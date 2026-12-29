// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Bars, Chart, Circles, Histogram, Line, PieChart, ScatterPlot, XAxis, YAxis } from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let observed: Array<(width: number) => void> = []
class FakeResizeObserver {
  constructor(private cb: ResizeObserverCallback) {}
  observe() {
    observed.push((width) =>
      this.cb([{ contentRect: { width } } as ResizeObserverEntry], this as unknown as ResizeObserver),
    )
  }
  disconnect() {}
  unobserve() {}
}

let container: HTMLDivElement
let root: Root
beforeEach(() => {
  observed = []
  ;(globalThis as { ResizeObserver?: unknown }).ResizeObserver = FakeResizeObserver
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})
afterEach(() => {
  act(() => root.unmount())
  container.remove()
  delete (globalThis as { ResizeObserver?: unknown }).ResizeObserver
})

const render = (chart: React.ReactElement) => act(() => root.render(chart))
const showAt = (width: number) => act(() => observed.forEach((fire) => fire(width)))
const svg = () => container.querySelector('svg')!
const texts = (selector: string) => Array.from(container.querySelectorAll(selector), (el) => el.textContent)
const tooltip = () => container.querySelector('[data-rfr-chart-tooltip]')?.textContent
const press = (key: string, held: KeyboardEventInit = {}) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...held })
  act(() => void svg().dispatchEvent(event))
  return event
}
const touch = (target: Element) => act(() => void target.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true })))

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const revenue = months.map((month, i) => ({ month, value: 1000 + i * 100 }))
const margin = { top: 10, right: 10, bottom: 30, left: 50 }
const plot = { width: 540, height: 260 }

interface BarOptions {
  name?: string
  formatValue?: (value: number) => string
  showLabels?: boolean
}

const Revenue = (props: BarOptions) => (
  <Chart width={600} height={300} margin={margin} aria-label="Revenue">
    <YAxis ticks={[0, 1000, 2000]} scale={(v) => plot.height * (1 - Number(v) / 2000)} tickSize={-plot.width} />
    <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} yDomain={[0, 2000]} {...props} />
  </Chart>
)

describe('the names of bars', () => {
  it('stand under them', () => {
    render(<Revenue />)
    expect(texts('text[text-anchor="middle"]')).toEqual(months)
  })

  it('are fewer where not all have room, and the last one stays', () => {
    render(<Revenue />)
    showAt(300)
    const shown = texts('text[text-anchor="middle"]')
    expect(shown.length).toBeLessThan(12)
    expect(shown.length).toBeGreaterThan(3)
    expect(shown[shown.length - 1]).toBe('Dec')
  })

  it('can be left out', () => {
    render(<Revenue showLabels={false} />)
    expect(texts('text[text-anchor="middle"]')).toEqual([])
  })
})

describe('a chart in a narrower container', () => {
  it('is drawn one to one, so that its text keeps its size', () => {
    render(<Revenue />)
    expect(svg().getAttribute('viewBox')).toBe('0 0 600 300')
    showAt(300)
    // The height that the browser gives an svg of this width and height at 300 px.
    const height = (Number(svg().getAttribute('height')) * 300) / 600
    expect(svg().getAttribute('viewBox')).toBe(`0 0 300 ${height}`)
  })

  it('takes the stretch of the plot back in each part, and leaves it for what the page draws', () => {
    render(
      <Chart width={600} height={300} margin={margin}>
        <rect id="own" width={plot.width} height={10} />
        <Circles data={[0, 540]} cx={(d) => d} cy={(d) => d} />
        <XAxis ticks={[0, 540]} scale={Number} height={plot.height} />
      </Chart>,
    )
    showAt(330)
    const [, x, y] = /scale\(([\d.]+),([\d.]+)\)/.exec(container.querySelector('g')!.getAttribute('transform')!)!
    expect(Number(x)).toBeCloseTo(270 / 540)
    for (const part of [container.querySelector('circle')!.parentElement!, container.querySelector('[data-rfr-chart-xaxis]')!]) {
      const [, backX, backY] = /scale\(([\d.]+),([\d.]+)\)/.exec(part.getAttribute('transform')!)!
      expect(Number(x) * Number(backX)).toBeCloseTo(1)
      expect(Number(y) * Number(backY)).toBeCloseTo(1)
    }
    expect(Number(container.querySelectorAll('circle')[1].getAttribute('cx'))).toBeCloseTo(270)
    expect(container.querySelector('#own')!.hasAttribute('transform')).toBe(false)
  })

  it('has fewer numbers along its axes', () => {
    render(<ScatterPlot data={[1000, 9000]} x={(d) => d} y={(d) => d} width={600} height={300} margin={margin} />)
    const across = () => texts('text[text-anchor="middle"]').length
    const wide = across()
    showAt(200)
    expect(across()).toBeLessThan(wide)
    expect(across()).toBeGreaterThan(1)
  })

  it('stays as round as it was, for a pie', () => {
    render(<PieChart data={[1, 2]} value={(d) => d} />)
    showAt(120)
    expect(svg().getAttribute('viewBox')).toBe('0 0 120 120')
  })

  it('keeps the hole of a ring, however thin the ring is', () => {
    render(<PieChart data={[1, 2]} value={(d) => d} holeRadius={130} />)
    // The arc that goes back is the one of the hole.
    const hole = () => Number(/A([\d.]+),[\d.]+ 0 \d 0/.exec(container.querySelector('path')!.getAttribute('d')!)![1])
    expect(hole()).toBeCloseTo(130)
    showAt(120)
    // The pie has a radius of 140px, and of 50 at this width.
    expect(hole()).toBeCloseTo((130 * 50) / 140)
  })

  it('draws the area of a line along with it', () => {
    render(
      <Chart width={600} height={300} margin={margin}>
        <Line data={[0, 1]} x={(d) => d} y={(d) => d} area />
      </Chart>,
    )
    const paths = () => Array.from(container.querySelectorAll('path'), (path) => path.getAttribute('d')!)
    expect(paths()).toEqual(['M0,260L540,0L540,260L0,260Z', 'M0,260L540,0'])
    showAt(330)
    const [area, line] = paths()
    expect(line).not.toBe('M0,260L540,0')
    expect(area.startsWith(`${line}L`)).toBe(true)
    const [wash, own] = Array.from(container.querySelectorAll('path'))
    expect(wash.parentElement!.getAttribute('transform')).toBe(own.getAttribute('transform'))
  })
})

