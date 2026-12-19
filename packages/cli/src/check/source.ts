import type { Catalog } from '../catalog/types.js'
import type { Project } from '../project/project.js'
import { DART_FILE, scanDart } from '../source/dart.js'
import { ASTRO_FILE, scanFile, SCRIPT_FILE } from '../source/scan.js'
import { checkDartFile } from './dart.js'
import { checkFile, type Finding } from './rules.js'

/** The files a project's interface is written in: Dart for a Dart package, scripts and Astro for an npm one. */
export function isInterfaceFile(project: Project, file: string): boolean {
  return project.kind === 'pub' ? DART_FILE.test(file) && !GENERATED.test(file) : SCRIPT_FILE.test(file) || ASTRO_FILE.test(file)
}

/** Written by a tool, and written again by it whatever a person changes. */
const GENERATED = /\.(g|freezed|gen|gr|mocks|config)\.dart$/

/** What the rules find in one file of a project, in the language that project is written in. */
export function checkSource(project: Project, file: string, source: string, catalog: Catalog): { findings: Finding[]; error?: string } {
  if (project.kind === 'pub') return { findings: checkDartFile(scanDart(source), catalog) }
  const scan = scanFile(file, source)
  return { findings: checkFile(scan, catalog), ...(scan.error ? { error: scan.error } : {}) }
}

/** The names from the library that one file uses. */
export function usedNames(project: Project, file: string, source: string, catalog: Catalog | undefined): string[] {
  const library = project.library!
  if (project.kind === 'pub') {
    const scan = scanDart(source)
    if (!catalog || !scan.imports.some((imported) => imported.source.startsWith(`package:${library}/`))) return []
    return [...scan.names].filter((name) => Object.hasOwn(catalog.exports, name))
  }
  return scanFile(file, source)
    .imports.filter(({ source: from, name, typeOnly }) => !typeOnly && name !== '*' && (from === library || from.startsWith(`${library}/`)))
    .map(({ name }) => name)
}

/** The classes and components one file shares with the rest of its project. */
export function declaredNames(project: Project, file: string, source: string): string[] {
  const declared = project.kind === 'pub' ? scanDart(source).classes : scanFile(file, source).components
  return declared.filter((declaration) => declaration.exported).map((declaration) => declaration.name)
}
