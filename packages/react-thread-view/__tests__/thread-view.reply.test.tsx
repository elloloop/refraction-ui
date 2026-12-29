// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { ThreadView } from '../src/thread-view.js'
import type { MessageData } from '@refraction-ui/thread-view'

const message = (id: string): MessageData => ({
  id,
  author: { id: 'u1', name: 'Ada' },
  content: `Message ${id}`,
  timestamp: new Date(2026, 0, 15, 15, 5),
})

describe('ThreadView Reply', () => {
  let host: HTMLDivElement
  let root: Root

  beforeEach(() => {
    ;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true
    host = document.body.appendChild(document.createElement('div'))
    root = createRoot(host)
  })

  afterEach(() => {
    act(() => root.unmount())
    host.remove()
  })

  it('says which message Reply was pressed on', () => {
    const onReply = vi.fn()
    act(() => root.render(<ThreadView messages={[message('m1'), message('m2')]} onReply={onReply} />))
    const replies = [...host.querySelectorAll<HTMLButtonElement>('button')].filter((b) => b.textContent === 'Reply')
    act(() => replies[1].click())
    expect(onReply.mock.calls).toEqual([['m2', '']])
  })

  it('has no Reply button without a listener', () => {
    act(() => root.render(<ThreadView messages={[message('m1')]} />))
    expect(host.querySelector('button')).toBeNull()
  })

  it('shows the answers on a press, one in the other', () => {
    const answer = { ...message('r1'), replies: [message('r2')] }
    act(() => root.render(<ThreadView messages={[{ ...message('m1'), replies: [answer] }]} />))
    const toggles = () => [...host.querySelectorAll<HTMLButtonElement>('button[aria-expanded]')]
    expect(host.textContent).not.toContain('Message r1')
    act(() => toggles()[0].click())
    expect(host.textContent).toContain('Message r1')
    expect(toggles()[0].getAttribute('aria-expanded')).toBe('true')
    const answers = document.getElementById(toggles()[0].getAttribute('aria-controls')!)!
    expect(answers.contains(toggles()[1])).toBe(true)
    act(() => toggles()[1].click())
    expect(host.textContent).toContain('Message r2')
    act(() => toggles()[0].click())
    expect(host.textContent).not.toContain('Message r1')
  })

  it('sends a reaction, or only shows it', () => {
    const onReact = vi.fn()
    const messages = [{ ...message('m1'), reactions: [{ emoji: '👍', count: 2, userReacted: true }] }]
    act(() => root.render(<ThreadView messages={messages} onReact={onReact} />))
    act(() => host.querySelector<HTMLButtonElement>('button[aria-pressed="true"]')!.click())
    expect(onReact.mock.calls).toEqual([['m1', '👍']])
    act(() => root.render(<ThreadView messages={messages} />))
    expect(host.querySelector('button')).toBeNull()
    expect(host.querySelector('[role="img"]')!.getAttribute('aria-label')).toBe('👍 2 reactions, you reacted')
  })
})

describe('ThreadView author picture', () => {
  it('gives way to the initial when it does not load', () => {
    ;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true
    const host = document.body.appendChild(document.createElement('div'))
    const root = createRoot(host)
    const author = { id: 'u1', name: 'Ada', avatarUrl: '/gone.png' }
    act(() => root.render(<ThreadView messages={[{ ...message('m1'), author }]} />))
    act(() => void host.querySelector('img')!.dispatchEvent(new Event('error')))
    expect(host.querySelector('img')).toBeNull()
    expect(host.textContent).toContain('A')
    act(() => root.unmount())
    host.remove()
  })
})
