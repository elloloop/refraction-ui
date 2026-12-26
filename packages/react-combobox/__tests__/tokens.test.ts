import { describe, it, expect } from 'vitest'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import {
  comboboxCheckClass,
  comboboxContentVariants,
  comboboxEmptyVariants,
  comboboxFieldVariants,
  comboboxIconClass,
  comboboxInputVariants,
  comboboxItemVariants,
  comboboxListVariants,
  comboboxTokens,
  comboboxTriggerVariants,
  comboboxValueClass,
} from '../src/index.js'

describe('comboboxTokens', () => {
  const classes = [
    ...(['sm', 'default', 'lg'] as const).map((size) => comboboxTriggerVariants({ size })),
    comboboxValueClass,
    comboboxIconClass,
    comboboxFieldVariants({ disabled: 'true' }),
    comboboxFieldVariants({ disabled: 'false' }),
    comboboxContentVariants(),
    comboboxInputVariants(),
    comboboxListVariants(),
    comboboxItemVariants(),
    comboboxCheckClass,
    comboboxEmptyVariants(),
  ]
    .join(' ')
    // How a class writes a space.
    .replaceAll('_', ' ')

  it.each(Object.entries(comboboxTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set([comboboxTokens, menuTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})
