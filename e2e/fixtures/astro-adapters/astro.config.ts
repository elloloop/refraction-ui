import { defineConfig } from 'astro/config'
import tailwindcss from '@tailwindcss/postcss'
import autoprefixer from 'autoprefixer'
import { workspaceSources } from '../../../packages/astro-meta/__tests__/workspace-sources'

export default defineConfig({
  devToolbar: { enabled: false },
  // The emoji pictures that the examples draw.
  publicDir: '../../../docs-site/public',
  vite: {
    plugins: [workspaceSources],
    oxc: { jsx: { runtime: 'automatic', importSource: 'react' } },
    resolve: { dedupe: ['react', 'react-dom'] },
    css: { postcss: { plugins: [tailwindcss({ base: import.meta.dirname }), autoprefixer()] } },
  },
})
