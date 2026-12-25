import { describe, it, expect } from 'vitest'
import { statusBarVariants, tabVariants } from '../src/diff-viewer.styles.js'

// Text sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed.
const PIXEL_TEXT = /\btext-\[\d+(?:\.\d+)?px\]/
// A fixed pixel height would clip the text once it grows.
const PIXEL_HEIGHT = /\bh-\[\d+(?:\.\d+)?px\]/

describe('DiffViewer text size', () => {
  it.each(['dark', 'light'] as const)('sizes the %s status bar in rem', (theme) => {
    const classes = statusBarVariants({ theme })
    expect(classes).not.toMatch(PIXEL_TEXT)
    expect(classes).not.toMatch(PIXEL_HEIGHT)
    expect(classes).toContain('text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))]')
    expect(classes).toContain('h-[var(--rfr-diff-viewer-status-bar-height,1.75rem)]')
  })

  it.each(['true', 'false'] as const)('lets a file tab (active=%s) grow with its text', (active) => {
    const classes = tabVariants({ active, theme: 'dark' })
    expect(classes).not.toMatch(PIXEL_HEIGHT)
    expect(classes).toContain('h-[var(--rfr-diff-viewer-tab-height,2.25rem)]')
  })
})
