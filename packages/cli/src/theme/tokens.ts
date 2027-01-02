import { getDepthVariables, refractionTheme, THEMES } from '@refraction-ui/tailwind-config'
import { channels, darken, fillOn, isDark, layers, mix, onColor, pixels, readableOn, solid, toHsl, turnHue, type Rgb } from './values.js'

/** The tokens of a theme, by the names they have in CSS without the two dashes. */
export type Tokens = Record<string, string>
export type Mode = 'light' | 'dark'
export const MODES: Mode[] = ['light', 'dark']

/** What a missing token is worked out from. It is the default theme's own when none of `from` is given. */
interface Rule {
  from: string[]
  make: (color: (name: string) => Rgb, dark: boolean) => Rgb
}

const SURFACES = ['background', 'card', 'popover', 'muted']
const GROUND = ['background', 'foreground']
const same = (name: string): Rule => ({ from: [name], make: (color) => color(name) })
const on = (name: string): Rule => ({ from: [name], make: (color) => onColor(color(name)) })
/** Some of the text colour in the page's background. */
const tint = (light: number, dark: number): Rule => ({
  from: GROUND,
  make: (color, isDarkMode) => mix(color('background'), color('foreground'), isDarkMode ? dark : light),
})
/** A colour that is a fill, as words on any surface. */
const words = (name: string): Rule => ({ from: [name, ...SURFACES], make: (color) => readableOn(color(name), SURFACES.map(color)) })
const soft = (name: string): Rule => ({ from: [name, 'background'], make: (color) => mix(color('background'), color(name), 0.12) })
const onSoft = (name: string): Rule => ({ from: [name, `${name}-soft`], make: (color) => readableOn(color(name), [color(`${name}-soft`)]) })
const given: Rule = { from: [], make: () => [0, 0, 0] }

const series = (index: number, degrees: number): Rule => ({
  from: ['primary', 'card'],
  make: (color) => {
    const primary = color('primary')
    // The default theme's series go with a gray, which has no hue to turn.
    const name = channels(primary)
    const chosen = Object.values(THEMES).flatMap(({ colors }) => MODES.map((mode) => colors[mode])).find((colors) => channels(solid(colors['--primary'])) === name)
    const own = chosen ?? (toHsl(primary).saturation < 0.1 ? refractionTheme.colors[isDark(color('card')) ? 'dark' : 'light'] : undefined)
    return readableOn(own ? solid(own[`--chart-${index}`]) : turnHue(primary, degrees), [color('card')], 3)
  },
})

