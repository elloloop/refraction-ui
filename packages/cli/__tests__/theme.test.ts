import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { generateThemeCSS, THEMES } from '@refraction-ui/tailwind-config'
import { describe, expect, it } from 'vitest'
import { importThemes } from '../src/theme/import.js'
import { COLORS, DEFAULTS, DEPTH, MODES, readShape, resolveTheme, SHAPE, WEB_ONLY } from '../src/theme/tokens.js'
import { bytes, channels, contrast, flutterBlur, layers, pixels, readableOn, readColor, solid } from '../src/theme/values.js'
import { folder, refraction } from './support.js'

const root = join(import.meta.dirname, '../../..')
const source = (path: string) => readFileSync(join(root, path), 'utf8')
const themeFile = (themes: object, output: object = { css: 'theme.css', dart: 'theme.g.dart' }) => ({ 'refraction.theme.json': { output, themes } })
const brand = { light: { background: '#ffffff', primary: '#0f766e' } }
const build = (cwd: string, ...args: string[]) => refraction(['theme', 'build', ...args], { cwd })

describe('the values of a theme', () => {
  it.each(['#0f766e', '#0F766EFF', 'rgb(15, 118, 110)', 'rgb(15 118 110 / 100%)', 'rgba(15,118,110,1)'])('reads %s', (text) => {
    expect(bytes(solid(text))).toEqual([15, 118, 110])
  })

  it.each([
    ['250 50% 50%', [85, 64, 191]],
    ['hsl(250deg, 50%, 50%)', [85, 64, 191]],
    ['#abc', [170, 187, 204]],
    ['rgb(100% 0% 50%)', [255, 0, 128]],
    ['white', [255, 255, 255]],
  ])('reads %s', (text, expected) => expect(bytes(solid(text))).toEqual(expected))

  it.each(['', 'teal-ish', '#12345', '250 50 50', 'oklch(0.7 0.1 200)', 'rgb(1 2)', 'hsl(a 1% 1%)'])('refuses "%s" as a colour', (text) => {
    expect(() => readColor(text)).toThrow('Not a colour')
  })

  it('refuses a colour that shows what is behind it', () => expect(() => solid('#00000080')).toThrow('Not a solid colour'))

  it('writes the three numbers so that the same bytes come back', () => {
    for (const hex of ['#0f766e', '#010203', '#fffdf8', '#808080', '#ff00aa', '#0000ff']) expect(bytes(solid(channels(solid(hex))))).toEqual(bytes(solid(hex)))
  })

  it('reads lengths and shadows', () => {
    expect([pixels('0.75rem'), pixels('12px'), pixels('0')]).toEqual([12, 12, 0])
    expect(() => pixels('2em')).toThrow('Not a length')
    expect(layers('none')).toEqual([])
    expect(layers('0 1px 2px #0008, 1px 2px 3px -1px rgb(1 2 3 / 0.5)')).toEqual([
      { x: 0, y: 1, blur: 2, spread: 0, color: [0, 0, 0, 136 / 255] },
      { x: 1, y: 2, blur: 3, spread: -1, color: [1, 2, 3, 0.5] },
    ])
    for (const wrong of ['1px', 'inset 0 1px 2px #000', '0 1px 2px']) expect(() => layers(wrong)).toThrow('Not a shadow')
    expect(flutterBlur(0)).toBe(0)
    expect(flutterBlur(9) / Math.sqrt(3) + 0.5).toBeCloseTo(4.5, 3)
  })

  it('reads numbers, times and curves, and says what is wrong', () => {
    expect(readShape('time', '0.25s')).toBe(250)
    expect(readShape('time', '150ms')).toBe(150)
    expect(readShape('em', '-0.02em')).toBe(-0.02)
    expect(readShape('curve', 'cubic-bezier(0, 0, 1, 1)')).toEqual([0, 0, 1, 1])
    for (const [kind, value] of [['time', '5'], ['curve', 'ease'], ['number', 'bold'], ['em', '2px'], ['font', ' ']] as const) expect(() => readShape(kind, value)).toThrow('Not a')
  })

  it('changes a colour until it can be read, and ends at white or black', () => {
    expect(contrast(readableOn(solid('#ffe000'), [solid('#fff')]), solid('#fff'))).toBeGreaterThanOrEqual(4.5)
    expect(contrast(readableOn(solid('#000080'), [solid('#000')]), solid('#000'))).toBeGreaterThanOrEqual(4.5)
    expect(readableOn(solid('#777'), [solid('#777')], 21)).toEqual([0, 0, 0])
    expect(readableOn(solid('#111'), [solid('#222')], 21)).toEqual([1, 1, 1])
  })
})

