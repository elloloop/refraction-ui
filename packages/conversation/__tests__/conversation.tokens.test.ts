import { describe, it, expect } from 'vitest'
import * as styles from '../src/conversation.styles.js'

const each = <T extends string>(names: readonly T[], write: (name: T) => string) => names.map(write)

const classes = [
  ...each(['default', 'ghost'], (variant) => styles.conversationButtonVariants({ variant })),
  ...each(['xs', 'sm'], (size) => styles.conversationIconButtonVariants({ size })),
  ...each(['true', 'false'], (chosen) => styles.conversationModeOptionVariants({ chosen })),
  ...each(['true', 'false'], (current) => styles.conversationEntryButtonVariants({ current })),
  ...each(['true', 'false'], (own) => styles.conversationMessageVariants({ own })),
  ...each(['true', 'false'], (open) => styles.conversationActionsVariants({ open })),
  ...each(['default', 'destructive'], (tone) => styles.conversationActionVariants({ tone })),
  ...each(['true', 'false'], (active) => styles.conversationMenuItemVariants({ active })),
  ...each(['true', 'false'], (active) => styles.conversationMenuIconVariants({ active })),
  ...each(['true', 'false'], (active) => styles.conversationMenuHintVariants({ active })),
  ...each(['true', 'false'], (own) => styles.conversationLineVariants({ own })),
  ...Object.values(styles).filter((value) => typeof value === 'string'),
].join(' ')

describe('conversationTokens', () => {
  it.each(Object.entries(styles.conversationTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(conversation|nav|menu)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('draws buttons, fields and the choice of threading as those components do, so a brand sets them once', () => {
    for (const name of ['--rfr-button-bg', '--rfr-button-radius', '--rfr-icon-button-radius', '--rfr-textarea-border', '--rfr-segmented-control-bg']) {
      expect(classes).toContain(`var(${name},`)
    }
  })
})

describe('the look of a conversation', () => {
  it('gives the text of a bubble one colour, also its links, code and quotes', () => {
    for (const part of ['fg', 'heading-fg', 'link', 'link-hover', 'code-fg', 'quote-fg', 'marker']) {
      expect(styles.conversationBubbleStyles).toContain(`[--rfr-markdown-renderer-${part}:currentColor]`)
    }
  })

  it('shows what is hidden until the pointer comes to the keyboard and on a touch screen too', () => {
    expect(styles.conversationActionsVariants()).toContain('focus-within:opacity-100')
    expect(styles.conversationActionsVariants()).toContain('[@media(hover:none)]:opacity-100')
    expect(styles.conversationEntryDeleteStyles).toContain('focus-visible:opacity-100')
    expect(styles.conversationEntryDeleteStyles).toContain('[@media(hover:none)]:opacity-100')
    expect(styles.conversationActionsVariants({ open: 'true' })).not.toContain('opacity-0')
  })

  it('stops what moves for a reader who asked for less motion', () => {
    expect(styles.conversationTypingDotStyles).toContain('motion-reduce:animate-none')
    expect(styles.conversationMenuStyles).toContain('motion-reduce:animate-none')
    for (const value of classes.split(' ').filter((name) => name.startsWith('transition-'))) {
      expect(value).not.toBe('transition-all')
    }
    for (const value of [styles.conversationMessageVariants(), styles.conversationActionVariants(), styles.conversationSendStyles, styles.conversationComposerCardStyles]) {
      expect(value).toContain('motion-reduce:transition-none')
    }
  })

  it('starts at the newest message and stays there, without a script', () => {
    expect(styles.conversationMessagesStyles.split(' ')).toEqual(expect.arrayContaining(['flex', 'flex-col-reverse', 'overflow-y-auto']))
    // The margin keeps a few messages at the top, instead of down at the field.
    expect(styles.conversationMessageListStyles.split(' ')).toContain('mb-auto')
  })

  it('fills the open conversation in one colour, whether the pointer is over it or not', () => {
    expect(styles.conversationEntryButtonVariants({ current: 'true' })).not.toContain('hover:')
  })
})