/** Every colour that React and Flutter both have, and how a missing one is made. */
export const COLORS: Record<string, Rule> = {
  background: given,
  foreground: on('background'),
  card: { from: GROUND, make: (color, dark) => (dark ? mix(color('background'), color('foreground'), 0.04) : color('background')) },
  'card-foreground': same('foreground'),
  popover: same('card'),
  'popover-foreground': same('foreground'),
  primary: given,
  'primary-foreground': on('primary'),
  'primary-text': words('primary'),
  'primary-hover': { from: ['primary'], make: (color) => darken(color('primary'), 0.06) },
  'primary-active': { from: ['primary'], make: (color) => darken(color('primary'), 0.12) },
  'primary-soft': soft('primary'),
  'primary-soft-foreground': onSoft('primary'),
  secondary: same('muted'),
  'secondary-foreground': { from: ['secondary', 'foreground'], make: (color) => readableOn(color('foreground'), [color('secondary')]) },
  tertiary: same('accent-foreground'),
  'tertiary-foreground': on('tertiary'),
  'tertiary-soft': soft('tertiary'),
  'tertiary-soft-foreground': onSoft('tertiary'),
  accent: { from: ['primary', 'background'], make: (color, dark) => mix(color('background'), color('primary'), dark ? 0.2 : 0.1) },
  'accent-foreground': { from: ['primary', 'accent'], make: (color) => readableOn(color('primary'), [color('accent')]) },
  muted: tint(0.04, 0.12),
  'muted-foreground': {
    from: [...GROUND, 'card', 'popover', 'muted'],
    make: (color) => readableOn(mix(color('background'), color('foreground'), 0.6), SURFACES.map(color)),
  },
  placeholder: same('muted-foreground'),
  'surface-subtle': same('muted'),
  border: tint(0.1, 0.14),
  'border-subtle': { from: ['border', 'background'], make: (color) => mix(color('border'), color('background'), 0.375) },
  input: same('border'),
  ring: same('primary'),
  overlay: { from: GROUND, make: (color, dark) => color(dark ? 'background' : 'foreground') },
  destructive: given,
  'destructive-foreground': on('destructive'),
  'destructive-text': words('destructive'),
  success: given,
  'success-foreground': on('success'),
  'success-text': words('success'),
  warning: given,
  'warning-foreground': on('warning'),
  'warning-text': words('warning'),
  info: given,
  'info-foreground': on('info'),
  'info-text': words('info'),
  pending: same('warning'),
  'pending-foreground': on('pending'),
  'pending-text': words('pending'),
  neutral: same('muted-foreground'),
  'neutral-foreground': on('neutral'),
  positive: same('success'),
  'positive-foreground': on('positive'),
  caution: same('warning'),
  'caution-foreground': on('caution'),
  done: same('info'),
  'chart-1': { from: ['primary', 'card'], make: (color) => readableOn(color('primary'), [color('card')], 3) },
  'chart-2': series(2, 45),
  'chart-3': series(3, 135),
  'chart-4': series(4, 215),
  'chart-5': series(5, 300),
  'sidebar-background': same('background'),
  'sidebar-foreground': same('foreground'),
  'sidebar-primary': same('primary'),
  'sidebar-primary-foreground': same('primary-foreground'),
  'sidebar-accent': same('accent'),
  'sidebar-accent-foreground': same('accent-foreground'),
  'sidebar-border': same('border'),
  'sidebar-ring': same('ring'),
}

/** The colours of selected text, which Flutter has no setting for. */
const SELECTION: Record<string, Rule> = { 'selection-background': same('primary'), 'selection-foreground': same('primary-foreground') }

type Kind = 'length' | 'number' | 'em' | 'time' | 'curve' | 'font' | 'shadow'

/** What both have besides colours: what kind of value it is, and the token that a missing one is taken from. */
export const SHAPE: Record<string, { kind: Kind; from?: string }> = {
  'font-sans': { kind: 'font' },
  'font-heading': { kind: 'font', from: 'font-sans' },
  'font-mono': { kind: 'font' },
  'heading-weight': { kind: 'number' },
  'heading-letter-spacing': { kind: 'em' },
  'heading-line-height': { kind: 'number' },
  radius: { kind: 'length' },
  'card-radius': { kind: 'length', from: 'radius' },
  'button-radius': { kind: 'length', from: 'radius' },
  'badge-radius': { kind: 'length' },
  'avatar-radius': { kind: 'length' },
  'radius-sheet': { kind: 'length' },
  'radius-pill': { kind: 'length' },
  'card-padding': { kind: 'length' },
  'input-height': { kind: 'length' },
  'border-width': { kind: 'length' },
  'focus-ring-width': { kind: 'length' },
  'disabled-opacity': { kind: 'number' },
  'transition-duration': { kind: 'time' },
  'transition-easing': { kind: 'curve' },
}

/** The same for what differs between light and dark without being a colour. */
export const DEPTH: Record<string, { kind: Kind; from?: string }> = {
  'overlay-opacity': { kind: 'number' },
  'shadow-sm': { kind: 'shadow' },
  'shadow-md': { kind: 'shadow' },
  'shadow-lg': { kind: 'shadow' },
  'shadow-xl': { kind: 'shadow', from: 'shadow-lg' },
  'card-shadow': { kind: 'shadow', from: 'shadow-sm' },
  'button-shadow': { kind: 'shadow' },
  'dropdown-shadow': { kind: 'shadow', from: 'shadow-lg' },
  'dialog-shadow': { kind: 'shadow', from: 'shadow-xl' },
}

