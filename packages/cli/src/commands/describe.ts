import { readFileSync } from 'node:fs'
import { join, relative } from 'node:path'
import type { Result } from '../io.js'
import type { Context } from '../context.js'
import { loadCatalog } from '../catalog/load.js'
import type { Catalog } from '../catalog/types.js'
import { usedNames } from '../check/source.js'
import { CliError } from '../io.js'
import { findProjects, type Project } from '../project/project.js'
import { findLibrary } from '../project/pub.js'
import { columns, count } from '../text.js'
import { interfaceFiles } from './check.js'

export interface Use {
  name: string
  files: string[]
}

/**
 * What a project uses from the library, most used first. A script names what it imports; Dart
 * imports a whole library, so there the names are those the catalogue says the library exports.
 */
export function usesOf(project: Project, catalog?: Catalog): Use[] {
  const uses = new Map<string, Set<string>>()
  for (const file of project.library ? interfaceFiles(project) : []) {
    const source = readFileSync(join(project.dir, file), 'utf8')
    if (!source.includes(project.library!)) continue
    for (const name of usedNames(project, file, source, catalog)) uses.set(name, (uses.get(name) ?? new Set()).add(file))
  }
  return [...uses].map(([name, files]) => ({ name, files: [...files] })).sort((a, b) => b.files.length - a.files.length || a.name.localeCompare(b.name))
}

/** The catalogue of what a project has installed, when it has one that can be read. */
function catalogOf(context: Context, project: Project): Catalog | undefined {
  try {
    return loadCatalog(context, project.dir).catalog
  } catch (error) {
    if (error instanceof CliError) return undefined
    throw error
  }
}

/** `refraction describe` */
export function describe(context: Context): Result {
  const { io } = context
  const projects = findProjects(io.cwd).map((project) => ({
    name: project.name,
    dir: relative(io.cwd, project.dir) || '.',
    library: project.library,
    version: project.library && findLibrary(project.dir, project.library)?.version,
    uses: usesOf(project, project.kind === 'pub' ? catalogOf(context, project) : undefined),
  }))
  const text = projects
    .map(({ name, dir, library, version, uses }) => {
      const head = `${name} (${dir}): ${library ? `${library} ${version ?? 'not installed'}` : 'does not use Refraction'}`
      return uses.length ? `${head}\n${columns(uses.map((use) => [use.name, count(use.files.length, 'file')]), '  ')}` : head
    })
    .join('\n\n')
  return { data: { projects }, text }
}
