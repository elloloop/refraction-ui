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
  paginationItemVariants({ state: 'current' }),
  paginationEllipsisClass,
].join(' ')

describe('paginationTokens', () => {
  it.each(Object.entries(paginationTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-pagination-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
