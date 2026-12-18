import { parse } from '@babel/parser'
import type * as t from '@babel/types'
import { existsSync, readFileSync, statSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { readManifest, type Installed } from '../project/packages.js'
import { readTokens } from '../generate/tokens.js'
import type { Catalog } from './types.js'

type Kind = 'value' | 'type'
type Names = Map<string, Kind>

/** A file a re-export may point at, for the specifier as it is written. */
const ENDINGS = ['', '.d.ts', '.ts', '.tsx', '/index.d.ts', '/index.ts']
const SCRIPT_ENDING = /\.[cm]?js$/
const TYPES_FILE = /\.d\.[cm]?ts$/
const TYPESCRIPT_FILE = /\.[cm]?tsx?$/

function resolveModule(from: string, specifier: string): string | undefined {
  if (!specifier.startsWith('.')) return undefined
  const path = resolve(dirname(from), specifier)
  // Types are imported under the name of the script they describe.
  const candidates = [...ENDINGS.map((ending) => path + ending), ...ENDINGS.map((ending) => path.replace(SCRIPT_ENDING, '') + ending)]
  return candidates.find((candidate) => statSync(candidate, { throwIfNoEntry: false })?.isFile())
}

const TYPE_DECLARATIONS = new Set(['TSInterfaceDeclaration', 'TSTypeAliasDeclaration'])

function declaredNames(node: t.Statement): string[] {
  if (node.type === 'VariableDeclaration') return node.declarations.flatMap((declaration) => (declaration.id.type === 'Identifier' ? [declaration.id.name] : []))
  const id = (node as { id?: t.Node | null }).id
  return id?.type === 'Identifier' ? [id.name] : []
}

/** Reads the names a module exports, following its re-exports. */
class ExportReader {
  private readonly modules = new Map<string, Names>()

  read(file: string): Names {
    const known = this.modules.get(file)
    if (known) return known
    const names: Names = new Map()
    // Stored before it is filled, so that two modules that export each other end.
    this.modules.set(file, names)
    if (!TYPESCRIPT_FILE.test(file)) return names
    const program = parse(readFileSync(file, 'utf8'), { sourceType: 'module', errorRecovery: true, plugins: [['typescript', { dts: TYPES_FILE.test(file) }]] }).program
    const local: Names = new Map()
    const imported = new Map<string, { source: string; name: string; kind?: Kind }>()
    for (const node of program.body) {
      if (node.type === 'ImportDeclaration') {
        for (const specifier of node.specifiers) {
          const name = specifier.type === 'ImportSpecifier' ? (specifier.imported.type === 'Identifier' ? specifier.imported.name : specifier.imported.value) : 'default'
          const typeOnly = node.importKind === 'type' || (specifier.type === 'ImportSpecifier' && specifier.importKind === 'type')
          imported.set(specifier.local.name, { source: node.source.value, name, ...(typeOnly ? { kind: 'type' } : {}) })
        }
      }
      const declaration = node.type === 'ExportNamedDeclaration' ? node.declaration : node
      if (declaration && declaration.type !== 'ImportDeclaration') {
        for (const name of declaredNames(declaration as t.Statement)) local.set(name, TYPE_DECLARATIONS.has(declaration.type) ? 'type' : 'value')
      }
    }
    const kindOf = (name: string): Kind => {
      const from = imported.get(name)
      if (!from) return local.get(name) ?? 'value'
      const module = resolveModule(file, from.source)
      return from.kind ?? (module ? this.read(module).get(from.name) : undefined) ?? 'value'
    }

    for (const node of program.body) {
      if (node.type === 'ExportAllDeclaration') {
        const module = resolveModule(file, node.source.value)
        if (module) for (const [name, kind] of this.read(module)) if (name !== 'default' && !names.has(name)) names.set(name, node.exportKind === 'type' ? 'type' : kind)
      } else if (node.type === 'ExportNamedDeclaration') {
        if (node.declaration) for (const name of declaredNames(node.declaration as t.Statement)) names.set(name, local.get(name)!)
        const module = node.source ? resolveModule(file, node.source.value) : undefined
        for (const specifier of node.specifiers) {
          if (specifier.type !== 'ExportSpecifier') continue
          const exported = specifier.exported.type === 'Identifier' ? specifier.exported.name : specifier.exported.value
          const typeOnly = node.exportKind === 'type' || specifier.exportKind === 'type'
          // What comes from a file that is not TypeScript, such as an .astro component, is a value.
          const fromSource = module ? this.read(module).get(specifier.local.name) : undefined
          const kind = typeOnly ? 'type' : node.source ? (fromSource ?? 'value') : kindOf(specifier.local.name)
          names.set(exported, kind)
        }
      }
    }
    return names
  }
}

type Target = string | { types?: Target; import?: Target; default?: Target } | undefined

function entryFile(target: Target): string | undefined {
  if (typeof target === 'string' || target === undefined) return target
  return entryFile(target.types) ?? entryFile(target.import) ?? entryFile(target.default)
}

/** The entry points of a package that hold code, by the specifier they are imported with. */
function entries(installed: Installed): [string, string][] {
  const manifest = readManifest(installed.dir) as { exports?: Record<string, Target>; types?: string } | undefined
  const targets: Record<string, Target> = manifest?.exports ?? { '.': manifest?.types }
  return Object.entries(targets).flatMap(([subpath, target]): [string, string][] => {
    const file = entryFile(target)
    if (!file || !TYPESCRIPT_FILE.test(file) || !existsSync(join(installed.dir, file))) return []
    return [[subpath === '.' ? installed.name : `${installed.name}/${subpath.slice(2)}`, join(installed.dir, file)]]
  })
}

const read = new Map<string, Catalog | undefined>()

/**
 * A catalogue for a version that was published without one. Its names are exactly what that
 * version exports, read from its types; the props and examples are those of `newer`, for the
 * components both have.
 */
export function catalogFromTypes(installed: Installed, newer: Catalog): Catalog | undefined {
  const key = `${installed.dir}\n${newer.version}`
  if (!read.has(key)) read.set(key, build(installed, newer))
  return read.get(key)
}

function build(installed: Installed, newer: Catalog): Catalog | undefined {
  const found = entries(installed)
  if (!found.length) return undefined
  const reader = new ExportReader()
  const exports: Catalog['exports'] = {}
  const typeExports: Catalog['typeExports'] = {}
  for (const [from, file] of found) {
    for (const [name, kind] of reader.read(file)) {
      if (name !== 'default') ((kind === 'type' ? typeExports : exports)[name] ??= []).push(from)
    }
  }
  const components = newer.components.flatMap((component) => {
    const parts = component.parts.filter((part) => exports[part.name]).map((part) => ({ ...part, from: exports[part.name][0] }))
    return parts.length ? [{ ...component, parts }] : []
  })
  return { ...newer, version: installed.version, components, exports, typeExports, tokens: tokensOf(installed, newer) }
}

/** The tokens of the installed version's own default theme, named as the newer catalogue names them. */
function tokensOf(installed: Installed, newer: Catalog): Catalog['tokens'] {
  const sheet = join(installed.dir, 'dist', 'styles.css')
  if (!existsSync(sheet)) return newer.tokens
  const colors = Object.fromEntries(newer.tokens.flatMap((token) => (token.color ? [[token.color, `var(${token.name})`]] : [])))
  return readTokens(readFileSync(sheet, 'utf8'), colors)
}
