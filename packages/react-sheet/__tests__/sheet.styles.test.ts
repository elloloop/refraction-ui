import { describe, it, expect } from 'vitest'
import {
  sheetContentVariants,
  sheetDescriptionStyles,
  sheetFooterStyles,
  sheetHeaderStyles,
  sheetOverlayStyles,
  sheetTitleStyles,
  sheetTokens,
} from '../src/index.js'

const sides = ['top', 'right', 'bottom', 'left'] as const

describe('sheetTokens', () => {
  const classes = [
    sheetOverlayStyles,
    ...sides.map((side) => sheetContentVariants({ side })),
    sheetHeaderStyles,
    sheetFooterStyles,
    sheetTitleStyles,
    sheetDescriptionStyles,
  ].join(' ')

  it.each(Object.entries(sheetTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('sheet panel', () => {
  it.each(sides)('from the %s leaves its size, padding and scrolling to a class of the consumer', (side) => {
    const own = sheetContentVariants({ side }).split(' ')
    for (const utility of ['w-', 'h-', 'max-w-', 'max-h-', 'gap-', 'px-', 'pt-', 'pb-', 'overflow-']) {
      expect(own.some((name) => name.startsWith(utility))).toBe(false)
    }
    for (const utility of ['px-', 'pt-', 'pb-', 'overflow-']) {
      expect(own.some((name) => name.startsWith(`[:where(&)]:${utility}`))).toBe(true)
    }
  })

  it.each(sides)('from the %s appears without motion when the reader asks for less', (side) => {
    expect(sheetContentVariants({ side })).toContain('motion-reduce:transition-none')
    expect(sheetOverlayStyles).toContain('motion-reduce:transition-none')
  })

  it('draws one line, on the edge that meets the page', () => {
    const line = 'border-width,1px))]'
    expect(sheetContentVariants({ side: 'right' })).toContain('border-l-[length:')
    expect(sheetContentVariants({ side: 'left' })).toContain('border-r-[length:')
    expect(sheetContentVariants({ side: 'top' })).toContain('border-b-[length:')
    expect(sheetContentVariants({ side: 'bottom' })).toContain('border-t-[length:')
    for (const side of sides) expect(sheetContentVariants({ side }).split(line)).toHaveLength(2)
  })
})
