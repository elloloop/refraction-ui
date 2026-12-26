import { describe, it, expect } from 'vitest'
import * as brandNetworkCell from '../src/brand-network-cell.styles.js'

const classes = [
  brandNetworkCell.brandNetworkCellVariants({ current: 'true' }),
  brandNetworkCell.brandNetworkCellVariants({ current: 'false' }),
  ...Object.values(brandNetworkCell).filter((value) => typeof value === 'string'),
].join(' ')

describe('brandNetworkCellTokens', () => {
  it.each(Object.entries(brandNetworkCell.brandNetworkCellTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(?:brand-network-cell|badge)-/)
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
    expect(brandNetworkCell.brandNetworkCellVariants()).not.toMatch(bare)
  })
})
