import { describe, it, expect } from 'vitest'
import { highlightTextMarkClass, highlightTextTokens } from '../src/index.js'

describe('highlight text look', () => {
  it.each(Object.entries(highlightTextTokens.tokens))('reads %s with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-highlight-text-/)
    expect(token.description).toBeTruthy()
    expect(highlightTextMarkClass).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('keeps its corners when a match wraps across lines', () => {
    expect(highlightTextMarkClass).toContain('box-decoration-clone')
  })
})
