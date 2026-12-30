import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import path from 'node:path'
import { generateThemeCSS, refractionTheme } from '@refraction-ui/tailwind-config'
import { describe, expect, it } from 'vitest'
import { ADVANCED_THEME_TEMPLATE, SIMPLE_THEME_TEMPLATE, UNREAD_VARIABLES } from '../src/app/theme/complete-template'
import { buildThemePrompt } from '../src/app/theme/theme-prompt'
import { readThemeCSS } from '../src/lib/theme-css'
import {
  OPTIONAL_COLORS,
  REQUIRED_COLORS,
  dartThemeOf,
  pixels,
} from '../../packages/flutter-docs-site/src/app/theme-generator/dart-theme'

const root = path.join(__dirname, '../..')
const read = (file: string) => readFileSync(path.join(root, file), 'utf8')
const camel = (name: string) => name.replace(/-(\w)/g, (_, next: string) => next.toUpperCase())

/** Every custom property that the source of a component names in a `var()` or an arbitrary value. */
const readByComponents = () =>
  new Set(
    execFileSync(
      'git',
      ['grep', '-hoE', String.raw`(var\(|\(|\[)--[a-z0-9-]+`, '--', 'packages/*/src/*', ':!packages/flutter-docs-site', ':!packages/*/src/**/*.test.*'],
      { cwd: root, encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 },
    ).match(/--[a-z0-9-]+/g),
  )

describe('the theme that the prompt asks for', () => {
  const theme = readThemeCSS(generateThemeCSS(refractionTheme))
  const advanced = readThemeCSS(ADVANCED_THEME_TEMPLATE)
  const simple = readThemeCSS(SIMPLE_THEME_TEMPLATE)

  it('has every value of a theme that is read, and no other', () => {
    const used = readByComponents()
    const asked = Object.keys(theme.light).filter((name) => !name.startsWith('--category-'))
    expect(asked.filter((name) => !used.has(name)).sort()).toEqual([...UNREAD_VARIABLES].sort())
    expect(Object.keys(advanced.light).sort()).toEqual(asked.filter((name) => used.has(name)).sort())
  })

  it.each([
    ['simple', simple],
    ['advanced', advanced],
  ])('asks for the same colours in light and dark: %s', (_, { light, dark }) => {
    const colours = Object.keys(light).filter((name) => /^\d+ [\d.]+% [\d.]+%$/.test(light[name]))
    expect(Object.keys(dark)).toEqual(expect.arrayContaining(colours))
  })

  it('leaves nothing in the default brand colour after the simple one, but for the charts', () => {
    const hue = refractionTheme.colors.light['--primary'].split(' ')[0]
    const branded = Object.keys(theme.light).filter((name) => theme.light[name].startsWith(`${hue} `) && !/^--(chart|category|selection)-/.test(name))
    expect(Object.keys(simple.light)).toEqual(expect.arrayContaining(branded))
  })

  it('puts the brand and the template into the prompt', () => {
    const prompt = buildThemePrompt('simple', '  a tea shop ')
    expect(prompt).toContain('My brand is: a tea shop\n')
    expect(prompt).toContain(SIMPLE_THEME_TEMPLATE)
    expect(buildThemePrompt('advanced', '')).toContain('[DESCRIBE YOUR BRAND HERE')
  })
})

describe('the Flutter theme made from it', () => {
  it('knows the colours of RefractionColors', () => {
    const dart = read('packages/flutter/lib/src/theme/refraction_colors.dart')
    const [, constructor] = /const RefractionColors\(\{([\s\S]*?)\}\)/.exec(dart)!
    const required = Array.from(constructor.matchAll(/required this\.(\w+)/g), ([, name]) => name)
    const optional = Array.from(constructor.matchAll(/Color\? (\w+)/g), ([, name]) => name)
    expect(REQUIRED_COLORS.map(camel).sort()).toEqual(required.sort())
    expect(OPTIONAL_COLORS.map(camel).sort()).toEqual(optional.sort())
  })

  it('writes both modes, with what dark shares with light', () => {
    const code = dartThemeOf(readThemeCSS(ADVANCED_THEME_TEMPLATE))
    const [light, dark] = code.split('final brandDark')
    expect(light).toContain("primary: HSLColor.fromAHSL(1, 250, 0.5, 0.5).toColor(),")
    expect(dark).toContain("primary: HSLColor.fromAHSL(1, 250, 0.5, 0.65).toColor(),")
    for (const half of [light, dark]) {
      expect(half).toContain('borderRadius: 6,')
      expect(half).toContain("fontFamily: 'Inter',")
      expect(half).toContain("fontMono: 'JetBrains Mono',")
      expect(half).toContain('headingWeight: FontWeight.w600,')
      expect(half).toContain('headingLetterSpacing: -0.02,')
    }
    expect(code).not.toMatch(/\$\{|undefined|NaN/)
  })

  it('leaves out what Flutter cannot read', () => {
    const code = dartThemeOf({ light: { '--primary': 'hsl(1 2% 3%)', '--radius': 'var(--x)', '--font-sans': 'system-ui' }, dark: {} })
    expect(code).not.toMatch(/primary:|borderRadius|fontFamily/)
  })

  it.each([['0.375rem', 6], ['8px', 8], ['0', 0], ['12', undefined], ['', undefined]])('reads %s as %s pixels', (length, expected) =>
    expect(pixels(length)).toBe(expected),
  )
})

it.each(['lib/theme-css.ts', 'app/theme/complete-template.ts', 'app/theme/theme-prompt.ts', 'app/theme/generate/page.tsx'])(
  'the Flutter site has the same %s',
  (file) => expect(read(`packages/flutter-docs-site/src/${file}`)).toBe(read(`docs-site/src/${file}`)),
)
