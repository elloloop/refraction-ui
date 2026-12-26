export interface LineChartSeries {
  /** Stable key for the series. */
  id: string
  /** Legend / tooltip name. */
  name: string
  /**
   * Any CSS colour (a token `hsl(var(--…))` or a data colour). Defaults to the
   * theme's chart palette (`--chart-1` … `--chart-5`) by series position.
   */
  color?: string
  /** One value per label, in label order. */
  data: number[]
}

export interface LineChartPadding {
  top: number
  right: number
  bottom: number
  left: number
}

export interface LineChartOptions {
  series: LineChartSeries[]
  labels: string[]
  /** viewBox width — the SVG scales to its container's width. */
  width: number
  /** viewBox height. */
  height: number
  padding?: Partial<LineChartPadding>
  /** Target number of gridline intervals on the y-axis (the nice scale may use fewer). */
  tickCount?: number
  /** Headroom multiplier above the largest value. */
  headroom?: number
  /**
   * Show every n-th x label (the last label is always shown). Defaults to
   * thinning so that labels do not run into each other.
   */
  labelEvery?: number
  /**
   * What the ticks on the y-axis say. The room to the left grows with it,
   * unless `padding.left` is given.
   */
  formatTick?: (value: number) => string
}

export interface LineChartTick {
  value: number
  y: number
  label: string
}

export interface LineChartXLabel {
  index: number
  label: string
  x: number
  /** Not `middle` for a first or last label that would run over the edge of the chart. */
  anchor: 'start' | 'middle' | 'end'
}

export interface LineChartPath {
  id: string
  /** Resolved stroke colour. */
  color: string
  /** The stroke path. */
  line: string
  /** The line closed down to the zero baseline, for an area fill. */
  area: string
  /** Where the value is when it is the only one: one point draws no line. */
  dot?: { x: number; y: number }
}

export interface LineChartColumn {
  index: number
  x: number
  width: number
}

export interface LineChartGeometry {
  width: number
  height: number
  padding: LineChartPadding
  /** Top of the shared y-scale. */
  max: number
  /** Bottom of the shared y-scale: zero, or below it for negative values. */
  min: number
  ticks: LineChartTick[]
  xLabels: LineChartXLabel[]
  paths: LineChartPath[]
  /** One hover/focus column per category. */
  columns: LineChartColumn[]
  x: (index: number) => number
  y: (value: number) => number
  /** Top and bottom of the plot area, for a crosshair. */
  plotTop: number
  plotBottom: number
}

export const DEFAULT_LINE_CHART_PADDING: LineChartPadding = {
  top: 14,
  right: 14,
  bottom: 24,
  left: 40,
}

export const DEFAULT_LINE_CHART_WIDTH = 760
export const DEFAULT_LINE_CHART_HEIGHT = 230
const DEFAULT_TICK_COUNT = 4
const DEFAULT_HEADROOM = 1.08
/** Minimum horizontal room per x label when thinning automatically. */
const MIN_LABEL_SPACING = 48
/** About the width of a character along an axis, and the room beside a label. */
const CHARACTER_WIDTH = 7
const LABEL_GAP = 12
/** Number of `--chart-N` tokens the theme defines. */
const CHART_TOKEN_COUNT = 5

/** The theme chart colour for the series at `index` (wraps around). */
export function lineChartColor(index: number): string {
  return `hsl(var(--chart-${(index % CHART_TOKEN_COUNT) + 1}))`
}

const NICE_STEPS = [1, 2, 5, 10]

/**
 * A "nice" y-scale: a 1-2-5 × 10^k step so there are at most `tickCount`
 * intervals up to `rawMax`, and the max rounded up to a whole step. Tick
 * values are therefore round numbers by construction (0, 2000, 4000, …) —
 * never 5999.9999 — so any tick formatter prints clean labels.
 */
