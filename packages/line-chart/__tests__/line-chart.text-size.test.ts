import { describe, it, expect } from 'vitest'
import { lineChartClasses, lineChartTokens } from '../src/line-chart.styles.js'

// Text sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed.
const PIXEL_TEXT = /\btext-\[\d+(?:\.\d+)?px\]/

describe('LineChart text size', () => {
  it.each(Object.entries(lineChartClasses))('sizes the %s slot in rem', (_slot, classes) => {
    expect(classes).not.toMatch(PIXEL_TEXT)
  })

  it('keeps the axis and legend sizes', () => {
    expect(lineChartClasses.axis).toContain('text-[length:var(--rfr-line-chart-axis-font-size,var(--font-size-xs,0.75rem))]')
    expect(lineChartClasses.legendItem).toContain(
      'text-[length:var(--rfr-line-chart-legend-font-size,var(--font-size-xs,0.75rem))]',
    )
  })
})

describe('lineChartTokens', () => {
  const classes = Object.values(lineChartClasses).join(' ')

  it.each(Object.entries(lineChartTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('declares every custom property that a class reads', () => {
    const declared = Object.values(lineChartTokens.tokens).map((token) => token.variable)
    for (const [read] of classes.matchAll(/--rfr-[\w-]+/g)) expect(declared).toContain(read)
  })
})
