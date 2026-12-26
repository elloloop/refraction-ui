import { describe, expect, it } from 'vitest'
import {
  segmentedControlItemVariants,
  segmentedControlTokens,
  segmentedControlVariants,
} from '../src/segmented-control.styles.js'

const classes = [
  segmentedControlVariants(),
  ...(['sm', 'md'] as const).map((size) => segmentedControlItemVariants({ size })),
  ...(['checked', 'unchecked'] as const).map((state) => segmentedControlItemVariants({ state })),
].join(' ')

describe('segmentedControlTokens', () => {
  it.each(Object.entries(segmentedControlTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-segmented-control-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
