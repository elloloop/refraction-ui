import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import type { Context } from '../context.js'
import { CliError } from '../io.js'
import { loadCatalog } from '../catalog/load.js'
import type { Catalog } from '../catalog/types.js'
import { checkSource } from '../check/source.js'
import { interfaceFiles } from '../commands/check.js'
import { usesOf } from '../commands/describe.js'
import { findPart } from '../catalog/search.js'
import { findInstalled, installCommand, packageManagerOf, readManifest, TAILWIND_CONFIG, type Installed } from '../project/packages.js'
import type { Project } from '../project/project.js'
import { compareVersions, findRelease } from '../project/registry.js'
import { colorSource, fullColorOf, readStyles, scansLibrary, setsBorderColor, tokenValues, type ColorSource, type Styles } from '../project/styles.js'
import { count } from '../text.js'

export type Status = 'ok' | 'info' | 'warn' | 'fail'

export interface Check {
  name: string
  status: Status
  message: string
  fix?: string
}

export interface DoctorOptions {
  offline?: boolean
}

/** The Tailwind version that stopped giving borders a colour of their own. */
const TEXT_COLOR_BORDERS = '4.0.0'
const LISTED_TOKENS = 8
const LISTED_IMPORTS = 5

/** Everything doctor looks at in one project, in the order a person would fix it. */
export async function checkProject(context: Context, project: Project, options: DoctorOptions): Promise<Check[]> {
  if (!project.library) {
    const command = installCommand(packageManagerOf(project.dir), [loadCatalog(context).catalog.package])
    return [{ name: 'library', status: 'fail', message: 'Refraction is not a dependency of this package.', fix: command }]
  }
  const installed = findInstalled(project.dir, project.library)
  if (!installed) {
    return [{ name: 'library', status: 'fail', message: `${project.library} is declared but not installed.`, fix: `${packageManagerOf(project.dir)} install` }]
  }
  const { catalog, note } = loadCatalog(context, project.dir)
  return [
    { name: 'library', status: 'ok', message: `${installed.name} ${installed.version} is installed.` },
    ...(note ? [{ name: 'catalogue', status: 'info', message: note, fix: 'refraction update' } as const] : []),
    ...(options.offline ? [] : [await checkLatest(context, installed)]),
    ...checkPeers(project, installed),
    ...checkStyles(project, catalog),
    checkImports(project, catalog),
  ]
}

export async function checkLatest({ io }: Context, { name, version }: Installed): Promise<Check> {
  try {
    const latest = (await findRelease(io, name)).version
    if (compareVersions(version, latest) >= 0) return { name: 'latest', status: 'ok', message: 'This is the latest version.' }
    return { name: 'latest', status: 'info', message: `${latest} is out.`, fix: 'refraction update' }
  } catch (error) {
    if (!(error instanceof CliError)) throw error
    return { name: 'latest', status: 'info', message: `Could not look up the latest version. ${error.message}` }
  }
}

function checkPeers(project: Project, installed: Installed): Check[] {
  const manifest = readManifest(installed.dir) as { peerDependencies?: Record<string, string>; peerDependenciesMeta?: Record<string, { optional?: boolean }> }
  return Object.entries(manifest.peerDependencies ?? {}).flatMap(([name, range]): Check[] => {
    const found = findInstalled(project.dir, name)
    const optional = manifest.peerDependenciesMeta?.[name]?.optional
    if (!found) {
      if (optional) return []
      return [{ name: 'peer', status: 'fail', message: `${name} ${range} is needed and is not installed.`, fix: installCommand(packageManagerOf(project.dir), [name]) }]
    }
    const minimum = /^>=\s*([\d.]+)$/.exec(range)?.[1]
    if (minimum && compareVersions(found.version, minimum) < 0) {
      return [{ name: 'peer', status: 'fail', message: `${name} ${found.version} is installed and ${installed.name} needs ${range}.`, fix: installCommand(packageManagerOf(project.dir), [`${name}@latest`]) }]
    }
    return [{ name: 'peer', status: 'ok', message: `${name} ${found.version} works with it.` }]
  })
}

function checkStyles(project: Project, catalog: Catalog): Check[] {
  const library = catalog.package
  if (project.manifest.peerDependencies?.[library]) {
    return [{ name: 'styles', status: 'info', message: 'This package is used by apps, and they provide the theme. Run doctor in the app to check it.' }]
  }
  const styles = readStyles(project)
  if (!styles.sheets.length && !styles.configs.length) {
    return [{ name: 'styles', status: 'info', message: 'There is no stylesheet in this package, so the app that uses it has to provide the theme.' }]
  }
  const tailwind = findInstalled(project.dir, 'tailwindcss')
  if (!tailwind) {
    return [{ name: 'tailwind', status: 'fail', message: 'Tailwind CSS is not installed, and the components are styled with its classes.', fix: installCommand(packageManagerOf(project.dir), ['tailwindcss'], true) }]
  }
  const colors = colorSource(styles)
  const values = tokenValues(styles)
  return [
    { name: 'tailwind', status: 'ok', message: `Tailwind CSS ${tailwind.version} is installed.` },
    checkClasses(styles, library),
    checkColors(styles, colors),
    // A project with colours of its own gives Tailwind those, so only what is read by name matters.
    ...(colors === 'own' ? [] : [checkTokens(values, catalog), ...(colors === 'preset' ? checkFormat(values, catalog) : [])]),
    checkReads(project, values, catalog),
    ...(compareVersions(tailwind.version, TEXT_COLOR_BORDERS) >= 0 ? [checkBorders(styles)] : []),
  ]
}

