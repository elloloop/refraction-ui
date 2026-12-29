// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import type { AuthAdapter, User } from '@refraction-ui/auth'
import { AuthProvider } from '../src/auth-provider.js'
import { AuthGuard } from '../src/auth-guard.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const user: User = { uid: '1', email: null, displayName: null, photoURL: null, roles: [] }
const replace = vi.fn()

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  vi.stubGlobal('location', { href: 'https://app.test/private', replace })
  replace.mockClear()
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.unstubAllGlobals()
})

const adapter = (signedIn: User | null) =>
  ({
    onAuthStateChange: (callback: (next: User | null) => void) => {
      callback(signedIn)
      return () => {}
    },
  }) as unknown as AuthAdapter

const show = (signedIn: User | null, redirectTo: string) =>
  act(() =>
    root.render(
      <React.StrictMode>
        <AuthProvider adapter={adapter(signedIn)}>
          <AuthGuard redirectTo={redirectTo}>secret</AuthGuard>
        </AuthProvider>
      </React.StrictMode>,
    ),
  )

describe('AuthGuard redirectTo', () => {
  it('goes there when nobody is signed in', () => {
    show(null, '/login')
    expect(replace).toHaveBeenCalledWith('/login')
  })

  it('stays for a signed in user', () => {
    show(user, '/login')
    expect(container.textContent).toBe('secret')
    expect(replace).not.toHaveBeenCalled()
  })

  it('does not load the page it is on again', () => {
    show(null, '/private')
    expect(replace).not.toHaveBeenCalled()
  })
})
