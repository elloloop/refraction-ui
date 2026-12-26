// @vitest-environment jsdom
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import type { MessageAttachment } from '@refraction-ui/thread-view'
import { ThreadView, type ThreadViewProps } from '../src/index.js'

const file = (id: string, url: string): MessageAttachment => ({ id, name: `${id}.pdf`, url, type: 'application/pdf' })
const spec = file('spec', 'https://example.com/spec.pdf')

let host: HTMLElement
let root: Root

beforeEach(() => {
  Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})
afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

function show(attachments: MessageAttachment[], props: Partial<ThreadViewProps> = {}) {
  const message = { id: 'm1', author: { id: 'u1', name: 'Ada' }, content: 'Files', timestamp: new Date(2026, 0, 15), attachments }
  act(() => root.render(<ThreadView messages={[message]} {...props} />))
}

/** Clicks and says whether the browser would still follow the link. */
function click(el: Element): boolean {
  const event = new MouseEvent('click', { bubbles: true, cancelable: true })
  let follows = true
  const settle = (e: Event) => {
    follows = !e.defaultPrevented
    // jsdom does not navigate.
    e.preventDefault()
  }
  window.addEventListener('click', settle, { once: true })
  act(() => void el.dispatchEvent(event))
  return follows
}

describe('ThreadView attachments', () => {
  it('links an attachment, in a new tab that cannot reach back', () => {
    show([spec, file('own', '/files/own.pdf')])
    const links = [...host.querySelectorAll('a')]
    expect(links.map((a) => a.getAttribute('href'))).toEqual(['https://example.com/spec.pdf', '/files/own.pdf'])
    for (const link of links) {
      expect(link.target).toBe('_blank')
      expect(link.rel).toContain('noopener')
    }
    expect(links[0].textContent).toBe('spec.pdf(opens in a new tab)')
  })

  it('shows a picture as one, and the size of a file', () => {
    show([
      { ...file('photo', '/files/photo.png'), type: 'image/png' },
      { ...spec, size: 1536 },
    ])
    const image = host.querySelector('a img')!
    expect([image.getAttribute('src'), image.getAttribute('alt')]).toEqual(['/files/photo.png', 'photo.pdf'])
    expect(host.querySelectorAll('a')[1].textContent).toBe('spec.pdf1.5 KB(opens in a new tab)')
  })

  it('shows only the name when the address is not safe to open', () => {
    show([file('bad', 'javascript:alert(1)'), file('data', 'data:text/html,x'), file('none', '')])
    expect(host.querySelector('a')).toBeNull()
    expect(host.innerHTML).not.toContain('javascript:')
    for (const name of ['bad.pdf', 'data.pdf', 'none.pdf']) expect(host.textContent).toContain(name)
  })

  it('follows the link unless the app takes the click over', () => {
    show([spec])
    expect(click(host.querySelector('a')!)).toBe(true)

    const heard = vi.fn()
    show([spec], { onAttachmentClick: heard })
    expect(click(host.querySelector('a')!)).toBe(true)
    expect(heard).toHaveBeenCalledWith(spec, expect.objectContaining({ type: 'click' }))

    show([spec], { onAttachmentClick: (_, event) => event.preventDefault() })
    expect(click(host.querySelector('a')!)).toBe(false)
  })
})
