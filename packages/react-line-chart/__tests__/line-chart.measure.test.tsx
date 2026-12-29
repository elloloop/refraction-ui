// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { LineChart } from '../src/line-chart.js'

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

const props = {
  ariaLabel: 'Revenue',
  labels: ['Jan', 'Feb', 'Mar'],
  series: [{ id: 'r', name: 'Revenue', data: [1200, 5555, 3100] }],
  height: 200,
  formatTick: (n: number) => (n >= 1000 ? `${(n / 1000).toFixed(1)}k` : `${n}`),
}

describe('LineChart measures its container', () => {
  it('draws at the measured width so text is not scaled down', () => {
    act(() => root.render(<LineChart {...props} />))
    const svg = () => container.querySelector('svg')!
    act(() => observed.forEach((fire) => fire(430)))
    expect(svg().getAttribute('viewBox')).toBe('0 0 430 200')
    act(() => observed.forEach((fire) => fire(900)))
    expect(svg().getAttribute('viewBox')).toBe('0 0 900 200')
  })

  it('renders clean tick labels from the nice scale', () => {
    act(() => root.render(<LineChart {...props} />))
    const ticks = Array.from(container.querySelectorAll('text[text-anchor="end"]')).map((t) => t.textContent)
    expect(ticks).toEqual(['0', '2.0k', '4.0k', '6.0k'])
  })
})

describe('LineChart shows the values at one point', () => {
  const two = [...props.series, { id: 'c', name: 'Costs', data: [900, 1000] }]
  const press = (key: string, held: KeyboardEventInit = {}) => {
    const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...held })
    act(() => {
      container.querySelector('svg')!.dispatchEvent(event)
    })
    return event
  }
  const tooltip = () => container.querySelector('[role="status"]')

  it('of every series in one tooltip, with a crosshair and a point on each line', () => {
    act(() => root.render(<LineChart {...props} series={two} />))
    expect(tooltip()).toBeNull()
    press('ArrowRight')
    expect(tooltip()!.textContent).toBe('JanRevenue1200Costs900')
    expect(tooltip()!.querySelectorAll('i')).toHaveLength(2)
    expect(container.querySelectorAll('circle')).toHaveLength(2)
    press('End')
    expect(tooltip()!.textContent).toBe('MarRevenue3100Costs—')
    expect(container.querySelectorAll('circle')).toHaveLength(1)
  })

  it('without a format of its own, with their decimals', () => {
    act(() => root.render(<LineChart {...props} series={[{ id: 'a', name: 'Rate', data: [0.4, 1, 2] }]} />))
    press('ArrowRight')
    expect(tooltip()!.textContent).toBe('JanRate0.4')
  })

  it('and gives a screen reader all of them', () => {
    act(() => root.render(<LineChart {...props} series={two} />))
    const id = container.querySelector('svg')!.getAttribute('aria-describedby')!
    expect(document.getElementById(id)!.textContent).toContain('Jan: Revenue 1200, Costs 900; ')
  })

  it('or that a value is missing, in its own words', () => {
    act(() => root.render(<LineChart {...props} noValueLabel="not measured" series={[{ id: 'a', name: 'Rate', data: [null, 1, 2] }]} />))
    press('Home')
    expect(tooltip()!.textContent).toBe('JanRatenot measured')
    expect(container.querySelectorAll('circle')).toHaveLength(0)
    expect(container.querySelector('desc')!.textContent).toContain('Jan: Rate not measured')
  })

  it('until Escape, which is for something else when there is nothing to put away', () => {
    act(() => root.render(<LineChart {...props} />))
    press('Home')
    expect(press('Escape').defaultPrevented).toBe(true)
    expect(tooltip()).toBeNull()
    expect(press('Escape').defaultPrevented).toBe(false)
  })

  it('and leaves the shortcuts of the browser alone', () => {
    act(() => root.render(<LineChart {...props} />))
    expect(press('ArrowLeft', { altKey: true }).defaultPrevented).toBe(false)
    expect(press('ArrowRight', { metaKey: true }).defaultPrevented).toBe(false)
    expect(tooltip()).toBeNull()
  })

  it('and lets go of a label that is taken away', () => {
    act(() => root.render(<LineChart {...props} />))
    press('End')
    act(() => root.render(<LineChart {...props} labels={['Jan']} />))
    expect(tooltip()).toBeNull()
    expect(container.innerHTML).not.toMatch(/NaN/)
  })

  it('under a finger that moves, until it touches something else', () => {
    act(() => root.render(<LineChart {...props} width={760} />))
    const touch = (type: string, target: Element, clientX = 0) =>
      act(() => {
        target.dispatchEvent(new MouseEvent(type, { bubbles: true, clientX }))
      })
    touch('pointermove', container.querySelector('svg')!, 740)
    expect(tooltip()!.textContent).toBe('MarRevenue3100')
    touch('pointermove', container.querySelector('svg')!, 390)
    expect(tooltip()!.textContent).toBe('FebRevenue5555')
    touch('pointerdown', container.querySelector('svg')!)
    expect(tooltip()).not.toBeNull()
    touch('pointerdown', document.body)
    expect(tooltip()).toBeNull()
  })

  it('and puts them away when the focus leaves', () => {
    act(() => root.render(<LineChart {...props} />))
    press('Home')
    expect(tooltip()).not.toBeNull()
    act(() => {
      container.querySelector('svg')!.dispatchEvent(new FocusEvent('focusout', { bubbles: true }))
    })
    expect(tooltip()).toBeNull()
  })
})
