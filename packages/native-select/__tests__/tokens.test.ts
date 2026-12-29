import { describe, it, expect } from 'vitest'
import {
  nativeSelectIconClass,
  nativeSelectTokens,
  nativeSelectVariants,
} from '../src/index.js'

describe('nativeSelectTokens', () => {
  const classes = [
    ...(['sm', 'default', 'lg'] as const).map((size) => nativeSelectVariants({ size })),
    nativeSelectIconClass,
  ].join(' ')

  it.each(Object.entries(nativeSelectTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set(Object.values(nativeSelectTokens.tokens).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})

describe('nativeSelectIconClass', () => {
  it('keeps the chevron as far from the outer edge as the text: the padding and the outline', () => {
    expect(nativeSelectIconClass).toContain(
      'end-[calc(var(--rfr-native-select-padding-x,0.75rem)+var(--rfr-native-select-border-width,max(1px,var(--border-width,1px))))]',
    )
  })
})
