// @vitest-environment jsdom
import { afterEach, beforeEach, describe, it, expect } from 'vitest'
import { combineDimensions } from '@refraction-ui/charts'
import { initCharts } from '../src/charts-client.js'
import { drawPart, marksIn, type ChartPart } from '../src/charts-svg.js'

const dimensions = combineDimensions({ width: 600, height: 300, margin: { top: 10, right: 10, bottom: 30, left: 50 } })
const plot = { width: dimensions.boundedWidth, height: dimensions.boundedHeight }

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const values = months.map((_, i) => 1000 + i * 100)
const bars: ChartPart = { kind: 'bars', labels: months, values, texts: values.map(String), fill: 'teal', name: 'Shop', showLabels: true, ...plot }
const line: ChartPart = { kind: 'line', xValues: [0, 1], yValues: [0, 1], ...plot }

let resize: ((width: number) => void)[] = []
beforeEach(() => {
  resize = []
  ;(globalThis as { ResizeObserver?: unknown }).ResizeObserver = class {
    constructor(callback: (entries: { contentRect: { width: number } }[]) => void) {
      resize.push((width) => callback([{ contentRect: { width } }]))
    }
    observe() {}
    disconnect() {}
  }
})
afterEach(() => {
  document.body.innerHTML = ''
  delete (globalThis as { ResizeObserver?: unknown }).ResizeObserver
})

const json = (value: unknown) => JSON.stringify(value).replace(/"/g, '&quot;')

/** A chart as the server sends it. */
function chart() {
  document.body.innerHTML = `
    <svg width="600" height="300" viewBox="0 0 600 300" tabindex="0" data-rfr-chart-dimensions="${json(dimensions)}">
      <g data-rfr-chart-plot transform="translate(50,10)">
        <g data-rfr-chart-part="${json(bars)}">${drawPart(bars).html}</g>
        <path data-rfr-chart-part="${json(line)}" d="${drawPart(line).d}"></path>
      </g>
    </svg>`
  initCharts()
  return document.querySelector('svg')!
}
const names = () => Array.from(document.querySelectorAll('text'), (el) => el.textContent)

describe('drawPart', () => {
  it('names each bar, and hands over what it says', () => {
    const { html = '' } = drawPart(bars)
    expect(html.match(/<text/g)).toHaveLength(12)
    expect(marksIn(html)[0]).toEqual({ name: 'Shop', label: 'Jan', value: '1000' })
  })

  it('writes what a page gives it as text', () => {
    const label = `<b>"R&D"</b>`
    const { html = '' } = drawPart({ ...bars, labels: [label], values: [1], texts: ['1'] })
    expect(html).not.toContain('<b>')
    expect(marksIn(html)[0].label).toBe(label)
  })
})

describe('initCharts', () => {
  it('draws a chart again at the width it has', () => {
    const svg = chart()
    const before = svg.querySelector('path')!.getAttribute('d')
    expect(names()).toEqual(months)
    resize.forEach((fire) => fire(300))
    expect(svg.getAttribute('viewBox')).toBe('0 0 300 200')
    expect(svg.getAttribute('height')).toBe('400')
    expect(names().length).toBeLessThan(12)
    expect(names().at(-1)).toBe('Dec')
    expect(svg.querySelector('path')!.getAttribute('d')).not.toBe(before)
    resize.forEach((fire) => fire(600))
    expect(names()).toEqual(months)
    expect(svg.querySelector('path')!.getAttribute('d')).toBe(before)
    expect(svg.querySelector('path')!.hasAttribute('transform')).toBe(false)
  })

  it('shows the value that the arrow keys or the pointer are on', () => {
    const svg = chart()
    const tooltip = svg.lastElementChild!
    const press = (key: string) => svg.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true }))
    press('ArrowRight')
    expect(tooltip.textContent).toBe('JanShop1000')
    expect(document.querySelector('[role="status"]')!.textContent).toBe('Shop, Jan: 1000')
    svg.querySelectorAll('rect')[2].dispatchEvent(new MouseEvent('mousemove', { bubbles: true }))
    expect(tooltip.textContent).toBe('MarShop1200')
    svg.dispatchEvent(new MouseEvent('mouseleave'))
    expect(tooltip.textContent).toBe('')
  })

  it('starts each chart once', () => {
    chart()
    initCharts()
    expect(resize).toHaveLength(1)
  })
})
