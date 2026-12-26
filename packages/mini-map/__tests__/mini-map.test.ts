import { describe, it, expect } from 'vitest'
import {
  contentBounds,
  miniScale,
  miniOffset,
  worldToMini,
  itemRectInMini,
  viewportRectInMini,
  clipToMini,
  createMiniMap,
  miniMapTokens,
} from '../src/index.js'

describe('contentBounds', () => {
  it('returns a zero rect when there are no items', () => {
    expect(contentBounds([])).toEqual({ x: 0, y: 0, width: 0, height: 0 })
  })

  it('encloses all items with their extents', () => {
    const bounds = contentBounds([
      { id: 'a', x: 10, y: 20, width: 50, height: 30 },
      { id: 'b', x: 100, y: 5, width: 20, height: 10 },
    ])
    // minX=10, minY=5, maxX=120, maxY=50
    expect(bounds.x).toBe(10)
    expect(bounds.y).toBe(5)
    expect(bounds.width).toBe(110)
    expect(bounds.height).toBe(45)
  })

  it('treats items with no width/height as points', () => {
    const bounds = contentBounds([
      { id: 'a', x: 0, y: 0 },
      { id: 'b', x: 200, y: 100 },
    ])
    expect(bounds.width).toBe(200)
    expect(bounds.height).toBe(100)
  })
})

describe('miniScale', () => {
  it('returns ≤1 when content is larger than the minimap box', () => {
    const content = { x: 0, y: 0, width: 1000, height: 800 }
    const scale = miniScale(content, 200, 140, 8)
    expect(scale).toBeLessThanOrEqual(1)
    expect(scale).toBeGreaterThan(0)
  })

  it('fits content within available area', () => {
    const content = { x: 0, y: 0, width: 100, height: 100 }
    const scale = miniScale(content, 200, 140, 0)
    // available = 200x140; fits 140/100 = 1.4 — but we take the min so 1.4
    expect(scale).toBeCloseTo(1.4)
  })

  it('returns 1 for zero-size content', () => {
    expect(miniScale({ x: 0, y: 0, width: 0, height: 0 }, 200, 140, 8)).toBe(1)
  })
})

describe('content in one line', () => {
  it('is fitted along that line', () => {
    const row = { x: 0, y: 0, width: 1000, height: 0 }
    expect(miniScale(row, 200, 140, 0)).toBeCloseTo(0.2)
  })
})

describe('miniOffset', () => {
  it('puts the content in the middle of the box', () => {
    const content = { x: 50, y: 50, width: 100, height: 100 }
    const scale = miniScale(content, 200, 140, 20)
    const start = miniOffset(content, scale, 200, 140)
    expect(start).toEqual({ x: 50, y: 20 })
    expect(worldToMini({ x: 100, y: 100 }, content, scale, start)).toEqual({ x: 100, y: 70 })
  })
})

describe('clipToMini', () => {
  it('leaves a rectangle in the box as it is', () => {
    const rect = { x: 10, y: 10, width: 50, height: 40 }
    expect(clipToMini(rect, 200, 140)).toEqual(rect)
  })

  it('keeps the four sides of one that reaches beyond it', () => {
    expect(clipToMini({ x: -50, y: 20, width: 500, height: 40 }, 200, 140, 3)).toEqual({
      x: 3,
      y: 20,
      width: 194,
      height: 40,
    })
  })

  it('gives nothing for one outside of it', () => {
    expect(clipToMini({ x: 300, y: 0, width: 50, height: 50 }, 200, 140)).toBeNull()
  })
})

describe('miniMapTokens', () => {
  it('names every property after the component', () => {
    for (const { variable } of Object.values(miniMapTokens.tokens)) {
      expect(variable).toMatch(/^--rfr-mini-map-/)
    }
  })
})

describe('worldToMini', () => {
  it('maps the top-left corner of content to ~padding', () => {
    const content = { x: 50, y: 50, width: 500, height: 400 }
    const scale = miniScale(content, 200, 140, 8)
    const pt = worldToMini({ x: 50, y: 50 }, content, scale, 8)
    expect(pt.x).toBeCloseTo(8)
    expect(pt.y).toBeCloseTo(8)
  })

  it('shifts correctly for non-zero content origin', () => {
    const content = { x: 100, y: 200, width: 200, height: 100 }
    const scale = 0.5
    const pt = worldToMini({ x: 150, y: 250 }, content, scale, 0)
    // (150-100)*0.5=25, (250-200)*0.5=25
    expect(pt.x).toBeCloseTo(25)
    expect(pt.y).toBeCloseTo(25)
  })
})

describe('itemRectInMini', () => {
  const content = { x: 0, y: 0, width: 100, height: 100 }

  it('scales an item that has a size', () => {
    expect(itemRectInMini({ id: 'a', x: 10, y: 20, width: 30, height: 40 }, content, 2, 0)).toEqual({
      x: 20,
      y: 40,
      width: 60,
      height: 80,
    })
  })

  it('draws a point around its place, and small items large enough to see', () => {
    expect(itemRectInMini({ id: 'a', x: 50, y: 50 }, content, 1, 0)).toEqual({
      x: 46,
      y: 46,
      width: 8,
      height: 8,
    })
    // Neither a far-away view nor a close one makes a dot vanish or swell.
    expect(itemRectInMini({ id: 'a', x: 50, y: 50 }, content, 0.1, 0).width).toBe(4)
    expect(itemRectInMini({ id: 'a', x: 50, y: 50 }, content, 20, 0).width).toBe(8)
    expect(itemRectInMini({ id: 'a', x: 50, y: 50, width: 10, height: 10 }, content, 0.1, 0)).toEqual({
      x: 3.5,
      y: 3.5,
      width: 4,
      height: 4,
    })
  })
})

describe('viewportRectInMini', () => {
  it('scales the viewport width/height by the scale factor', () => {
    const content = { x: 0, y: 0, width: 1000, height: 800 }
    const viewport = { x: 0, y: 0, width: 400, height: 300 }
    const scale = miniScale(content, 200, 140, 8)
    const rect = viewportRectInMini(viewport, content, scale, 8)
    expect(rect.width).toBeCloseTo(viewport.width * scale)
    expect(rect.height).toBeCloseTo(viewport.height * scale)
  })

  it('positions the viewport rect at the correct minimap coordinates', () => {
    const content = { x: 0, y: 0, width: 500, height: 500 }
    const viewport = { x: 100, y: 200, width: 50, height: 50 }
    const scale = 0.2
    const rect = viewportRectInMini(viewport, content, scale, 0)
    // worldToMini({100,200}, {0,0,...}, 0.2, 0) = {20, 40}
    expect(rect.x).toBeCloseTo(20)
    expect(rect.y).toBeCloseTo(40)
  })
})

describe('createMiniMap', () => {
  it('returns role=img aria-label=Minimap', () => {
    const { ariaProps } = createMiniMap()
    expect(ariaProps.role).toBe('img')
    expect(ariaProps['aria-label']).toBe('Minimap')
  })

  it('includes a data-component attribute', () => {
    const { dataAttributes } = createMiniMap()
    expect(dataAttributes['data-component']).toBe('mini-map')
  })
})
