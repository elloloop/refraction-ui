import { defineConfig } from 'vitest/config'

export default defineConfig({
  resolve: {
    // The sources of the other packages, so that nothing has to be built first.
    alias: [{ find: /^@refraction-ui\/([\w-]+)$/, replacement: new URL('../$1/src/index.ts', import.meta.url).pathname }],
  },
  test: {
    environment: 'node',
    passWithNoTests: true,
  },
})
