import { existsSync } from 'node:fs'
import { dirname, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const packages = resolve(dirname(fileURLToPath(import.meta.url)), '../..')

/**
 * Reads this repo's packages from their sources, so nothing has to be built
 * and no test can see a stale build.
 */
export const workspaceSources = {
  name: 'refraction:workspace-sources',
  enforce: 'pre' as const,
  resolveId(id: string): string | undefined {
    const match = /^@refraction-ui\/([\w-]+)(?:\/([\w-]+))?$/.exec(id)
    if (!match) return
    const folder = match[1] === 'react' || match[1] === 'astro' ? `${match[1]}-meta` : match[1]
    return ['ts', 'tsx']
      .map((extension) => resolve(packages, folder, 'src', `${match[2] ?? 'index'}.${extension}`))
      .find((file) => existsSync(file))
  },
}