describe('the tokens of a theme', () => {
  it('has every colour that Flutter has', () => {
    const dart = source('packages/flutter/lib/src/theme/refraction_colors.dart')
    const names = new Set([...dart.matchAll(/^ {2}(?:final Color|Color get) (\w+)/gm)].map(([, name]) => name).filter((name) => !name.startsWith('_')))
    const camel = Object.keys(COLORS).map((name) => name.replace(/-(\w)/g, (_, next: string) => next.toUpperCase()))
    expect(camel.sort()).toEqual([...names].sort())
  })

  it('knows every token of the stylesheet, and has the value it has there', () => {
    const { themes } = importThemes(source('packages/react-meta/src/styles.css'), 'page')
    const names = [...source('packages/react-meta/src/styles.css').matchAll(/^\s+--([\w-]+):/gm)].map(([, name]) => name)
    expect(names.filter((name) => !(name in COLORS) && !(name in SHAPE) && !(name in DEPTH) && !WEB_ONLY.has(name) && !name.startsWith('rfr-'))).toEqual([])
    for (const mode of MODES) expect(Object.entries(COLORS).filter(([name]) => themes.page[mode][name] && themes.page[mode][name] !== DEFAULTS[mode][name]).map(([name]) => name)).toEqual([])
  })

  it('keeps every value of a theme that gives them all', () => {
    for (const theme of Object.values(THEMES)) {
      const { themes, left } = importThemes(generateThemeCSS(theme), theme.name)
      expect(left).toEqual([])
      const resolved = resolveTheme(themes[theme.name])
      for (const mode of MODES) {
        for (const [name, value] of Object.entries(theme.colors[mode])) expect([theme.name, mode, name, resolved[mode][name.slice(2)]]).toEqual([theme.name, mode, name, value])
      }
    }
  })

  it('makes the rest from a few, which can all be read', () => {
    for (const primary of ['#0f766e', '#ffcc00', '#111111', '#ff3366', '#9ca3af']) {
      const { light, dark, made } = resolveTheme({ light: { background: '#fff', primary, radius: '1rem' }, dark: { background: '#101418' } })
      expect(made).toContain('primary-hover')
      expect(made).not.toContain('success')
      expect([light['card-radius'], light['button-radius'], light['badge-radius'], dark['card-radius']]).toEqual(['1rem', '1rem', '9999px', '1rem'])
      for (const tokens of [light, dark]) {
        for (const name of ['background', 'card', 'primary', 'secondary', 'muted', 'accent', 'primary-soft', 'tertiary', 'tertiary-soft', 'neutral', 'sidebar-accent', 'sidebar-primary']) {
          const text = name === 'background' ? 'foreground' : `${name}-foreground`
          expect(contrast(solid(tokens[text]), solid(tokens[name])), `${primary} ${text}`).toBeGreaterThanOrEqual(4.45)
        }
        for (const index of [1, 2, 3, 4, 5]) expect(contrast(solid(tokens[`chart-${index}`]), solid(tokens.card))).toBeGreaterThanOrEqual(2.95)
      }
    }
  })
})

