import { describe, it, expect } from 'vitest'
import {
  formDescriptionVariants,
  formItemVariants,
  formLabelVariants,
  formMessageVariants,
  formTokens,
} from '../src/index.js'

describe('formTokens', () => {
  const read = [
    formItemVariants(),
    formLabelVariants(),
    formLabelVariants({ invalid: 'true' }),
    formDescriptionVariants(),
    formMessageVariants(),
  ].join(' ')

  it.each(Object.entries(formTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(read).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('formLabelVariants', () => {
  it('takes the colour of an error while the field is invalid', () => {
    expect(formLabelVariants({ invalid: 'true' })).toContain('--rfr-form-label-fg-invalid')
    expect(formLabelVariants()).not.toContain('--rfr-form-label-fg-invalid')
  })
})
