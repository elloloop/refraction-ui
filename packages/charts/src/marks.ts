import type { BarRect } from './layout.js'

/** What a chart has to say of one bar, point or slice, and where it is. */
export interface ChartMark {
  /** The middle of a point or slice, or of the free end of a bar, in px of the plot. */
  x: number
  y: number
  /** How far it reaches from there, sideways and up and down. */
  reachX: number
  reachY: number
  /** Name of its series. */
  name?: string
  /** What it is the value of. */
  label?: string
  value: string
}

/** A mark as it stands in the drawing. */
export interface DrawnMark extends ChartMark {
  fill: string
  fillOpacity?: string
}

/** The radius of the point that shows which mark is looked at. */
export const ACTIVE_POINT_RADIUS = 6
/** How far beside a mark the pointer still finds it. */
const POINTER_REACH = 24
/** Room between a mark and its tooltip. */
const TOOLTIP_GAP = 8
/** Room for a tooltip of two lines. */
const TOOLTIP_HEIGHT = 64
/** A screen reader reads the description as one text, so it has an end. */
const MOST_DESCRIBED = 50

const SELECTOR = '[data-rfr-chart-mark]'

/** What a value says without a `formatValue`: two decimals at most, and never a small number as zero. */
export function formatChartValue(value: number): string {
  if (!Number.isFinite(value)) return '—'
  return value.toLocaleString('en-US', Math.abs(value) < 1 ? { maximumSignificantDigits: 3 } : { maximumFractionDigits: 2 })
}

/** The mark of a bar: anywhere over or under a bar finds it, however low the bar is. */
export function barMark(bar: BarRect, plotHeight: number, text: Pick<ChartMark, 'name' | 'label' | 'value'>): ChartMark {
  const y = bar.below ? bar.y + bar.height : bar.y
  return { x: bar.x + bar.width / 2, y, reachX: bar.width / 2, reachY: plotHeight, ...text }
}

/** What the element of a mark carries, for the chart around it to read. */
export function markAttributes({ x, y, reachX, reachY, name, label, value }: ChartMark) {
  return {
    'data-rfr-chart-mark': [x, y, reachX, reachY].map((number) => Number(number.toFixed(2))).join(' '),
    'data-rfr-chart-name': name,
    'data-rfr-chart-label': label,
    'data-rfr-chart-value': value,
  }
}

/** The elements of the marks in a chart, in the order they are drawn. */
export function chartMarks(chart: Element | null): Element[] {
  return chart ? Array.from(chart.querySelectorAll(SELECTOR)) : []
}

export function readMark(element: Element): DrawnMark {
  const read = (name: string) => element.getAttribute(name) ?? undefined
  const [x, y, reachX, reachY] = (read('data-rfr-chart-mark') ?? '').split(' ').map(Number)
  return {
    x,
    y,
    reachX,
    reachY,
    name: read('data-rfr-chart-name'),
    label: read('data-rfr-chart-label'),
    value: read('data-rfr-chart-value') ?? '',
    fill: read('fill') ?? 'currentColor',
    fillOpacity: read('fill-opacity'),
  }
}

type MarkText = Pick<ChartMark, 'name' | 'label' | 'value'>

/** A mark in words: "Costs, March: 1,200". */
export function markText({ name, label, value }: MarkText): string {
  const what = [name, label].filter(Boolean).join(', ')
  return what ? `${what}: ${value}` : value
}

/** The marks in words, for those who cannot see them. */
export function describeMarks<T>(marks: T[], read: (mark: T) => MarkText): string {
  const texts = marks.slice(0, MOST_DESCRIBED).map((mark) => markText(read(mark)))
  return (marks.length > MOST_DESCRIBED ? [...texts, '…'] : texts).join('; ')
}

/** Which of the elements of `marks` the pointer is on, or near enough to mean. The point is in px of the plot. */
export function markAt(marks: Element[], target: Element | null, x: number, y: number): number | null {
  const over = target?.closest(SELECTOR)
  if (over) return marks.indexOf(over)
  let found: number | null = null
  let nearest = { gap: POINTER_REACH, distance: Infinity }
  marks.forEach((element, i) => {
    const mark = readMark(element)
    const dx = Math.abs(x - mark.x)
    const dy = Math.abs(y - mark.y)
    const gap = Math.hypot(Math.max(0, dx - mark.reachX), Math.max(0, dy - mark.reachY))
    const distance = Math.hypot(dx, dy)
    if (gap > nearest.gap || (gap === nearest.gap && distance >= nearest.distance)) return
    found = i
    nearest = { gap, distance }
  })
  return found
}

/** The mark that `key` goes to from `current`, or `current` for a key that a chart has no use for. */
export function nextMark(current: number | null, key: string, count: number): number | null {
  if (count === 0) return null
  const last = count - 1
  switch (key) {
    case 'ArrowRight':
      return current === null ? 0 : Math.min(current + 1, last)
    case 'ArrowLeft':
      return current === null ? last : Math.max(current - 1, 0)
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

/** The room that the tooltip of a mark has, in px of the drawing: on the side with more of it, up to the edge. */
export function tooltipBox(
  mark: ChartMark,
  { width, height }: { width: number; height: number },
  { left, top }: { left: number; top: number },
  /** How high the tooltip is, where that has been measured. */
  tooltipHeight = TOOLTIP_HEIGHT,
): { x: number; y: number; width: number; height: number; before: boolean } {
  const x = left + mark.x
  const gap = Math.max(mark.reachX, ACTIVE_POINT_RADIUS) + TOOLTIP_GAP
  const before = x > width / 2
  return {
    x: before ? 0 : x + gap,
    y: Math.max(0, Math.min(top + mark.y - tooltipHeight / 2, height - tooltipHeight)),
    width: Math.max(0, before ? x - gap : width - x - gap),
    height: tooltipHeight,
    before,
  }
}
