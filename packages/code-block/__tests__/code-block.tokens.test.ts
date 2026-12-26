import { describe, it, expect } from 'vitest'
import { codeTokenClass, type CodeTokenKind } from '@refraction-ui/shared'
import {
  codeBlockContentVariants,
  codeBlockCopyButtonClass,
  codeBlockHeaderVariants,
  codeBlockLanguageClass,
  codeBlockTokens,
  codeBlockVariants,
} from '../src/index.js'

const content = codeBlockContentVariants()
const classes = [codeBlockVariants(), codeBlockHeaderVariants(), content, codeBlockLanguageClass, codeBlockCopyButtonClass].join(' ')

describe('code block look', () => {
  it.each(Object.entries(codeBlockTokens.tokens))('reads %s with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-code-block-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it.each([
    ['comment', '.token.comment', '.hljs-comment', 'comment'],
    ['keyword', '.token.keyword', '.hljs-keyword', 'keyword'],
    ['string', '.token.string', '.hljs-string', 'string'],
    ['number', '.token.number', '.hljs-number', 'constant'],
    ['function', '.token.function', '.hljs-title', 'function'],
    ['punctuation', '.token.punctuation', '.hljs-punctuation', 'punctuation'],
  ])('paints a %s of every highlighter in the same colour', (kind, prism, hljs, shiki) => {
    const rule = content.split(' ').find((name) => name.includes(`:text-[color:var(--rfr-code-block-syntax-${kind},`))
    expect(rule).toContain(prism)
    expect(rule).toContain(hljs)
    expect(content).toContain(`[--shiki-token-${shiki}:var(--rfr-code-block-syntax-${kind},`)
  })

  it.each<CodeTokenKind>(['comment', 'keyword', 'string', 'number', 'type', 'function', 'punctuation'])(
    'paints a %s of its own highlighter',
    (kind) => {
      const rule = content.split(' ').find((name) => name.includes(`:text-[color:var(--rfr-code-block-syntax-${kind},`))
      expect(rule).toMatch(new RegExp(`[(,]\\.${codeTokenClass(kind).replace(' ', '\\.')}[,)]`))
    },
  )
})
