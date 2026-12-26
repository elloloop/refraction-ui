import { describe, it, expect } from 'vitest'
import {
  collapsibleRailTokens,
  collapsibleRailVariants,
  railBackdropVariants,
  railEdgeToggleVariants,
} from '../src/collapsible-rail.styles.js'

const classes = [
  collapsibleRailVariants({ open: 'true' }),
  railEdgeToggleVariants({ tone: 'default' }),
  railEdgeToggleVariants({ tone: 'tertiary' }),
  railBackdropVariants(),
].join(' ')

describe('collapsibleRailTokens', () => {
  it.each(Object.entries(collapsibleRailTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-collapsible-rail-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