/** What `styles.css` has and Flutter has no setting for. A theme may set it, and it reaches the web alone. */
export const WEB_ONLY = new Set(
  [
    ...Object.keys(SELECTION),
    ...Array.from({ length: 8 }, (_, index) => `category-${index + 1}`).flatMap((name) => [name, `${name}-wash`, `${name}-foreground`]),
    ...['none', 'sm', 'md', 'lg', 'xl', '2xl', 'full'].map((step) => `radius-${step}`),
    ...['xs', 'sm', 'base', 'lg', 'xl', '2xl', '3xl', '4xl', '5xl'].map((step) => `font-size-${step}`),
    ...['normal', 'medium', 'semibold', 'bold'].map((step) => `font-weight-${step}`),
    ...['tighter', 'tight', 'normal', 'wide', 'wider'].map((step) => `letter-spacing-${step}`),
    ...['tight', 'normal', 'relaxed'].map((step) => `line-height-${step}`),
    ...`active-effect animation-speed backdrop-blur border-style button-height button-style button-weight container-max-width
      container-padding divider-opacity divider-style enter-transition exit-transition focus-ring-offset focus-ring-style font-serif
      glass-bg glass-border hover-effect hover-transition icon-size icon-stroke-width icon-style input-border-on-focus input-radius
      input-style link-style link-weight page-max-width page-nav-height placeholder-opacity primary-gradient scrollbar-style
      scrollbar-thumb scrollbar-track section-gap shadow-none shell-header-height shell-sidebar-full-width shell-sidebar-width
      spacing-scale spinner-style table-header-weight table-style tooltip-radius tooltip-style`.split(/\s+/),
  ],
)

export const isKnown = (name: string) => name in COLORS || name in SHAPE || name in DEPTH || WEB_ONLY.has(name)
/** A colour of the library that is written as three numbers. */
export const isColor = (name: string) => name in COLORS || name in SELECTION || /^category-\d/.test(name)

const plain = (tokens: Record<string, string>) => Object.fromEntries(Object.entries(tokens).map(([name, value]) => [name.slice(2), value]))

const DEFAULT_SHAPE: Tokens = {
  'font-sans': refractionTheme.fonts.sans,
  'font-heading': refractionTheme.fonts.heading,
  'font-mono': refractionTheme.fonts.mono,
  'heading-weight': refractionTheme.headingWeight,
  'heading-letter-spacing': refractionTheme.headingLetterSpacing,
  'heading-line-height': refractionTheme.headingLineHeight,
  radius: refractionTheme.radius,
  'card-radius': refractionTheme.cardRadius,
  'button-radius': refractionTheme.buttonRadius,
  'badge-radius': refractionTheme.badgeRadius,
  'avatar-radius': refractionTheme.avatarRadius,
  'card-padding': refractionTheme.cardPadding,
  'input-height': refractionTheme.inputHeight,
  'border-width': refractionTheme.borderWidth,
  'disabled-opacity': refractionTheme.disabledOpacity,
  // Not values of a theme there, but of `styles.css`.
  'radius-sheet': '1.5rem',
  'radius-pill': '9999px',
  'focus-ring-width': '2px',
  'transition-duration': '150ms',
  'transition-easing': 'cubic-bezier(0.4, 0, 0.2, 1)',
}

/** The value of every token that both sides have, in the theme that an app has without one of its own. */
export const DEFAULTS: Record<Mode, Tokens> = {
  light: { ...plain(refractionTheme.colors.light), ...DEFAULT_SHAPE, ...plain(getDepthVariables(refractionTheme, 'light')) },
  dark: { ...plain(refractionTheme.colors.dark), ...DEFAULT_SHAPE, ...plain(getDepthVariables(refractionTheme, 'dark')) },
}

/** Throws with the reason when `value` is not one that `name` can have on both sides. */
export function checkValue(name: string, value: string): void {
  const kind = (SHAPE[name] ?? DEPTH[name])?.kind
  if (isColor(name)) solid(value)
  else if (kind) readShape(kind, value)
}

