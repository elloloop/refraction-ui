import { existsSync, readFileSync } from 'node:fs'
import { dirname, resolve } from 'node:path'
import ts from 'typescript'

/** An `.astro` file is read as the module its frontmatter would be. */
const ASTRO_MODULE = '.astro.ts'
/** The name a component file's default export gets, so a reader can recognise it. */
export const ASTRO_COMPONENT = '__AstroComponent'

const OPTIONS: ts.CompilerOptions = {
  module: ts.ModuleKind.ESNext,
  moduleResolution: ts.ModuleResolutionKind.Bundler,
  target: ts.ScriptTarget.ES2022,
  jsx: ts.JsxEmit.ReactJSX,
  allowImportingTsExtensions: true,
  strict: true,
  skipLibCheck: true,
  noEmit: true,
  types: [],
}

export function astroModule(source: string): string {
  const frontmatter = /^\s*---\r?\n([\s\S]*?)\r?\n---/.exec(source)?.[1] ?? ''
  const props = /\b(?:interface|type)\s+Props\b/.test(frontmatter) ? 'Props' : '{}'
  return `${frontmatter}\nexport default function ${ASTRO_COMPONENT}(props: ${props}): void {}\n`
}

/** A type-checked view of the entry files, where importing an `.astro` file works. */
export function createProgram(entries: string[]): ts.Program {
  const host = ts.createCompilerHost(OPTIONS)
  const readFile = host.readFile.bind(host)
  const fileExists = host.fileExists.bind(host)
  const isAstroModule = (path: string) => path.endsWith(ASTRO_MODULE)
  const astroFile = (path: string) => path.slice(0, -'.ts'.length)
  host.fileExists = (path) => (isAstroModule(path) ? existsSync(astroFile(path)) : fileExists(path))
  host.readFile = (path) =>
    isAstroModule(path) ? astroModule(readFileSync(astroFile(path), 'utf8')) : readFile(path)
  host.resolveModuleNameLiterals = (literals, containingFile, _redirect, options) =>
    literals.map(({ text }) => {
      if (text.startsWith('.') && text.endsWith('.astro')) {
        const resolvedFileName = `${resolve(dirname(containingFile), text)}.ts`
        return { resolvedModule: { resolvedFileName, extension: ts.Extension.Ts } }
      }
      return ts.resolveModuleName(text, containingFile, options, host)
    })
  return ts.createProgram(entries, OPTIONS, host)
}
