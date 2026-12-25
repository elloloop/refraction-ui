import { describe, it, expect } from 'vitest'
import {
  skipToContentTokens,
  skipToContentVariants,
} from '../src/skip-to-content.js'

const classes = [
  skipToContentVariants(),
].join(' ')

describe('skipToContentTokens', () => {
  it.each(Object.entries(skipToContentTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-skip-to-content-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
