import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, it, expect } from 'vitest'
import { toastIconPaths, toastVariants } from '../../toast/src/toast.styles.js'
import { calloutIconPaths } from '../../callout/src/callout.styles.js'
import { badgeVariants } from '../../badge/src/badge.styles.js'
import { THEMES, parseHSL } from '../src/index.js'
import { VISIONS, contrast, distance, type Vision } from './color-vision.js'

describe('toast variants — color-blind safe patterns', () => {
  /** The shape of a status, once it is known to be like no other. */
  const ownShape = (status: 'success' | 'error' | 'warning') => {
    const { [status]: shape, ...others } = toastIconPaths
    expect(Object.values(others)).not.toContain(shape)
    return shape
  }

  it('success variant has an icon shape of its own for non-color distinction', () => {
    expect(ownShape('success')).toMatch(/^M\S/)
  })

  it('error variant has an icon shape of its own for non-color distinction', () => {
    expect(ownShape('error')).toMatch(/^M\S/)
  })

  it('warning variant has an icon shape of its own for non-color distinction', () => {
    expect(ownShape('warning')).toMatch(/^M\S/)
  })

  it('default variant does not have an icon (no semantic color)', () => {
    expect(toastIconPaths).not.toHaveProperty('default')
  })

  it('all semantic variants use distinct border colors', () => {
    const success = toastVariants({ variant: 'success' })
    const error = toastVariants({ variant: 'error' })
    const warning = toastVariants({ variant: 'warning' })

    // Each should have a unique color in its border class
    expect(success).toContain('border-[color:var(--rfr-toast-success-border,hsl(var(--success)/')
    expect(error).toContain('border-[color:var(--rfr-toast-error-border,hsl(var(--destructive-text,var(--destructive))/')
    expect(warning).toContain('border-[color:var(--rfr-toast-warning-border,hsl(var(--warning)/')
  })
})

describe('callout variants — color-blind safe patterns', () => {
  it('each status has an icon shape of its own', () => {
    const shapes = (['success', 'warning', 'destructive', 'info'] as const).map((status) => calloutIconPaths[status])
    for (const shape of shapes) expect(shape).toMatch(/^M\S/)
    expect(new Set(shapes).size).toBe(shapes.length)
  })

  it('default variant does not have an icon (no semantic color)', () => {
    expect(calloutIconPaths).not.toHaveProperty('default')
  })
})

describe('badge status variants — color-blind safe patterns', () => {
  // A step heavier than the weight of every other badge, whatever that is.
  const heavier = (variant: string) =>
    `[font-weight:var(--rfr-badge-${variant}-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))]`

  it('success variant is semibold for visual weight', () => {
    const classes = badgeVariants({ variant: 'success' })
    expect(classes).toContain(heavier('success'))
  })

  it('warning variant is semibold for visual weight', () => {
    const classes = badgeVariants({ variant: 'warning' })
    expect(classes).toContain(heavier('warning'))
  })

  it('destructive variant is semibold for visual weight', () => {
    const classes = badgeVariants({ variant: 'destructive' })
    expect(classes).toContain(heavier('destructive'))
  })

  it('a badge that is no status keeps the usual weight', () => {
    for (const variant of ['default', 'secondary', 'outline'] as const) {
      expect(badgeVariants({ variant })).toContain('[font-weight:var(--rfr-badge-font-weight,500)]')
    }
  })
})

const CHART_KEYS = ['--chart-1', '--chart-2', '--chart-3', '--chart-4', '--chart-5'] as const

/** WCAG 1.4.11: a bar or a line is told from the card behind it. */
const LEAST_CONTRAST = 3
/** The least distance of two colors, see `distance`, that reads as two colors. */
const LEAST_APART = 15
/** The same for people who see fewer colors. The names in the legend and the tooltip help them. */
const LEAST_APART_COLORBLIND = 8
/** Mono has one hue. Its grays are a step of lightness apart, and further from the one before. */
const LEAST_STEP_OF_GRAY = 7
const LEAST_APART_NEIGHBORING_GRAYS = 14

describe('chart colors — colorblind-safe documentation', () => {
  /**
   * Chart colors should be distinguishable for users with color vision deficiencies.
   *
   * The refraction theme chart colors use hues spread across the spectrum:
   *   chart-1: 250 (violet)
   *   chart-2: 171 (teal)
   *   chart-3: 33  (amber)
   *   chart-4: 331 (pink)
   *   chart-5: 202 (sky)
   *
   * Hue alone does not do it: without the cones for red or green, teal and pink are one gray. The
   * colors differ in lightness too, which the tests below measure in every theme.
   *
   * Recommended: When building charts, supplement colors with:
   *   - Different shapes (circle, square, triangle, diamond, star)
   *   - Different line patterns (solid, dashed, dotted)
   *   - Direct labels instead of color-only legends
   *   - Texture/pattern fills for area charts
   */

  it('chart colors use at least 5 distinct hues', () => {
    const hues = CHART_KEYS.map((key) => parseHSL(THEMES.refraction.colors.light[key]).h)

    // Verify all 5 chart colors exist
    expect(hues).toHaveLength(5)

    // Verify hues are spread across the spectrum (min 20 degrees apart)
    for (let i = 0; i < hues.length; i++) {
      for (let j = i + 1; j < hues.length; j++) {
        const diff = Math.abs(hues[i] - hues[j])
        const circularDiff = Math.min(diff, 360 - diff)
        expect(circularDiff).toBeGreaterThanOrEqual(20)
      }
    }
  })
})

/** Every two of the five: lines cross and points mix, so any two can meet. */
const PAIRS = CHART_KEYS.flatMap((a, i) => CHART_KEYS.slice(i + 1).map((b) => [a, b] as const))

