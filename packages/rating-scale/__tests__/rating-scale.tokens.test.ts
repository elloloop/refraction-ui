import { describe, expect, it } from 'vitest'
import {
  ratingScaleItemVariants,
  ratingScaleLabelClass,
  ratingScaleTokens,
  ratingScaleTrackClass,
  ratingScaleVariants,
} from '../src/rating-scale.styles.js'

const classes = [
  ratingScaleVariants(),
  ratingScaleTrackClass,
  ratingScaleLabelClass,
  ...(['sm', 'md'] as const).map((size) => ratingScaleItemVariants({ size })),
  ...(['checked', 'unchecked'] as const).map((state) => ratingScaleItemVariants({ state })),
].join(' ')

describe('ratingScaleTokens', () => {
  it.each(Object.entries(ratingScaleTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-rating-scale-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
