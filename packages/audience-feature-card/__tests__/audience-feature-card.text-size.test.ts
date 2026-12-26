import { describe, it, expect } from 'vitest'
import { audienceFeatureCardKickerClass } from '../src/audience-feature-card.styles.js'

// Text sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed.
const PIXEL_TEXT = /\btext-\[[^\]]*\d(?:\.\d+)?px/

describe('AudienceFeatureCard text size', () => {
  it('sizes the kicker in rem', () => {
    expect(audienceFeatureCardKickerClass).not.toMatch(PIXEL_TEXT)
    expect(audienceFeatureCardKickerClass).toContain(
      'text-[length:var(--rfr-audience-feature-card-kicker-font-size,0.6875rem)]',
    )
  })
})
