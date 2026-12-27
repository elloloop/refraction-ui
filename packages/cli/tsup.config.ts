import { defineConfig } from 'tsup'

export default defineConfig([
  {
    // Bundled whole: the packages it ships in must not give their users new dependencies.
    entry: { refraction: 'src/main.ts' },
    format: ['esm'],
    platform: 'node',
    target: 'node22',
    noExternal: [/.*/],
    minify: true,
    clean: true,
    // commander is CommonJS and asks for Node's own modules with `require`.
    banner: { js: "#!/usr/bin/env node\nimport { createRequire as __createRequire } from 'node:module';\nconst require = __createRequire(import.meta.url);" },
  },
  {
    // `sync` compares the React and the Flutter catalogue, for scripts/sync-check.mjs.
    entry: { embed: 'src/embed.ts', sync: 'src/catalog/sync.ts' },
    format: ['esm'],
    platform: 'node',
    target: 'node22',
    // Both are CommonJS and ask for Node's own modules, and both are installed where this runs.
    external: ['typescript', 'yaml'],
    dts: true,
  },
])
