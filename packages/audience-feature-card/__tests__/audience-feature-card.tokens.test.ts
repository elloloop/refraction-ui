import { describe, it, expect } from 'vitest'
import * as audienceFeatureCard from '../src/audience-feature-card.styles.js'

const classes = [
  audienceFeatureCard.audienceFeatureCardVariants(),
  ...Object.values(audienceFeatureCard).filter((value) => typeof value === 'string'),
].join(' ')

describe('audienceFeatureCardTokens', () => {
  it.each(Object.entries(audienceFeatureCard.audienceFeatureCardTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-audience-feature-card-/)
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
    expect(audienceFeatureCard.audienceFeatureCardVariants()).not.toMatch(bare)
  })
})
