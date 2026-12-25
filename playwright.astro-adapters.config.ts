import { defineConfig, devices } from '@playwright/test'

// Every Astro adapter on a built page: see packages/astro-meta/browser_test.

export default defineConfig({
  testDir: './packages/astro-meta/browser_test',
  outputDir: './e2e/results/astro-adapters',
  fullyParallel: true,
  use: { baseURL: 'http://127.0.0.1:4398' },
  projects: [{ name: 'chromium', use: devices['Desktop Chrome'] }],
  webServer: {
    command: 'pnpm exec astro build --root e2e/fixtures/astro-adapters && ASTRO_PREVIEW_BACKGROUND=1 pnpm exec astro preview --root e2e/fixtures/astro-adapters --host 127.0.0.1 --port 4398',
    url: 'http://127.0.0.1:4398',
    // A server that is already there would show an older build.
    reuseExistingServer: false,
    // The build before it takes most of this on a busy machine.
    timeout: 180_000,
  },
})
