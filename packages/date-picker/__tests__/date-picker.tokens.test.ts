import { describe, expect, it } from 'vitest'
import {
  datePickerButtonStyles,
  datePickerDayVariants,
  datePickerDropdownStyles,
  datePickerFieldStyles,
  datePickerMessageStyles,
  datePickerPopoverPresetsStyles,
  datePickerPresetStyles,
  datePickerPresetsStyles,
  datePickerRootStyles,
  datePickerTimeInputStyles,
  datePickerTimeStyles,
  datePickerTokens,
  datePickerTriggerStyles,
  datePickerValueStyles,
} from '../src/index.js'

const classes = [
  datePickerRootStyles,
  datePickerFieldStyles,
  datePickerButtonStyles,
  datePickerMessageStyles,
  datePickerPopoverPresetsStyles,
  datePickerTriggerStyles,
  datePickerValueStyles,
  datePickerDropdownStyles,
  datePickerTimeStyles,
  datePickerTimeInputStyles,
  datePickerPresetsStyles,
  datePickerPresetStyles,
  ...(['default', 'selected', 'today', 'disabled', 'outside'] as const).map((state) => datePickerDayVariants({ state })),
].join(' ')

describe('datePickerTokens', () => {
  it.each(Object.entries(datePickerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(date-picker|popover|calendar|button)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads nothing it does not declare', () => {
    const declared = new Set(Object.values(datePickerTokens.tokens).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[\w-]+)/g)].map(([, name]) => name)
    expect(read.filter((name) => !declared.has(name!))).toEqual([])
  })

  it('paints selected text in the colour of the theme', () => {
    expect(datePickerFieldStyles.split(' ')).toContain('selection:bg-[hsl(var(--primary)/0.2)]')
  })
})
