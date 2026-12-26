import { describe, it, expect } from 'vitest'
import { cardGridTokens, cardGridVariants } from '../src/index.js'

const classes = cardGridVariants()

describe('cardGridTokens', () => {
  it.each(Object.entries(cardGridTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-card-grid-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('cardGridVariants', () => {
  it('lets every class of a consumer win', () => {
    for (const name of classes.split(' ')) expect(name).toMatch(/^\[:where\(&\)\]:/)
  })
})
