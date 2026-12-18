import { basename, dirname, join, relative } from 'node:path'
import { CliError } from '../io.js'
import { ancestors, declaredRange, LIBRARIES, readManifest, type Manifest } from './packages.js'
import { listFiles } from './files.js'

/** One package that uses Refraction, with its own files. */
export interface Project {
  name: string
  dir: string
  manifest: Manifest
  /** The published library it declares, or `undefined` when it declares none. */
  library?: string
  /** Relative to `dir`, without the files of packages nested in it. */
  files: string[]
}

/** The nearest folder at or above `dir` with a package.json. */
export function packageRoot(dir: string): string | undefined {
  return ancestors(dir).find((folder) => readManifest(folder))
}

/**
 * The projects a command is about. Inside a package, that package. At the root of a
 * workspace that does not use Refraction itself, every package under it that does.
 */
export function findProjects(cwd: string): Project[] {
  const root = packageRoot(cwd)
  if (!root) throw new CliError(`No package.json at or above ${cwd}.`, 'Run this in your app, or start one with `refraction create`.')
  const files = listFiles(root)
  const nested = files.filter((file) => basename(file) === 'package.json' && file !== 'package.json').map(dirname)
  const own = toProject(root, files, nested)
  if (own.library) return [own]
  const inner = nested
    .map((dir) => toProject(join(root, dir), under(files, dir), under(nested, dir)))
    .filter((project) => project.library)
  return inner.length ? inner : [own]
}

function under(paths: string[], dir: string): string[] {
  return paths.filter((path) => path.startsWith(`${dir}/`)).map((path) => path.slice(dir.length + 1))
}

function toProject(dir: string, files: string[], nested: string[]): Project {
  const manifest = readManifest(dir) ?? {}
  const library = LIBRARIES.find((name) => declaredRange(manifest, name))
  return {
    name: manifest.name ?? basename(dir),
    dir,
    manifest,
    ...(library ? { library } : {}),
    files: files.filter((file) => !nested.some((folder) => file.startsWith(`${folder}/`))),
  }
}

/** How to name a project's file to someone standing in `cwd`. */
export function displayPath(cwd: string, project: Project, file: string): string {
  return relative(cwd, join(project.dir, file)) || file
}
