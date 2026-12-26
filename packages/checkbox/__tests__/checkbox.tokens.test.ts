import { describe, expect, it } from 'vitest'
import {
  checkboxTokens,
  checkboxVariants,
} from '../src/checkbox.styles.js'

const classes = [
  ...(['true', 'false', 'indeterminate'] as const).map((checked) => checkboxVariants({ checked })),
  ...(['sm', 'default', 'lg'] as const).map((size) => checkboxVariants({ size })),
].join(' ')

describe('checkboxTokens', () => {
  it.each(Object.entries(checkboxTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-checkbox-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
