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

  it('gives a mark the colour that the list has for it, also once the list was sent', () => {
    const fills = (part: ChartPart) => [...drawPart(part).html!.matchAll(/ fill="([^"]*)"/g)].map((match) => match[1])
    const three = { labels: ['a', 'b', 'c'], texts: ['1', '2', '3'], fill: ['teal', undefined, 'navy'], ...plot }
    const points = { xValues: [1, 2, 3], yValues: [1, 2, 3], r: 4, ...three }
    const parts: ChartPart[] = [
      { kind: 'bars', values: [1, 2, 3], showLabels: true, ...three },
      { kind: 'circles', ...points },
      { kind: 'scatter', ...points },
    ]
    for (const part of parts) {
      expect(fills(part)).toEqual(['teal', 'hsl(var(--chart-1))', 'navy'])
      expect(fills(JSON.parse(JSON.stringify(part)))).toEqual(fills(part))
    }
    expect(fills({ kind: 'circles', ...points, fill: undefined })).toEqual(Array(3).fill('hsl(var(--chart-1))'))
  })

  it('leaves the room between bars that it is given', () => {
    const { html = '' } = drawPart({ ...bars, barSpacing: 12 })
    const [first, second] = [...html.matchAll(/ x="([\d.]+)"[^>]*? width="([\d.]+)"/g)].map(([, x, width]) => ({ x: Number(x), width: Number(width) }))
    expect(second.x - first.x - first.width).toBeCloseTo(12)
  })

  it('starts and ends a line across the plot where it is told to', () => {
    expect(drawPart({ ...line, xDomain: [0, 2] }).d).toBe('M0,260L270,0')
  })

  it('washes the area of a line down to zero, with a gradient of its own', () => {
    const { html = '' } = drawPart({ kind: 'area', id: 'wash', color: 'teal', xValues: [0, 1], yValues: [-1, 3], ...plot })
    expect(html).toContain('<linearGradient id="wash" ')
    expect(html).toContain('<path d="M0,260L540,0L540,195L0,195Z" fill="url(#wash)">')
    expect(html.match(/stop-color="teal"/g)).toHaveLength(3)
    expect(html.match(/--rfr-charts-area-opacity/g)).toHaveLength(2)
  })

  it('makes a ring of a pie, which stays one when it is drawn smaller', () => {
    const pie: ChartPart = { kind: 'pie', values: [1], texts: ['1'], width: 300, height: 300, holeRadius: 70 }
    const radii = (html = '') => [...html.matchAll(/A([\d.]+),/g)].map((match) => Number(match[1]))
    expect(radii(drawPart(pie).html)).toEqual([140, 140, 70, 70])
    expect(radii(drawPart(pie, { x: 0.4, y: 0.4 }).html)).toEqual([50, 50, 25, 25])
    const { html = '' } = drawPart({ ...pie, values: [], texts: [] })
    expect(html).toContain('--rfr-charts-empty-bg')
    expect(radii(html)).toEqual([140, 140, 70, 70])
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

  it('leaves a key that is held with another one to the browser', () => {
    const svg = chart()
    for (const held of [{ altKey: true }, { ctrlKey: true }, { metaKey: true }]) {
      const event = new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true, ...held })
      svg.dispatchEvent(event)
      expect(event.defaultPrevented).toBe(false)
      expect(svg.lastElementChild!.textContent).toBe('')
    }
  })

  it('lets go of a value with a touch elsewhere, not with one on the chart', () => {
    const svg = chart()
    const tooltip = svg.lastElementChild!
    const touch = (target: Element) => target.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true }))
    svg.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true }))
    touch(svg.querySelector('rect')!)
    expect(tooltip.textContent).toBe('JanShop1000')
    touch(document.body)
    expect(tooltip.textContent).toBe('')
  })

  it('starts each chart once', () => {
    chart()
    initCharts()
    expect(resize).toHaveLength(1)
  })
})