/** The value as Flutter needs it: pixels, milliseconds, numbers. */
export function readShape(kind: Kind, value: string): number | number[] {
  const number = (pattern: RegExp, what: string) => {
    const found = pattern.exec(value.trim())
    if (!found) throw new Error(`Not ${what}: "${value}"`)
    return Number(found[1])
  }
  switch (kind) {
    case 'length':
      return pixels(value)
    case 'number':
      return number(/^(\d*\.?\d+)$/, 'a number')
    case 'em':
      return number(/^(-?\d*\.?\d+)(?:em)?$/, 'a length in em')
    case 'time':
      return value.trim().endsWith('ms') ? number(/^(\d*\.?\d+)ms$/, 'a time in ms or s') : number(/^(\d*\.?\d+)s$/, 'a time in ms or s') * 1000
    case 'curve': {
      const numbers = /^cubic-bezier\(([^)]+)\)$/.exec(value.trim())?.[1].split(',').map(Number)
      if (numbers?.length !== 4 || numbers.some(Number.isNaN)) throw new Error(`Not a cubic-bezier(): "${value}"`)
      return numbers
    }
    case 'shadow':
      // Its layers are read where they are written out; here it only has to be one.
      layers(value)
      return []
    case 'font':
      if (!value.trim()) throw new Error('Not a font: ""')
      return []
  }
}

export interface Resolved {
  light: Tokens
  dark: Tokens
  /** The tokens that were not given in either, and were worked out from others. */
  made: string[]
}

/** Gives every token of a theme a value, in light and in dark, from those that are written down. */
export function resolveTheme(theme: Record<Mode, Tokens>): Resolved {
  const made = new Set<string>()
  const [light, dark] = MODES.map((mode) => resolveMode(theme, mode, made))
  return { light, dark, made: [...made] }
}

function resolveMode(theme: Record<Mode, Tokens>, mode: Mode, made: Set<string>): Tokens {
  const own = theme[mode]
  const inherited: Tokens = mode === 'dark' ? { ...without(theme.light, isColor), ...own } : own
  const rules = { ...COLORS, ...SELECTION }
  const colors = new Map<string, Rgb>()
  const given = new Map<string, boolean>()

  /** Whether the theme says something that this token follows from. */
  const isGiven = (name: string): boolean => {
    const known = given.get(name)
    if (known !== undefined) return known
    // The brand colour of the light theme is the one of the dark theme too.
    const answer = own[name] !== undefined || (name === 'primary' && theme.light.primary !== undefined) || rules[name].from.some(isGiven)
    given.set(name, answer)
    return answer
  }
  const color = (name: string): Rgb => {
    const known = colors.get(name)
    if (known) return known
    const value = make(name)
    colors.set(name, value)
    return value
  }
  const make = (name: string): Rgb => {
    if (own[name] !== undefined) return solid(own[name])
    if (!isGiven(name)) return solid(DEFAULTS[mode][name] ?? channels(color(rules[name].from[0])))
    made.add(name)
    if (name === 'primary') return fillOn(solid(theme.light.primary), color('background'))
    return rules[name].make(color, mode === 'dark')
  }

  const result: Tokens = {}
  for (const name of Object.keys(rules)) {
    const value = color(name)
    result[name] = own[name] === undefined ? (isGiven(name) ? channels(value) : (DEFAULTS[mode][name] ?? channels(value))) : asChannels(own[name])
  }
  const all = { ...SHAPE, ...DEPTH }
  const shape = (name: string): { value: string; given: boolean } => {
    if (inherited[name] !== undefined) return { value: inherited[name], given: true }
    const from = all[name].from && shape(all[name].from)
    if (!from || !from.given) return { value: DEFAULTS[mode][name], given: false }
    made.add(name)
    return from
  }
  for (const name of Object.keys(all)) result[name] = shape(name).value
  for (const [name, value] of Object.entries(inherited)) {
    if (!(name in result)) result[name] = isColor(name) ? asChannels(value) : value
  }
  return result
}

/** As it is written when that is three numbers, which keeps a theme's own digits. */
export const asChannels = (value: string) => (/^[^(#]+%$/.test(value.trim()) ? value.trim().replace(/\s+/g, ' ') : channels(solid(value)))

const without = (tokens: Tokens, drop: (name: string) => boolean) => Object.fromEntries(Object.entries(tokens).filter(([name]) => !drop(name)))