export function niceScale(rawMax: number, tickCount: number): { max: number; step: number; ticks: number[] } {
  const intervals = Math.max(1, Math.floor(tickCount))
  if (!(rawMax > 0)) return { max: 1, step: 1, ticks: [0, 1] }
  const target = rawMax / intervals
  const magnitude = 10 ** Math.floor(Math.log10(target))
  const step = NICE_STEPS.map((m) => m * magnitude).find((candidate) => candidate >= target) ?? 10 * magnitude
  const count = Math.ceil(rawMax / step - 1e-9)
  // Strip binary floating-point noise (e.g. 0.1 * 3) to the step's precision.
  const decimals = Math.max(0, -Math.floor(Math.log10(step)))
  const clean = (value: number) => Number(value.toFixed(decimals))
  const ticks = Array.from({ length: count + 1 }, (_, i) => clean(i * step))
  return { max: ticks[ticks.length - 1], step: clean(step), ticks }
}

/** A nice scale from zero up to `peak`, and down to `trough` where that is below zero. */
function scaleAroundZero(trough: number, peak: number, tickCount: number): { min: number; max: number; ticks: number[] } {
  if (trough >= 0) return { min: 0, ...niceScale(peak, tickCount) }
  const { step } = niceScale(Math.max(0, peak) - trough, tickCount)
  const decimals = Math.max(0, -Math.floor(Math.log10(step)))
  const first = Math.floor(trough / step + 1e-9)
  const last = Math.max(0, Math.ceil(peak / step - 1e-9))
  const ticks = Array.from({ length: last - first + 1 }, (_, i) => Number(((first + i) * step).toFixed(decimals)))
  return { min: ticks[0], max: ticks[ticks.length - 1], ticks }
}

function longest(labels: string[]): number {
  return labels.reduce((most, label) => Math.max(most, label.length), 0)
}

function pathFrom(points: Array<[number, number]>): string {
  return points.map(([px, py], i) => (i ? 'L' : 'M') + px.toFixed(1) + ' ' + py.toFixed(1)).join(' ')
}

/**
 * Pure geometry for a responsive multi-series line chart. Every series shares
 * ONE y-scale (from zero, or the lowest negative value, to the largest value
 * plus headroom), so series are comparable. Coordinates are in viewBox units;
 * the SVG scales to its container.
 */
export function computeLineChart(options: LineChartOptions): LineChartGeometry {
  const {
    series,
    labels,
    width,
    height,
    tickCount = DEFAULT_TICK_COUNT,
    headroom = DEFAULT_HEADROOM,
    formatTick = String,
  } = options
  const n = labels.length
  const values = series.flatMap((s) => s.data)
  const peak = values.length ? Math.max(...values) : 0
  const trough = values.length ? Math.min(...values) : 0
  const { min, max, ticks: tickValues } = scaleAroundZero(trough * headroom, peak > 0 ? peak * headroom : 0, tickCount)
  // Without values there is nothing the numbers could be of.
  const tickLabels = tickValues.map((value) => (values.length ? formatTick(value) : ''))
  const padding = {
    ...DEFAULT_LINE_CHART_PADDING,
    left: Math.max(DEFAULT_LINE_CHART_PADDING.left, longest(tickLabels) * CHARACTER_WIDTH + LABEL_GAP),
    ...options.padding,
  }
  const plotW = width - padding.left - padding.right
  const plotTop = padding.top
  const plotBottom = height - padding.bottom
  const plotH = plotBottom - plotTop

  const labelSpacing = Math.max(MIN_LABEL_SPACING, longest(labels) * CHARACTER_WIDTH + LABEL_GAP)
  const labelEvery =
    options.labelEvery ?? Math.max(1, Math.ceil(n / Math.max(1, Math.floor(plotW / labelSpacing))))
  // Counted from the last one, which is always there, it never meets its neighbour.
  const offset = options.labelEvery === undefined ? (n - 1) % labelEvery : 0

  const x = (index: number) => padding.left + (n > 1 ? (index / (n - 1)) * plotW : plotW / 2)
  const y = (value: number) => plotTop + ((max - value) / (max - min)) * plotH

  const ticks: LineChartTick[] = tickValues.map((value, i) => ({ value, y: y(value), label: tickLabels[i] }))

  const xLabels: LineChartXLabel[] = labels
    .map((label, index): LineChartXLabel => {
      const half = (label.length * CHARACTER_WIDTH) / 2
      if (n > 1 && x(index) - half < 0) return { index, label, x: 0, anchor: 'start' }
      if (n > 1 && x(index) + half > width) return { index, label, x: width, anchor: 'end' }
      return { index, label, x: x(index), anchor: 'middle' }
    })
    .filter(({ index }) => index % labelEvery === offset || index === n - 1)

  const paths: LineChartPath[] = series.map((s, si) => {
    const points = s.data.map((v, i): [number, number] => [x(i), y(v)])
    const line = pathFrom(points)
    const first = points.length ? points[0][0] : x(0)
    const last = points.length ? points[points.length - 1][0] : x(0)
    const base = y(0).toFixed(1)
    const area = `${line} L ${last.toFixed(1)} ${base} L ${first.toFixed(1)} ${base} Z`
    const dot = points.length === 1 ? { x: points[0][0], y: points[0][1] } : undefined
    return { id: s.id, color: s.color ?? lineChartColor(si), line, area, dot }
  })

  const colW = n > 1 ? plotW / (n - 1) : plotW
  const columns: LineChartColumn[] = labels.map((_, index) => ({
    index,
    x: x(index) - colW / 2,
    width: colW,
  }))

  return { width, height, padding, min, max, ticks, xLabels, paths, columns, x, y, plotTop, plotBottom }
}

