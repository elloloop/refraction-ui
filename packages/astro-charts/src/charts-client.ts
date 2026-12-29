import {
  chartMarks,
  fitChart,
  markAt,
  markText,
  nextMark,
  plotTransform,
  readMark,
  watchWidth,
  type Dimensions,
} from '@refraction-ui/charts'
import { createLiveRegion, type LiveRegion } from '@refraction-ui/shared'
import { drawPart, drawTooltip, type ChartPart } from './charts-svg.js'

export function initCharts() {
  document.querySelectorAll<SVGSVGElement>('svg[data-rfr-chart-dimensions]').forEach((svg) => {
    if (svg.hasAttribute('data-rfr-chart-init')) return
    svg.setAttribute('data-rfr-chart-init', '')

    const dimensions = JSON.parse(svg.dataset.rfrChartDimensions!) as Dimensions
    const minPlotHeight = svg.dataset.rfrChartMinPlotHeight
    const fitAt = (width?: number) => fitChart(dimensions, width, minPlotHeight === undefined ? undefined : Number(minPlotHeight))
    const plot = svg.querySelector('[data-rfr-chart-plot]')!
    const tooltip = svg.appendChild(document.createElementNS('http://www.w3.org/2000/svg', 'g'))
    tooltip.setAttribute('pointer-events', 'none')
    let fit = fitAt()
    let active: number | null = null
    let liveRegion: LiveRegion | undefined

    // A finger does not leave the chart as a mouse does: it touches something else.
    const letGo = (event: Event) => {
      if (!svg.contains(event.target as Node)) look(null)
    }

    function look(index: number | null) {
      active = index
      if (index === null) document.removeEventListener('pointerdown', letGo)
      else document.addEventListener('pointerdown', letGo)
      const mark = index === null ? undefined : chartMarks(svg)[index]
      tooltip.innerHTML = mark ? drawTooltip(readMark(mark), fit, dimensions.margin) : ''
      // Drawn again at the height it turns out to have, to be in the middle of its mark.
      const height = tooltip.querySelector('div')?.offsetHeight
      if (mark && height) tooltip.innerHTML = drawTooltip(readMark(mark), fit, dimensions.margin, height)
    }

    // Drawn at the width it has: scaled by the browser, its text would shrink with it.
    watchWidth(svg, (width) => {
      const next = fitAt(width)
      if (next.width === fit.width) return
      fit = next
      svg.setAttribute('viewBox', `0 0 ${fit.width} ${fit.height}`)
      svg.setAttribute('height', String(fit.attributeHeight))
      plot.setAttribute('transform', plotTransform(dimensions.margin, fit.stretch))
      plot.querySelectorAll<SVGElement>('[data-rfr-chart-part]').forEach((part) => {
        const { transform, d, html } = drawPart(JSON.parse(part.dataset.rfrChartPart!) as ChartPart, fit.stretch)
        if (transform) part.setAttribute('transform', transform)
        else part.removeAttribute('transform')
        if (d !== undefined) part.setAttribute('d', d)
        if (html !== undefined) part.innerHTML = html
      })
      look(active)
    })

    svg.addEventListener('mousemove', (event) => {
      const box = svg.getBoundingClientRect()
      const scale = box.width ? fit.width / box.width : 1
      const x = (event.clientX - box.left) * scale - dimensions.margin.left
      const y = (event.clientY - box.top) * scale - dimensions.margin.top
      const next = markAt(chartMarks(svg), event.target as Element, x, y)
      if (next !== active) look(next)
    })
    svg.addEventListener('mouseleave', () => look(null))
    svg.addEventListener('blur', () => look(null))
    svg.addEventListener('keydown', (event) => {
      // With one of these a key is the browser's: Alt and an arrow go back a page.
      if (event.altKey || event.ctrlKey || event.metaKey) return
      const marks = chartMarks(svg)
      const next = nextMark(active, event.key, marks.length)
      if (next === active) return
      event.preventDefault()
      look(next)
      if (next === null) return
      liveRegion ??= createLiveRegion()
      liveRegion.announce(markText(readMark(marks[next])))
    })
  })
}
