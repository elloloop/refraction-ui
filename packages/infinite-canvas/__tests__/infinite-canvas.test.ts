import { describe, it, expect } from 'vitest'
import {
  clampZoom,
  fitTransform,
  zoomAt,
  pinchTransform,
  infiniteCanvasVariants,
  canvasGridStyle,
  transformToCss,
  createInfiniteCanvas,
  measureCanvasContent,
  canvasControlsClass,
  canvasZoomButtonVariants,
  resolveInfiniteCanvasLabels,
  type CanvasPinch,
} from '../src/index.js'

describe('clampZoom', () => {
  it('clamps below the minimum', () => {
    expect(clampZoom(0.1)).toBe(0.25)
  })

  it('clamps above the maximum', () => {
    expect(clampZoom(10)).toBe(4)
  })

  it('passes through a value within range', () => {
    expect(clampZoom(1.5)).toBe(1.5)
  })

  it('respects custom min and max', () => {
    expect(clampZoom(0.5, 0.5, 2)).toBe(0.5)
    expect(clampZoom(3, 0.5, 2)).toBe(2)
  })
})

describe('fitTransform', () => {
  it('centers a 200×100 bound in a 800×600 viewport', () => {
    const t = fitTransform({ minX: 0, minY: 0, maxX: 200, maxY: 100 }, 800, 600)
    // zoom should be limited by height: (600 - 64) / 100 = 5.36 → clamped to 4
    // but width: (800 - 64) / 200 = 3.68 → min(3.68, 5.36) = 3.68 → clamped to 3.68
    expect(t.zoom).toBeCloseTo(3.68, 1)
    // x centers: (800 - 200*3.68) / 2 - 0 = (800 - 736) / 2 = 32
    expect(t.x).toBeCloseTo(32, 0)
  })

  it('centers content that is smaller than the viewport', () => {
    const t = fitTransform({ minX: 0, minY: 0, maxX: 100, maxY: 100 }, 400, 400)
    // zoom: (400 - 64) / 100 = 3.36 → clamped to 3.36
    expect(t.zoom).toBeGreaterThan(1)
    // content should be centered: x = y
    expect(t.x).toBeCloseTo(t.y, 5)
  })

  it('returns identity for degenerate bounds', () => {
    expect(fitTransform({ minX: 0, minY: 0, maxX: 0, maxY: 0 }, 800, 600)).toEqual({
      zoom: 1,
      x: 0,
      y: 0,
    })
  })

  it('clamps zoom to max 4', () => {
    // Very small content in a large viewport → raw zoom would exceed 4
    const t = fitTransform({ minX: 0, minY: 0, maxX: 1, maxY: 1 }, 800, 600)
    expect(t.zoom).toBe(4)
  })
})

describe('fitTransform range', () => {
  it('keeps to the range it is given', () => {
    const small = { minX: 0, minY: 0, maxX: 10, maxY: 10 }
    expect(fitTransform(small, 800, 600, 32, 0.5, 2).zoom).toBe(2)
    expect(fitTransform({ ...small, maxX: 9000 }, 800, 600, 32, 0.5, 2).zoom).toBe(0.5)
  })
})

describe('zoomAt', () => {
  it('leaves what is under the point where it is', () => {
    const before = { zoom: 1, x: 30, y: -20 }
    const point = { x: 200, y: 100 }
    const after = zoomAt(before, 2, point)
    const under = (t: typeof before) => [(point.x - t.x) / t.zoom, (point.y - t.y) / t.zoom]
    expect(under(after)).toEqual(under(before))
    expect(after.zoom).toBe(2)
  })
})

describe('pinchTransform', () => {
  const start: CanvasPinch = [{ x: 100, y: 100 }, { x: 200, y: 100 }]

  it('zooms by how far the fingers part, around the middle between them', () => {
    const before = { zoom: 1, x: 30, y: -20 }
    const after = pinchTransform(before, start, [{ x: 50, y: 100 }, { x: 250, y: 100 }])
    expect(after.zoom).toBe(2)
    const under = (t: typeof before) => [(150 - t.x) / t.zoom, (100 - t.y) / t.zoom]
    expect(under(after)).toEqual(under(before))
  })

  it('moves with two fingers that keep their distance', () => {
    expect(pinchTransform({ zoom: 1, x: 0, y: 0 }, start, [{ x: 130, y: 90 }, { x: 230, y: 90 }])).toEqual({ zoom: 1, x: 30, y: -10 })
  })

  it('keeps to its range, and to a number when both fingers are on one spot', () => {
    expect(pinchTransform({ zoom: 1, x: 0, y: 0 }, start, [{ x: 0, y: 100 }, { x: 900, y: 100 }], 0.5, 2).zoom).toBe(2)
    expect(pinchTransform({ zoom: 1, x: 0, y: 0 }, start, [{ x: 150, y: 100 }, { x: 150, y: 100 }], 0.5, 2).zoom).toBe(0.5)
    expect(pinchTransform({ zoom: 1, x: 0, y: 0 }, [start[0], start[0]], start).zoom).toBe(4)
  })

  it('takes both fingers from the page only where the canvas moves', () => {
    expect(infiniteCanvasVariants({ pan: 'true' }).split(' ')).toContain('touch-none')
    expect(infiniteCanvasVariants({ pan: 'false' })).not.toContain('touch-none')
  })
})

