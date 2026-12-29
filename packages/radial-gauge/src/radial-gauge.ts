
// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

/** The visual size of the gauge. */
export type GaugeSize = 'sm' | 'md' | 'lg'

/** Tone mapped to a zone range. */
export type GaugeTone = 'default' | 'success' | 'warning' | 'danger'

/**
 * A threshold zone that applies a semantic tone when the gauge value falls
 * at or below `upTo`. Zones should be listed in ascending `upTo` order; the
 * first zone whose `upTo >= value` wins.
 */
export interface GaugeZone {
  /** Value up to (and including) which this zone applies. */
  upTo: number
  /** Semantic tone for the arc while the value is in this zone. */
  tone: GaugeTone
}

export interface RadialGaugeProps {
  /** Current gauge value. */
  value: number
  /** Minimum possible value. */
  min?: number
  /** Maximum possible value. */
  max?: number
  /** Visual size. */
  size?: GaugeSize
}

export interface RadialGaugeAPI {
  /** ARIA attributes to spread on the SVG element (`role="meter"`). */
  ariaProps: Record<string, string | number>
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

// ---------------------------------------------------------------------------
// Pixel diameters for each size variant (exported for use in adapters)
// ---------------------------------------------------------------------------
export const GAUGE_SIZE_PX: Record<GaugeSize, number> = {
  sm: 80,
  md: 120,
  lg: 160,
}

// ---------------------------------------------------------------------------
// Pure geometry helpers
// ---------------------------------------------------------------------------

/** What a screen reader calls a gauge that is given no name. */
export const GAUGE_DEFAULT_NAME = 'Radial Gauge'

/**
 * Clamp `value` to the inclusive range `[min, max]`. A missing reading (`NaN`,
 * `Infinity`) is `min`: it must not show a full gauge.
 */
export function clampValue(value: number, min: number, max: number): number {
  if (!Number.isFinite(value)) return min
  return Math.min(Math.max(value, min), max)
}

/**
 * Map a `value` within `[min, max]` to a fraction in `[0, 1]`.
 * Returns 0 when `min === max` to avoid division by zero.
 */
export function valueToFraction(value: number, min: number, max: number): number {
  if (max === min) return 0
  return clampValue((value - min) / (max - min), 0, 1)
}

/**
 * Convert polar coordinates to Cartesian.
 * `angleDeg` is measured clockwise from the positive x-axis (SVG convention).
 */
export function polarToCartesian(
  cx: number,
  cy: number,
  r: number,
  angleDeg: number,
): { x: number; y: number } {
  const rad = ((angleDeg - 90) * Math.PI) / 180
  return {
    x: cx + r * Math.cos(rad),
    y: cy + r * Math.sin(rad),
  }
}

/**
 * Build an SVG arc path `d` string from `startAngleDeg` to `endAngleDeg`
 * (both measured clockwise from the top / 12-o'clock position).
 *
 * Returns an empty string when the arc span is zero.
 */
export function describeArc(
  cx: number,
  cy: number,
  r: number,
  startAngleDeg: number,
  endAngleDeg: number,
): string {
  const span = endAngleDeg - startAngleDeg
  if (span === 0) return ''

  // For a full circle we need two arcs to avoid SVG treating start === end as
  // a no-op.  Shift the end by 0.001° so the path stays valid.
  const clampedEnd = span >= 360 ? startAngleDeg + 359.999 : endAngleDeg

  const start = polarToCartesian(cx, cy, r, startAngleDeg)
  const end = polarToCartesian(cx, cy, r, clampedEnd)
  const largeArc = clampedEnd - startAngleDeg > 180 ? 1 : 0

  return [
    `M ${start.x} ${start.y}`,
    `A ${r} ${r} 0 ${largeArc} 1 ${end.x} ${end.y}`,
  ].join(' ')
}

/**
 * Compute the `stroke-dashoffset` for a full-circle ring gauge.
 *
 * With `stroke-dasharray="circumference circumference"` and this offset, the
 * visible portion of the stroke equals `fraction × circumference`.
 *
 * `cap` is the stroke width of an arc with round ends. They reach over half of
 * it each, so without room for them 98% would look like a full ring.
 */
export function gaugeStrokeDashoffset(fraction: number, circumference: number, cap = 0): number {
  const offset = circumference * (1 - fraction)
  return fraction < 1 && cap > 0 ? Math.min(circumference, Math.max(offset, cap * 1.25)) : offset
}

// ---------------------------------------------------------------------------
// Centre text
// ---------------------------------------------------------------------------

/** The value as the gauge shows it: whole, or with one decimal. */
export function formatGaugeValue(value: number): string {
  return String(Math.round(value * 10) / 10)
}

/** A label as text. An element is the caller's own, and nothing is known of it. */
const labelText = (label: unknown) => (typeof label === 'string' || typeof label === 'number' ? String(label) : '')

/**
 * What the ring says, for a screen reader, which hears the number and nothing of
 * the text inside a meter: "64, Good, of 100". Nothing where the number is all
 * there is.
 */
export function gaugeValueText(value: number, label?: unknown, sublabel?: unknown): string | undefined {
  const texts = [labelText(label), labelText(sublabel)]
  if (texts.every((text) => text === '')) return undefined
  const number = formatGaugeValue(value)
  const saysNumber = texts[0].match(/-?\d+(\.\d+)?/g)?.includes(number)
  return [saysNumber ? '' : number, ...texts].filter(Boolean).join(', ')
}

/** What a character takes of the text size: a wide script a full square, others about this. */
const CHARACTER_WIDTH = 0.6

/**
 * How much a text in the ring shrinks, from 0 to 1, so that it does not run
 * into it. `radius` is the inner edge of the ring and `dy` how far the text
 * sits from the middle, where the ring leaves less room. `measured` is the
 * width of the drawn text, where it is known; without it, it is estimated.
 */
export function gaugeTextScale(text: string, fontSize: number, radius: number, dy = 0, measured?: number): number {
  const width =
    measured ?? [...text].reduce((sum, character) => sum + (character > '\u2e7f' ? 1 : CHARACTER_WIDTH), 0) * fontSize
  if (width === 0) return 1
  const farthest = Math.min(radius, Math.abs(dy) + fontSize / 2)
  const room = 2 * Math.sqrt(radius * radius - farthest * farthest)
  return Math.min(1, Math.round((room / width) * 100) / 100)
}

/** The `transform` that shrinks a text by `scale` around its own middle. */
export function gaugeTextTransform(x: number, y: number, scale: number): string | undefined {
  if (scale >= 1) return undefined
  const kept = (n: number) => Math.round(n * (1 - scale) * 100) / 100
  return `translate(${kept(x)} ${kept(y)}) scale(${scale})`
}

// ---------------------------------------------------------------------------
// Zone resolution
// ---------------------------------------------------------------------------

/**
 * Find the active zone tone for the current `value`.
 * Zones are tested in ascending `upTo` order; the first zone whose
 * `upTo >= value` wins. Falls back to `'default'` when no zone matches.
 */
export function resolveZoneTone(
  value: number,
  zones: GaugeZone[],
  _max: number,
): GaugeTone {
  if (!zones || zones.length === 0) return 'default'

  // Sort a copy ascending by upTo so callers don't have to pre-sort.
  const sorted = [...zones].sort((a, b) => a.upTo - b.upTo)

  for (const zone of sorted) {
    if (value <= zone.upTo) return zone.tone
  }

  // Value is above all zone thresholds — use the last zone's tone.
  return sorted[sorted.length - 1].tone
}

// ---------------------------------------------------------------------------
// Factory
// ---------------------------------------------------------------------------

/**
 * Build the framework-agnostic props for a radial gauge element.
 *
 * Returns `role="meter"` plus ARIA value attributes and data attributes;
 * adapters spread these onto their `<svg>` element.
 */
export function createRadialGauge(props: RadialGaugeProps): RadialGaugeAPI {
  const { value, min = 0, max = 100, size = 'md' } = props

  const clamped = clampValue(value, min, max)

  const ariaProps: Record<string, string | number> = {
    role: 'meter',
    'aria-valuenow': clamped,
    'aria-valuemin': min,
    'aria-valuemax': max,
  }

  const dataAttributes: Record<string, string> = {
    'data-size': size,
    'data-value': String(clamped),
  }

  return { ariaProps, dataAttributes }
}
