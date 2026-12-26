import { areaFade, axisTextWidth, fittingLabels, type AreaFadeStop } from '@refraction-ui/shared'
import { computeExtent, computeHistogramBins } from './data.js'
import type { HistogramBin } from './data.js'
import { arcPath, areaPath } from './geometry.js'
import type { Point } from './geometry.js'
import { createBandScale, createLinearScale } from './scales.js'

/** The colours a pie takes its slices from, in this order. */
export const SERIES_COLORS = [
  'hsl(var(--chart-1))',
  'hsl(var(--chart-2))',
  'hsl(var(--chart-3))',
  'hsl(var(--chart-4))',
  'hsl(var(--chart-5))',
]

/** The colour of a series that is given none. */
export const DEFAULT_SERIES_COLOR = SERIES_COLORS[0]

/** Further rounds through the colours are paler, so that no two of the first fifteen look the same. */
const ROUND_OPACITY = [1, 0.55, 0.3]

/** How solid the colour of the series at `index` is. */
export function seriesOpacity(index: number): number {
  return ROUND_OPACITY[Math.floor(index / SERIES_COLORS.length) % ROUND_OPACITY.length]
}

/** Empty room between two marks that would otherwise touch. */
const GAP = 2
/** A bar wider than this reads as a block. */
const MAX_BAR_WIDTH = 40
/** The share of its band a bar fills. */
const BAR_SHARE = 0.7
const DEFAULT_PADDING = 0.1
/** The room between two labels along an axis. */
const LABEL_ROOM = 12
/** The room that a label needs along an axis that goes up. */
const LABEL_HEIGHT = 16
/** The least margin under a plot in which the names along it can be read. */
export const AXIS_LABEL_ROOM = 18
/** Between how many round numbers an axis has its steps, where they fit. */
const MOST_INTERVALS = 5

/** A domain with some length: one value alone sits in the middle of it. */
export function computeDomain(values: number[]): [number, number] {
  const [min, max] = computeExtent(values)
  return min === max ? [min - 1, max + 1] : [min, max]
}

export interface AxisTick {
  /** Where it goes, in px along the axis. */
  position: number
  label: string
}

/** The room a label takes along an axis, as its text is not measured. */
function labelRoom(label: string, along: 'x' | 'y'): number {
  return along === 'y' ? LABEL_HEIGHT : axisTextWidth(label) + LABEL_ROOM
}

/** Every n-th of `ticks`, counted from the last one, for the least n with which no label meets another. */
export function thinLabels<T extends AxisTick>(ticks: T[], along: 'x' | 'y' = 'x'): T[] {
  const taken = ticks.map(({ position, label }) => {
    const half = labelRoom(label, along) / 2
    return { start: position - half, end: position + half }
  })
  return fittingLabels(taken).map((i) => ticks[i])
}

/** The smallest domain with round ends that holds `min` and `max`, and round ticks in it. */
export function niceDomain(
  min: number,
  max: number,
  { intervals = MOST_INTERVALS, integers = false }: { intervals?: number; integers?: boolean } = {},
): { domain: [number, number]; ticks: number[]; format: (value: number) => string } {
  const span = max - min || 1
  const target = span / intervals
  const magnitude = 10 ** Math.floor(Math.log10(target))
  const nice = [1, 2, 5, 10].map((m) => m * magnitude).find((s) => s >= target * (1 - 1e-9)) ?? target
  const step = integers ? Math.max(1, nice) : nice
  const first = Math.floor(min / step + 1e-9)
  const last = Math.max(first + 1, Math.ceil(max / step - 1e-9))
  const decimals = Math.max(0, -Math.floor(Math.log10(step) + 1e-9))
  // Without this a step of 0.1 gives ticks such as 0.30000000000000004.
  const ticks = Array.from({ length: last - first + 1 }, (_, i) => Number(((first + i) * step).toFixed(decimals)))
  return {
    domain: [ticks[0], ticks[ticks.length - 1]],
    ticks,
    format: (value) => value.toLocaleString('en-US', { maximumFractionDigits: decimals }),
  }
}

/**
 * The ticks an axis is given, at `positions` on the plot as it was meant to be.
 * On a shorter plot, those whose labels would meet are left out.
 */
export function axisTicks(ticks: (number | string)[], positions: number[], along: 'x' | 'y', stretch: number): AxisTick[] {
  const places = ticks.map((tick, i) => ({ label: String(tick), position: positions[i] * stretch }))
  return stretch < 1 ? thinLabels(places, along) : places
}

export interface TickOptions {
  /** Fewer numbers along an axis that is too short for all of their labels. */
  thin?: boolean
}

/** The domain that holds `min` and `max`, with as many round numbers as have room in `length` px. */
function domainAlong(
  along: 'x' | 'y',
  length: number,
  min: number,
  max: number,
  { thin = false, integers }: TickOptions & { integers?: boolean },
): ReturnType<typeof niceDomain> {
  for (let intervals = MOST_INTERVALS; ; intervals--) {
    const nice = niceDomain(min, max, { intervals, integers })
    const widest = Math.max(...nice.ticks.map((tick) => labelRoom(nice.format(tick), along)))
    if (!thin || intervals === 1 || widest * (nice.ticks.length - 1) <= length) return nice
  }
}

