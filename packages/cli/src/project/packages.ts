import { existsSync, readFileSync, realpathSync } from 'node:fs'
import { dirname, join } from 'node:path'

export const REACT = '@refraction-ui/react'
export const ASTRO = '@refraction-ui/astro'
export const TAILWIND_CONFIG = '@refraction-ui/tailwind-config'
/** Everything Refraction publishes to npm. Any other `@refraction-ui/*` name is private. */
export const PUBLISHED = [REACT, ASTRO, TAILWIND_CONFIG]
export const LIBRARIES = [REACT, ASTRO]

export interface Manifest {
  name?: string
  version?: string
  packageManager?: string
  workspaces?: unknown
  scripts?: Record<string, string>
  dependencies?: Record<string, string>
  devDependencies?: Record<string, string>
  peerDependencies?: Record<string, string>
  refraction?: unknown
}

export interface Installed {
  name: string
  version: string
  /** The folder itself, with links followed. */
  dir: string
  /** The path in a node_modules folder, which may be a link. */
  link: string
}

export function readManifest(dir: string): Manifest | undefined {
  const file = join(dir, 'package.json')
  if (!existsSync(file)) return undefined
  try {
    return JSON.parse(readFileSync(file, 'utf8')) as Manifest
  } catch (error) {
    throw new Error(`${file} is not valid JSON: ${(error as Error).message}`)
  }
}

/** `dir` and every folder above it, nearest first. */
export function ancestors(dir: string): string[] {
  const parent = dirname(dir)
  return parent === dir ? [dir] : [dir, ...ancestors(parent)]
}

/** The copy of a package that code in `dir` would import. */
export function findInstalled(dir: string, name: string): Installed | undefined {
  for (const folder of ancestors(dir)) {
    const candidate = join(folder, 'node_modules', name)
    const version = readManifest(candidate)?.version
    if (version) return { name, version, dir: realpathSync(candidate), link: candidate }
  }
  return undefined
}

export function declaredRange(manifest: Manifest, name: string): string | undefined {
  return manifest.dependencies?.[name] ?? manifest.devDependencies?.[name] ?? manifest.peerDependencies?.[name]
}

export type PackageManager = 'pnpm' | 'yarn' | 'bun' | 'npm'

const LOCKFILES: [string, PackageManager][] = [
  ['pnpm-lock.yaml', 'pnpm'],
  ['yarn.lock', 'yarn'],
  ['bun.lock', 'bun'],
  ['bun.lockb', 'bun'],
  ['package-lock.json', 'npm'],
]

export function packageManagerOf(dir: string): PackageManager {
  for (const folder of ancestors(dir)) {
    const named = readManifest(folder)?.packageManager?.split('@')[0]
    const locked = LOCKFILES.find(([file]) => existsSync(join(folder, file)))?.[1]
    const manager = LOCKFILES.find(([, name]) => name === named)?.[1] ?? locked
    if (manager) return manager
  }
  return 'npm'
}

export function installCommand(manager: PackageManager, packages: string[], dev = false): string {
  const verb = manager === 'npm' ? 'install' : 'add'
  return [manager, verb, ...(dev ? ['-D'] : []), ...packages].join(' ')
}
