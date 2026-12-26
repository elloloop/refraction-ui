import { describe, it, expect } from 'vitest'
import * as pricingCard from '../src/pricing-card.styles.js'

const classes = [
  pricingCard.pricingCardVariants({ featured: 'true' }),
  pricingCard.pricingCardVariants({ featured: 'false' }),
  pricingCard.pricingCtaVariants({ variant: 'default' }),
  pricingCard.pricingCtaVariants({ variant: 'outline' }),
  ...Object.values(pricingCard).filter((value) => typeof value === 'string'),
].join(' ')

describe('pricingCardTokens', () => {
  it.each(Object.entries(pricingCard.pricingCardTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(?:pricing-card|badge|button)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('what a consumer changes most often carries no specificity', () => {
  it.each([
    ['room', /(?:^| )p-\[/],
    ['shadow', /(?:^| )\[box-shadow:/],
    ['outline width', /(?:^| )border-\[length:/],
  ])('%s', (_, bare) => {
    expect(pricingCard.pricingCardVariants()).not.toMatch(bare)
  })
})
