import { describe, it, expect } from 'vitest'
import { badgeTokens } from '@refraction-ui/badge'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import { selectTokens } from '@refraction-ui/select'
import {
  latestBadgeVariants,
  optionVariants,
  versionSelectorCheckClass,
  versionSelectorIconClass,
  versionSelectorListClass,
  versionSelectorTokens,
  versionSelectorValueClass,
  versionSelectorVariants,
} from '../src/index.js'

it('has the sizes of every other field', () => {
  expect(versionSelectorVariants()).toBe(versionSelectorVariants({ size: 'default' }))
  expect(versionSelectorVariants({ size: 'md' })).toBe(versionSelectorVariants({ size: 'default' }))
})

describe('versionSelectorTokens', () => {
  const classes = [
    ...(['sm', 'default', 'lg'] as const).map((size) => versionSelectorVariants({ size })),
    versionSelectorValueClass,
    versionSelectorIconClass,
    versionSelectorListClass,
    optionVariants(),
    versionSelectorCheckClass,
    latestBadgeVariants(),
  ]
    .join(' ')
    // How a class writes a space.
    .replaceAll('_', ' ')

  it.each(Object.entries(versionSelectorTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set([versionSelectorTokens, badgeTokens, menuTokens, selectTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})
