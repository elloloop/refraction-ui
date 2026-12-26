import { describe, expect, it } from 'vitest'
import {
  radioCircleVariants,
  radioDotClass,
  radioGroupVariants,
  radioItemVariants,
  radioTokens,
} from '../src/radio.styles.js'

const classes = [
  ...(['vertical', 'horizontal'] as const).map((orientation) => radioGroupVariants({ orientation })),
  ...(['true', 'false'] as const).map((disabled) => radioItemVariants({ disabled })),
  ...(['true', 'false'] as const).map((checked) => radioCircleVariants({ checked })),
  radioDotClass,
].join(' ')

describe('radioTokens', () => {
  it.each(Object.entries(radioTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-radio-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
