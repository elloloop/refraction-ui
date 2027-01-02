/**
 * Colours, lengths and shadows of CSS as numbers, and as Flutter has them.
 *
 * `scripts/theme-tokens.mjs` reads this file as it is, so it imports nothing and has only types
 * that can be left out.
 */

/** Red, green and blue, 0 to 1. */
export type Rgb = [number, number, number]

/** A layer of a shadow, in pixels, with its colour as red, green and blue to 255 and an opacity to 1. */
export interface Layer {
  x: number
  y: number
  blur: number
  spread: number
  color: [number, number, number, number]
}

const round = (number: number, digits = 4) => Number(number.toFixed(digits))

/** `0.75rem`, `12px` and `0` as pixels. */
export function pixels(length: string): number {
  const [, number, unit] = /^(-?[\d.]+)(rem|px)?$/.exec(length.trim()) ?? []
  if (number === undefined || (!unit && Number(number) !== 0)) throw new Error(`Not a length in rem or px: "${length}"`)
  return round(Number(number) * (unit === 'rem' ? 16 : 1))
}

function fromHsl(hue: number, saturation: number, lightness: number): Rgb {
  const turn = (((hue % 360) + 360) % 360) / 30
  const reach = saturation * Math.min(lightness, 1 - lightness)
  const channel = (offset: number) => {
    const place = (offset + turn) % 12
    return lightness - reach * Math.max(-1, Math.min(place - 3, 9 - place, 1))
  }
  return [channel(0), channel(8), channel(4)]
}

export function toHsl([red, green, blue]: Rgb): { hue: number; saturation: number; lightness: number } {
  const most = Math.max(red, green, blue)
  const least = Math.min(red, green, blue)
  const range = most - least
  const lightness = (most + least) / 2
  if (range === 0) return { hue: 0, saturation: 0, lightness }
  const sector = most === red ? (green - blue) / range + 6 : most === green ? (blue - red) / range + 2 : (red - green) / range + 4
  return { hue: (sector % 6) * 60, saturation: range / (1 - Math.abs(2 * lightness - 1)), lightness }
}

/** The colour as the three numbers that `hsl(var(--name))` needs. */
export function channels(color: Rgb): string {
  const { hue, saturation, lightness } = toHsl(color)
  return `${round(hue, 2)} ${round(saturation * 100, 2)}% ${round(lightness * 100, 2)}%`
}

const WORDS: Record<string, Rgb> = { white: [1, 1, 1], black: [0, 0, 0] }

/** A colour and its opacity: `250 50% 50%`, `hsl()`, `rgb()`, a hex value, `white` or `black`. */
export function readColor(text: string): { color: Rgb; alpha: number } {
  const value = text.trim().toLowerCase()
  const wrong = () => new Error(`Not a colour in HSL, RGB or hex: "${text}"`)
  if (WORDS[value]) return { color: WORDS[value], alpha: 1 }
  const hex = /^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/.exec(value)?.[1]
  if (hex) {
    const digits = hex.length < 6 ? [...hex].map((digit) => digit + digit).join('') : hex
    const [red, green, blue, alpha = 1] = digits.match(/../g)!.map((pair) => parseInt(pair, 16) / 255)
    return { color: [red, green, blue], alpha }
  }
  const [, name, inside] = /^(hsl|rgb)a?\(([^()]+)\)$/.exec(value) ?? [undefined, 'hsl', value]
  const parts = inside.split(/[\s,/]+/).filter(Boolean)
  if (parts.length < 3 || parts.length > 4) throw wrong()
  const number = (part: string, unit: RegExp) => {
    const digits = part.replace(unit, '')
    if (!/^-?(\d+\.?\d*|\.\d+)$/.test(digits)) throw wrong()
    return Number(digits)
  }
  const share = (part: string) => number(part, /%$/) / (part.endsWith('%') ? 100 : 1)
  const alpha = parts[3] === undefined ? 1 : share(parts[3])
  const [first, second, third] = parts
  if (name === 'rgb') {
    const channel = (part: string) => (part.endsWith('%') ? share(part) : number(part, /$/) / 255)
    return { color: [channel(first), channel(second), channel(third)], alpha }
  }
  if (!second.endsWith('%') || !third.endsWith('%')) throw wrong()
  return { color: fromHsl(number(first, /deg$/), share(second), share(third)), alpha }
}

