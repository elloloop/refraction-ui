import { describe, it, expect } from 'vitest'
import { computePopoverPosition, popoverContentVariants, popoverTokens, popoverButtonClass } from '../src/index.js'

const viewport = { width: 1000, height: 800 }
const content = { width: 200, height: 100 }
const middle = { top: 380, bottom: 420, left: 450, right: 550 }

describe('computePopoverPosition', () => {
  it.each([
    ['top', { left: 400, top: 380 - 8 - 100 }],
    ['bottom', { left: 400, top: 420 + 8 }],
    ['left', { left: 450 - 8 - 200, top: 350 }],
    ['right', { left: 550 + 8, top: 350 }],
  ] as const)('sits on the %s, centred on the trigger', (side, at) => {
    expect(computePopoverPosition({ trigger: middle, content, viewport, side })).toMatchObject({ side, ...at })
  })

  it.each([
    ['top', 'bottom', { top: 10, bottom: 50, left: 450, right: 550 }],
    ['bottom', 'top', { top: 750, bottom: 790, left: 450, right: 550 }],
    ['left', 'right', { top: 380, bottom: 420, left: 10, right: 110 }],
    ['right', 'left', { top: 380, bottom: 420, left: 890, right: 990 }],
  ] as const)('asked for the %s, goes to the %s when only there is space', (side, placed, trigger) => {
    expect(computePopoverPosition({ trigger, content, viewport, side }).side).toBe(placed)
  })

  it('stays inside the window beside a trigger at its edge', () => {
    const atLeft = { top: 380, bottom: 420, left: 0, right: 40 }
    const atRight = { top: 380, bottom: 420, left: 960, right: 1000 }
    expect(computePopoverPosition({ trigger: atLeft, content, viewport, side: 'bottom' }).left).toBe(8)
    expect(computePopoverPosition({ trigger: atRight, content, viewport, side: 'bottom' }).left).toBe(1000 - 200 - 8)
  })

  it('goes under the trigger when a narrow window has room on neither side', () => {
    const phone = { width: 320, height: 640 }
    const trigger = { top: 300, bottom: 340, left: 110, right: 210 }
    expect(computePopoverPosition({ trigger, content, viewport: phone, side: 'right' })).toMatchObject({ side: 'bottom', left: 60 })
  })

  it('leaves the window with its trigger', () => {
    const below = { top: 900, bottom: 940, left: 450, right: 550 }
    expect(computePopoverPosition({ trigger: below, content, viewport, side: 'right' }).top).toBe(940 - 100 - 8)
  })

  it('takes another gap', () => {
    expect(computePopoverPosition({ trigger: middle, content, viewport, side: 'bottom', offset: 20 }).top).toBe(440)
  })

  it('scrolls when neither side has room for all of it', () => {
    const tall = { width: 200, height: 2000 }
    const below = computePopoverPosition({ trigger: middle, content: tall, viewport, side: 'bottom' })
    expect(below).toMatchObject({ side: 'bottom', maxHeight: 800 - 420 - 8 - 8 })
    const beside = computePopoverPosition({ trigger: middle, content: tall, viewport, side: 'right' })
    expect(beside).toMatchObject({ side: 'right', top: 8, maxHeight: 784 })
    expect(computePopoverPosition({ trigger: middle, content, viewport, side: 'bottom' })).not.toHaveProperty('maxHeight')
  })

  it('grows from the point at the trigger', () => {
    expect(computePopoverPosition({ trigger: middle, content, viewport, side: 'top' }).transformOrigin).toBe('100px 100%')
    expect(computePopoverPosition({ trigger: middle, content, viewport, side: 'right' }).transformOrigin).toBe('0 50px')
  })
})

describe('popoverTokens', () => {
  it('declares every property the classes read, with the same fallback', () => {
    expect(popoverTokens.name).toBe('popover')
    const classes = [popoverContentVariants({ sheetOnPhone: 'true' }), popoverButtonClass].join(' ').replace(/_/g, ' ')
    for (const { variable, fallback } of Object.values(popoverTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })
})
