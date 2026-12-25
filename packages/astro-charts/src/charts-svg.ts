import {
  axisTicks,
  barMark,
  chartsClasses as c,
  computeBarLabels,
  computeBars,
  computeDomain,
  computePie,
  computeScatter,
  createLinearScale,
  layoutHistogram,
  linePath,
  markAttributes,
  partTransform,
  seriesOpacity,
  tooltipBox,
  ACTIVE_POINT_RADIUS,
  NO_STRETCH,
  SERIES_COLORS,
  type AxisTick,
  type BarRect,
  type ChartMark,
  type DrawnMark,
  type HistogramBin,
  type Margin,
  type Stretch,
} from '@refraction-ui/charts'

/** The size of the plot a part is made for. */
interface Plot {
  width: number
  height: number
}

interface Points extends Plot {
  xValues: number[]
  yValues: number[]
  yDomain?: [number, number]
}

interface Axis {
  ticks: (number | string)[]
  positions: number[]
  tickSize: number
  fontSize?: number
}

/**
 * What a part of a chart is drawn from. The page hands it to its script, which
 * draws the part again at the width it finds. What a number says is written
 * here, as a function cannot be sent.
 */
export type ChartPart =
  | (Plot & {
      kind: 'bars'
      labels: string[]
      values: number[]
      texts: string[]
      yDomain?: [number, number]
      padding?: number
      fill: string
      name?: string
      showLabels: boolean
    })
  | (Points & { kind: 'circles'; labels: string[]; texts: string[]; r: number; fill: string; name?: string })
  | (Points & { kind: 'line' })
  | (Axis & { kind: 'xaxis'; height: number })
  | (Axis & { kind: 'yaxis' })
  | (Plot & { kind: 'histogram'; bins: HistogramBin[]; fill: string })
  | (Points & { kind: 'scatter'; labels?: string[]; texts: string[]; r: number; fill: string })
  | (Plot & { kind: 'pie'; values: number[]; labels?: string[]; texts: string[]; colors?: string[] })

const escape = (text: string) =>
  text.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
const unescape = (text: string) =>
  text.replace(/&gt;/g, '>').replace(/&lt;/g, '<').replace(/&quot;/g, '"').replace(/&amp;/g, '&')

const element = (tag: string, attributes: Record<string, string | number | undefined>, content = '') => {
  const written = Object.entries(attributes)
    .filter(([, value]) => value !== undefined)
    .map(([name, value]) => ` ${name}="${escape(String(value))}"`)
  return `<${tag}${written.join('')}>${content}</${tag}>`
}

const axisLabel = (label: string, attributes: Record<string, string | number | undefined>) =>
  element('text', { class: c.axisText, ...attributes }, escape(label))

const drawBars = (bars: BarRect[], marks: ChartMark[], fill: string) =>
  bars
    .map(({ below, ...rect }, i) => element('rect', { class: below ? c.barBelow : c.bar, ...rect, fill, ...markAttributes(marks[i]) }))
    .join('')

const drawPoint = (mark: ChartMark, r: number, fill: string) =>
  element('circle', { class: c.point, cx: mark.x, cy: mark.y, r, fill, ...markAttributes(mark) })

/** Gridlines and the zero line, the marks over them, and the numbers outside the plot. */
function drawPlot({ xTicks, yTicks }: { xTicks: AxisTick[]; yTicks: AxisTick[] }, { width, height }: Plot, marks: string): string {
  const values = yTicks.map(({ position, label }) =>
    element(
      'g',
      { transform: `translate(0,${position})` },
      element('line', { class: c.gridLine, x2: width }) + axisLabel(label, { x: -8, dy: '0.32em', 'text-anchor': 'end' }),
    ),
  )
  const names = xTicks.map(({ position, label }) =>
    element(
      'g',
      { transform: `translate(${position},${height})` },
      element('line', { class: c.axisLine, y2: 4 }) + axisLabel(label, { y: 10, dy: '0.71em', 'text-anchor': 'middle' }),
    ),
  )
  return [...values, element('line', { class: c.axisLine, x2: width, y1: height, y2: height }), ...names, marks].join('')
}

