import { describe, it, expect } from 'vitest'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import {
  selectContentVariants,
  selectIconClass,
  selectItemCheckClass,
  selectItemVariants,
  selectTokens,
  selectTriggerVariants,
  selectValueClass,
} from '../src/index.js'

describe('selectTokens', () => {
  const classes = [
    ...(['sm', 'default', 'lg'] as const).map((size) => selectTriggerVariants({ size })),
    selectValueClass,
    selectIconClass,
    selectContentVariants(),
    selectItemVariants(),
    selectItemCheckClass,
  ]
    .join(' ')
    // How a class writes a space.
    .replaceAll('_', ' ')

  it.each(Object.entries(selectTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set([selectTokens, menuTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})
