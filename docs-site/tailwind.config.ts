import type { Config } from 'tailwindcss'
// Read from its source, so the site's styles never depend on a build being fresh.
import { refractionPreset } from '../packages/tailwind-config/src/preset'

const config: Config = {
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  presets: [refractionPreset as any],
  content: [
    './src/**/*.{ts,tsx}',
    // The class names that the packages' own styles use.
    '../packages/*/src/**/*.{ts,tsx}',
    '!../packages/*/src/**/*.test.{ts,tsx}',
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}

export default config
