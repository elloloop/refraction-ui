import { describe, it, expect } from 'vitest'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import { selectTokens } from '@refraction-ui/select'
import {
  languageSelectorCheckClass,
  languageSelectorGroupClass,
  languageSelectorIconClass,
  languageSelectorListClass,
  languageSelectorTokens,
  languageSelectorValueClass,
  optionVariants,
  selectorVariants,
} from '../src/index.js'

it('has the sizes of every other field', () => {
  expect(selectorVariants()).toBe(selectorVariants({ size: 'default' }))
  expect(selectorVariants({ size: 'md' })).toBe(selectorVariants({ size: 'default' }))
})

describe('languageSelectorTokens', () => {
  const classes = [
    ...(['sm', 'default', 'lg'] as const).map((size) => selectorVariants({ size })),
    languageSelectorValueClass,
    languageSelectorIconClass,
    languageSelectorListClass,
    languageSelectorGroupClass,
    optionVariants(),
    languageSelectorCheckClass,
  ]
    .join(' ')
    // How a class writes a space.
    .replaceAll('_', ' ')

  it.each(Object.entries(languageSelectorTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set([languageSelectorTokens, menuTokens, selectTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})
