import { basename, dirname, join, relative } from 'node:path'
import { CliError } from '../io.js'
import { ancestors, declaredRange, LIBRARIES, readManifest, type Manifest } from './packages.js'
import { listFiles } from './files.js'
import { declaredSource, PUB_LIBRARIES, PUBSPEC, readPubspec } from './pub.js'

const MANIFESTS = ['package.json', PUBSPEC]

/** One package that uses Refraction, with its own files. */
export interface Project {
  /** An npm package, or a Dart one. */
  kind: 'npm' | 'pub'
  name: string
  dir: string
  manifest: Manifest
  /** The published library it declares, or `undefined` when it declares none. */
  library?: string
  /** Relative to `dir`, without the files of packages nested in it. */
  files: string[]
}

/** The nearest folder at or above `dir` with a package.json or a pubspec.yaml. */
export function packageRoot(dir: string): string | undefined {
  return ancestors(dir).find((folder) => readManifest(folder) || readPubspec(folder))
}

/** The Refraction library that the package in `dir` declares. A Dart package's pubspec is asked first. */
export function declaredLibrary(dir: string): string | undefined {
  const pubspec = readPubspec(dir)
  const manifest = readManifest(dir)
  return PUB_LIBRARIES.find((name) => pubspec && declaredSource(pubspec, name) !== undefined) ?? LIBRARIES.find((name) => manifest && declaredRange(manifest, name))
}

/**
 * The projects a command is about. Inside a package, that package. At the root of a
 * workspace that does not use Refraction itself, every package under it that does.
 */
export function findProjects(cwd: string): Project[] {
  const root = packageRoot(cwd)
  if (!root) throw new CliError(`No package.json at or above ${cwd}, nor a pubspec.yaml.`, 'Run this in your app, or start one with `refraction create`.')
  const files = listFiles(root)
  const nested = [...new Set(files.filter((file) => MANIFESTS.includes(basename(file)) && dirname(file) !== '.').map(dirname))]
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

/** A folder with both a pubspec and a package.json is a Dart package when its pubspec is the one that asks for Refraction. */
export function kindOf(dir: string): Project['kind'] {
  return readPubspec(dir) !== undefined && (PUB_LIBRARIES.includes(declaredLibrary(dir) ?? '') || !readManifest(dir)) ? 'pub' : 'npm'
}

function toProject(dir: string, files: string[], nested: string[]): Project {
  const pubspec = readPubspec(dir)
  const library = declaredLibrary(dir)
  const kind = kindOf(dir)
  const manifest: Manifest = kind === 'pub' ? { name: pubspec!.name, refraction: pubspec!.refraction } : (readManifest(dir) ?? {})
  return {
    kind,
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
