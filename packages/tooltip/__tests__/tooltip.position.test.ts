import { describe, it, expect } from 'vitest'
import { computeTooltipPosition, tooltipContentVariants, tooltipTokens } from '../src/index.js'

const viewport = { width: 1000, height: 800 }
const content = { width: 200, height: 100 }
const middle = { top: 380, bottom: 420, left: 450, right: 550 }

describe('computeTooltipPosition', () => {
  it.each([
    ['top', { left: 400, top: 380 - 6 - 100 }],
    ['bottom', { left: 400, top: 420 + 6 }],
    ['left', { left: 450 - 6 - 200, top: 350 }],
    ['right', { left: 550 + 6, top: 350 }],
  ] as const)('sits on the %s, centred on the trigger', (side, at) => {
    expect(computeTooltipPosition({ trigger: middle, content, viewport, side })).toMatchObject({ side, ...at })
  })

  it.each([
    ['top', 'bottom', { top: 10, bottom: 50, left: 450, right: 550 }],
    ['bottom', 'top', { top: 750, bottom: 790, left: 450, right: 550 }],
    ['left', 'right', { top: 380, bottom: 420, left: 10, right: 110 }],
    ['right', 'left', { top: 380, bottom: 420, left: 890, right: 990 }],
  ] as const)('asked for the %s, goes to the %s when only there is space', (side, placed, trigger) => {
    expect(computeTooltipPosition({ trigger, content, viewport, side }).side).toBe(placed)
  })

  it('stays inside the window beside a trigger at its edge', () => {
    const atLeft = { top: 380, bottom: 420, left: 0, right: 40 }
    const atRight = { top: 380, bottom: 420, left: 960, right: 1000 }
    expect(computeTooltipPosition({ trigger: atLeft, content, viewport, side: 'bottom' }).left).toBe(8)
    expect(computeTooltipPosition({ trigger: atRight, content, viewport, side: 'bottom' }).left).toBe(1000 - 200 - 8)
  })

  it('goes under the trigger when a narrow window has room on neither side', () => {
    const phone = { width: 320, height: 640 }
    const trigger = { top: 300, bottom: 340, left: 110, right: 210 }
    expect(computeTooltipPosition({ trigger, content, viewport: phone, side: 'right' })).toMatchObject({ side: 'bottom', left: 60 })
  })

  it('leaves the window with its trigger', () => {
    const below = { top: 900, bottom: 940, left: 450, right: 550 }
    expect(computeTooltipPosition({ trigger: below, content, viewport, side: 'right' }).top).toBe(940 - 100 - 8)
  })

  it('takes another gap', () => {
    expect(computeTooltipPosition({ trigger: middle, content, viewport, side: 'bottom', offset: 20 }).top).toBe(440)
  })
})

describe('tooltipTokens', () => {
  it('declares every property the classes read, with the same fallback', () => {
    expect(tooltipTokens.name).toBe('tooltip')
    const classes = tooltipContentVariants().replace(/_/g, ' ')
    for (const { variable, fallback } of Object.values(tooltipTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })
})
