import { describe, it, expect } from 'vitest'
import {
  getTableOfContentsDepth,
  tableOfContentsLinkVariants,
  tableOfContentsListStyles,
  tableOfContentsStyles,
  tableOfContentsTokens,
} from '../src/table-of-contents.styles.js'

const classes = [
  tableOfContentsStyles,
  tableOfContentsListStyles,
  ...(['0', '1', '2'] as const).map((depth) => tableOfContentsLinkVariants({ active: 'false', depth })),
  tableOfContentsLinkVariants({ active: 'true', depth: '0' }),
].join(' ')

describe('tableOfContentsTokens', () => {
  it.each(Object.entries(tableOfContentsTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-table-of-contents-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

it('an entry without a level stands at the start', () => {
  expect(getTableOfContentsDepth()).toBe('0')
  expect(getTableOfContentsDepth(3)).toBe('1')
})
