import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { declaredNames } from '../check/source.js'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { CATALOG_FILE, CLI_DIR, readCatalog } from '../catalog/load.js'
import { catalogFromTypes } from '../catalog/installed.js'
import { compareParts, newComponents, type PartChange } from '../catalog/compare.js'
import { findPart } from '../catalog/search.js'
import { CATALOG_SCHEMA, type Catalog } from '../catalog/types.js'
import { installCommand, packageManagerOf } from '../project/packages.js'
import { findProjects, type Project } from '../project/project.js'
import { findLibrary, pubAddCommand } from '../project/pub.js'
import { compareVersions, findRelease, readPublishedFile } from '../project/registry.js'
import { count } from '../text.js'
import { interfaceFiles } from './check.js'
import { usesOf } from './describe.js'

/** `refraction update` says what a newer version changes for this project. It edits nothing. */
export async function update(context: Context, options: { to?: string }): Promise<Result> {
  const { io } = context
  const projects = findProjects(io.cwd)
  if (projects.length > 1) throw new CliError(`${count(projects.length, 'package')} here use Refraction.`, 'Run this inside one of them. `refraction doctor` lists them.')
  const [project] = projects
  const installed = project.library && findLibrary(project.dir, project.library)
  if (!installed) throw new CliError('Refraction is not installed here.', 'refraction doctor')

  const release = await findRelease(io, installed.name, options.to)
  const { name, version } = installed
  if (release.version === version) return { data: { package: name, from: version, to: version }, text: `${name} ${version} is the version you asked for already.` }
  // A registry's latest is its newest finished release, and a pre-release of the next one is ahead of it.
  if (!options.to || options.to === 'latest') {
    if (compareVersions(release.version, version) < 0) return { data: { package: name, from: version, to: version, latest: release.version }, text: `${name} ${version} is newer than the latest release, ${release.version}.` }
  }

  const command = project.kind === 'pub' ? pubAddCommand([`${name}:^${release.version}`]) : installCommand(packageManagerOf(project.dir), [`${name}@${release.version}`])
  const to = parseCatalog(await readPublishedFile(io, release, `${CLI_DIR}/${CATALOG_FILE}`))
  const head = `${name} ${version} → ${release.version}`
  if (!to) {
    return {
      data: { package: name, from: version, to: release.version, command, compared: false },
      text: `${head}\n\n${release.version} has no catalogue, so what changed can not be listed. Read the release notes, then run:\n  ${command}`,
    }
  }
  const own = readCatalog(join(installed.dir, CLI_DIR, CATALOG_FILE))
  // Without a catalogue of its own, the installed version still says which names it exports.
  const from = own ?? (project.kind === 'pub' ? undefined : catalogFromTypes(installed, to))
  if (!from) {
    return {
      data: { package: name, from: version, to: release.version, command, compared: false },
      text: `${head}\n\n${version} has no catalogue and no types to read, so what changed can not be listed. Read the release notes, then run:\n  ${command}`,
    }
  }
  const used = new Map(usesOf(project, from).map((use) => [use.name, use.files]))
  const changes = compareParts(from, to, [...used.keys()]).map((change) => ({ ...change, files: used.get(change.name)! }))
  const added = newComponents(from, to)
  const replaced = ownComponents(project).filter((component) => !from.exports[component.name] && findPart(to, component.name))
  const breaking = changes.filter((change) => change.breaking.length)
  const compared = own ? 'props' : 'names'
  const blocks = [
    head,
    breaking.length ? `Needs a change in your code:\n${breaking.map((change) => describeChange(change, change.breaking)).join('\n')}` : own ? 'Nothing you use was removed or changed its type.' : 'Every name you import is still exported.',
    ...(own ? [] : [`${version} came without a catalogue, so props are not compared. After updating, your type check shows what else changed.`]),
    ...optional('New on components you use', changes.filter((change) => change.added.length).map((change) => `  ${change.name}: ${change.added.join(', ')}`)),
    ...optional('Now in Refraction, and written here too', replaced.map((component) => `  ${component.name} (${component.file})`)),
    ...optional('New components', [`  ${added.join(', ')}`].filter(() => added.length)),
    `To update:\n  ${command}`,
  ]
  return { data: { package: name, from: version, to: release.version, command, compared, changes, replaced, newComponents: added }, text: blocks.join('\n\n') }
}

/** The components a project shares between its own files. */
function ownComponents(project: Project): { name: string; file: string }[] {
  return interfaceFiles(project).flatMap((file) =>
    declaredNames(project, file, readFileSync(join(project.dir, file), 'utf8')).map((name) => ({ name, file })),
  )
}

function optional(title: string, lines: string[]): string[] {
  return lines.length ? [`${title}:\n${lines.join('\n')}`] : []
}

function describeChange({ name, files }: PartChange & { files: string[] }, lines: string[]): string {
  return [`  ${name} (${files.join(', ')})`, ...lines.map((line) => `    ${line}`)].join('\n')
}

function parseCatalog(text: string | undefined): Catalog | undefined {
  const catalog = text === undefined ? undefined : (JSON.parse(text) as Catalog)
  return catalog?.schema === CATALOG_SCHEMA ? catalog : undefined
}
