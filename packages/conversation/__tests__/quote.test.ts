import { describe, it, expect } from 'vitest'
import { getQuoteSnippet } from '../src/quote.js'

describe('getQuoteSnippet', () => {
  it('leaves plain words as they are', () => {
    expect(getQuoteSnippet('Shall we ship it at 5 * 60 minutes, my_name?')).toBe('Shall we ship it at 5 * 60 minutes, my_name?')
  })

  it('takes the marks of markdown out', () => {
    expect(getQuoteSnippet('**Bold**, `code` and [a link](https://example.com)')).toBe('Bold, code and a link')
    expect(getQuoteSnippet('## Title\n\n- one\n- two\n1. three\n> four')).toBe('Title one two three four')
  })

  it('keeps the code of a block, without its fences and language', () => {
    expect(getQuoteSnippet('Look:\n\n```ts\nconst a = 1\n```\n\nDone')).toBe('Look: const a = 1 Done')
  })

  it('shortens what is long, never in the middle of an emoji', () => {
    expect(getQuoteSnippet('a'.repeat(81))).toBe(`${'a'.repeat(80)}…`)
    expect(getQuoteSnippet('a'.repeat(80))).toBe('a'.repeat(80))
    expect(getQuoteSnippet('👍👍👍', 2)).toBe('👍👍…')
  })
})
