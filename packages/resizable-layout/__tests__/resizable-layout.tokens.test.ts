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

  it('makes the part that can be grabbed wider for a finger', () => {
    for (const orientation of ['horizontal', 'vertical'] as const) {
      expect(resizableDividerVariants({ orientation })).toMatch(/\[@media\(pointer:coarse\)\]:before:[wh]-\[var\(--rfr-resizable-divider-grab-size,max\(24px,/)
    }
  })
})
