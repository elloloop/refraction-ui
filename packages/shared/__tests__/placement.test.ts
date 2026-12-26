import { describe, it, expect } from 'vitest'
import { placeBeside, type PlacementInput } from '../src/index.js'

const base: PlacementInput = {
  trigger: { top: 380, bottom: 420, left: 450, right: 550 },
  content: { width: 200, height: 100 },
  viewport: { width: 1000, height: 800 },
  side: 'bottom',
  offset: 4,
}
const place = (change: Partial<PlacementInput> = {}) => placeBeside({ ...base, ...change })

describe('placeBeside', () => {
  it.each([
    ['top', { left: 400, top: 380 - 4 - 100, transformOrigin: '100px 100%' }],
    ['bottom', { left: 400, top: 420 + 4, transformOrigin: '100px 0' }],
    ['left', { left: 450 - 4 - 200, top: 350, transformOrigin: '100% 50px' }],
    ['right', { left: 550 + 4, top: 350, transformOrigin: '0 50px' }],
  ] as const)('sits on the %s, centred, and grows from the trigger', (side, at) => {
    expect(place({ side })).toEqual({ side, ...at })
  })

  it('lines up with the start or the end of the trigger', () => {
    expect(place({ align: 'start' }).left).toBe(450)
    expect(place({ align: 'end' }).left).toBe(550 - 200)
    expect(place({ side: 'right', align: 'start' }).top).toBe(380)
    expect(place({ side: 'right', align: 'end' }).top).toBe(420 - 100)
  })

  it('starts at the right where the text runs from right to left', () => {
    expect(place({ align: 'start', direction: 'rtl' }).left).toBe(550 - 200)
    expect(place({ align: 'end', direction: 'rtl' }).left).toBe(450)
    expect(place({ align: 'center', direction: 'rtl' }).left).toBe(400)
    // Beside it the start is the top, whatever the text does.
    expect(place({ side: 'right', align: 'start', direction: 'rtl' }).top).toBe(380)
  })

  it.each([
    ['top', 'bottom', { top: 10, bottom: 50, left: 450, right: 550 }],
    ['bottom', 'top', { top: 750, bottom: 790, left: 450, right: 550 }],
    ['left', 'right', { top: 380, bottom: 420, left: 10, right: 110 }],
    ['right', 'left', { top: 380, bottom: 420, left: 890, right: 990 }],
  ] as const)('asked for the %s, goes to the %s when only there is space', (side, placed, trigger) => {
    expect(place({ side, trigger }).side).toBe(placed)
  })

  it('goes under the trigger when the window has room on neither side of it', () => {
    const phone = { width: 320, height: 640 }
    const trigger = { top: 300, bottom: 340, left: 110, right: 210 }
    expect(place({ side: 'right', viewport: phone, trigger })).toMatchObject({ side: 'bottom', left: 60 })
  })

  it('keeps 8 px from the edges of the window, whichever edge it lines up with', () => {
    const atLeft = { top: 380, bottom: 420, left: 0, right: 40 }
    const atRight = { top: 380, bottom: 420, left: 960, right: 1000 }
    for (const align of ['start', 'center', 'end'] as const) {
      expect(place({ align, trigger: atLeft }).left).toBe(8)
      expect(place({ align, trigger: atRight }).left).toBe(1000 - 200 - 8)
    }
  })

  it('leaves the window with its trigger', () => {
    const below = { top: 900, bottom: 940, left: 450, right: 550 }
    expect(place({ side: 'right', trigger: below }).top).toBe(940 - 100 - 8)
  })

  it('takes the larger side and scrolls when neither has room for all of it', () => {
    const content = { width: 200, height: 2000 }
    expect(place({ content })).toMatchObject({ side: 'bottom', top: 424, maxHeight: 800 - 420 - 4 - 8 })
    const low = { top: 600, bottom: 640, left: 450, right: 550 }
    expect(place({ content, trigger: low })).toMatchObject({ side: 'top', top: 8, maxHeight: 600 - 4 - 8 })
    expect(place({ content, side: 'right' })).toMatchObject({ side: 'right', top: 8, maxHeight: 784 })
    expect(place()).not.toHaveProperty('maxHeight')
  })
})
