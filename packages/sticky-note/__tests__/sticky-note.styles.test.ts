import { describe, it, expect } from 'vitest'
import { STICKY_NOTE_COLORS, stickyNoteAuthorClass, stickyNoteTextClass, stickyNoteTokens, stickyNoteVariants } from '../src/index.js'

const classes = [
  ...STICKY_NOTE_COLORS.map((color) => stickyNoteVariants({ color, draggable: 'true' })),
  stickyNoteTextClass,
  stickyNoteAuthorClass,
].join(' ')

describe('stickyNoteTokens', () => {
  it.each(Object.entries(stickyNoteTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('the width of a note', () => {
  it('stops at 15rem on a board, and fills its room elsewhere', () => {
    expect(stickyNoteVariants({ placed: 'true' })).toContain('max-w-[var(--rfr-sticky-note-max-width,15rem)]')
    expect(stickyNoteVariants()).toContain('max-w-[var(--rfr-sticky-note-max-width,none)]')
  })
})
