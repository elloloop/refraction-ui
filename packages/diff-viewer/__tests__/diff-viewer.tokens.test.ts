import { describe, it, expect } from 'vitest'
import {
  diffFileStatusLabels,
  diffFileStatusPaths,
  diffViewerTokens,
  diffViewerVariants,
  sidebarItemVariants,
  tabVariants,
} from '../src/index.js'

describe('diff viewer look', () => {
  it('names every custom property after the component and says what it does', () => {
    for (const { variable, fallback, description } of Object.values(diffViewerTokens.tokens)) {
      expect(variable).toMatch(/^--rfr-diff-viewer-/)
      expect(fallback).not.toBe('')
      expect(description).toBeTruthy()
    }
  })

  it('takes the dark palette of the theme for dark, and the palette of the page for light', () => {
    expect(diffViewerVariants().split(' ')).toContain('dark')
    expect(diffViewerVariants({ theme: 'light' }).split(' ')).not.toContain('dark')
  })

  it('marks the active file with more than a colour', () => {
    for (const variants of [sidebarItemVariants, tabVariants]) {
      expect(variants({ active: 'true' })).toContain('box-shadow:inset')
      expect(variants({ active: 'false' })).not.toContain('box-shadow:inset')
    }
  })

  it('gives every status a name and a mark', () => {
    expect(Object.keys(diffFileStatusLabels)).toEqual(Object.keys(diffFileStatusPaths))
    expect(new Set(Object.values(diffFileStatusPaths)).size).toBe(4)
  })
})
