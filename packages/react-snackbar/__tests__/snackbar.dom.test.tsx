// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Snackbar, type SnackbarProps } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  vi.useFakeTimers()
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
})

const draw = (props: Partial<SnackbarProps> & Pick<SnackbarProps, 'onClose'>) => act(() => root.render(<Snackbar open message="Message sent" {...props} />))
const bar = () => document.body.querySelector<HTMLDivElement>('[role="status"]')
const button = (name: string) => [...document.body.querySelectorAll('button')].find((candidate) => (candidate.getAttribute('aria-label') ?? candidate.textContent) === name)!
const wait = (ms: number) => act(() => vi.advanceTimersByTime(ms))

describe('Snackbar', () => {
  it('announces its message politely, outside the place it was drawn from', () => {
    draw({ onClose: () => {} })
    expect(bar()!.getAttribute('aria-live')).toBe('polite')
    expect(bar()!.textContent).toContain('Message sent')
    expect(container.contains(bar())).toBe(false)
    expect(bar()!.parentElement).toBe(document.body)
  })

  it('shows nothing while closed', () => {
    act(() => root.render(<Snackbar open={false} message="Message sent" onClose={() => {}} />))
    expect(bar()).toBeNull()
  })

  it('closes by itself when its time runs out', () => {
    const onClose = vi.fn()
    draw({ onClose, duration: 1000 })
    wait(999)
    expect(onClose).not.toHaveBeenCalled()
    wait(1)
    expect(onClose).toHaveBeenCalledWith('timeout')
  })

  it('waits while it is pointed at or has focus inside it', () => {
    const onClose = vi.fn()
    const onMouseEnter = vi.fn()
    const onMouseLeave = vi.fn()
    const onFocus = vi.fn()
    const onBlur = vi.fn()
    draw({ onClose, duration: 1000, onMouseEnter, onMouseLeave, onFocus, onBlur, actionLabel: 'Undo', onAction: () => {} })
    act(() => bar()!.dispatchEvent(new MouseEvent('mouseover', { bubbles: true })))
    wait(5000)
    expect(onMouseEnter).toHaveBeenCalled()
    expect(onClose).not.toHaveBeenCalled()
    act(() => bar()!.dispatchEvent(new MouseEvent('mouseout', { bubbles: true })))
    expect(onMouseLeave).toHaveBeenCalled()
    act(() => button('Undo').focus())
    expect(onFocus).toHaveBeenCalled()
    wait(5000)
    expect(onClose).not.toHaveBeenCalled()
    // Focus moving between its own buttons is still inside it.
    act(() => button('Dismiss').focus())
    wait(5000)
    expect(onClose).not.toHaveBeenCalled()
    act(() => button('Dismiss').blur())
    expect(onBlur).toHaveBeenCalled()
    wait(1000)
    expect(onClose).toHaveBeenCalledWith('timeout')
  })

  it('takes its action and closes with that reason, once', () => {
    const onClose = vi.fn()
    const onAction = vi.fn()
    draw({ onClose, onAction, actionLabel: 'Undo', duration: 1000 })
    act(() => button('Undo').click())
    wait(5000)
    expect(onAction).toHaveBeenCalledTimes(1)
    expect(onClose.mock.calls).toEqual([['action']])
  })

  it('has no action without both a label and a handler, and is dismissed by its button', () => {
    const onClose = vi.fn()
    draw({ onClose, actionLabel: 'Undo', dismissLabel: 'Close' })
    expect(button('Undo')).toBeUndefined()
    act(() => button('Close').click())
    expect(onClose.mock.calls).toEqual([['dismiss']])
  })

  it('is dismissed with Escape from inside it, and leaves the key to its caller first', () => {
    const onClose = vi.fn()
    const outside = vi.fn()
    document.addEventListener('keydown', outside)
    const press = () => act(() => void button('Dismiss').dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true })))

    draw({ onClose, onKeyDown: (event) => event.preventDefault() })
    press()
    expect(onClose).not.toHaveBeenCalled()

    draw({ onClose })
    press()
    expect(onClose).toHaveBeenCalledTimes(1)
    expect(onClose).toHaveBeenCalledWith('dismiss')
    // A dialog behind the bar stays open.
    expect(outside).toHaveBeenCalledTimes(1)
    document.removeEventListener('keydown', outside)
  })

  it('stays until it is acted on when its duration is 0', () => {
    const onClose = vi.fn()
    draw({ onClose, duration: 0 })
    wait(600_000)
    expect(onClose).not.toHaveBeenCalled()
  })

  it('starts its time again for a new message', () => {
    const onClose = vi.fn()
    draw({ onClose, duration: 1000 })
    wait(900)
    draw({ onClose, duration: 1000, message: 'Message archived' })
    wait(900)
    expect(onClose).not.toHaveBeenCalled()
    wait(100)
    expect(onClose).toHaveBeenCalledTimes(1)
  })

  it('draws into the container it is given, with its class and ref', () => {
    const host = document.createElement('section')
    document.body.appendChild(host)
    const ref = React.createRef<HTMLDivElement>()
    act(() => root.render(<Snackbar ref={ref} open message="Saved" onClose={() => {}} container={host} className="mb-8" />))
    expect(host.contains(ref.current)).toBe(true)
    expect(ref.current!.className).toContain('mb-8')
    expect(ref.current!.className).toContain('bg-[var(--rfr-snackbar-bg,')
    host.remove()
  })
})

describe('Snackbar held twice', () => {
  const pointer = (type: 'mouseover' | 'mouseout') => act(() => bar()!.dispatchEvent(new MouseEvent(type, { bubbles: true })))

  it('waits while focus is inside it, though the pointer leaves', () => {
    const onClose = vi.fn()
    draw({ onClose, duration: 1000 })
    act(() => button('Dismiss').focus())
    pointer('mouseover')
    pointer('mouseout')
    wait(5000)
    expect(onClose).not.toHaveBeenCalled()
  })

  it('still waits under the pointer when its message changes', () => {
    const onClose = vi.fn()
    draw({ onClose, duration: 1000 })
    pointer('mouseover')
    draw({ onClose, duration: 1000, message: 'Sent again' })
    wait(5000)
    expect(onClose).not.toHaveBeenCalled()
    pointer('mouseout')
    wait(1000)
    expect(onClose).toHaveBeenCalledWith('timeout')
  })

  it('runs on when the new message takes away the button that had the focus', () => {
    const onClose = vi.fn()
    draw({ onClose, duration: 1000, actionLabel: 'Undo', onAction: () => {} })
    act(() => button('Undo').focus())
    draw({ onClose, duration: 1000, message: 'Sent again' })
    wait(1000)
    expect(onClose).toHaveBeenCalledWith('timeout')
  })
})
