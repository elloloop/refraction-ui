import { describe, it, expect } from 'vitest'
import {
  paginationEllipsisClass,
  paginationItemVariants,
  paginationTokens,
  paginationVariants,
} from '../src/pagination.styles.js'

const classes = [
  paginationVariants(),
  paginationItemVariants(),
  paginationItemVariants({ part: 'page', state: 'current' }),
  paginationEllipsisClass,
].join(' ')

describe('paginationItemVariants', () => {
  it('puts the arrow nearer to the edge than the text', () => {
    const less = 'max(0px,calc(var(--rfr-pagination-padding-x,0.75rem)-0.25rem))'
    expect(paginationItemVariants({ part: 'previous' })).toContain(`ps-[${less}]`)
    expect(paginationItemVariants({ part: 'next' })).toContain(`pe-[${less}]`)
  })
})

describe('paginationVariants', () => {
  it('leaves its place to a class of the page', () => {
    expect(paginationVariants()).toContain('[:where(&)]:[justify-content:var(--rfr-pagination-justify,flex-start)]')
  })
})

describe('paginationTokens', () => {
  it.each(Object.entries(paginationTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-pagination-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
