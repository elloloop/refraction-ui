// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot } from 'react-dom/client'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { Terminal } from '../src/terminal.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

function mount(): HTMLElement {
  const container = document.body.appendChild(document.createElement('div'))
  act(() => createRoot(container).render(<Terminal lines={[{ kind: 'stdout', text: 'a' }]} />))
  return container.querySelector('[role="log"]') as HTMLElement
}

afterEach(() => {
  vi.restoreAllMocks()
  document.body.innerHTML = ''
})

describe('Terminal as a tab stop', () => {
  it('is none while there is nothing to scroll to', () => {
    expect(mount().hasAttribute('tabindex')).toBe(false)
  })

  it('is one while there is more than it shows', () => {
    vi.spyOn(Element.prototype, 'scrollWidth', 'get').mockReturnValue(500)
    expect(mount().getAttribute('tabindex')).toBe('0')
  })

  it('becomes one when a late font makes the lines longer', async () => {
    let ready = () => {}
    Object.defineProperty(document, 'fonts', {
      configurable: true,
      value: { ready: new Promise<void>((resolve) => (ready = resolve)) },
    })
    const width = vi.spyOn(Element.prototype, 'scrollWidth', 'get').mockReturnValue(0)
    const terminal = mount()
    width.mockReturnValue(500)
    await act(async () => ready())
    expect(terminal.getAttribute('tabindex')).toBe('0')
    Reflect.deleteProperty(document, 'fonts')
  })
})
