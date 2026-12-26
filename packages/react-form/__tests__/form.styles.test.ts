import { describe, it, expect } from 'vitest'
import {
  formDescriptionVariants,
  formErrorVariants,
  formItemVariants,
  formLabelVariants,
  formMessageVariants,
  formOptionalClass,
  formRequiredClass,
  formTokens,
} from '../src/index.js'

describe('formTokens', () => {
  const read = [
    formItemVariants(),
    formLabelVariants(),
    formLabelVariants({ invalid: 'true' }),
    formDescriptionVariants(),
    formMessageVariants(),
    formErrorVariants(),
    formOptionalClass,
    formRequiredClass,
  ].join(' ')

  it.each(Object.entries(formTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(read).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('formLabelVariants', () => {
  it('has a colour of its own while the field is invalid, which is that of the label until it is set', () => {
    expect(formLabelVariants({ invalid: 'true' })).toContain('var(--rfr-form-label-fg-invalid,var(--rfr-form-label-fg,')
    expect(formLabelVariants()).not.toContain('--rfr-form-label-fg-invalid')
  })
})
