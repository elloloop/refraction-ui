import { describe, it, expect } from 'vitest'
import * as styles from '../src/styles.js'

const each = <T extends string>(names: readonly T[], write: (name: T) => string) => names.map(write)

const classes = [
  ...each(['outlined', 'filled'], (surface) => styles.composerSurfaceVariants({ surface })),
  ...each(['true', 'false'], (error) => styles.composerSurfaceVariants({ error })),
  styles.composerSurfaceVariants({ disabled: 'true' }),
  ...each(['error', 'neutral'], (tone) => styles.composerBannerVariants({ tone })),
  ...each(['error', 'neutral'], (tone) => styles.composerNoticeVariants({ tone })),
  ...each(['error', 'neutral'], (tone) => styles.composerMenuMessageVariants({ tone })),
  ...each(['pending', 'uploading', 'ready', 'error'], (status) => styles.composerAttachmentChipVariants({ status })),
  ...each(['pending', 'uploading', 'ready', 'error'], (status) => styles.composerChipIconVariants({ status })),
  ...each(['true', 'false'], (active) => styles.composerMenuItemVariants({ active })),
  ...each(['true', 'false'], (active) => styles.composerMenuHintVariants({ active })),
  ...each(['true', 'false'], (active) => styles.composerAccessoryToggleVariants({ active })),
  ...each(['true', 'false'], (overLimit) => styles.composerCounterVariants({ overLimit })),
  ...each(['true', 'false'], (enabled) => styles.composerPrimaryActionVariants({ enabled })),
  ...Object.values(styles).filter((value) => typeof value === 'string'),
].join(' ')

describe('composerTokens', () => {
  it.each(Object.entries(styles.composerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(composer|menu)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('draws its buttons as Button does, so a brand sets them once', () => {
    for (const name of ['--rfr-button-bg', '--rfr-button-fg', '--rfr-button-radius', '--rfr-button-ghost-bg-hover']) {
      expect(classes).toContain(`var(${name},`)
    }
  })
})

describe('the look of a composer', () => {
  it('has one outline and one ring at a time, neutral or invalid', () => {
    const neutral = styles.composerSurfaceVariants({ error: 'false' })
    const invalid = styles.composerSurfaceVariants({ error: 'true' })
    expect(neutral).toContain('hover:border-')
    expect(neutral).not.toContain('--rfr-composer-border-invalid')
    expect(invalid).not.toContain('hover:border-')
    expect(invalid).not.toContain('--rfr-composer-ring')
  })

  it('marks a token without taking room, so the words of the mirror stay under those of the field', () => {
    expect(styles.composerTokenMarkClass).not.toMatch(/(^| )(p|m|border)[xytrbse]?-/)
    expect(styles.composerTokenPillClass).toContain(styles.composerTokenMarkClass)
  })

  it('has one highlight in the menu, moved by the pointer and the keyboard', () => {
    expect(styles.composerMenuItemVariants({ active: 'false' })).not.toMatch(/hover:|bg-/)
  })

  it('stops what moves for a reader who asked for less motion', () => {
    for (const value of classes.split(' ').filter((name) => /^(transition|animate)-/.test(name))) {
      expect(value).not.toMatch(/^(transition-all|animate-)/)
    }
    for (const value of [
      styles.composerSurfaceVariants(),
      styles.composerAttachmentChipVariants(),
      styles.composerAccessoryToggleVariants(),
      styles.composerPrimaryActionVariants(),
      styles.composerTextButtonClass,
      styles.composerChipRemoveClass,
    ]) {
      expect(value).toContain('motion-reduce:transition-none')
    }
    expect(styles.composerMenuClass).toContain('motion-reduce:animate-none')
  })
})
