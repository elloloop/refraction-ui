import { describe, it, expect } from 'vitest'
import * as styles from '../src/thread-view.styles.js'

const classes = [
  styles.threadReactionVariants({ reacted: 'true' }),
  styles.threadReactionVariants({ reacted: 'false' }),
  styles.threadRepliesVariants({ nested: 'true' }),
  styles.threadRepliesVariants({ nested: 'false' }),
  ...Object.values(styles).filter((value) => typeof value === 'string'),
].join(' ')

describe('threadViewTokens', () => {
  it.each(Object.entries(styles.threadViewTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-thread-view-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('draws the avatar as Avatar does, so a brand sets it once', () => {
    const avatar = `${styles.threadAvatarStyles} ${styles.threadAvatarInitialStyles}`
    for (const name of ['bg', 'fg', 'radius', 'font-size', 'font-weight']) {
      expect(avatar).toContain(`var(--rfr-avatar-${name},`)
    }
  })
})

describe('what a message looks like at rest', () => {
  it('does not dress the number of replies as a link, which it is not', () => {
    expect(styles.threadReplyIndicatorStyles).not.toMatch(/cursor-pointer|underline|primary/)
  })

  it('answers to the pointer on a reaction only where that can be pressed', () => {
    expect(styles.threadReactionVariants()).toMatch(/cursor-pointer.*hover:/)
    expect(styles.threadReactionVariants({ interactive: 'false' })).not.toMatch(/cursor-pointer|hover:/)
  })

  it('shows the actions without a hover on a touch screen, over the message', () => {
    expect(styles.threadActionsStyles).toContain('[@media(hover:none)]:opacity-100')
    expect(styles.threadActionsStyles).toContain('absolute')
  })

  it('stops every transition for a reader who asked for less motion', () => {
    for (const value of [styles.threadMessageStyles, styles.threadActionsStyles, styles.threadReplyButtonStyles, styles.threadReactionVariants()]) {
      expect(value).toContain('motion-reduce:transition-none')
    }
  })
})
