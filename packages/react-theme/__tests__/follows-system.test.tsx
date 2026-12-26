// @vitest-environment jsdom
import { afterEach, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot } from 'react-dom/client'
import { ThemeProvider, useTheme } from '../src/index.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

afterEach(() => vi.unstubAllGlobals())

it('follows the system in strict mode, where React mounts it twice', () => {
  localStorage.clear()
  const heard = new Set<(event: { matches: boolean }) => void>()
  vi.stubGlobal('matchMedia', () => ({
    matches: false,
    addEventListener: (_: string, listener: (event: { matches: boolean }) => void) => heard.add(listener),
    removeEventListener: (_: string, listener: (event: { matches: boolean }) => void) => heard.delete(listener),
  }))
  const Resolved = () => <p>{useTheme().resolved}</p>
  const container = document.createElement('div')
  const root = createRoot(container)
  act(() =>
    root.render(
      <React.StrictMode>
        <ThemeProvider>
          <Resolved />
        </ThemeProvider>
      </React.StrictMode>,
    ),
  )
  expect(container.textContent).toBe('light')
  act(() => heard.forEach((listener) => listener({ matches: true })))
  expect(container.textContent).toBe('dark')
  expect(document.documentElement.classList.contains('dark')).toBe(true)
  act(() => root.unmount())
  expect(heard.size).toBe(0)
})
