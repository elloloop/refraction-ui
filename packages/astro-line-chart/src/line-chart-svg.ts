import { lineChartClasses as c, type LineChartGeometry, type LineChartSeries } from '@refraction-ui/line-chart'

const MARKER_RADIUS = 4

const escape = (text: string) =>
  text.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;')

const element = (tag: string, attributes: Record<string, string | number | undefined>, content = '') => {
  const written = Object.entries(attributes)
    .filter(([, value]) => value !== undefined)
    .map(([name, value]) => ` ${name}="${escape(String(value))}"`)
  return `<${tag}${written.join('')}>${content}</${tag}>`
}

export interface LineChartDrawing {
  series: LineChartSeries[]
  /** Whether the room under each line is filled. */
  area: boolean
  /** Prefix of the ids of the gradients, a different one for each chart on the page. */
  id: string
  /** The point that is looked at. */
  active?: number | null
}

/** What stands in the `<svg>`. The page draws it once, its script again at the width it finds. */
export function drawLineChart(geo: LineChartGeometry, { series, area, id, active = null }: LineChartDrawing): string {
  const { padding, width, height } = geo
  const ticks = geo.ticks.map((tick) =>
    element(
      'g',
      {},
      element('line', { class: tick.value === 0 ? c.baseline : c.gridline, x1: padding.left, y1: tick.y, x2: width - padding.right, y2: tick.y }) +
        element('text', { class: c.axis, x: padding.left - 8, y: tick.y, dy: '0.32em', 'text-anchor': 'end' }, escape(tick.label)),
    ),
  )
  const labels = geo.xLabels.map((label) =>
    element('text', { class: c.axis, x: label.x, y: height - 6, 'text-anchor': label.anchor }, escape(label.label)),
  )
  const crosshair =
    active === null ? '' : element('line', { class: c.crosshair, x1: geo.x(active), y1: geo.plotTop, x2: geo.x(active), y2: geo.plotBottom })
  const lines = geo.paths.map((path, i) => {
    const gradient = `${id}-${i}`
    const fill =
      element(
        'defs',
        {},
        element(
          'linearGradient',
          { id: gradient, x1: 0, y1: 0, x2: 0, y2: 1 },
          element('stop', { class: c.areaStart, offset: '0%', 'stop-color': path.color }) +
            element('stop', { offset: '100%', 'stop-color': path.color, 'stop-opacity': 0 }),
        ),
      ) + element('path', { d: path.area, fill: `url(#${gradient})` })
    const line = element('path', {
      class: c.line,
      d: path.line,
      fill: 'none',
      stroke: path.color,
      'stroke-linecap': 'round',
      'stroke-linejoin': 'round',
    })
    return element('g', {}, (area ? fill : '') + line)
  })
  const markers = geo.paths.map((path, i) => {
    const value = active === null ? undefined : series[i].data[active]
    const point = active !== null && value !== undefined && value !== null ? { x: geo.x(active), y: geo.y(value) } : path.dot
    return point ? element('circle', { class: c.marker, cx: point.x, cy: point.y, r: MARKER_RADIUS, fill: path.color }) : ''
  })
  const columns = geo.columns.map((column) =>
    element('rect', { 'data-index': column.index, x: column.x, y: 0, width: column.width, height, fill: 'transparent' }),
  )
  return [...ticks, ...labels, crosshair, ...lines, ...markers, ...columns].join('')
}
