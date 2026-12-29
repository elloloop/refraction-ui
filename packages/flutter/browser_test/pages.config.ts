// The example pages of the Flutter package in a real browser: what widget tests
// cannot prove. They run against the app that shows one example at a time:
//
//   (cd packages/flutter/example && flutter build web -t lib/parity.dart -o build/web-parity)
//   pnpm exec playwright test -c packages/flutter/browser_test/pages.config.ts
//
// The files are named *.pages.ts so that playwright.flutter.config.ts, which
// serves the composer harness, does not pick them up.
import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: '.',
  testMatch: '*.pages.ts',
  outputDir: '../../../e2e/results/flutter-pages',
  timeout: 90_000,
  workers: 2,
  use: { baseURL: 'http://127.0.0.1:7358', trace: 'retain-on-failure' },
  webServer: {
    command: 'python3 -m http.server 7358 --bind 127.0.0.1 --directory ../example/build/web-parity',
    url: 'http://127.0.0.1:7358',
    reuseExistingServer: false,
  },
});
