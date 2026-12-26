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

  it('does nothing without a listener', () => {
    act(() => root.render(<ThreadView messages={[message('m1')]} />))
    expect(() => act(() => host.querySelector('button')!.click())).not.toThrow()
  })
})
