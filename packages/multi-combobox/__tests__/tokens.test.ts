import { describe, it, expect } from 'vitest'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import {
  multiComboboxCheckClass,
  multiComboboxChipClass,
  multiComboboxChipRemoveClass,
  multiComboboxFieldVariants,
  multiComboboxInputClass,
  multiComboboxListboxClass,
  multiComboboxOptionVariants,
  multiComboboxPopoverClass,
  multiComboboxStatusClass,
  multiComboboxTokens,
} from '../src/index.js'

describe('multiComboboxTokens', () => {
  const classes = [
    multiComboboxFieldVariants({ disabled: 'true' }),
    multiComboboxFieldVariants({ disabled: 'false' }),
    multiComboboxChipClass,
    multiComboboxChipRemoveClass,
    multiComboboxInputClass,
    multiComboboxPopoverClass,
    multiComboboxListboxClass,
    multiComboboxOptionVariants({ active: 'true' }),
    multiComboboxOptionVariants({ disabled: 'true' }),
    multiComboboxCheckClass,
    multiComboboxStatusClass,
  ]
    .join(' ')
    // How a class writes a space.
    .replaceAll('_', ' ')

  it.each(Object.entries(multiComboboxTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('reads no property it does not declare', () => {
    const declared = new Set([multiComboboxTokens, menuTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[a-z-]+)/g)].map((match) => match[1])
    expect(read.filter((variable) => !declared.has(variable))).toEqual([])
  })
})