/** A colour that has to cover what is behind it. */
export function solid(text: string): Rgb {
  const { color, alpha } = readColor(text)
  if (alpha !== 1) throw new Error(`Not a solid colour: "${text}"`)
  return color
}

/** Red, green and blue to 255, as a screen has them. */
export const bytes = (color: Rgb) => color.map((part) => Math.round(part * 255)) as Rgb

const SHADOW_COLOR = /\s+((?:rgb|hsl)a?\([^()]+\)|#[0-9a-f]+)$/i

/** The layers of a `box-shadow`, the first one on top. */
export function layers(shadow: string): Layer[] {
  if (shadow.trim() === 'none') return []
  return shadow.split(/,(?![^(]*\))/).map((text) => {
    const layer = text.trim()
    const found = SHADOW_COLOR.exec(layer)
    const lengths = found ? layer.slice(0, found.index).split(/\s+/) : []
    if (!found || lengths.length < 2 || lengths.length > 4 || lengths.includes('inset')) throw new Error(`Not a shadow: "${layer}"`)
    const [x, y, blur = 0, spread = 0] = lengths.map(pixels)
    const { color, alpha } = readColor(found[1])
    return { x, y, blur, spread, color: [...bytes(color), alpha] }
  })
}

/**
 * The `blurRadius` of Flutter that blurs as much as the blur of a `box-shadow`. CSS blurs with a
 * sigma of half its length, Flutter with one of `blurRadius / √3 + 0.5`.
 */
export const flutterBlur = (css: number) => round(Math.max(0, css / 2 - 0.5) * Math.sqrt(3))

/** The relative luminance of WCAG. */
function luminance(color: Rgb): number {
  const [red, green, blue] = color.map((part) => (part <= 0.04045 ? part / 12.92 : ((part + 0.055) / 1.055) ** 2.4))
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue
}

/** The contrast of WCAG, 1 to 21. */
export function contrast(one: Rgb, other: Rgb): number {
  const [high, low] = [luminance(one), luminance(other)].sort((a, b) => b - a)
  return (high + 0.05) / (low + 0.05)
}

/** The least contrast that text needs. */
const TEXT = 4.5
/** Below this luminance, white is easier to read on a colour than black. */
const DARK = 0.18
const WHITE: Rgb = [1, 1, 1]
const INK: Rgb = [23 / 255, 23 / 255, 28 / 255]

export const isDark = (color: Rgb) => luminance(color) < DARK

/** `share` of `over` on `base`. */
export const mix = (base: Rgb, over: Rgb, share: number) => base.map((part, index) => part + (over[index] - part) * share) as Rgb

export function darken(color: Rgb, amount: number): Rgb {
  const { hue, saturation, lightness } = toHsl(color)
  return fromHsl(hue, saturation, Math.max(0, lightness - amount))
}

export function turnHue(color: Rgb, degrees: number): Rgb {
  const { hue, saturation, lightness } = toHsl(color)
  return fromHsl(hue + degrees, saturation, lightness)
}

/** White or near black, whichever can be read on `background`. */
export function onColor(background: Rgb): Rgb {
  const white = contrast(WHITE, background)
  return white >= TEXT || white >= contrast(INK, background) ? WHITE : INK
}

/** `color`, made only as much darker or lighter as it takes to be read on every one of `surfaces`. */
export const readableOn = (color: Rgb, surfaces: Rgb[], least = TEXT) =>
  shift(color, surfaces[0], (candidate) => surfaces.every((surface) => contrast(candidate, surface) >= least))

/** The same for a fill: text can also be read on it. Between white and black lie colours that neither reads on. */
export const fillOn = (color: Rgb, background: Rgb) =>
  shift(color, background, (candidate) => contrast(candidate, background) >= TEXT && contrast(onColor(candidate), candidate) >= TEXT)

function shift(color: Rgb, surface: Rgb, reads: (candidate: Rgb) => boolean): Rgb {
  if (reads(color)) return color
  const { hue, saturation, lightness } = toHsl(color)
  const lighter = isDark(surface)
  for (let step = 1; step <= 100; step++) {
    const next = lightness + (lighter ? step : -step) / 100
    if (next <= 0 || next >= 1) break
    const candidate = fromHsl(hue, saturation, next)
    if (reads(candidate)) return candidate
  }
  return lighter ? WHITE : [0, 0, 0]
}
