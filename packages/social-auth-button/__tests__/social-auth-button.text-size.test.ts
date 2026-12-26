import { describe, it, expect } from 'vitest'
import { lastUsedBadgeVariants } from '../src/social-auth-button.styles.js'

// Text sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed.
const PIXEL_TEXT = /\btext-\[(?:length:)?[^\]]*\d(?:\.\d+)?px[^\]]*\]/

describe('SocialAuthButton text size', () => {
  it('sizes the "Last used" badge in rem', () => {
    expect(lastUsedBadgeVariants()).not.toMatch(PIXEL_TEXT)
    expect(lastUsedBadgeVariants()).toContain(
      '[--rfr-badge-font-size-sm:var(--rfr-social-auth-button-badge-font-size,0.6875rem)]',
    )
  })
})
