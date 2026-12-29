// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { InstallPrompt, type InstallPromptProps } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  vi.useFakeTimers()
  const kept = new Map<string, string>()
  vi.stubGlobal('localStorage', {
    getItem: (key: string) => kept.get(key) ?? null,
    setItem: (key: string, value: string) => void kept.set(key, value),
  })
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

const draw = (props: InstallPromptProps = {}) => act(() => root.render(<InstallPrompt {...props} />))
const banner = () => container.querySelector<HTMLDivElement>('[role="region"]')
const button = (name: string) => [...container.querySelectorAll('button')].find((candidate) => candidate.textContent === name)!
const wait = (ms: number) => act(() => vi.advanceTimersByTime(ms))
function offer() {
  const event = Object.assign(new Event('beforeinstallprompt', { cancelable: true }), { prompt: vi.fn() })
  act(() => void window.dispatchEvent(event))
  return event
}

describe('InstallPrompt in a browser', () => {
  it('shows once the browser has offered to install and the delay has passed', () => {
    draw()
    expect(offer().defaultPrevented).toBe(true)
    wait(2999)
    expect(banner()).toBeNull()
    wait(1)
    expect(banner()!.textContent).toContain('Install this app for a better experience')
    expect(banner()!.getAttribute('aria-label')).toBe('Install application')
  })

  it('shows at once when the offer comes after the delay', () => {
    draw({ delay: 100 })
    wait(100)
    expect(banner()).toBeNull()
    offer()
    expect(banner()).not.toBeNull()
  })

  it('comes with the offer itself when there is no delay', () => {
    draw({ delay: 0 })
    expect(banner()).toBeNull()
    offer()
    expect(banner()).not.toBeNull()
  })

  it('does not wait again when it is drawn again', () => {
    draw({ message: 'One' })
    offer()
    wait(2000)
    draw({ message: 'Two' })
    wait(1000)
    expect(banner()!.textContent).toContain('Two')
  })

  it('asks the browser to install, and leaves', () => {
    draw({ delay: 0, installLabel: 'Get the app' })
    const event = offer()
    wait(0)
    act(() => button('Get the app').click())
    expect(event.prompt).toHaveBeenCalledOnce()
    expect(banner()).toBeNull()
  })

  it('says that it was installed or dismissed', () => {
    const onInstall = vi.fn()
    const onDismiss = vi.fn()
    draw({ delay: 0, onInstall, onDismiss })
    offer()
    act(() => button('Install').click())
    expect(onInstall).toHaveBeenCalledOnce()
    expect(onDismiss).not.toHaveBeenCalled()
    offer()
    act(() => button('Dismiss').click())
    expect(onDismiss).toHaveBeenCalledOnce()
    expect(onInstall).toHaveBeenCalledOnce()
  })

  it('leaves when dismissed, and stays away the next time', () => {
    draw({ delay: 0, storageKey: 'my-key', dismissLabel: 'Not now' })
    offer()
    wait(0)
    act(() => button('Not now').click())
    expect(banner()).toBeNull()
    expect(localStorage.getItem('my-key')).toBe('true')

    act(() => root.unmount())
    root = createRoot(container)
    draw({ delay: 0, storageKey: 'my-key' })
    offer()
    wait(0)
    expect(banner()).toBeNull()
  })

  it('gives its banner and its buttons their looks, and takes a class of its own', () => {
    draw({ delay: 0, className: 'my-prompt' })
    offer()
    wait(0)
    expect(banner()!.className).toContain('my-prompt')
    expect(banner()!.className).toContain('bg-[var(--rfr-install-prompt-bg,')
    expect(button('Install').className).toContain('bg-[var(--rfr-button-bg,')
    expect(button('Dismiss').className).toContain('bg-[var(--rfr-button-ghost-bg,')
  })
})
