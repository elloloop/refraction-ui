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
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

describe('what a consumer changes most often carries no specificity', () => {
  it.each([
    ['room', /(?:^| )p-\[/],
    ['fill', /(?:^| )bg-\[/],
    ['shadow', /(?:^| )\[box-shadow:/],
    ['outline width', /(?:^| )border-\[length:/],
  ])('%s', (_, bare) => {
    expect(brandNetworkCell.brandNetworkCellVariants()).not.toMatch(bare)
  })
})

describe('the link of a cell', () => {
  it('covers the whole cell, whose fill answers the pointer', () => {
    expect(brandNetworkCell.brandNetworkCellVariants()).toMatch(/^relative /)
    expect(brandNetworkCell.brandNetworkCellLinkClass).toContain('after:absolute')
    expect(brandNetworkCell.brandNetworkCellVariants()).toContain(':has(a:hover))]:bg-[var(--rfr-brand-network-cell-bg-hover,')
  })

  it('draws its focus ring around the cell', () => {
    expect(brandNetworkCell.brandNetworkCellLinkClass).toContain('focus-visible:after:[outline:2px_solid_var(--rfr-brand-network-cell-ring,')
  })
})
