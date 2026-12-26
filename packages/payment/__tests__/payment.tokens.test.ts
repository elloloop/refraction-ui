import { describe, expect, it } from 'vitest'
import { buttonTokens } from '@refraction-ui/button'
import {
  paymentSummaryClass,
  paymentItemsClass,
  paymentSumsClass,
  paymentItemClass,
  paymentTotalClass,
  paymentDetailClass,
  paymentSumLabelClass,
  paymentSeparatorClass,
  paymentMethodListClass,
  paymentMethodClass,
  paymentMethodIconClass,
  paymentMethodTextClass,
  paymentMethodMarkClass,
  paymentButtonClass,
  paymentContentClass,
  paymentDescriptionClass,
  paymentElementClass,
  paymentFooterClass,
  paymentHeaderClass,
  paymentTitleClass,
  paymentTokens,
  paymentVariants,
} from '../src/index.js'

const classes = [
  paymentVariants({ disabled: 'false' }),
  paymentVariants({ disabled: 'true' }),
  paymentHeaderClass,
  paymentTitleClass,
  paymentDescriptionClass,
  paymentContentClass,
  paymentFooterClass,
  paymentButtonClass,
  paymentElementClass,
  paymentSummaryClass,
  paymentItemsClass,
  paymentSumsClass,
  paymentItemClass,
  paymentTotalClass,
  paymentDetailClass,
  paymentSumLabelClass,
  paymentSeparatorClass,
  paymentMethodListClass,
  paymentMethodClass,
  paymentMethodIconClass,
  paymentMethodTextClass,
  paymentMethodMarkClass,
].join(' ')

describe('paymentTokens', () => {
  it.each(Object.entries(paymentTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(payment|button)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads nothing it does not declare', () => {
    const declared = new Set([paymentTokens, buttonTokens].flatMap(({ tokens }) => Object.values(tokens)).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[\w-]+)/g)].map(([, name]) => name)
    // The circle of a payment method is a Radio's.
    expect(read.filter((name) => !declared.has(name!) && !name!.startsWith('--rfr-radio-'))).toEqual([])
  })
})
