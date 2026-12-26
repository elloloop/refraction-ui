import { describe, it, expect } from 'vitest'
import {
  cardContentVariants,
  cardDescriptionVariants,
  cardFooterVariants,
  cardHeaderVariants,
  cardTitleVariants,
  cardTokens,
  cardVariants,
} from '../src/card.styles.js'

const classes = [
  ...(['default', 'subtle', 'tertiary'] as const).map((variant) => cardVariants({ variant })),
  ...(['default', 'compact'] as const).map((padding) => cardVariants({ padding })),
  ...(['sm', 'default', 'lg'] as const).map((size) => cardTitleVariants({ size })),
  cardHeaderVariants(),
  cardDescriptionVariants(),
  cardContentVariants(),
  cardFooterVariants(),
].join(' ')

describe('cardTokens', () => {
  it.each(Object.entries(cardTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-card-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

describe('what a consumer changes most often carries no specificity', () => {
  it.each([
    ['room', cardVariants({ padding: 'default' }), /(?<!\[:where\(&\)\]:)\bp-\[/],
    ['room of the header', cardHeaderVariants(), /(?<!\[:where\(&\)\]:)\bp-\[/],
    ['shadow', cardVariants(), /(?:^| )\[box-shadow:/],
    ['outline width', cardVariants(), /(?:^| )border-\[length:/],
  ])('%s', (_, value, bare) => {
    expect(value).not.toMatch(bare)
  })
})
