import {
  computeLineChart,
  lineChartIndexAt,
  nextLineChartIndex,
  tooltipRoom,
  type LineChartSeries,
} from '@refraction-ui/line-chart'
import { drawLineChart } from './line-chart-svg.js'

/** What the page hands to its script. What a number says is written there, as a function cannot be sent. */
export interface LineChartData {
  id: string
  series: LineChartSeries[]
  labels: string[]
  width: number
  height: number
  area: boolean
  /** What each tick says, by its value. */
  ticks: Record<string, string>
  /** What the tooltip says for each label of each series. */
  values: string[][]
}

export function initLineCharts() {
  document.querySelectorAll<HTMLElement>('[data-rfr-line-chart]').forEach((root) => {
    if (root.hasAttribute('data-rfr-line-chart-init')) return
    root.setAttribute('data-rfr-line-chart-init', '')

    const data = JSON.parse(root.dataset.rfrLineChart!) as LineChartData
    const svg = root.querySelector('svg')!
    const description = svg.querySelector('desc')?.outerHTML ?? ''
    const room = root.querySelector<HTMLElement>('[data-rfr-line-chart-tooltip]')!
    const [title, ...values] = Array.from(room.querySelectorAll('[data-rfr-line-chart-text]'))
    const geometryAt = (width: number) =>
      computeLineChart({ ...data, width, formatTick: (value) => data.ticks[value] ?? String(value) })
    let geometry = geometryAt(data.width)
    let active: number | null = null

    function draw() {
      svg.setAttribute('viewBox', `0 0 ${geometry.width} ${geometry.height}`)
      svg.innerHTML = description + drawLineChart(geometry, { ...data, active })
      room.hidden = active === null
      if (active === null) return
      title.textContent = data.labels[active]
      values.forEach((value, i) => (value.textContent = data.values[i][active!]))
      const { left, right, justifyContent } = tooltipRoom(geometry, active)
      Object.assign(room.style, { left: String(left), right: String(right), justifyContent })
    }

    // A finger does not leave the chart as a mouse does: it touches something else.
    const letGo = (event: Event) => {
      if (!root.contains(event.target as Node)) look(null)
    }

    function look(index: number | null) {
      if (index === active) return
      active = index
      if (index === null) document.removeEventListener('pointerdown', letGo)
      else document.addEventListener('pointerdown', letGo)
      draw()
    }

    // Drawn at the width it has: stretched, its text would shrink or grow with it.
    new ResizeObserver(([entry]) => {
      const width = Math.round(entry.contentRect.width)
      if (width === 0 || width === geometry.width) return
      geometry = geometryAt(width)
      draw()
    }).observe(root)

    svg.addEventListener('pointerover', (event) => {
      const column = (event.target as Element).closest('[data-index]')
      if (column) look(Number(column.getAttribute('data-index')))
    })
    svg.addEventListener('pointermove', (event) => {
      // A mouse is over one of the columns, and a finger stays with the one it came down on.
      if (event.pointerType === 'mouse') return
      const box = svg.getBoundingClientRect()
      look(lineChartIndexAt(geometry, (event.clientX - box.left) * (box.width ? geometry.width / box.width : 1)))
    })
    svg.addEventListener('mouseleave', () => look(null))
    svg.addEventListener('blur', () => look(null))
    svg.addEventListener('keydown', (event) => {
      // With one of these a key is the browser's: Alt and an arrow go back a page.
      if (event.altKey || event.ctrlKey || event.metaKey) return
      const next = nextLineChartIndex(active, event.key, data.labels.length)
      if (next === active) return
      event.preventDefault()
      look(next)
    })
  })
}
