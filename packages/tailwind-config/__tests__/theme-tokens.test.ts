import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'
import { DART, LIST, STYLES, outputs, tokenList } from '../../../scripts/theme-tokens.mjs'
import * as source from '../src/index.js'

const { THEMES, generateThemeCSS } = source
const root = join(dirname(fileURLToPath(import.meta.url)), '../../..')
const read = (path: string) => readFileSync(join(root, path), 'utf8')

describe('the list of values that the Flutter themes are tested against', () => {
  // Not current? Run `pnpm tokens` in the root of the repository, and commit what it writes.
  it.each([LIST, DART])('%s is what the themes give', (file) => {
    expect(read(file) === outputs(source, read(STYLES))[file], `run \`pnpm tokens\` to bring ${file} up to date`).toBe(true)
  })

  it('has every theme, light and dark', () => {
    const { themes } = JSON.parse(read(LIST))
    expect(Object.keys(themes)).toEqual(Object.keys(THEMES))
    for (const [name, theme] of Object.entries(THEMES)) {
      for (const mode of ['light', 'dark'] as const) {
        // The categories are the same in every theme, and are in the list once.
        const own = Object.keys(theme.colors[mode]).filter((key) => key !== '--radius' && !key.startsWith('--category-'))
        expect(Object.keys(themes[name][mode].colors)).toHaveLength(own.length)
      }
    }
  })

  it('refuses a length and a shadow that it cannot give in pixels', () => {
    const list = (theme: object) =>
      tokenList({ ...source, THEMES: { refraction: { ...THEMES.refraction, ...theme } } }, read(STYLES))
    expect(() => list({ radius: '3vw' })).toThrow('3vw')
    expect(() => list({ shadows: { ...THEMES.refraction.shadows, md: 'inset 0 0 1px red' } })).toThrow('Not a shadow')
  })
})

describe('the default theme, where it is written out again', () => {
  const values = (css: string) =>
    Object.fromEntries(
      [...css.replace(/\/\*[\s\S]*?\*\//g, '').matchAll(/(--[\w-]+):\s*([^;]+);/g)].map(([, name, value]) => [
        name,
        value.replace(/\s+/g, ' '),
      ]),
    )
  /** The variables in the light and in the dark, where those that stay the same are written once. */
  const modes = (source: string) => {
    // Sizes for a finger are not values of the theme.
    const css = source.replace(/@media \(pointer: coarse\) \{(?:[^{}]*\{[^{}]*\})*[^{}]*\}/g, '')
    const at = css.search(/\n(\.dark|\[data-theme=.dark.\])\s*[,{]/)
    expect(at).toBeGreaterThan(0)
    const light = values(css.slice(0, at))
    return { light, dark: { ...light, ...values(css.slice(at)) } }
  }
  const theme = modes(generateThemeCSS(THEMES.refraction))

  it.each([
    STYLES,
    '.storybook/tokens.css',
    'docs-site/src/app/globals.css',
    'packages/flutter-docs-site/src/app/globals.css',
  ])('%s has its values', (file) => {
    const css = modes(read(file))
    for (const mode of ['light', 'dark'] as const) {
      const own = Object.fromEntries(Object.keys(theme[mode]).map((name) => [name, css[mode][name]]))
      expect(own, mode).toEqual(theme[mode])
    }
  })
})
