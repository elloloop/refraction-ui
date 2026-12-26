import { describe, it, expect } from 'vitest'
import {
  CURSOR_COLORS,
  assignCursorColor,
  assignCursorColors,
  createLiveCursors,
  cursorWrapperClass,
  getCursorInk,
} from '../src/index.js'

describe('CURSOR_COLORS', () => {
  it('is non-empty', () => {
    expect(CURSOR_COLORS.length).toBeGreaterThan(0)
  })

  it('contains valid hex color strings', () => {
    for (const color of CURSOR_COLORS) {
      expect(color).toMatch(/^#[0-9A-Fa-f]{6}$/)
    }
  })
})

describe('assignCursorColor', () => {
  it('returns a color within the palette', () => {
    expect(CURSOR_COLORS).toContain(assignCursorColor('user-1'))
    expect(CURSOR_COLORS).toContain(assignCursorColor('user-2'))
  })

  it('is deterministic — same id always returns same color', () => {
    const a = assignCursorColor('maya')
    const b = assignCursorColor('maya')
    expect(a).toBe(b)
  })

  it('varies by id (different ids should not all map to one color)', () => {
    const ids = ['alice', 'bob', 'charlie', 'diana', 'evan', 'fiona', 'george', 'hannah']
    const colors = ids.map((id) => assignCursorColor(id))
    const unique = new Set(colors)
    // With 8 ids and 8 palette entries we expect more than 1 distinct color
    expect(unique.size).toBeGreaterThan(1)
  })

  it('uses index when provided (index % palette length)', () => {
    expect(assignCursorColor('any', 0)).toBe(CURSOR_COLORS[0])
    expect(assignCursorColor('any', 3)).toBe(CURSOR_COLORS[3])
    expect(assignCursorColor('any', CURSOR_COLORS.length)).toBe(CURSOR_COLORS[0])
  })

  it('index-based colors vary by index', () => {
    const c0 = assignCursorColor('x', 0)
    const c1 = assignCursorColor('x', 1)
    expect(c0).not.toBe(c1)
  })
})

describe('assignCursorColors', () => {
  const people = (...ids: string[]) => ids.map((id) => ({ id }))

  it('starts with the palette in the order of the list', () => {
    const ids = Array.from({ length: 10 }, (_, index) => `p${index}`)
    expect(assignCursorColors(people(...ids))).toEqual(ids.map((id, index) => assignCursorColor(id, index)))
  })

  it('keeps the color of everybody who stays when somebody at the top leaves', () => {
    const remembered = new Map<string, string>()
    const [, second, third] = assignCursorColors(people('a', 'b', 'c'), remembered)
    expect(assignCursorColors(people('b', 'c'), remembered)).toEqual([second, third])
  })

  it('gives somebody new a color that nobody has, and somebody who returns their own', () => {
    const remembered = new Map<string, string>()
    const [first] = assignCursorColors(people('a', 'b', 'c'), remembered)
    const [b, c, d] = assignCursorColors(people('b', 'c', 'd'), remembered)
    expect(new Set([b, c, d]).size).toBe(3)
    expect(assignCursorColors(people('b', 'a'), remembered)[1]).toBe(first)
  })

  it('leaves an own color alone and gives it to nobody else', () => {
    const [own, other] = assignCursorColors([{ id: 'a', color: CURSOR_COLORS[1] }, { id: 'b' }])
    expect(own).toBe(CURSOR_COLORS[1])
    expect(other).not.toBe(CURSOR_COLORS[1])
  })
})

describe('cursorWrapperClass', () => {
  it('keeps the arrow at the left of the name where people read right to left', () => {
    expect(cursorWrapperClass).toContain('[direction:ltr]')
  })
})

describe('getCursorInk', () => {
  const luminance = (hex: string) => {
    const [r, g, b] = [1, 3, 5].map((at) => {
      const value = Number.parseInt(hex.slice(at, at + 2), 16) / 255
      return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4
    })
    return 0.2126 * r + 0.7152 * g + 0.0722 * b
  }

  it.each(CURSOR_COLORS)('makes a name readable (4.5:1) on %s', (color) => {
    const [ink, paper] = [getCursorInk(color) === 'white' ? 1 : 0, luminance(color)]
    const [light, dark] = [Math.max(ink, paper), Math.min(ink, paper)]
    expect((light + 0.05) / (dark + 0.05)).toBeGreaterThanOrEqual(4.5)
  })

  it('reads short hex and leaves other notations on white text', () => {
    expect(getCursorInk('#fff')).toBe('black')
    expect(getCursorInk('#000')).toBe('white')
    expect(getCursorInk('rebeccapurple')).toBe('white')
  })
})

describe('createLiveCursors', () => {
  it('exposes group role', () => {
    const { ariaProps } = createLiveCursors()
    expect(ariaProps.role).toBe('group')
  })

  it('sets aria-hidden true (decorative overlay)', () => {
    const { ariaProps } = createLiveCursors()
    expect(ariaProps['aria-hidden']).toBe(true)
  })

  it('sets aria-label for semantic correctness', () => {
    const { ariaProps } = createLiveCursors()
    expect(ariaProps['aria-label']).toBe('Collaborators')
  })

  it('emits a data-live-cursors attribute', () => {
    const { dataAttributes } = createLiveCursors()
    expect('data-live-cursors' in dataAttributes).toBe(true)
  })
})
