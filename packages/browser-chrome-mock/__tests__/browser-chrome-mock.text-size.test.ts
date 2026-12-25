import { describe, it, expect } from 'vitest'
import { statusBadgeVariants, urlBarClass } from '../src/browser-chrome-mock.styles.js'

// Text sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed.
const PIXEL_TEXT = /\btext-\[[^\]]*\d(?:\.\d+)?px[^\]]*\]/

describe('BrowserChromeMock text size', () => {
  it('sizes the URL bar in rem', () => {
    expect(urlBarClass).not.toMatch(PIXEL_TEXT)
    expect(urlBarClass).toContain('text-[length:var(--rfr-browser-chrome-mock-url-font-size,0.6875rem)]')
  })

  it('sizes the status badge in rem', () => {
    expect(statusBadgeVariants()).not.toMatch(PIXEL_TEXT)
    expect(statusBadgeVariants()).toContain('var(--rfr-badge-font-size-sm,0.6875rem))]')
  })
})
