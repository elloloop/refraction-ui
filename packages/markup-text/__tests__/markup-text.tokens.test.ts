import { describe, it, expect } from 'vitest'
import {
  markupTextCodeClass,
  markupTextLinkClass,
  markupTextMentionVariants,
  markupTextStrongClass,
  markupTextTokens,
} from '../src/index.js'

const classes = [
  markupTextStrongClass,
  markupTextCodeClass,
  markupTextLinkClass,
  markupTextMentionVariants({ interactive: 'true' }),
].join(' ')

describe('markup text look', () => {
  it.each(Object.entries(markupTextTokens.tokens))('reads %s with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-markup-text-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('answers the pointer only where there is something to press', () => {
    expect(markupTextMentionVariants({ interactive: 'true' })).toContain('hover:bg-')
    expect(markupTextMentionVariants()).not.toContain('hover:')
  })

  it('tells a link from the text by more than its colour', () => {
    expect(markupTextLinkClass).toMatch(/(^| )underline( |$)/)
  })

  it('draws a thicker line under a link that is pointed at', () => {
    expect(markupTextLinkClass.split(' ')).toContain('hover:decoration-2')
  })
})
