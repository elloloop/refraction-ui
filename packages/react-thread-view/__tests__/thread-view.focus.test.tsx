import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { ThreadView } from '../src/thread-view.js'
import type { MessageData } from '@refraction-ui/thread-view'

const FOCUS_RING = [
  'focus-visible:[outline:2px_solid_var(--rfr-thread-view-ring,hsl(var(--ring)))]',
  'focus-visible:[outline-offset:2px]',
]

/** Reply is a Button, so it draws Button's ring in the colour of the thread's. */
const REPLY_RING = [
  'focus-visible:[outline:2px_solid_var(--rfr-button-ring,hsl(var(--ring)))]',
  'focus-visible:[outline-offset:2px]',
  '[--rfr-button-ring:var(--rfr-thread-view-ring,hsl(var(--ring)))]',
]

const message: MessageData = {
  id: 'm1',
  author: { id: 'u1', name: 'Ada' },
  content: 'Hello thread',
  timestamp: new Date(2026, 0, 15, 15, 5),
  reactions: [
    { emoji: '👍', count: 2, userReacted: true },
    { emoji: '🎉', count: 1, userReacted: false },
  ],
}

/** The class list of every `<button>` in the SSR markup, in document order. */
function buttonClasses(html: string): string[][] {
  return [...html.matchAll(/<button[^>]*class="([^"]*)"/g)].map((match) => match[1].split(/\s+/))
}

describe('ThreadView focus rings (React SSR)', () => {
  const html = renderToString(React.createElement(ThreadView, { messages: [message], onReact: () => {}, onReply: () => {} }))

  it('renders every control (two reactions and Reply) with a focus ring', () => {
    const buttons = buttonClasses(html)
    expect(buttons).toHaveLength(3)
    const [reacted, notReacted, reply] = buttons
    for (const classes of [reacted, notReacted]) {
      expect(classes).toEqual(expect.arrayContaining(FOCUS_RING))
    }
    expect(reply).toEqual(expect.arrayContaining(REPLY_RING))
  })

  it('keeps the reacted pill highlighted', () => {
    const [reacted, notReacted] = buttonClasses(html)
    expect(reacted).toContain('border-[color:var(--rfr-thread-view-reaction-border-pressed,hsl(var(--primary)))]')
    expect(notReacted).toContain('border-[color:var(--rfr-thread-view-reaction-border,hsl(var(--border)))]')
  })

  it('says which reactions are the reader’s own, not by colour alone', () => {
    const pressed = [...html.matchAll(/aria-pressed="(true|false)"/g)].map((match) => match[1])
    expect(pressed).toEqual(['true', 'false'])
  })

  it('reveals the Reply action when it receives keyboard focus', () => {
    expect(html).toMatch(/<div class="[^"]*focus-within:opacity-100[^"]*"><button[^>]*aria-label="Reply to Ada"/)
  })
})
