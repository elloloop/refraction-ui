import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join, resolve, sep } from 'node:path'
import { CATALOG_SCHEMA, type Catalog, type Component, type Framework, type Part, type TypeShape } from '../catalog/types.js'
import { readDocsPage, type DocsPage, type PropsTable } from './docs-page.js'
import { createProgram } from './program.js'
import { readExports, type ReadExport } from './components.js'
import { codeIn, readsOf } from './reads.js'
import { ownDefaultsOf } from './own-defaults.js'
import { settingsOf } from './settings.js'
import { readTokens, type ColorScale } from './tokens.js'

export interface GenerateOptions {
  framework: Framework
  package: string
  version: string
  /** Specifier to entry file, root first: `{ '@refraction-ui/react': '…/dist/index.d.ts' }`. */
  entries: Record<string, string>
  /** Each component's docs page and story live in a folder here. */
  docsDir: string
  docsUrl: string
  stylesheet: string
  /** The Tailwind preset's colours, which name the utility for each colour token. */
  colors: ColorScale
  /** The folders with the code of one component alone, such as its adapter and its core. */
  codeOf: (origin: string) => string[]
}

/** Docs folders that are not named after the package they document. */
const PACKAGE_OF_PAGE: Record<string, string> = { 'sidebar-component': 'sidebar' }
const PAGE_OF_PACKAGE = new Map(Object.entries(PACKAGE_OF_PAGE).map(([page, name]) => [name, page]))
/** The docs folder that documents a component. */
export function pageFolder(id: string): string {
  return PAGE_OF_PACKAGE.get(id) ?? id
}

const STORY_CATEGORY = /title:\s*(['"])([^/'"]+)\/[^'"]+\1/
const UNCATEGORISED = 'Other'

export function generateCatalog(options: GenerateOptions): Catalog {
  const { framework, entries, docsDir } = options
  const prefix = `${framework}-`
  const roots = Object.values(entries).map((entry) => resolve(entry, '..'))
  const isLibraryFile = (path: string) => roots.some((root) => resolve(path).startsWith(root + sep)) && !path.includes('/node_modules/')
  const originOf = (path: string) => {
    const root = roots.find((candidate) => resolve(path).startsWith(candidate + sep))
    const parts = root ? resolve(path).slice(root.length + 1).split(sep) : []
    return (parts[0] === 'internal' ? parts[1] : parts[0]) ?? ''
  }

  const program = createProgram(Object.values(entries))
  const exports: Catalog['exports'] = {}
  const typeExports: Catalog['typeExports'] = {}
  const byOrigin = new Map<string, { parts: Part[]; types: Map<string, TypeShape> }>()
  for (const [from, entry] of Object.entries(entries)) {
    for (const read of readExports(program, entry, isLibraryFile, originOf)) {
      const record = read.typeOnly ? typeExports : exports
      ;(record[read.name] ??= []).push(from)
      addPart(byOrigin, read, from)
    }
  }

  const components = [...byOrigin].map(([origin, { parts, types }]) => {
    const id = origin.startsWith(prefix) ? origin.slice(prefix.length) : origin
    const folder = join(docsDir, pageFolder(id))
    const pageFile = join(folder, 'page.tsx')
    const page = existsSync(pageFile) ? readDocsPage(readFileSync(pageFile, 'utf8'), framework) : undefined
    if (page) applyDocs(parts, types, page)
    const code = options.codeOf(origin)
    applyOwnDefaults(parts, code)
    const reads = readsOf(code)
    const settings = settingsOf(code)
    const component = { ...toComponent(id, parts, [...types.values()], page, folder, options.docsUrl), ...(reads.length ? { reads } : {}), ...(settings.length ? { settings } : {}) }
    // The examples are React code, and only the React package can draw them.
    return framework === 'react' ? component : { ...component, examples: [] }
  })

  return {
    schema: CATALOG_SCHEMA,
    package: options.package,
    version: options.version,
    framework,
    components: components.sort((a, b) => a.id.localeCompare(b.id)),
    exports,
    typeExports,
    tokens: readTokens(readFileSync(options.stylesheet, 'utf8'), options.colors),
  }
}

function addPart(byOrigin: Map<string, { parts: Part[]; types: Map<string, TypeShape> }>, read: ReadExport, from: string): void {
  // Without an origin it is another library's, passed on: an export, and not a component of this one.
  if (!read.part || !read.origin) return
  let entry = byOrigin.get(read.origin)
  if (!entry) byOrigin.set(read.origin, (entry = { parts: [], types: new Map() }))
  // The same component from two entry points is listed once, under the first.
  if (entry.parts.some((part) => part.name === read.name)) return
  const { name, ...rest } = read.part
  entry.parts.push({ name, from, ...rest })
  for (const type of read.types) if (!entry.types.has(type.name)) entry.types.set(type.name, type)
}

/** Adds the defaults and descriptions that only the docs page has. */
function applyDocs(parts: Part[], types: Map<string, TypeShape>, page: DocsPage): void {
  for (const table of page.tables) {
    const named = partsNamed(table, parts)
    const owners = named.length ? named : parts
    const props = [...owners.flatMap((part) => part.props), ...[...types.values()].flatMap((type) => type.members ?? [])]
    for (const row of table.rows) {
      const part = parts.find((candidate) => candidate.name === row.name)
      if (part && row.description) part.description ??= row.description
      for (const prop of props.filter((candidate) => candidate.name === row.name)) {
        if (row.default !== undefined) prop.default ??= row.default
        if (row.description) prop.description ??= row.description
      }
    }
  }
}

/** Puts right a default that was taken from a table a part shares with the component it wraps. */
function applyOwnDefaults(parts: Part[], code: string[]): void {
  const defaults = ownDefaultsOf(code.flatMap(codeIn))
  for (const part of parts) {
    for (const prop of part.props) {
      const own = defaults.get(part.name)?.get(prop.name)
      if (own !== undefined && prop.default !== undefined) prop.default = own
    }
  }
}

/** A table headed "DialogContent props" is about that part only. */
function partsNamed(table: PropsTable, parts: Part[]): Part[] {
  const words = new Set(table.heading.split(/[^A-Za-z0-9]+/))
  return parts.filter((part) => words.has(part.name))
}

function toComponent(id: string, parts: Part[], types: TypeShape[], page: DocsPage | undefined, folder: string, docsUrl: string): Component {
  const name = id.replace(/-/g, '')
  const main = parts.findIndex((part) => part.name.toLowerCase() === name)
  if (main > 0) parts.unshift(...parts.splice(main, 1))
  return {
    id,
    title: page?.title || parts[0].name,
    category: categoryOf(folder),
    summary: page?.summary || parts[0].description || '',
    ...(page ? { docsUrl: `${docsUrl}/components/${folder.split(sep).pop()}/` } : {}),
    parts,
    types: types.sort((a, b) => a.name.localeCompare(b.name)),
    usage: page?.usage ?? [],
    examples: page?.examples ?? [],
  }
}

/** The category a component's story files it under, which every framework's catalogue shares. */
export function categoryOf(folder: string): string {
  if (!existsSync(folder)) return UNCATEGORISED
  const story = readdirSync(folder).find((file) => file.endsWith('.stories.tsx'))
  return (story && STORY_CATEGORY.exec(readFileSync(join(folder, story), 'utf8'))?.[2]) ?? UNCATEGORISED
}
