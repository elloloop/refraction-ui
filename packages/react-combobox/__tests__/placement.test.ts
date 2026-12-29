// @vitest-environment jsdom
import { describe, expect, it, vi } from 'vitest'
import { computeComboboxPlacement, scrollOptionIntoList, type ComboboxPlacementInput } from '../src/placement.js'

const viewport = { top: 0, left: 0, bottom: 600, right: 1000 }
const boxAt = (left: number, top: number, width: number, height: number) => ({
  left,
  top,
  width,
  height,
  right: left + width,
  bottom: top + height,
})

const place = (input: Partial<ComboboxPlacementInput>) =>
  computeComboboxPlacement({
    anchor: boxAt(100, 50, 200, 36),
    content: { width: 200, height: 300 },
    viewport,
    frame: viewport,
    align: 'start',
    sideOffset: 4,
    ...input,
  })

describe('computeComboboxPlacement', () => {
  it('places the list just under its anchor, at least as wide, with every offset set', () => {
    const { side, room, style } = place({ content: { width: 120, height: 300 } })
    expect(side).toBe('bottom')
    expect(room).toBe(600 - 8 - 90)
    expect(style).toEqual({
      position: 'fixed',
      top: 90,
      right: 'auto',
      bottom: 'auto',
      left: 100,
      minWidth: 200,
      margin: 0,
      '--combobox-available-height': '502px',
    })
  })

  it('aligns to the end or the centre of the anchor', () => {
    const anchor = boxAt(400, 50, 100, 36)
    expect(place({ anchor, align: 'end' }).style.left).toBe(300)
    expect(place({ anchor, align: 'center' }).style.left).toBe(350)
  })

  it('starts at the right edge where the text runs from right to left', () => {
    const content = { width: 300, height: 300 }
    const anchor = boxAt(400, 50, 100, 36)
    expect(place({ anchor, content, rtl: true }).style.left).toBe(200)
    expect(place({ anchor, content, rtl: true, align: 'end' }).style.left).toBe(400)
    expect(place({ anchor, content, rtl: true, align: 'center' }).style.left).toBe(300)
  })

  it('aligns a list narrower than its anchor by the width it will have', () => {
    expect(place({ content: { width: 50, height: 300 }, align: 'end' }).style.left).toBe(100)
  })

  it('keeps a wide list 8px inside both side edges', () => {
    const content = { width: 400, height: 300 }
    expect(place({ anchor: boxAt(900, 50, 80, 36), content }).style.left).toBe(592)
    expect(place({ anchor: boxAt(20, 50, 80, 36), content, align: 'end' }).style.left).toBe(8)
  })

  it('goes above when it does not fit below and there is more room above', () => {
    const { side, room, style } = place({ anchor: boxAt(100, 500, 200, 36) })
    expect(side).toBe('top')
    expect(room).toBe(496 - 8)
    expect(style.top).toBe('auto')
    // Its bottom edge is 4px over the anchor, however tall the list becomes.
    expect(style.bottom).toBe(600 - 496)
  })

  it('stays below when it fits there, however much room there is above', () => {
    expect(
      place({ anchor: boxAt(100, 400, 200, 36), content: { width: 200, height: 100 } }).side,
    ).toBe('bottom')
  })

  it('takes the larger side, and only its room, when it fits on neither', () => {
    const { side, room } = place({ anchor: boxAt(100, 200, 200, 36), content: { width: 200, height: 500 } })
    expect(side).toBe('bottom')
    expect(room).toBe(600 - 8 - 240)
  })

  it('never gives a negative room', () => {
    const { room } = place({ viewport: { top: 0, left: 0, bottom: 40, right: 1000 }, anchor: boxAt(0, 0, 200, 36) })
    expect(room).toBe(0)
  })

  it('counts from the frame when a transformed ancestor holds the list', () => {
    const frame = { top: 20, left: 60, bottom: 420, right: 560 }
    expect(place({ frame }).style).toMatchObject({ top: 70, left: 40 })
    expect(place({ frame, anchor: boxAt(100, 500, 200, 36) }).style.bottom).toBe(420 - 496)
  })
})

describe('scrollOptionIntoList', () => {
  /** A list whose layout is `height` px high, drawn at `scale`, and an option of 32px in it. */
  const scrollTo = (optionTop: number, { height = 100, scale = 1, scrollTop = 0 }) => {
    const list = document.createElement('div')
    const option = document.createElement('div')
    list.scrollTop = scrollTop
    vi.spyOn(list, 'offsetHeight', 'get').mockReturnValue(Math.round(height))
    list.getBoundingClientRect = () => boxAt(0, 10, 200, height * scale) as DOMRect
    option.getBoundingClientRect = () =>
      boxAt(0, 10 + (optionTop - list.scrollTop) * scale, 200, 32 * scale) as DOMRect
    scrollOptionIntoList(option, list)
    return list.scrollTop
  }

  it('scrolls down or up just enough, and not at all for an option in view', () => {
    expect(scrollTo(320, {})).toBe(252)
    expect(scrollTo(64, { scrollTop: 200 })).toBe(64)
    expect(scrollTo(210, { scrollTop: 200 })).toBe(200)
  })

  it('shows all of the option in a list of a fractional height', () => {
    expect(scrollTo(500, { height: 120.47 })).toBe(Math.ceil(532 - 120.47))
  })

  it('scrolls by the real distance while an animation scales the list', () => {
    expect(scrollTo(320, { scale: 0.5 })).toBe(252)
  })
})