/** What stands in the element of a part, and what the element itself says of it. The page draws it once, its script again. */
export function drawPart(part: ChartPart, stretch: Stretch = NO_STRETCH): { transform?: string; d?: string; html?: string } {
  const transform = partTransform(stretch)

  if (part.kind === 'xaxis' || part.kind === 'yaxis') {
    const { ticks, positions, tickSize, fontSize } = part
    const across = part.kind === 'xaxis'
    const lineClass = tickSize < 0 ? c.gridLine : c.axisLine
    // Below zero the ticks run through the plot, and are as long as it is.
    const length = (along: number) => (tickSize < 0 ? tickSize * along : tickSize)
    const beside = Math.max(tickSize, 0) + 6
    const style = fontSize === undefined ? undefined : `font-size:${fontSize}px`
    return {
      transform: part.kind === 'xaxis' ? partTransform(stretch, `translate(0,${part.height * stretch.y})`) : transform,
      html: axisTicks(ticks, positions, across ? 'x' : 'y', across ? stretch.x : stretch.y)
        .map(({ position, label }) =>
          element(
            'g',
            { transform: across ? `translate(${position},0)` : `translate(0,${position})` },
            across
              ? element('line', { class: lineClass, y2: length(stretch.y) }) +
                  axisLabel(label, { style, y: beside, dy: '0.71em', 'text-anchor': 'middle' })
              : element('line', { class: lineClass, x2: -length(stretch.x) }) +
                  axisLabel(label, { style, x: -beside, dy: '0.32em', 'text-anchor': 'end' }),
          ),
        )
        .join(''),
    }
  }

  const width = part.width * stretch.x
  const height = part.height * stretch.y
  switch (part.kind) {
    case 'bars': {
      const { values, labels, texts, name, padding, yDomain, fill, showLabels } = part
      const { bars, baseline } = computeBars(values, width, height, padding, yDomain)
      const marks = bars.map((bar, i) => barMark(bar, height, { name, label: labels[i], value: texts[i] }))
      const names = computeBarLabels(bars, labels).map(({ position, label }) =>
        axisLabel(label, { x: position, y: height + 6, dy: '0.71em', 'text-anchor': 'middle' }),
      )
      return {
        transform,
        html:
          drawBars(bars, marks, fill) +
          element('line', { class: c.axisLine, x2: width, y1: baseline, y2: baseline }) +
          (showLabels ? element('g', { class: c.barLabels }, names.join('')) : ''),
      }
    }
    case 'circles':
    case 'line': {
      const x = createLinearScale(computeDomain(part.xValues), [0, width])
      const y = createLinearScale(part.yDomain ?? computeDomain(part.yValues), [height, 0])
      const points = part.xValues.map((value, i) => ({ x: x(value), y: y(part.yValues[i]) }))
      if (part.kind === 'line') return { transform, d: linePath(points) }
      const { r, fill, name, labels, texts } = part
      return {
        transform,
        html: points
          .map((point, i) => drawPoint({ ...point, reachX: r, reachY: r, name, label: labels[i], value: texts[i] }, r, fill))
          .join(''),
      }
    }
    case 'histogram': {
      const { bars, ranges, counts, ...ticks } = layoutHistogram(part.bins, width, height, { thin: true })
      const marks = bars.map((bar, i) => barMark(bar, height, { label: ranges[i], value: counts[i] }))
      return { transform, html: drawPlot(ticks, { width, height }, drawBars(bars, marks, part.fill)) }
    }
    case 'scatter': {
      const { xValues, yValues, r, fill, labels, texts } = part
      const { points, ...ticks } = computeScatter(xValues, yValues, width, height, { thin: true })
      const marks = points.map((point, i) => drawPoint({ ...point, reachX: r, reachY: r, label: labels?.[i], value: texts[i] }, r, fill))
      return { transform, html: drawPlot(ticks, { width, height }, marks.join('')) }
    }
    case 'pie': {
      const { cx, cy, radius, slices, centers, empty } = computePie(part.values, width, height)
      const palette = part.colors ?? SERIES_COLORS
      const drawn = slices.map((d, i) =>
        element('path', {
          d,
          fill: palette[i % palette.length],
          'fill-opacity': part.colors ? undefined : seriesOpacity(i),
          ...markAttributes({ ...centers[i], reachX: 0, reachY: 0, label: part.labels?.[i], value: part.texts[i] }),
        }),
      )
      return { transform, html: (empty ? element('circle', { class: c.empty, cx, cy, r: radius }) : '') + drawn.join('') }
    }
  }
}

/** What the marks in the written plot of a chart say, for the description that is on the page before its script runs. */
export function marksIn(html: string): Pick<ChartMark, 'name' | 'label' | 'value'>[] {
  const marks = html.matchAll(
    /data-rfr-chart-mark="[^"]*"(?: data-rfr-chart-name="([^"]*)")?(?: data-rfr-chart-label="([^"]*)")? data-rfr-chart-value="([^"]*)"/g,
  )
  return Array.from(marks, ([, name, label, value]) => ({
    name: name && unescape(name),
    label: label && unescape(label),
    value: unescape(value),
  }))
}

/** A point on the mark that is looked at, and what it says beside it. */
export function drawTooltip(mark: DrawnMark, size: { width: number; height: number }, margin: Margin): string {
  const { before, ...box } = tooltipBox(mark, size, margin)
  const colour = { fill: mark.fill, 'fill-opacity': mark.fillOpacity }
  const swatch = element('svg', { class: c.tooltipSwatch, 'aria-hidden': 'true' }, element('rect', { width: '100%', height: '100%', rx: 2, ...colour }))
  const row = [
    swatch,
    mark.name ? element('span', { class: c.tooltipName }, escape(mark.name)) : '',
    element('span', { class: c.tooltipValue }, escape(mark.value)),
  ]
  const card = element(
    'div',
    { class: `${c.tooltip} ${before ? c.tooltipBefore : c.tooltipAfter}` },
    (mark.label ? element('div', { class: c.tooltipLabel }, escape(mark.label)) : '') + element('div', { class: c.tooltipRow }, row.join('')),
  )
  return (
    element('circle', { class: c.point, cx: margin.left + mark.x, cy: margin.top + mark.y, r: ACTIVE_POINT_RADIUS, ...colour }) +
    element('foreignObject', { class: c.tooltipRoom, ...box }, card)
  )
}
