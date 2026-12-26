import { describe, it, expect } from 'vitest'
import {
  resizableDividerVariants,
  resizableLayoutTokens,
} from '../src/resizable-layout.styles.js'

const classes = [
  resizableDividerVariants({ orientation: 'horizontal' }),
  resizableDividerVariants({ orientation: 'vertical' }),
].join(' ')

describe('resizableLayoutTokens', () => {
  it.each(Object.entries(resizableLayoutTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-resizable-divider-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