/** Where a tooltip for `index` sits horizontally, as a percent of the chart width. */
export function tooltipLeftPercent(geometry: LineChartGeometry, index: number): number {
  return (geometry.x(index) / geometry.width) * 100
}

/** The room between the crosshair and its tooltip. */
const TOOLTIP_GAP = 12

/**
 * The room a tooltip for `index` has beside the crosshair: on the side with
 * more of it, up to the edge of the chart and never over the points.
 */
export function tooltipRoom(
  geometry: LineChartGeometry,
  index: number,
): { left: string | number; right: string | number; justifyContent: 'flex-start' | 'flex-end' } {
  const percent = tooltipLeftPercent(geometry, index)
  return percent <= 50
    ? { left: `calc(${percent}% + ${TOOLTIP_GAP}px)`, right: 0, justifyContent: 'flex-start' }
    : { left: 0, right: `calc(${100 - percent}% + ${TOOLTIP_GAP}px)`, justifyContent: 'flex-end' }
}

/** What a value says without a `formatValue`: two decimals at most, and never a small number as zero. */
export function formatLineChartValue(value: number): string {
  if (!Number.isFinite(value)) return '—'
  return String(Math.abs(value) < 1 ? Number(value.toPrecision(3)) : Math.round(value * 100) / 100)
}

/** A screen reader reads the description as one text, so it has an end. */
const MOST_DESCRIBED = 50

/** The values in words, for those who cannot see the lines: "Jan: Revenue 12, Costs 8; Feb: …". */
export function describeLineChart(
  series: LineChartSeries[],
  labels: string[],
  formatValue: (value: number) => string = formatLineChartValue,
): string {
  const texts = labels.slice(0, MOST_DESCRIBED).map((label, i) => {
    const values = series.map(({ name, data }) => {
      const value = data[i] == null ? '—' : formatValue(data[i])
      return series.length > 1 ? `${name} ${value}` : value
    })
    return `${label}: ${values.join(', ')}`
  })
  return (labels.length > MOST_DESCRIBED ? [...texts, '…'] : texts).join('; ')
}

/**
 * The category index a keyboard key moves to from `current` (null = nothing
 * active yet). Returns `current` unchanged for keys the chart doesn't handle.
 */
export function nextLineChartIndex(current: number | null, key: string, count: number): number | null {
  if (count === 0) return null
  const last = count - 1
  switch (key) {
    case 'ArrowRight':
      return current == null ? 0 : Math.min(current + 1, last)
    case 'ArrowLeft':
      return current == null ? last : Math.max(current - 1, 0)
    case 'Home':
      return 0
    case 'End':
      return last
    default:
      return current
  }
}
