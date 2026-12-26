import { describe, it, expect } from 'vitest'
import {
  breadcrumbEntryStyles,
  breadcrumbItemVariants,
  breadcrumbListStyles,
  breadcrumbSeparatorStyles,
  breadcrumbsTokens,
  breadcrumbsVariants,
  breadcrumbTextStyles,
} from '../src/breadcrumbs.styles.js'

const classes = [
  breadcrumbsVariants(),
  breadcrumbListStyles,
  breadcrumbEntryStyles,
  breadcrumbTextStyles,
  breadcrumbItemVariants({ active: 'true' }),
  breadcrumbItemVariants({ active: 'false' }),
  breadcrumbSeparatorStyles,
].join(' ')

describe('breadcrumbsTokens', () => {
  it.each(Object.entries(breadcrumbsTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-breadcrumbs-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
