import path from 'node:path'
import { defineConfig, mergeConfig } from 'vitest/config'
import sources from '../vitest.sources'
import { writeGuideMap } from './scripts/guide-map.mjs'

try {
  writeGuideMap()
} catch (error) {
  // scripts/guide-map.test.mjs fails for this. The test of one screen does not have to.
  console.warn((error as Error).message)
}

/** The tests of the site and of its screens, against the sources of the library. */
export default mergeConfig(
  sources,
  defineConfig({
    root: __dirname,
    // Next keeps JSX as it is, and the tests need it turned into calls.
    oxc: { jsx: { runtime: 'automatic' } },
    resolve: { alias: { '@': path.join(__dirname, 'src') } },
    test: {
      include: ['src/**/*.test.{ts,tsx}', '__tests__/**/*.test.{ts,tsx}', 'scripts/**/*.test.mjs'],
      setupFiles: ['./vitest.setup.ts'],
      // A whole screen is drawn in each test, which takes seconds on a busy machine.
      testTimeout: 30_000,
    },
  }),
)
