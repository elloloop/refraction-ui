import type { Config } from 'tailwindcss'
import { refractionPreset } from '../../../packages/tailwind-config/src/preset'

export default {
  presets: [refractionPreset as never],
  content: [
    './src/**/*.astro',
    '../../../packages/*/src/**/*.{ts,tsx,astro}',
    '../../../packages/astro-meta/__tests__/examples/*.tsx',
    // The previews, and the helpers they draw with.
    '../../../docs-site/src/app/components/**/*.tsx',
  ],
} satisfies Config