describe('canvasGridStyle', () => {
  it('moves the dots with the content and puts one on its origin', () => {
    expect(canvasGridStyle({ zoom: 1, x: 10, y: 20 })).toEqual({
      backgroundSize: 'calc(var(--rfr-infinite-canvas-grid-gap, 1.5rem) * 1) calc(var(--rfr-infinite-canvas-grid-gap, 1.5rem) * 1)',
      backgroundPosition:
        'calc(10px - var(--rfr-infinite-canvas-grid-gap, 1.5rem) * 1 / 2) calc(20px - var(--rfr-infinite-canvas-grid-gap, 1.5rem) * 1 / 2)',
    })
  })

  it('keeps the dots a readable distance apart at any zoom', () => {
    for (const zoom of [0.1, 0.25, 0.6, 1, 1.4, 2, 4, 7]) {
      const scale = Number(/\* ([\d.]+)\)/.exec(canvasGridStyle({ zoom, x: 0, y: 0 }).backgroundSize)![1])
      expect(scale).toBeGreaterThan(0.7)
      expect(scale).toBeLessThan(1.42)
    }
  })
})

describe('transformToCss', () => {
  it('produces the correct CSS string', () => {
    expect(transformToCss({ zoom: 1, x: 0, y: 0 })).toBe(
      'translate(0px, 0px) scale(1)',
    )
    expect(transformToCss({ zoom: 2.5, x: 100, y: -50 })).toBe(
      'translate(100px, -50px) scale(2.5)',
    )
  })
})

describe('createInfiniteCanvas', () => {
  it('returns role=group and aria-label=Canvas', () => {
    const { ariaProps } = createInfiniteCanvas()
    expect(ariaProps.role).toBe('group')
    expect(ariaProps['aria-label']).toBe('Canvas')
  })

  it('reflects the zoom in data-zoom', () => {
    expect(createInfiniteCanvas({ zoom: 1.5 }).dataAttributes['data-zoom']).toBe(1.5)
  })

  it('defaults data-zoom to 1', () => {
    expect(createInfiniteCanvas().dataAttributes['data-zoom']).toBe(1)
  })
})

describe('zoom buttons', () => {
  it('keep the words that are not given', () => {
    expect(resolveInfiniteCanvasLabels({ zoomIn: 'Vergrößern' })).toEqual({
      zoomControls: 'Zoom controls',
      zoomOut: 'Zoom out',
      zoomIn: 'Vergrößern',
      fit: 'Fit to content',
    })
  })

  it('are in the corner where a line ends, also on a page read from the right', () => {
    expect(canvasControlsClass).toMatch(/\bend-3\b/)
    expect(canvasControlsClass).not.toMatch(/\b(left|right)-3\b/)
  })

  it('are 44px to a finger, and do not reach into each other', () => {
    // 28px and 8px around it, with 16px between two of them.
    expect(canvasZoomButtonVariants()).toContain('--rfr-infinite-canvas-button-size,1.75rem')
    expect(canvasZoomButtonVariants()).toContain('[@media(pointer:coarse)]:after:-inset-2')
    expect(canvasControlsClass).toContain('[@media(pointer:coarse)]:gap-4')
  })
})

describe('measureCanvasContent', () => {
  const box = (left: number, top: number, width: number, height: number, hidden = false) => ({
    getAttribute: () => (hidden ? 'true' : null),
    getBoundingClientRect: () => ({ left, top, right: left + width, bottom: top + height, width, height }),
  })
  const layer = (children: unknown[]) =>
    ({ children, getBoundingClientRect: () => ({ left: 10, top: 20 }) }) as unknown as HTMLElement

  it('is the box around the children, in canvas coordinates', () => {
    expect(measureCanvasContent(layer([box(30, 40, 20, 20), box(50, 80, 60, 40)]), 2)).toEqual({
      minX: 10,
      minY: 10,
      maxX: 50,
      maxY: 50,
    })
  })

  it('leaves out decoration and what takes no space', () => {
    expect(measureCanvasContent(layer([box(0, 0, 500, 500, true), box(10, 20, 8, 8), box(400, 0, 0, 0)]), 1)).toEqual({
      minX: 0,
      minY: 0,
      maxX: 8,
      maxY: 8,
    })
  })

  it('is undefined when there is nothing to measure', () => {
    expect(measureCanvasContent(layer([]), 1)).toBeUndefined()
  })
})