describe('the value of a mark', () => {
  it('is shown with the arrow keys, and goes away with Escape', () => {
    render(<Revenue name="Shop" formatValue={(value) => `$${value}`} />)
    expect(svg().getAttribute('tabindex')).toBe('0')
    press('ArrowRight')
    expect(tooltip()).toBe('JanShop$1000')
    press('End')
    expect(tooltip()).toBe('DecShop$2100')
    expect(document.querySelector('[role="status"]')!.textContent).toBe('Shop, Dec: $2100')
    press('Escape')
    expect(tooltip()).toBeUndefined()
  })

  it('leaves a key that is held with another one to the browser', () => {
    render(<Revenue name="Shop" />)
    for (const held of [{ altKey: true }, { ctrlKey: true }, { metaKey: true }]) {
      expect(press('ArrowRight', held).defaultPrevented).toBe(false)
      expect(tooltip()).toBeUndefined()
    }
    expect(press('ArrowRight').defaultPrevented).toBe(true)
    expect(tooltip()).toBe('JanShop1,000')
  })

  it('goes away with a touch elsewhere, and stays with one on the chart', () => {
    render(<Revenue />)
    press('ArrowRight')
    touch(container.querySelectorAll('rect')[2])
    expect(tooltip()).toBe('Jan1,000')
    touch(document.body)
    expect(tooltip()).toBeUndefined()
  })

  it('has the colour of its mark', () => {
    render(
      <Chart width={600} height={300} margin={margin}>
        <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} fill={(d) => (d.month === 'Feb' ? 'teal' : undefined)} />
      </Chart>,
    )
    const swatch = () => container.querySelector('[data-rfr-chart-tooltip] rect')!.getAttribute('fill')
    press('Home')
    expect(swatch()).toBe('hsl(var(--chart-1))')
    press('ArrowRight')
    expect(swatch()).toBe('teal')
  })

  it('is shown under the pointer, and leaves with it', () => {
    render(<Revenue />)
    const bar = container.querySelectorAll('rect')[2]
    act(() => void bar.dispatchEvent(new MouseEvent('mousemove', { bubbles: true })))
    expect(tooltip()).toBe('Mar1,200')
    act(() => void svg().dispatchEvent(new MouseEvent('mouseout', { bubbles: true, relatedTarget: document.body })))
    expect(tooltip()).toBeUndefined()
  })

  it('is what a chart with a name says to a screen reader', () => {
    render(<Histogram data={[0, 1, 2, 3, 4]} bins={2} aria-label="Lengths" aria-describedby="note" />)
    const [note, own] = svg().getAttribute('aria-describedby')!.split(' ')
    expect(note).toBe('note')
    expect(document.getElementById(own)!.textContent).toBe('0 – 2: 2; 2 – 4: 3')
  })

  it('is said for a chart without a name whose data have names', () => {
    render(<PieChart data={[1, 2]} value={(d) => d} label={(d) => `Part ${d}`} />)
    expect(container.querySelector('desc')!.textContent).toBe('Part 1: 1; Part 2: 2')
    expect(svg().getAttribute('role')).toBe('img')
    expect(svg().getAttribute('tabindex')).toBe('0')
  })

  it('is not said for a chart without a name', () => {
    render(<PieChart data={[1, 2]} value={(d) => d} />)
    expect(svg().hasAttribute('aria-describedby')).toBe(false)
    expect(svg().hasAttribute('tabindex')).toBe(false)
  })

  it('has the label a page gives a slice or a point', () => {
    const cities = [{ name: 'Oslo', people: 700, area: 454 }]
    render(<PieChart data={cities} value={(d) => d.people} label={(d) => d.name} aria-label="People" />)
    expect(container.querySelector('desc')!.textContent).toBe('Oslo: 700')
    render(<ScatterPlot data={cities} x={(d) => d.area} y={(d) => d.people} label={(d) => d.name} aria-label="Cities" />)
    expect(container.querySelector('desc')!.textContent).toBe('Oslo: 454, 700')
  })
})
