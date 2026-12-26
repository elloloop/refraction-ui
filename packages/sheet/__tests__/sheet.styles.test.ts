import { describe, it, expect } from 'vitest'
import {
  sheetContentVariants,
  sheetDescriptionStyles,
  sheetFooterStyles,
  sheetHandleBarStyles,
  sheetHandleVariants,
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
    ...sides.map((side) => sheetHandleVariants({ side })),
    sheetHandleBarStyles,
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

  it('keeps clear of a notch and a home bar only on the edges that it touches', () => {
    const insets = (side: (typeof sides)[number]) =>
      ['top', 'bottom'].filter((edge) => sheetContentVariants({ side }).includes(`env(safe-area-inset-${edge},`))
    expect(insets('top')).toEqual(['top'])
    expect(insets('bottom')).toEqual(['bottom'])
    expect(insets('left')).toEqual(['top', 'bottom'])
    expect(insets('right')).toEqual(['top', 'bottom'])
  })

  it('has its handle on the free edge of a sheet from the top or the bottom', () => {
    // Past the sheet's padding, inside of which it would stick otherwise.
    const past = '[calc(-1*var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)))]'
    expect(sheetHandleVariants({ side: 'top' })).toContain(` bottom-${past} `)
    expect(sheetHandleVariants({ side: 'bottom' })).toContain(` top-${past} `)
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
