import { describe, it, expect } from 'vitest'
import { funnelChartClasses } from '../src/funnel-chart.styles.js'

// Text sized in rem, or by a token that is, follows the reader's browser
// text-size setting; a pixel size would stay fixed.
const PIXEL_TEXT = /\btext-\[\d+(?:\.\d+)?px\]/

describe('FunnelChart text size', () => {
  it.each(Object.entries(funnelChartClasses))('sizes the %s slot in rem', (_slot, classes) => {
    expect(classes).not.toMatch(PIXEL_TEXT)
  })

  it('sizes the label, value and share from the type scale', () => {
    expect(funnelChartClasses.label).toContain('var(--font-size-sm,0.875rem)')
    expect(funnelChartClasses.value).toContain('var(--font-size-base,1rem)')
    expect(funnelChartClasses.share).toContain('var(--font-size-xs,0.75rem)')
  })
})
