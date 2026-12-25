// @vitest-environment jsdom
import { afterEach, describe, it, expect, vi } from 'vitest'
import { combineDimensions, fitChart, partTransform, plotTransform, watchWidth, NO_MARGIN, NO_STRETCH } from '../src/index.js'

const dimensions = combineDimensions({ width: 600, height: 300, margin: { top: 10, right: 20, bottom: 30, left: 40 } })

describe('fitChart', () => {
  it('leaves a chart as it is until its width is known, and at its own width', () => {
    const own = { width: 600, height: 300, attributeHeight: 300, boundedWidth: 540, boundedHeight: 260, stretch: NO_STRETCH }
    expect(fitChart(dimensions)).toEqual(own)
    expect(fitChart(dimensions, 600)).toEqual(own)
  })

  it('draws a narrower chart one to one: its margins stay and its plot gives way', () => {
    const fit = fitChart(dimensions, 480)
    expect(fit.width).toBe(480)
    expect(fit.height).toBe(240)
    expect(fit.boundedWidth).toBe(420)
    expect(fit.boundedHeight).toBe(200)
    expect(540 * fit.stretch.x).toBeCloseTo(420)
    expect(260 * fit.stretch.y).toBeCloseTo(200)
  })

  it('keeps a plot high enough to be read', () => {
    const fit = fitChart(dimensions, 300)
    expect(fit.boundedHeight).toBe(160)
    expect(fit.height).toBe(200)
    // The browser shows an svg of 600 by this at 300 by 200.
    expect(fit.attributeHeight).toBe(400)
  })

  it('makes no plot higher than it was meant to be', () => {
    const low = combineDimensions({ width: 600, height: 120, margin: { top: 10, right: 20, bottom: 30, left: 40 } })
    expect(fitChart(low, 300).boundedHeight).toBe(80)
  })

  it('leaves a chart without margins its shape', () => {
    const pie = combineDimensions({ width: 300, height: 300, margin: NO_MARGIN })
    expect(fitChart(pie, 120, 0)).toMatchObject({ width: 120, height: 120, attributeHeight: 300 })
  })

  it('leaves the browser to scale a chart whose margins fill the width', () => {
    expect(fitChart(dimensions, 50)).toMatchObject({ width: 600, height: 300, stretch: NO_STRETCH })
  })
})

describe('the transforms of a fitted chart', () => {
  it('say nothing of a stretch where there is none', () => {
    expect(plotTransform({ left: 40, top: 10 })).toBe('translate(40,10)')
    expect(partTransform(NO_STRETCH)).toBeUndefined()
    expect(partTransform(NO_STRETCH, 'translate(0,260)')).toBe('translate(0,260)')
  })

  it('stretch the plot, and take it back for a part', () => {
    expect(plotTransform({ left: 40, top: 10 }, { x: 0.5, y: 0.8 })).toBe('translate(40,10) scale(0.5,0.8)')
    expect(partTransform({ x: 0.5, y: 0.8 })).toBe('scale(2,1.25)')
    expect(partTransform({ x: 0.5, y: 0.8 }, 'translate(0,200)')).toBe('scale(2,1.25) translate(0,200)')
  })
})

describe('watchWidth', () => {
  afterEach(() => vi.unstubAllGlobals())

  it('tells every width it is shown at, in whole px, and none while it is hidden', () => {
    let resize: (width: number) => void = () => {}
    const disconnect = vi.fn()
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(callback: (entries: { contentRect: { width: number } }[]) => void) {
          resize = (width) => callback([{ contentRect: { width } }])
        }
        observe() {}
        disconnect = disconnect
      },
    )
    const widths: number[] = []
    const stop = watchWidth(document.createElement('div'), (width) => widths.push(width))
    resize(320.4)
    resize(0)
    resize(480)
    expect(widths).toEqual([320, 480])
    stop()
    expect(disconnect).toHaveBeenCalled()
  })

  it('does nothing where nothing can be measured', () => {
    vi.stubGlobal('ResizeObserver', undefined)
    const use = vi.fn()
    watchWidth(document.createElement('div'), use)()
    expect(use).not.toHaveBeenCalled()
  })
})
