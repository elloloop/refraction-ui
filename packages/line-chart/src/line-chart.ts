import { areaFade, axisTextWidth, fittingLabels, type AreaFadeStop } from '@refraction-ui/shared'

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
  /** One value per label, in label order. A null leaves a gap in the line. */
  data: (number | null)[]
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
   * Show every n-th x label (the last label is always shown). By default as
   * many as fit without running into each other.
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

export interface LineChartPoint {
  x: number
  y: number
}

export interface LineChartPath {
  id: string
  /** Resolved stroke colour. */
  color: string
  /** The stroke path, broken where a value is missing. */
  line: string
  /** The line closed down to the zero baseline, for an area fill. */
  area: string
  /** The stops of the wash in the area, from its top to its bottom: clear at zero, solid where it is furthest from it. */
  fade: AreaFadeStop[]
  /** Where the value of each label is, or null for one without a value. */
  points: (LineChartPoint | null)[]
  /** Values with none beside them: one point draws no line. */
  dots: LineChartPoint[]
  /** @deprecated Use `dots`, as a line with gaps can have more than one. */
  dot?: LineChartPoint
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
/** What stands for a value that is missing. */
export const NO_LINE_CHART_VALUE = '—'
const DEFAULT_TICK_COUNT = 4
const DEFAULT_HEADROOM = 1.08
/** The room beside a label along an axis. */
const LABEL_GAP = 12
/** The height of a line of text along an axis. */
const AXIS_LINE_HEIGHT = 16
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

/** The value of a series at `index`, or null where it has none. */
export function lineChartValue({ data }: LineChartSeries, index: number): number | null {
  const value = data[index]
  return typeof value === 'number' && Number.isFinite(value) ? value : null
}

function pathFrom(points: LineChartPoint[]): string {
  return points.map(({ x, y }, i) => (i ? 'L' : 'M') + x.toFixed(1) + ' ' + y.toFixed(1)).join(' ')
}

/** Values that follow each other without a gap. */
function runsOf(points: (LineChartPoint | null)[]): LineChartPoint[][] {
  const runs: LineChartPoint[][] = [[]]
  for (const point of points) {
    if (point) runs[runs.length - 1].push(point)
    else runs.push([])
  }
  return runs
}

/** What is drawn of one series, between its points and the zero line at `base`. */
function drawSeries(points: (LineChartPoint | null)[], base: number): Omit<LineChartPath, 'id' | 'color'> {
  const runs = runsOf(points)
  const lines = runs.filter((run) => run.length > 1)
  const dots = runs.filter((run) => run.length === 1).map(([point]) => point)

  return {
    line: lines.map(pathFrom).join(' '),
    area: lines
      .map((run) => {
        const [first, last] = [run[0], run[run.length - 1]].map(({ x }) => x.toFixed(1))
        return `${pathFrom(run)} L ${last} ${base.toFixed(1)} L ${first} ${base.toFixed(1)} Z`
      })
      .join(' '),
    fade: areaFade(base, lines.flat().map(({ y }) => y)),
    points,
    dots,
    dot: dots[0],
  }
}

/** The points to draw on a line: those that stand alone, and the one at the category that is looked at. */
export function lineChartMarkers({ dots, points }: LineChartPath, active: number | null): LineChartPoint[] {
  const point = active === null ? null : points[active]
  return point && !dots.includes(point) ? [...dots, point] : dots
}

/** From where to where a label runs along the axis. */
function taken({ label, x, anchor }: LineChartXLabel): { start: number; end: number } {
  const width = axisTextWidth(label)
  const start = x - { start: 0, middle: width / 2, end: width }[anchor]
  return { start, end: start + width }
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
  const rows = series.map((s) => labels.map((_, i) => lineChartValue(s, i)))
  const values = rows.flat().filter((value): value is number => value !== null)
  const peak = values.length ? Math.max(...values) : 0
  const trough = values.length ? Math.min(...values) : 0
  const { min, max, ticks: tickValues } = scaleAroundZero(trough * headroom, peak > 0 ? peak * headroom : 0, tickCount)
  // Without values there is nothing the numbers could be of.
  const tickLabels = tickValues.map((value) => (values.length ? formatTick(value) : ''))
  const padding = {
    ...DEFAULT_LINE_CHART_PADDING,
    left: Math.max(DEFAULT_LINE_CHART_PADDING.left, ...tickLabels.map((label) => axisTextWidth(label) + LABEL_GAP)),
    ...options.padding,
  }
  const plotW = width - padding.left - padding.right
  const plotTop = padding.top
  const plotBottom = height - padding.bottom
  const plotH = plotBottom - plotTop

  const x = (index: number) => padding.left + (n > 1 ? (index / (n - 1)) * plotW : plotW / 2)
  const y = (value: number) => plotTop + ((max - value) / (max - min)) * plotH

  // In a plot too low for all the numbers, every n-th of them and zero.
  const every = Math.max(1, Math.ceil((AXIS_LINE_HEIGHT * (tickValues.length - 1)) / Math.max(1, plotH)))
  const ticks: LineChartTick[] = tickValues
    .map((value, i) => ({ value, y: y(value), label: tickLabels[i] }))
    .filter(({ value }, i) => i % every === 0 || value === 0)

  const placed = labels.map((label, index): LineChartXLabel => {
    const half = axisTextWidth(label) / 2
    if (n > 1 && x(index) - half < 0) return { index, label, x: 0, anchor: 'start' }
    if (n > 1 && x(index) + half > width) return { index, label, x: width, anchor: 'end' }
    return { index, label, x: x(index), anchor: 'middle' }
  })
  const { labelEvery } = options
  const xLabels =
    labelEvery === undefined
      ? fittingLabels(placed.map(taken), LABEL_GAP).map((index) => placed[index])
      : placed.filter(({ index }) => index % labelEvery === 0 || index === n - 1)

  const paths: LineChartPath[] = series.map((s, si) => ({
    id: s.id,
    color: s.color ?? lineChartColor(si),
    ...drawSeries(
      rows[si].map((value, i) => (value === null ? null : { x: x(i), y: y(value) })),
      y(0),
    ),
  }))

  const colW = n > 1 ? plotW / (n - 1) : plotW
  const columns: LineChartColumn[] = labels.map((_, index) => ({
    index,
    x: x(index) - colW / 2,
    width: colW,
  }))

  return { width, height, padding, min, max, ticks, xLabels, paths, columns, x, y, plotTop, plotBottom }
}

/** The category nearest to `at`, in px from the left edge of the chart, or null without any. */
export function lineChartIndexAt({ columns, padding }: LineChartGeometry, at: number): number | null {
  const last = columns.length - 1
  if (last < 1) return last < 0 ? null : 0
  // In a chart without room for a plot every category is at the same place.
  const nearest = Math.round((at - padding.left) / columns[0].width) || 0
  return Math.max(0, Math.min(nearest, last))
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
  if (!Number.isFinite(value)) return NO_LINE_CHART_VALUE
  return String(Math.abs(value) < 1 ? Number(value.toPrecision(3)) : Math.round(value * 100) / 100)
}

/** A screen reader reads the description as one text, so it has an end. */
const MOST_DESCRIBED = 50

/** What a series says at `index`. */
export function lineChartValueText(
  series: LineChartSeries,
  index: number,
  formatValue: (value: number) => string = formatLineChartValue,
  noValueLabel = NO_LINE_CHART_VALUE,
): string {
  const value = lineChartValue(series, index)
  return value === null ? noValueLabel : formatValue(value)
}

/** The values in words, for those who cannot see the lines: "Jan: Revenue 12, Costs 8; Feb: …". */
export function describeLineChart(
  series: LineChartSeries[],
  labels: string[],
  formatValue?: (value: number) => string,
  noValueLabel?: string,
): string {
  const texts = labels.slice(0, MOST_DESCRIBED).map((label, i) => {
    const values = series.map((s) => {
      return `${s.name} ${lineChartValueText(s, i, formatValue, noValueLabel)}`
    })
    return `${label}: ${values.join(', ')}`
  })
  return (labels.length > MOST_DESCRIBED ? [...texts, '…'] : texts).join('; ')
}

/**
 * The category index a keyboard key moves to from `current` (null = nothing
 * active yet, which is also where Escape leads). Returns `current` unchanged
 * for keys the chart doesn't handle.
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
    case 'Escape':
      return null
    default:
      return current
  }
}
