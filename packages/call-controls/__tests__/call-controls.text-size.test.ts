import { describe, it, expect } from 'vitest'
import { callControlLabelClass, callControlButtonVariants, callControlsBadgeClass } from '../src/index.js'

// Text sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed.
const PIXEL_TEXT = /\btext-\[\d+(?:\.\d+)?px\]/

describe('CallControls text size', () => {
  it('sizes the control label in rem', () => {
    expect(callControlLabelClass).not.toMatch(PIXEL_TEXT)
    expect(callControlLabelClass).toContain('text-[length:var(--font-size-xs,0.75rem)]')
  })

  it('sizes the visible label and the count in rem', () => {
    for (const cls of [callControlButtonVariants({ content: 'text' }), callControlsBadgeClass]) {
      expect(cls).not.toMatch(PIXEL_TEXT)
      expect(cls).toMatch(/text-\[length:var\([^\]]*rem\)+\]/)
    }
  })
})