describe('refraction theme build', () => {
  it('writes both files, and nothing when they are current', async () => {
    const cwd = folder(themeFile({ brand }))
    const first = await build(cwd)
    expect([first.code, first.out]).toEqual([0, 'written  theme.css\nwritten  theme.g.dart'])
    expect((await build(cwd)).out).toBe('current  theme.css\ncurrent  theme.g.dart')
    expect((await build(cwd, '--check')).code).toBe(0)
    writeFileSync(join(cwd, 'theme.css'), `${readFileSync(join(cwd, 'theme.css'), 'utf8')}\n.a {}\n`)
    const stale = await build(cwd, '--check', '--json')
    expect([stale.code, stale.json.files]).toEqual([1, [{ path: 'theme.css', state: 'out of date' }, { path: 'theme.g.dart', state: 'current' }]])
    expect(readFileSync(join(cwd, 'theme.css'), 'utf8')).toContain('.a {}')
    expect((await build(cwd, '--check')).out).toContain('Run `refraction theme build` and commit')
  })

  it('says a file is out of date that is not there, and leaves it so', async () => {
    const cwd = folder(themeFile({ brand }, { css: 'deep/theme.css' }))
    expect((await build(cwd, '--check')).code).toBe(1)
    expect(existsSync(join(cwd, 'deep'))).toBe(false)
  })

  it('replaces a file of somebody else only when told to', async () => {
    const cwd = folder({ ...themeFile({ brand }), 'theme.css': '.mine {}' })
    const refused = await build(cwd)
    expect([refused.code !== 0, refused.err]).toEqual([true, expect.stringContaining('theme.css was not written by this command')])
    expect(existsSync(join(cwd, 'theme.g.dart'))).toBe(false)
    expect((await build(cwd, '--force')).code).toBe(0)
  })

  it('names what stays on the web, the fonts to bring and the text that is hard to read', async () => {
    const light = { background: '#fff', primary: '#0f766e', foreground: '#ccc', 'hover-effect': 'lift', 'font-sans': "'It\\'s', serif", 'font-mono': 'monospace' }
    const cwd = folder(themeFile({ brand: { light } }))
    const { json, code } = await build(cwd, '--json')
    expect([code, json.webOnly, json.fonts]).toEqual([0, ['hover-effect'], ["It\\'s"]])
    expect(json.hardToRead).toContainEqual({ theme: 'brand', pair: 'light: foreground / background', ratio: 1.61 })
    const strict = await build(cwd, '--strict')
    expect([strict.code, strict.out]).toEqual([1, expect.stringContaining('On the web only')])
    expect(strict.out).toContain('Hard to read')
    expect(strict.out).toContain('pubspec.yaml')
  })

  it('names every mistake in a theme file', async () => {
    const themes = {
      Brand: { light: { primry: '#fff', primary: 'teal-ish', radius: 4, 'heading-weight': 'bold' }, shade: {} },
      other: { light: [], extra: { light: { Work: '#fff', primary: '#fff', ok: 'x' }, dark: { gone: '#fff' } } },
    }
    const { err, code } = await build(folder(themeFile(themes, { scss: 'a' })))
    expect(code).not.toBe(0)
    for (const words of [
      'the theme "Brand" has to be in small letters', 'Brand.light.primry is not a token', 'Brand.light.primary: Not a colour', 'Brand.light.radius has to be text',
      'Brand.light.heading-weight: Not a number', 'Brand has no "shade"', 'other.light has to be an object', 'other.extra.light.Work has to be in small letters',
      'other.extra.light.primary is a token', 'other.extra.light.ok: Not a colour', 'other.extra.dark.gone is not in', 'has to have the same names', 'output needs', 'output has no "scss"',
    ]) expect(err).toContain(words)
    expect((await build(folder({ 'refraction.theme.json': '{' }))).err).toContain('is not JSON')
    expect((await build(folder(themeFile({ brand }, { dart: 'theme.dart' })))).err).toContain('output.dart has to end in .g.dart')
    expect((await build(folder(themeFile({})))).err).toContain('at least one theme')
    expect((await build(folder({}))).err).toContain('There is no file refraction.theme.json')
  })

  it('has written the theme that the tests of Flutter read', async () => {
    const { code, out } = await build(join(root, 'packages/flutter/test/fixtures/custom_theme'), '--check')
    expect([code, out]).toEqual([0, expect.stringContaining('current  theme.g.dart')])
  })
})

