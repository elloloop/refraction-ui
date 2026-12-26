import { describe, expect, it } from 'vitest'
import { highlightCode } from '../src/index.js'
// The test of the Flutter package reads this file too.
import cases from './highlight-code.json'

describe('highlightCode', () => {
  it.each(cases)('colours $language: $code', ({ language, code, coloured }) => {
    const tokens = highlightCode(code, language)
    expect(tokens.map((token) => token.text).join('')).toBe(code)
    expect(tokens.filter((token) => token.kind).map((token) => [token.kind, token.text])).toEqual(coloured)
  })

  it('leaves code without a language in one piece', () => {
    expect(highlightCode('let x = 1')).toEqual([{ text: 'let x = 1' }])
    expect(highlightCode('let x = 1', 'constructor')).toEqual([{ text: 'let x = 1' }])
  })

  it('has nothing to say about nothing', () => expect(highlightCode('', 'js')).toEqual([]))

  it('leaves code plain that is too long to colour at once', () => {
    const code = 'let x = 1\n'.repeat(20_000)
    expect(highlightCode(code, 'js')).toEqual([{ text: code }])
  })
})
