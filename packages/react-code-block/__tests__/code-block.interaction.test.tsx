// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { CodeBlock } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root
const writeText = vi.fn(async (_text: string) => {})

beforeEach(() => {
  vi.useFakeTimers()
  writeText.mockClear()
  Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText } })
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
})

const button = () => container.querySelector('button')!
const press = () => act(async () => button().click())
const pass = (time: number) => act(() => vi.advanceTimersByTime(time))

describe('the copy button', () => {
  it('copies the code, says so, and is ready again', async () => {
    act(() => root.render(<CodeBlock code={'let x = 1\n'} language="js" />))
    await press()
    expect(writeText).toHaveBeenCalledWith('let x = 1\n')
    expect(button().textContent).toBe('Copied')
    expect(button().hasAttribute('data-copied')).toBe(true)
    expect(button().querySelector('[aria-live="polite"]')?.textContent).toBe('Copied')

    pass(1500)
    await press()
    pass(1500)
    expect(button().textContent).toBe('Copied')
    pass(500)
    expect(button().textContent).toBe('Copy')
    expect(button().hasAttribute('data-copied')).toBe(false)
  })

  it('does not say that it copied what the browser refused', async () => {
    writeText.mockRejectedValueOnce(new Error('refused'))
    act(() => root.render(<CodeBlock code="x" />))
    await press()
    expect(button().textContent).toBe('Copy')
  })
})