const root = join(dirname(fileURLToPath(import.meta.url)), '../../..')
const read = (path: string) => readFileSync(join(root, path), 'utf8')

const palettes = Object.entries(THEMES).flatMap(([name, theme]) =>
  (['light', 'dark'] as const).map((mode) => ({ name: `${name}, ${mode}`, vars: theme.colors[mode] })),
)

/** The themes of the example pages, which are there to be copied. */
const EXAMPLES = 'docs-site/src/app/examples/theme-configs.ts'
const examples = [...read(EXAMPLES).matchAll(/export const (\w+)Config = `([^`]*)`/g)].map(([, name, css]) => ({
  name: `the ${name} example`,
  vars: Object.fromEntries([...css.matchAll(/(--[\w-]+): ([^;]+);/g)].map(([, key, value]) => [key, value])),
}))

/** The pairs that are nearer than they may be, with their distance: none, when all is well. */
function tooNear(vars: Record<string, string>, vision: Vision, least: number, pairs: readonly (readonly [string, string])[] = PAIRS) {
  return pairs
    .map(([a, b]) => ({ a, b, apart: distance(vars[a], vars[b], vision) }))
    .filter(({ apart }) => apart < least)
}

describe('how far apart two colors look', () => {
  it('is 100 for black and white, and nothing for one color', () => {
    for (const vision of VISIONS) {
      expect(distance('0 0% 0%', '0 0% 100%', vision)).toBeCloseTo(100, 1)
      expect(distance('250 50% 50%', '250 50% 50%', vision)).toBe(0)
    }
  })

  it('is less for red and green of one lightness where a cone is missing', () => {
    const [red, green] = ['0 70% 45%', '100 70% 28%']
    expect(distance(red, green, 'normal')).toBeGreaterThan(25)
    expect(distance(red, green, 'deuteranopia')).toBeLessThan(10)
  })
})

it.each(palettes)('chart colors of $name begin with the primary color, or with a darker step of it', ({ vars }) => {
  const [primary, first] = [vars['--primary'], vars['--chart-1']]
  if (contrast(primary, vars['--card']) >= LEAST_CONTRAST) {
    expect(first).toBe(primary)
  } else {
    // Too faint for a line on the card.
    expect(Math.abs(parseHSL(first).h - parseHSL(primary).h)).toBeLessThan(1)
    expect(parseHSL(first).l).toBeLessThan(parseHSL(primary).l)
  }
})

describe.each([...palettes, ...examples])('chart colors of $name', ({ name, vars }) => {
  it('stand out from the card', () => {
    const faint = CHART_KEYS.map((key) => ({ key, ratio: contrast(vars[key], vars['--card']) })).filter(
      ({ ratio }) => ratio < LEAST_CONTRAST,
    )
    expect(faint).toEqual([])
  })

  if (name.startsWith('mono,')) {
    it('are grays with a step between any two, and more between neighbors', () => {
      const neighbors = PAIRS.filter(([a, b]) => CHART_KEYS.indexOf(b) - CHART_KEYS.indexOf(a) === 1)
      for (const vision of VISIONS) {
        expect(tooNear(vars, vision, LEAST_STEP_OF_GRAY)).toEqual([])
        expect(tooNear(vars, vision, LEAST_APART_NEIGHBORING_GRAYS, neighbors)).toEqual([])
      }
    })
    return
  }

  it('are five colors to everybody', () => {
    expect(tooNear(vars, 'normal', LEAST_APART)).toEqual([])
  })

  it.each(['protanopia', 'deuteranopia'] as const)('are five colors with %s', (vision) => {
    expect(tooNear(vars, vision, LEAST_APART_COLORBLIND)).toEqual([])
  })
})

describe('chart colors, where a theme is written out again', () => {
  const { light, dark } = THEMES.refraction.colors

  it('has the examples of both sites alike', () => {
    expect(examples).not.toEqual([])
    expect(read(`packages/flutter-docs-site/${EXAMPLES.slice('docs-site/'.length)}`)).toBe(read(EXAMPLES))
  })

  it.each(palettes)('has the colors of $name in Flutter too', ({ vars }) => {
    const dart = read('packages/flutter/lib/src/theme/chart_ramps.dart')
    // Black and white have those of the default theme there.
    const { light, dark } = THEMES.refraction.colors
    const primary = { '0 0% 0%': light['--primary'], '0 0% 100%': dark['--primary'] }[vars['--primary']] ?? vars['--primary']
    const [, ramp] = dart.match(new RegExp(`\\('${primary}'\\),\\s*\\[([^\\]]*)\\]`)) ?? []
    expect([...(ramp ?? '').matchAll(/'([^']+)'/g)].map(([, value]) => value)).toEqual(
      CHART_KEYS.slice(1).map((key) => vars[key]),
    )
  })

  it.each([
    ['packages/react-meta/src/styles.css', [light, dark]],
    ['.storybook/tokens.css', [light, dark]],
    ['docs-site/src/app/globals.css', [light, dark]],
    ['packages/flutter-docs-site/src/app/globals.css', [light, dark]],
    ['docs-site/src/app/theme/complete-template.ts', [light, dark]],
    ['packages/flutter-docs-site/src/app/theme/complete-template.ts', [light, dark]],
  ])('%s has the same chart colors', async (path, modes) => {
    // The template of a site is made from the default theme, so it is run and not read.
    const css = path.endsWith('.ts')
      ? (await import(/* @vite-ignore */ join(root, path))).ADVANCED_THEME_TEMPLATE
      : read(path)
    for (const key of CHART_KEYS) {
      const values = [...css.matchAll(new RegExp(`${key}: ([^;]+);`, 'g'))].map(([, value]) => value)
      expect(values, key).toEqual(modes.map((mode) => mode[key]))
    }
  })
})
