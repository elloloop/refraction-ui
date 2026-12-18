import { defineConfig } from 'vitest/config'

export default defineConfig({
  test: {
    environment: 'node',
    include: ['__tests__/**/*.test.ts'],
    // Several tests start a browser.
    testTimeout: 60_000,
    coverage: { include: ['src/**'], exclude: ['src/main.ts'] },
  },
})
