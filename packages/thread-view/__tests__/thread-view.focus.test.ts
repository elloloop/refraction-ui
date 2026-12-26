import { describe, it, expect } from 'vitest'
import {
  threadActionsStyles,
  threadReactionVariants,
  threadReplyButtonStyles,
} from '../src/thread-view.styles.js'

// The ring every focusable thread control must carry so keyboard focus is
// visible without a global `:focus-visible` rule in the host app.
const FOCUS_RING = [
  'focus-visible:[outline:2px_solid_var(--rfr-thread-view-ring,hsl(var(--ring)))]',
  'focus-visible:[outline-offset:2px]',
]

const classesOf = (styles: string) => styles.split(/\s+/)

describe('ThreadView focus styles', () => {
  it.each(['true', 'false'] as const)('gives a reaction pill (reacted=%s) a focus ring', (reacted) => {
    expect(classesOf(threadReactionVariants({ reacted }))).toEqual(expect.arrayContaining(FOCUS_RING))
  })

  it('keeps the reacted and not-reacted reaction colours', () => {
    expect(threadReactionVariants({ reacted: 'true' })).toContain('border-[color:var(--rfr-thread-view-reaction-border-pressed,hsl(var(--primary)))]')
    expect(threadReactionVariants({ reacted: 'false' })).toContain('border-[color:var(--rfr-thread-view-reaction-border,hsl(var(--border)))]')
    expect(threadReactionVariants()).toContain('border-[color:var(--rfr-thread-view-reaction-border,hsl(var(--border)))]')
  })

  it('gives the reply button a focus ring', () => {
    expect(classesOf(threadReplyButtonStyles)).toEqual(expect.arrayContaining([
      'focus-visible:[outline:2px_solid_var(--rfr-button-ring,hsl(var(--ring)))]',
      'focus-visible:[outline-offset:2px]',
      '[--rfr-button-ring:var(--rfr-thread-view-ring,hsl(var(--ring)))]',
    ]))
  })

  it('reveals the hover-only actions while one of them has focus', () => {
    expect(classesOf(threadActionsStyles)).toEqual(
      expect.arrayContaining(['opacity-0', 'group-hover:opacity-100', 'focus-within:opacity-100']),
    )
  })
})
