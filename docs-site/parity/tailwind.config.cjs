const { refractionPreset } = require('@refraction-ui/tailwind-config')

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['../../packages/*/src/**/*.{ts,tsx}', './**/*.{ts,tsx}'],
  presets: [refractionPreset],
}
