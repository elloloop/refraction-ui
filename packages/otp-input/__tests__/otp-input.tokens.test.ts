import { describe, expect, it } from 'vitest'
import { otpInputContainerVariants, otpInputSlotVariants, otpInputTokens } from '../src/index.js'

const sizes = ['sm', 'default', 'lg'] as const
const both = ['true', 'false'] as const

const classes = sizes
  .flatMap((size) => [
    otpInputContainerVariants({ size }),
    ...both.flatMap((invalid) => both.map((filled) => otpInputSlotVariants({ size, filled, invalid }))),
  ])
  .join(' ')

describe('otpInputTokens', () => {
  it.each(Object.entries(otpInputTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-otp-input-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads nothing it does not declare', () => {
    const declared = new Set(Object.values(otpInputTokens.tokens).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[\w-]+)/g)].map(([, name]) => name)
    expect(read.filter((name) => !declared.has(name!))).toEqual([])
  })
})