function checkBorders(styles: Styles): Check {
  if (setsBorderColor(styles)) return { name: 'borders', status: 'ok', message: 'Borders have the theme colour.' }
  return { name: 'borders', status: 'warn', message: 'Tailwind 4 draws borders in the colour of the text, because no base style gives them the theme colour.', fix: 'refraction init' }
}

function checkClasses(styles: Styles, library: string): Check {
  if (scansLibrary(styles, library)) return { name: 'classes', status: 'ok', message: `Tailwind reads the classes ${library} uses.` }
  const [config] = styles.configs
  const fix = config ? `Add './node_modules/${library}/dist/**/*.js' to \`content\` in ${config.path}.` : 'refraction init'
  if (styles.incomplete) return { name: 'classes', status: 'warn', message: `Nothing here tells Tailwind to read ${library}, unless a preset that could not be found does.`, fix }
  return { name: 'classes', status: 'fail', message: `Tailwind does not read ${library}, so its components have no styles.`, fix }
}

function checkColors({ configs }: Styles, colors: ColorSource): Check {
  if (colors === 'preset') return { name: 'colours', status: 'ok', message: "Tailwind has the theme colours from Refraction's preset." }
  if (colors === 'own') return { name: 'colours', status: 'ok', message: 'Tailwind has theme colours that this project defines itself.' }
  const fix = configs.length ? `Add refractionPreset from ${TAILWIND_CONFIG} to \`presets\` in ${configs[0].path}.` : 'refraction init'
  if (colors === 'unknown') return { name: 'colours', status: 'warn', message: 'No theme colours were found, unless a preset that could not be found has them.', fix }
  return { name: 'colours', status: 'fail', message: 'Tailwind has no theme colours, so classes such as bg-primary do nothing.', fix }
}

function checkTokens(values: Map<string, string[]>, catalog: Catalog): Check {
  const needed = catalog.tokens.filter((token) => token.color).map((token) => token.name)
  const missing = needed.filter((name) => !values.has(name))
  if (!missing.length) return { name: 'tokens', status: 'ok', message: needed.length === 1 ? 'The one colour token has a value.' : `All ${count(needed.length, 'colour token')} have a value.` }
  return {
    name: 'tokens',
    status: missing.includes('--primary') ? 'fail' : 'warn',
    message: `${missing.length} of the ${count(needed.length, 'colour token')} ${missing.length === 1 ? 'has' : 'have'} no value: ${shortList(missing)}.`,
    fix: `Import '${catalog.package}/styles.css' before your own tokens, or give these a value. \`refraction tokens <word>\` shows the defaults.`,
  }
}

function shortList(items: string[]): string {
  return `${items.slice(0, LISTED_TOKENS).join(', ')}${items.length > LISTED_TOKENS ? ` and ${items.length - LISTED_TOKENS} more` : ''}`
}

/** The preset reads every colour token as `hsl(var(--name))`, so a whole colour in one breaks its classes. */
function checkFormat(values: Map<string, string[]>, catalog: Catalog): Check[] {
  const wrong = catalog.tokens.flatMap((token) => {
    const color = token.color ? fullColorOf(values, token.name) : undefined
    return color ? [`${token.name} (${color})`] : []
  })
  if (!wrong.length) return []
  return [
    {
      name: 'format',
      status: 'fail',
      message: `${count(wrong.length, 'colour token')} ${wrong.length === 1 ? 'holds a whole colour' : 'hold whole colours'}, and Refraction reads each as hsl(var(--name)): ${shortList(wrong)}.`,
      fix: 'Write the three HSL numbers alone, such as `--primary: 250 50% 50%`.',
    },
  ]
}

/** What the components this project uses read by name, and so need wherever they are drawn. */
function checkReads(project: Project, values: Map<string, string[]>, catalog: Catalog): Check {
  const used = new Map(usesOf(project).flatMap(({ name }) => {
    const component = findPart(catalog, name)?.component
    return component?.reads ? [[component.id, component] as const] : []
  }))
  const problems = [...used.values()].flatMap(({ title, reads = [] }) =>
    reads.flatMap((read) => {
      const name = /--[\w-]+/.exec(read)![0]
      if (!values.has(name)) return [`${title} reads ${read}, and ${name} has no value here.`]
      const color = read.startsWith('hsl(') ? fullColorOf(values, name) : undefined
      return color ? [`${title} reads ${read}, and ${name} is a whole colour here (${color}).`] : []
    }),
  )
  if (!problems.length) return { name: 'reads', status: 'ok', message: 'Every token that a component used here reads by name has a value it can read.' }
  return {
    name: 'reads',
    status: 'warn',
    message: `${count(problems.length, 'token')} that components used here read by name ${problems.length === 1 ? 'has' : 'have'} no value they can read:\n${problems.join('\n')}`,
    fix: 'Give each a value next to your other tokens (inside hsl() the three HSL numbers, such as 250 50% 50%), or pass the component another colour where it takes one.',
  }
}

export function checkImports(project: Project, catalog: Catalog): Check {
  const mention = project.kind === 'pub' ? `package:${catalog.package}/` : '@refraction-ui/'
  const broken = interfaceFiles(project).flatMap((file) => {
    const source = readFileSync(join(project.dir, file), 'utf8')
    if (!source.includes(mention)) return []
    return checkSource(project, file, source, catalog)
      .findings.filter((finding) => finding.severity === 'error')
      .map((finding) => `${file}:${finding.line} ${finding.message}`)
  })
  if (!broken.length) return { name: 'imports', status: 'ok', message: 'Every import from Refraction exists.' }
  return {
    name: 'imports',
    status: 'fail',
    message: `${count(broken.length, 'import')} from Refraction will not work:\n${broken.slice(0, LISTED_IMPORTS).join('\n')}`,
    fix: 'refraction check',
  }
}
