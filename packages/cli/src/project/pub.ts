import { existsSync, readFileSync, realpathSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parse } from 'yaml'
import { ancestors, findInstalled, type Installed } from './packages.js'

/** The Flutter library, on pub.dev. */
export const FLUTTER = 'refraction_ui'
/** Everything Refraction publishes to pub.dev that has components. */
export const PUB_LIBRARIES = [FLUTTER]
export const PUBSPEC = 'pubspec.yaml'
const PACKAGE_CONFIG = join('.dart_tool', 'package_config.json')
/** A member of a pub workspace is resolved together with the others, at the workspace's root. */
const WORKSPACE = 'workspace'

export interface Pubspec {
  name?: string
  version?: unknown
  resolution?: string
  environment?: { sdk?: string; flutter?: string }
  dependencies?: Record<string, unknown> | null
  dev_dependencies?: Record<string, unknown> | null
  dependency_overrides?: Record<string, unknown> | null
  /** Settings for this command, as under the same key of a package.json. */
  refraction?: unknown
}

export function readPubspec(dir: string): Pubspec | undefined {
  const file = join(dir, PUBSPEC)
  if (!existsSync(file)) return undefined
  try {
    return (parse(readFileSync(file, 'utf8')) ?? {}) as Pubspec
  } catch (error) {
    throw new Error(`${file} is not valid YAML: ${(error as Error).message}`)
  }
}

/** How a pubspec asks for a package: a version range, or where else it comes from. */
export function declaredSource(pubspec: Pubspec, name: string): string | undefined {
  // An override is the one pub takes, whatever the dependencies say.
  const all = { ...pubspec.dev_dependencies, ...pubspec.dependencies, ...pubspec.dependency_overrides }
  if (!Object.hasOwn(all, name)) return undefined
  const entry = all[name]
  if (typeof entry === 'string') return entry
  // With nothing after the name, pub takes any version.
  if (!entry || typeof entry !== 'object') return 'any'
  const source = entry as { path?: string; git?: unknown; version?: string }
  if (source.path) return `path ${source.path}`
  return source.git ? 'git' : (source.version ?? 'any')
}

export function isPub(name: string): boolean {
  return PUB_LIBRARIES.includes(name)
}

export interface PackageConfig {
  packages: { name: string; rootUri: string }[]
  /** The Dart SDK that resolved the packages. */
  generatorVersion?: string
  flutterVersion?: string
}

/** What `pub get` resolved for the Dart package that `dir` is in. */
export function findPackageConfig(dir: string): { file: string; config: PackageConfig } | undefined {
  const root = ancestors(dir).find((folder) => existsSync(join(folder, PUBSPEC)))
  if (!root) return undefined
  const folders = readPubspec(root)?.resolution === WORKSPACE ? ancestors(root) : [root]
  const file = folders.map((folder) => join(folder, PACKAGE_CONFIG)).find((candidate) => existsSync(candidate))
  return file ? { file, config: JSON.parse(readFileSync(file, 'utf8')) as PackageConfig } : undefined
}

/** The copy of a Dart package that code in `dir` would import. */
export function findPubInstalled(dir: string, name: string): Installed | undefined {
  const found = findPackageConfig(dir)
  const entry = found?.config.packages.find((candidate) => candidate.name === name)
  if (!found || !entry) return undefined
  // A root that is not a whole URI is relative to the folder the file is in.
  const link = entry.rootUri.startsWith('file:') ? fileURLToPath(entry.rootUri) : resolve(dirname(found.file), entry.rootUri)
  const version = readPubspec(link)?.version
  return version === undefined ? undefined : { name, version: String(version), dir: realpathSync(link), link }
}

/** The installed copy of a Refraction library, from npm or from pub. */
export function findLibrary(dir: string, name: string): Installed | undefined {
  return isPub(name) ? findPubInstalled(dir, name) : findInstalled(dir, name)
}

/** The command that makes a pubspec ask for these packages. */
export function pubAddCommand(packages: string[]): string {
  return ['flutter', 'pub', 'add', ...packages].join(' ')
}
