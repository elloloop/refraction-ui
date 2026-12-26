import { describe, expect, it } from 'vitest'
import {
  switchThumbVariants,
  switchTokens,
  switchVariants,
} from '../src/switch.styles.js'

const classes = [
  ...(['sm', 'default', 'lg'] as const).flatMap((size) =>
    (['true', 'false'] as const).flatMap((checked) => [switchVariants({ size, checked }), switchThumbVariants({ size, checked })]),
  ),
].join(' ')

describe('switchTokens', () => {
  it.each(Object.entries(switchTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-switch-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
