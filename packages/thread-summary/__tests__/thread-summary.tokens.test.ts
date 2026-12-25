import { describe, it, expect } from 'vitest'
import * as styles from '../src/thread-summary.styles.js'

const classes = Object.values(styles).filter((value) => typeof value === 'string').join(' ')

describe('threadSummaryTokens', () => {
  it.each(Object.entries(styles.threadSummaryTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-thread-summary-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })
})

describe('the stack of faces', () => {
  it('overlaps by the size of the avatars, as AvatarGroup does', () => {
    expect(styles.threadSummaryAvatarsVariants({ size: 'xs' })).toContain('--rfr-avatar-group-overlap-xs,0.125rem')
    expect(styles.threadSummaryAvatarsVariants({ size: 'xl' })).toContain('--rfr-avatar-group-overlap-xl,0.75rem')
    expect(styles.threadSummaryAvatarsClass).toBe(styles.threadSummaryAvatarsVariants({ size: 'xs' }))
  })

  it('takes the fill behind it for the gap between them', () => {
    expect(styles.threadSummaryAvatarClass).toContain('var(--rfr-avatar-group-border,hsl(var(--background)))')
    expect(styles.threadSummaryAvatarClass).toContain('group-hover:')
  })
})
