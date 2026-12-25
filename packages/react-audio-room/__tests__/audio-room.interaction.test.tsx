// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { AudioRoom } from '../src/audio-room.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
  vi.restoreAllMocks()
})

const render = (avatarUrl: string) =>
  act(() => root.render(<AudioRoom participants={[{ id: '1', name: 'Ada Lovelace', avatarUrl }]} />))

describe('a picture in AudioRoom', () => {
  it('leaves only the initials when it fails, until there is another', () => {
    render('/ada.png')
    act(() => void host.querySelector('img')!.dispatchEvent(new Event('error')))
    expect(host.querySelector('img')).toBeNull()
    expect(host.querySelector('[role="img"]')!.textContent).toBe('AL')
    render('/ada-2.png')
    expect(host.querySelector('img')!.getAttribute('src')).toBe('/ada-2.png')
  })

  it('may have failed before the page was hydrated', () => {
    vi.spyOn(HTMLImageElement.prototype, 'complete', 'get').mockReturnValue(true)
    vi.spyOn(HTMLImageElement.prototype, 'naturalWidth', 'get').mockReturnValue(0)
    render('/ada.png')
    expect(host.querySelector('img')).toBeNull()
  })
})
