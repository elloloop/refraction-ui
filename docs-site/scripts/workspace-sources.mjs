import { existsSync, readdirSync } from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const packages = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../packages')

const firstExisting = (files) => files.find((file) => existsSync(file))

/** Entry points that are not a package's index, as `exports` in its package.json names them. */
const subpaths = {
  '@refraction-ui/react/theme': 'react-meta/src/theme.ts',
  '@refraction-ui/react/form': 'react-meta/src/form.ts',
  '@refraction-ui/analytics-sink-posthog/replay': 'analytics-sink-posthog/src/replay.ts',
}

function sourceAliases() {
  const aliases = {}
  for (const [id, file] of Object.entries(subpaths)) {
    const full = path.join(packages, file)
    if (existsSync(full)) aliases[`${id}$`] = full
  }
  for (const folder of readdirSync(packages)) {
    const name = folder === 'react-meta' ? 'react' : folder === 'astro-meta' ? 'astro' : folder
    const entry = firstExisting([
      path.join(packages, folder, 'src/index.ts'),
      path.join(packages, folder, 'src/index.tsx'),
    ])
    if (entry) aliases[`@refraction-ui/${name}$`] = entry
  }
  return aliases
}

/**
 * Runs the site against the sources of the packages instead of their builds,
 * so that nothing has to be built first: `REFRACTION_SOURCES=1 pnpm --filter refraction-ui-docs dev`.
 * Packages are written with `.js` in their imports, which name `.ts` files here.
 */
export function withWorkspaceSources(config) {
  return {
    ...config,
    experimental: { ...config.experimental, externalDir: true },
    webpack(webpackConfig, context) {
      const next = config.webpack ? config.webpack(webpackConfig, context) : webpackConfig
      next.resolve.alias = { ...next.resolve.alias, ...sourceAliases() }
      next.resolve.extensionAlias = {
        ...next.resolve.extensionAlias,
        '.js': ['.ts', '.tsx', '.js'],
      }
      return next
    },
  }
}
