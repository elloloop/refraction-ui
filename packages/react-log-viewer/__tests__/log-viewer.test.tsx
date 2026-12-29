// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, hydrateRoot, type Root } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { LogViewer, type LogEntry, type LogViewerProps } from '../src/index.js'

const logs: LogEntry[] = [
  { level: 'debug', message: 'App initialized', timestamp: new Date(2026, 0, 5, 10, 0, 0) },
  { level: 'info', message: 'User logged in', timestamp: new Date(2026, 0, 5, 10, 5, 0), data: { userId: 123 } },
  { level: 'warning', message: 'API rate limit approaching', timestamp: new Date(2026, 0, 5, 10, 15, 0) },
  { level: 'error', message: 'Failed to fetch data', timestamp: new Date(2026, 0, 5, 10, 20, 0), data: { error: 'Timeout' } },
]

describe('LogViewer', () => {
  let container: HTMLElement
  let root: Root | undefined
  const writeText = vi.fn(async (_text: string) => {})

  beforeEach(() => {
    ;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true
    vi.useFakeTimers()
    writeText.mockClear()
    Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText } })
    container = document.body.appendChild(document.createElement('div'))
  })

  afterEach(() => {
    act(() => root?.unmount())
    root = undefined
    container.remove()
    vi.useRealTimers()
    Reflect.deleteProperty(navigator, 'clipboard')
  })

  const show = (props: Partial<LogViewerProps> = {}) => {
    root ??= createRoot(container)
    act(() => root!.render(<LogViewer logs={logs} {...props} />))
  }
  const list = () => container.querySelector('[role=log]')
  const entries = () => [...(list()?.children ?? [])].map(({ textContent }) => textContent)
  const button = (name: string) =>
    [...container.querySelectorAll('button')].find((each) => (each.getAttribute('aria-label') ?? each.textContent) === name)!
  const press = (name: string) => act(async () => button(name).click())

  it('shows the time, the level, the message and the data of each entry', () => {
    show()
    expect(entries()).toEqual([
      '[10:00:00]DEBUGApp initialized',
      '[10:05:00]INFOUser logged in{userId: 123}',
      '[10:15:00]WARNINGAPI rate limit approaching',
      '[10:20:00]ERRORFailed to fetch data{error: Timeout}',
    ])
    // Nothing to scroll to, so no tab stop.
    expect(list()!.hasAttribute('tabindex')).toBe(false)
    expect(list()!.getAttribute('aria-label')).toBe('Log')
  })

  it('is a tab stop while there is something to scroll to', () => {
    // jsdom lays nothing out, and so has no size of its own to stand in for.
    Object.defineProperty(HTMLElement.prototype, 'scrollHeight', { configurable: true, get: () => 500 })
    show()
    expect(list()).toMatchObject({ tabIndex: 0 })
    Reflect.deleteProperty(HTMLElement.prototype, 'scrollHeight')
  })

  it('hides a level and shows it again', async () => {
    show()
    expect(button('Warn').getAttribute('aria-pressed')).toBe('true')
    await press('Warn')
    expect(button('Warn').getAttribute('aria-pressed')).toBe('false')
    expect(entries()).toHaveLength(3)
    expect(container.textContent).not.toContain('API rate limit approaching')
    await press('Warn')
    expect(entries()).toHaveLength(4)
  })

  it('says when there is nothing to list, and has nothing to copy then', async () => {
    show()
    for (const level of ['Debug', 'Info', 'Warn', 'Error']) await press(level)
    expect(list()).toBeNull()
    expect(container.textContent).toContain('No logs to display')
    expect(button('Copy logs').disabled).toBe(true)
  })

  it('copies what is shown, says so, and is ready again', async () => {
    show()
    await press('Debug')
    await press('Copy logs')
    expect(writeText.mock.calls).toEqual([
      [
        '[10:05:00] [INFO] User logged in\n  Data: {userId: 123}\n[10:15:00] [WARNING] API rate limit approaching\n[10:20:00] [ERROR] Failed to fetch data\n  Data: {error: Timeout}\n',
      ],
    ])
    expect(container.querySelector('[role=status]')!.textContent).toBe('Logs copied to clipboard')
    expect(button('Copy logs').hasAttribute('data-copied')).toBe(true)
    act(() => vi.advanceTimersByTime(2000))
    expect(container.querySelector('[role=status]')!.textContent).toBe('')
    expect(button('Copy logs').hasAttribute('data-copied')).toBe(false)
  })

  it('leaves out the filters, the copy button, or both', () => {
    show({ showFilters: false })
    expect([...container.querySelectorAll('button')].map((each) => each.getAttribute('aria-label'))).toEqual(['Copy logs'])
    show({ showCopy: false })
    expect(container.querySelectorAll('button')).toHaveLength(4)
    show({ showFilters: false, showCopy: false })
    expect(container.firstElementChild!.children).toHaveLength(1)
  })

  it('draws the entries your way', async () => {
    show({ renderItem: ({ message }) => <p>{message}!</p> })
    await press('Debug')
    expect(entries()).toEqual(['User logged in!', 'API rate limit approaching!', 'Failed to fetch data!'])
  })

  it('takes a height, a name and attributes', () => {
    show({ height: 300, 'aria-label': 'Log of the server', id: 'server', style: { margin: 4 } })
    const viewer = container.firstElementChild as HTMLElement
    expect(viewer.style.height).toBe('300px')
    expect(viewer.style.margin).toBe('4px')
    expect(viewer.id).toBe('server')
    expect(list()!.getAttribute('aria-label')).toBe('Log of the server')
  })

  it('writes the time of Greenwich on a server and that of the reader in the browser', () => {
    const at = '2026-01-05T10:05:00Z'
    const viewer = <LogViewer logs={[{ level: 'info', message: 'Ready', timestamp: at }]} />
    container.innerHTML = renderToString(viewer)
    expect(entries()).toEqual(['[10:05:00]INFOReady'])
    const failed = vi.fn()
    // A server a day's half away from the reader.
    vi.spyOn(Date.prototype, 'getHours').mockReturnValue(22)
    act(() => void (root = hydrateRoot(container, viewer, { onRecoverableError: failed })))
    expect(entries()).toEqual([expect.stringMatching(/^\[22:/)])
    expect(failed).not.toHaveBeenCalled()
    vi.restoreAllMocks()
  })
})
