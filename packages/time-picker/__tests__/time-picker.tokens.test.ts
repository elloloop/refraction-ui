import { describe, expect, it } from 'vitest'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import {
  timePickerIconClass,
  timePickerInputVariants,
  timePickerListboxClass,
  timePickerMessageClass,
  timePickerOptionCheckClass,
  timePickerOptionDurationClass,
  timePickerOptionVariants,
  timePickerRootClass,
  timePickerTokens,
} from '../src/index.js'

const classes = [
  timePickerRootClass,
  timePickerInputVariants(),
  timePickerInputVariants({ invalid: 'true' }),
  timePickerIconClass,
  timePickerListboxClass,
  timePickerOptionVariants(),
  timePickerOptionVariants({ selected: 'true' }),
  timePickerOptionCheckClass,
  timePickerOptionDurationClass,
  timePickerMessageClass,
].join(' ')

describe('timePickerTokens', () => {
  it.each(Object.entries(timePickerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(time-picker|menu)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads nothing it does not declare', () => {
    const declared = new Set([timePickerTokens, menuTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[\w-]+)/g)].map(([, name]) => name)
    expect(read.filter((name) => !declared.has(name!))).toEqual([])
  })
})