export interface LineLayout {
  points: Point[]
  /** Where zero is up the plot, or the end of the plot that is nearest to it. */
  base: number
}

/** Where the points of a line go. Each domain is that of the data by default. */
export function computeLine(
  xValues: number[],
  yValues: number[],
  width: number,
  height: number,
  { xDomain, yDomain }: { xDomain?: [number, number]; yDomain?: [number, number] } = {},
): LineLayout {
  const xScale = createLinearScale(xDomain ?? computeDomain(xValues), [0, width])
  const [min, max] = yDomain ?? computeDomain(yValues)
  const yScale = createLinearScale([min, max], [height, 0])
  return {
    points: xValues.map((x, i) => ({ x: xScale(x), y: yScale(yValues[i]) })),
    base: yScale(Math.min(Math.max(0, min), max)),
  }
}

export interface LineArea {
  path: string
  /** The stops of its wash, from its top to its bottom. */
  fade: AreaFadeStop[]
}

/** What lies between a line and its base. One point draws no line, so it has no area. */
export function computeLineArea({ points, base }: LineLayout): LineArea {
  return {
    path: points.length > 1 ? areaPath(points, base) : '',
    fade: areaFade(base, points.map(({ y }) => y)),
  }
}

export interface BarRect {
  x: number
  y: number
  width: number
  height: number
  /** Whether it hangs under the zero line. */
  below: boolean
}

/** The room each of `count` bars has along the plot, and how much of it the bar takes. */
function barBands(count: number, width: number, padding?: number, spacing?: number) {
  if (spacing !== undefined) {
    // Many bars in little room are never narrower than the gap beside them.
    const gap = Math.min(Math.max(0, spacing), width / Math.max(1, 2 * count - 1))
    const band = (width - gap * (count - 1)) / Math.max(1, count)
    return { startOf: (index: number) => index * (band + gap), band, barWidth: Math.min(MAX_BAR_WIDTH, band) }
  }
  // By place, not by name: two bars may have the same label.
  const places = Array.from({ length: count }, (_, i) => String(i))
  const xScale = createBandScale(places, [0, width], padding ?? DEFAULT_PADDING)
  const band = xScale.bandwidth()
  return {
    startOf: (index: number) => xScale(places[index]),
    band,
    barWidth: padding === undefined ? Math.min(MAX_BAR_WIDTH, band * BAR_SHARE) : band,
  }
}

/** Every bar from the zero line, in the middle of its band. */
export function computeBars(
  values: number[],
  width: number,
  height: number,
  /** The share of a band that stays empty. By default bars also stay slim. */
  padding?: number,
  /** The least and the greatest value of the plot, which always holds zero. Those of the data by default. */
  yDomain?: [number, number],
  /** What is between two bars, in px. They fill the rest of the plot, but stay slim. It wins over `padding`. */
  spacing?: number,
): { bars: BarRect[]; baseline: number } {
  const [min, max] = yDomain ?? computeExtent(values)
  const { startOf, band, barWidth } = barBands(values.length, width, padding, spacing)
  const yScale = createLinearScale([Math.min(0, min), Math.max(0, max)], [height, 0])
  const baseline = yScale(0)
  return {
    baseline,
    bars: values.map((value, i) => {
      const y = yScale(value)
      return {
        x: startOf(i) + (band - barWidth) / 2,
        y: Math.min(y, baseline),
        width: barWidth,
        height: Math.abs(y - baseline),
        below: value < 0,
      }
    }),
  }
}

/** Where the names of bars go: under the middle of each, as many as fit. */
export function computeBarLabels(bars: BarRect[], labels: string[]): AxisTick[] {
  return thinLabels(bars.map((bar, i) => ({ position: bar.x + bar.width / 2, label: labels[i] })))
}

export interface HistogramLayout {
  bars: BarRect[]
  /** What each bar counts, from one value to another, and how many there are. */
  ranges: string[]
  counts: string[]
  /** The edges of the bins, as many as fit. */
  xTicks: AxisTick[]
  yTicks: AxisTick[]
}

/** Bars, edges and counts of a histogram. */
export function computeHistogram(
  data: number[],
  binCount: number,
  width: number,
  height: number,
  options?: TickOptions,
): HistogramLayout {
  const [min, max] = computeExtent(data)
  // Values that are all the same are one bar, not one bar and empty bins beside it.
  return layoutHistogram(computeHistogramBins(data, min === max ? 1 : binCount), width, height, options)
}

