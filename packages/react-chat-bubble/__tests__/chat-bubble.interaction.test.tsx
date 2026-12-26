// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { ChatBubble, type ChatAttachment } from '../src/index.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.append(container)
  root = createRoot(container)
})
afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const show = (ui: React.ReactElement) => act(() => root.render(ui))
const picture: ChatAttachment = { id: 'a', name: 'a.png', url: 'https://example.com/a.png', type: 'image/png' }

describe('ChatBubble', () => {
  it('lets the app open an attachment in place of the new tab', () => {
    const onAttachmentClick = vi.fn((_: ChatAttachment, event: React.MouseEvent) => event.preventDefault())
    show(<ChatBubble attachments={[picture]} onAttachmentClick={onAttachmentClick} />)
    const event = new MouseEvent('click', { bubbles: true, cancelable: true })
    act(() => {
      container.querySelector('a')!.dispatchEvent(event)
    })
    expect(onAttachmentClick).toHaveBeenCalledWith(picture, expect.anything())
    expect(event.defaultPrevented).toBe(true)
  })

  it('has a button where only the app can open an attachment', () => {
    const onAttachmentClick = vi.fn()
    const unsent = { ...picture, url: '' }
    show(<ChatBubble attachments={[unsent]} onAttachmentClick={onAttachmentClick} />)
    act(() => container.querySelector('button')!.click())
    expect(onAttachmentClick).toHaveBeenCalledWith(unsent, expect.anything())
  })

  it('holds the place of a picture until it is there', () => {
    show(<ChatBubble attachments={[picture]} />)
    expect(container.querySelector('svg')).not.toBeNull()
    act(() => {
      container.querySelector('img')!.dispatchEvent(new Event('load'))
    })
    expect(container.querySelector('svg')).toBeNull()
  })

  it('names a picture that does not come, and tries again at a new address', () => {
    show(<ChatBubble attachments={[picture]} />)
    act(() => {
      container.querySelector('img')!.dispatchEvent(new Event('error'))
    })
    expect(container.querySelector('img')).toBeNull()
    expect(container.querySelector('[role="img"]')!.getAttribute('aria-label')).toBe('a.png')
    show(<ChatBubble attachments={[{ ...picture, url: 'https://example.com/b.png' }]} />)
    expect(container.querySelector('img')!.getAttribute('src')).toBe('https://example.com/b.png')
  })

  it('hands its element and attributes to the app', () => {
    const ref = React.createRef<HTMLDivElement>()
    show(<ChatBubble ref={ref} text="Hello" id="m1" className="mb-6" />)
    expect(ref.current).toBe(container.firstElementChild)
    expect(ref.current!.id).toBe('m1')
    expect(ref.current!.classList.contains('mb-6')).toBe(true)
  })
})
