import { describe, expect, it } from 'vitest'
import {
  sliderTokens,
  sliderVariants,
} from '../src/slider.styles.js'

const classes = [
  sliderVariants(),
].join(' ')

describe('sliderTokens', () => {
  it.each(Object.entries(sliderTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-slider-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('is as tall as a finger needs, where there is one', () => {
    expect(classes).toContain('[@media(pointer:coarse)]:[:where(&)]:h-[max(2.5rem,var(--rfr-slider-height,1.25rem))]')
  })
})