/** The same from the bins, as a page can count them once and lay them out at every width. */
export function layoutHistogram(bins: HistogramBin[], width: number, height: number, options: TickOptions = {}): HistogramLayout {
  const min = bins[0].x0
  const max = bins[bins.length - 1].x1
  const empty = bins.every(({ count }) => count === 0)
  const axis = domainAlong('y', height, 0, Math.max(...bins.map((b) => b.count)), { ...options, integers: true })
  const yScale = createLinearScale(axis.domain, [height, 0])
  const binWidth = width / bins.length
  const barWidth = min === max ? Math.min(MAX_BAR_WIDTH, width) : Math.max(binWidth / 2, binWidth - GAP)

  const edges = min === max ? (empty ? [] : [min]) : [...bins.map((b) => b.x0), max]
  const binSpan = (max - min) / bins.length
  const decimals = binSpan > 0 ? Math.max(0, Math.min(6, 1 - Math.floor(Math.log10(binSpan)))) : 2
  const labels = edges.map((edge) => edge.toLocaleString('en-US', { maximumFractionDigits: decimals }))

  return {
    bars: (empty ? [] : bins).map((bin, i) => {
      const y = yScale(bin.count)
      return { x: i * binWidth + (binWidth - barWidth) / 2, y, width: barWidth, height: height - y, below: false }
    }),
    ranges: bins.map((_, i) => (min === max ? (labels[0] ?? '') : `${labels[i]} – ${labels[i + 1]}`)),
    xTicks: thinLabels(labels.map((label, i) => ({ label, position: min === max ? width / 2 : i * binWidth }))),
    counts: bins.map(({ count }) => count.toLocaleString('en-US')),
    yTicks: axis.ticks.map((tick) => ({ position: yScale(tick), label: empty ? '' : axis.format(tick) })),
  }
}

export interface ScatterLayout {
  points: { x: number; y: number }[]
  xTicks: AxisTick[]
  yTicks: AxisTick[]
}

/** Points between round ends of both axes, so that none sits on the frame. */
export function computeScatter(
  xValues: number[],
  yValues: number[],
  width: number,
  height: number,
  options: TickOptions = {},
): ScatterLayout {
  const xs = domainAlong('x', width, ...computeDomain(xValues), options)
  const ys = domainAlong('y', height, ...computeDomain(yValues), options)
  const xScale = createLinearScale(xs.domain, [0, width])
  const yScale = createLinearScale(ys.domain, [height, 0])
  const empty = xValues.length === 0
  return {
    points: xValues.map((x, i) => ({ x: xScale(x), y: yScale(yValues[i]) })),
    // Without points there is nothing the numbers could be of.
    xTicks: xs.ticks.map((tick) => ({ position: xScale(tick), label: empty ? '' : xs.format(tick) })),
    yTicks: ys.ticks.map((tick) => ({ position: yScale(tick), label: empty ? '' : ys.format(tick) })),
  }
}

export interface PieLayout {
  cx: number
  cy: number
  radius: number
  /** One path per value. */
  slices: string[]
  /** The middle of each slice. */
  centers: { x: number; y: number }[]
  /** Whether no value is more than zero. */
  empty: boolean
  /** The path of the whole disc or ring, which stands for an empty pie. */
  whole: string
}

/** How far out the middle of a slice is, where a pie is wide enough to put something on it. */
const SLICE_MIDDLE = 0.65

/** The pie in a chart of this size, with a little room around it. */
const pieRadius = ({ width, height }: { width: number; height: number }) => Math.max(0, Math.min(width, height) / 2 - 10)

/** The slices of a pie, clockwise from the top, with a little room between them. */
export function computePie(
  values: number[],
  width: number,
  height: number,
  /** Radius of the hole that makes a ring of the pie, in px. A hole as big as the pie leaves nothing to draw. */
  holeRadius = 0,
  /** The size of the chart that `holeRadius` is given for, where it is drawn at another one. */
  meant = { width, height },
): PieLayout {
  const cx = width / 2
  const cy = height / 2
  const radius = pieRadius({ width, height })
  const meantRadius = pieRadius(meant)
  // A ring that is drawn smaller stays the same share of its pie.
  const hole = meantRadius > 0 ? (Math.max(0, holeRadius) * radius) / meantRadius : 0
  const middle = hole > 0 ? (radius + hole) / 2 : radius * SLICE_MIDDLE
  const pathOf = (start: number, end: number, gap = 0) =>
    hole > 0 && hole >= radius ? '' : arcPath(cx, cy, radius, start, end, gap, hole)
  const sizes = values.map((v) => (v > 0 ? v : 0))
  const total = sizes.reduce((sum, v) => sum + v, 0)
  const gap = sizes.filter((v) => v > 0).length > 1 ? GAP : 0
  let angle = -Math.PI / 2
  const arcs = sizes.map((v) => {
    const start = angle
    if (total > 0) angle += (v / total) * Math.PI * 2
    return { start, end: angle }
  })
  return {
    cx,
    cy,
    radius,
    empty: total === 0,
    whole: pathOf(0, Math.PI * 2),
    slices: arcs.map(({ start, end }, i) => (sizes[i] > 0 ? pathOf(start, end, gap) : '')),
    centers: arcs.map(({ start, end }) => ({
      x: cx + Math.cos((start + end) / 2) * middle,
      y: cy + Math.sin((start + end) / 2) * middle,
    })),
  }
}
