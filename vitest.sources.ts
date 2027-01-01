import { existsSync, readFileSync } from 'node:fs'
import path from 'node:path'
import { defineConfig } from 'vitest/config'

const packages = path.resolve(__dirname, 'packages')

/**
 * Runs a package's tests against the sources of every other package, so that
 * nothing has to be built first and no test reads a stale build:
 *
 *   cd packages/react-button && npx vitest run --config ../../vitest.sources.ts
 */
export default defineConfig({
  root: process.cwd(),
  plugins: [
    {
      name: 'workspace-sources',
      enforce: 'pre',
      resolveId(id) {
        const match = /^@refraction-ui\/([\w-]+)(?:\/([\w-]+))?$/.exec(id)
        if (!match) return
        const name = match[1] === 'react' ? 'react-meta' : match[1] === 'astro' ? 'astro-meta' : match[1]
        const entry = match[2] ?? 'index'
        return [`${entry}.ts`, `${entry}.tsx`].map((file) => path.join(packages, name, 'src', file)).find((file) => existsSync(file))
      },
    },
  ],
  // Vite 6 takes the setting for JSX from `esbuild`, and Vite 8 from `oxc`.
  esbuild: { jsx: 'automatic' },
  ...{ oxc: { jsx: { runtime: 'automatic' } } },
  resolve: { dedupe: ['react', 'react-dom'] },
  test: {
    globals: true,
    environment: readFileSync(path.join(process.cwd(), 'package.json'), 'utf8').includes('"react"') ? 'jsdom' : 'node',
    pool: 'threads',
    maxWorkers: 2,
  },
})
