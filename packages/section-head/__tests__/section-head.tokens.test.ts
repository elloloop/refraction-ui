import { describe, it, expect } from 'vitest'
import {
  sectionHeadKickerClass,
  sectionHeadLedeClass,
  sectionHeadTitleClass,
  sectionHeadTokens,
  sectionHeadVariants,
} from '../src/section-head.styles.js'

const classes = [
  sectionHeadVariants(),
  sectionHeadKickerClass,
  sectionHeadTitleClass,
  sectionHeadLedeClass,
].join(' ')

describe('sectionHeadTokens', () => {
  it.each(Object.entries(sectionHeadTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-section-head-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
