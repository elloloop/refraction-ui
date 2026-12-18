import { readFileSync } from 'node:fs'
import { join, relative } from 'node:path'
import type { Result } from '../io.js'
import type { Context } from '../context.js'
import { findInstalled } from '../project/packages.js'
import { findProjects, type Project } from '../project/project.js'
import { scanFile } from '../source/scan.js'
import { columns, count } from '../text.js'
import { interfaceFiles } from './check.js'

export interface Use {
  name: string
  files: string[]
}

/** What a project imports from the library, most used first. */
export function usesOf(project: Project): Use[] {
  const uses = new Map<string, Set<string>>()
  for (const file of project.library ? interfaceFiles(project) : []) {
    const source = readFileSync(join(project.dir, file), 'utf8')
    if (!source.includes(project.library!)) continue
    for (const { source: from, name, typeOnly } of scanFile(file, source).imports) {
      if (typeOnly || name === '*' || !(from === project.library || from.startsWith(`${project.library}/`))) continue
      uses.set(name, (uses.get(name) ?? new Set()).add(file))
    }
  }
  return [...uses].map(([name, files]) => ({ name, files: [...files] })).sort((a, b) => b.files.length - a.files.length || a.name.localeCompare(b.name))
}

/** `refraction describe` */
export function describe({ io }: Context): Result {
  const projects = findProjects(io.cwd).map((project) => ({
    name: project.name,
    dir: relative(io.cwd, project.dir) || '.',
    library: project.library,
    version: project.library && findInstalled(project.dir, project.library)?.version,
    uses: usesOf(project),
  }))
  const text = projects
    .map(({ name, dir, library, version, uses }) => {
      const head = `${name} (${dir}): ${library ? `${library} ${version ?? 'not installed'}` : 'does not use Refraction'}`
      return uses.length ? `${head}\n${columns(uses.map((use) => [use.name, count(use.files.length, 'file')]), '  ')}` : head
    })
    .join('\n\n')
  return { data: { projects }, text }
}
