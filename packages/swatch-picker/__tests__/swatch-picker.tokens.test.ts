import { describe, expect, it } from 'vitest'
import {
  swatchPickerTokens,
  swatchPickerVariants,
  swatchTickEdgeClass,
  swatchTickMarkClass,
  swatchVariants,
} from '../src/swatch-picker.styles.js'

const classes = [
  swatchPickerVariants(),
  ...(['true', 'false'] as const).map((chosen) => swatchVariants({ chosen })),
  swatchTickEdgeClass,
  swatchTickMarkClass,
].join(' ')

describe('swatchPickerTokens', () => {
  it.each(Object.entries(swatchPickerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-swatch-picker-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