describe('refraction theme import', () => {
  const css = `
    @import 'tailwindcss';
    @layer base {
      :root { --background: 0 0% 100%; --primary: #0f766e; --brand: 10 80% 40%; --ring: hsl(var(--brand)); --radius: 0.5rem; --gap: 4px; }
      .dark { --background: 200 20% 8%; --brand: 10 80% 60%; --night: #123456; }
    }
    [data-theme="ocean"] { --primary: #0369a1; --radius: calc(1px + 2px); --input: var(--nowhere); --border: var(--nowhere, #ccc) }
    [data-theme="ocean"].dark { --primary: #38bdf8; }
    .theme-sand-light { --background: #fefaf0; }
    .card > .title { --primary: #000; }
    .sale { --price: #f00; }
    @media (prefers-color-scheme: dark) { .theme-sand { --background: #201810; } }
    a::after { content: 'x'; }
  `

  it('takes over several themes, with what they inherit and the colours of the app', () => {
    const { themes, left } = importThemes(css, 'brand')
    expect(Object.keys(themes)).toEqual(['brand', 'ocean', 'sand'])
    expect(themes.brand.light).toMatchObject({ background: '0 0% 100%', radius: '0.5rem', ring: '10 80% 40%' })
    expect(themes.brand.dark).toMatchObject({ background: '200 20% 8%', ring: '10 80% 60%' })
    expect(themes.brand.dark.radius).toBeUndefined()
    expect(themes.brand.extra).toEqual({ light: { brand: '10 80% 40%' }, dark: { brand: '10 80% 60%' } })
    expect(themes.ocean.selectors).toEqual({ light: '[data-theme="ocean"]', dark: '[data-theme="ocean"].dark' })
    expect(themes.ocean.dark).toMatchObject({ background: '200 20% 8%', border: '0 0% 80%' })
    expect(bytes(solid(themes.sand.dark.background))).toEqual([32, 24, 16])
    const reasons = left.map(({ what, why }) => `${what}: ${why}`).join('\n')
    for (const words of ['.card > .title: it is about a part', 'sale: it sets neither', '--gap of brand in light: it is neither', '--night of brand: it has a value in the dark only', '--radius of ocean in light: Not a length', '--input of ocean in light: var(--nowhere) leads']) expect(reasons).toContain(words)
  })

  it('does not hang on a variable that leads to itself', () => {
    expect(importThemes(':root { --background: #fff; --primary: var(--primary) }', 'a').left[0].why).toContain('leads to a variable')
  })

  it('writes a theme file that builds', async () => {
    const cwd = folder({ 'app.css': css })
    const { code, out } = await refraction(['theme', 'import', 'app.css', '--name', 'shop', '--css', 'out.css', '--dart', 'out.g.dart'], { cwd })
    expect([code, out]).toEqual([0, expect.stringContaining('written  refraction.theme.json')])
    expect(out).toContain('Left out')
    expect((await refraction(['theme', 'import', 'app.css'], { cwd })).err).toContain('is there already')
    expect((await refraction(['theme', 'import', 'app.css', '--force', '--json'], { cwd })).json.themes[0].name).toBe('brand')
  })

  it('refuses what has no theme in it', async () => {
    const cwd = folder({ 'app.css': '.a { color: red }' })
    expect((await refraction(['theme', 'import', 'app.css'], { cwd })).err).toContain('There is no theme in this CSS')
    expect((await refraction(['theme', 'import', 'gone.css'], { cwd })).err).toContain('There is no file gone.css')
  })
})
