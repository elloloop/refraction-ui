import { describe, it, expect } from 'vitest'
import { markdownRendererTokens, proseVariants } from '../src/index.js'

const classes = [
  proseVariants({ size: 'sm' }),
  proseVariants({ size: 'default' }),
  proseVariants({ size: 'lg' }),
].join(' ')

describe('markdown look', () => {
  it.each(Object.entries(markdownRendererTokens.tokens))('reads %s with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-markdown-renderer-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  // Whatever the plugin is left to colour itself is a grey that no theme set.
  it.each([
    'body', 'lead', 'headings', 'bold', 'links', 'bullets', 'counters', 'captions', 'quotes', 'quote-borders',
    'hr', 'th-borders', 'td-borders', 'code', 'kbd', 'pre-code', 'pre-bg',
  ])('gives the typography plugin a colour for its %s', (name) => {
    expect(classes).toContain(`[--tw-prose-${name}:`)
  })

  it('writes no backticks around code and no quotation marks around a quote', () => {
    expect(classes).toContain('prose-code:before:content-none')
    expect(classes).toContain('[&_:where(blockquote_p)]:before:content-none')
  })

  it('follows the page, unless it is given a theme of its own', () => {
    expect(proseVariants()).not.toMatch(/(^| )dark( |$)/)
    expect(proseVariants({ theme: 'dark' })).toMatch(/(^| )dark( |$)/)
    expect(proseVariants({ theme: 'light' })).toContain('hsl(var(--background))')
  })

  it.each([
    ['comment', '.token.comment', '.hljs-comment'],
    ['keyword', '.token.keyword', '.hljs-keyword'],
    ['string', '.token.string', '.hljs-string'],
    ['number', '.token.number', '.hljs-number'],
    ['type', '.token.class-name', '.hljs-type'],
    ['function', '.token.function', '.hljs-title'],
    ['punctuation', '.token.punctuation', '.hljs-punctuation'],
  ])('paints a %s of every highlighter in the same colour', (kind, prism, hljs) => {
    const rule = classes
      .split(' ')
      .find((name) => name.includes(`:text-[color:var(--rfr-markdown-renderer-syntax-${kind},`))
    expect(rule).toContain(prism)
    expect(rule).toContain(hljs)
  })
})

describe('markdown look on both sides', () => {
  it('draws the box of a task itself and the bar of a quote at its start', () => {
    expect(classes).toContain('[&_.task-list-item_input]:appearance-none')
    expect(classes).not.toContain('rounded-[3px]')
    expect(classes).toContain('prose-blockquote:border-s-')
    expect(classes).not.toContain('prose-blockquote:border-l-')
  })
})
