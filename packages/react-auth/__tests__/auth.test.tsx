import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { AuthProvider, useAuth } from '../src/auth-provider.js'
import { AuthGuard } from '../src/auth-guard.js'

describe('AuthProvider (SSR)', () => {
  it('renders children', () => {
    const html = renderToString(
      React.createElement(AuthProvider, { adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement('div', null, 'App content'),
      ),
    )
    expect(html).toContain('App content')
  })

  it('works with test mode', () => {
    const testUser = {
      uid: 'test',
      email: 'test@test.com',
      displayName: 'Test User',
      photoURL: null,
      roles: ['admin'],
    }
    const html = renderToString(
      React.createElement(AuthProvider, { testMode: true, testUser, adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement('div', null, 'Authenticated'),
      ),
    )
    expect(html).toContain('Authenticated')
  })

  it('starts signed out in test mode without a user or an adapter, and signs one in', async () => {
    let auth: ReturnType<typeof useAuth>
    function Status() {
      auth = useAuth()
      return React.createElement('div', null, auth.isLoading ? 'Loading' : auth.isAuthenticated ? 'In' : 'Out')
    }
    const html = renderToString(<AuthProvider testMode><Status /></AuthProvider>)
    expect(html).toContain('Out')
    expect((await auth!.signIn('ada@example.com', 'secret')).email).toBe('ada@example.com')
    expect(await auth!.getToken()).toBeTruthy()
  })

  it('signs the test user out in test mode without an adapter', async () => {
    const testUser = { uid: 'test', email: null, displayName: 'Ada', photoURL: null, roles: [] }
    let auth: ReturnType<typeof useAuth>
    function Status() {
      auth = useAuth()
      return React.createElement('div', null, auth.user?.displayName)
    }
    const html = renderToString(<AuthProvider testMode testUser={testUser}><Status /></AuthProvider>)
    expect(html).toContain('Ada')
    await expect(auth!.signOut()).resolves.toBeUndefined()
  })
})

describe('AuthGuard (SSR)', () => {
  it('renders children within AuthProvider', () => {
    const testUser = {
      uid: 'test',
      email: 'test@test.com',
      displayName: 'Test User',
      photoURL: null,
      roles: ['admin'],
    }
    const html = renderToString(
      React.createElement(AuthProvider, { testMode: true, testUser, adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement(AuthGuard, null,
          React.createElement('div', null, 'Protected content'),
        ),
      ),
    )
    expect(html).toContain('Protected content')
  })

  it('renders fallback when not authenticated', () => {
    const html = renderToString(
      React.createElement(AuthProvider, { adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement(AuthGuard, {
          fallback: React.createElement('div', null, 'Loading...'),
        },
          React.createElement('div', null, 'Protected'),
        ),
      ),
    )
    // Mock adapter never fires onAuthStateChange, so SSR stays unauthenticated
    // and the guard renders the fallback.
    expect(html).toContain('Loading...')
    expect(html).not.toContain('Protected')
  })
})

describe('AuthGuard with roles (SSR)', () => {
  it('renders children when user has required role', () => {
    const testUser = {
      uid: 'test',
      email: 'test@test.com',
      displayName: 'Test User',
      photoURL: null,
      roles: ['admin'],
    }
    const html = renderToString(
      React.createElement(AuthProvider, { testMode: true, testUser, adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement(AuthGuard, { roles: ['admin'] },
          React.createElement('div', null, 'Admin content'),
        ),
      ),
    )
    expect(html).toContain('Admin content')
  })

  it('renders unauthorized fallback when user lacks required role', () => {
    const testUser = {
      uid: 'test',
      email: 'test@test.com',
      displayName: 'Test User',
      photoURL: null,
      roles: ['student'],
    }
    const html = renderToString(
      React.createElement(AuthProvider, { testMode: true, testUser, adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement(AuthGuard, {
          roles: ['admin'],
          unauthorized: React.createElement('div', null, 'Access denied'),
        },
          React.createElement('div', null, 'Admin content'),
        ),
      ),
    )
    expect(html).toContain('Access denied')
    expect(html).not.toContain('Admin content')
  })

  it('renders children immediately with AuthProvider', () => {
    const html = renderToString(
      React.createElement(AuthProvider, { adapter: { onAuthStateChange: () => () => {} } as any },
        React.createElement('div', null, 'Immediate content'),
      ),
    )
    expect(html).toContain('Immediate content')
  })
})

describe('useAuth outside provider', () => {
  it('throws when used outside AuthProvider', () => {
    function BadComponent() {
      useAuth()
      return React.createElement('div', null, 'Should not render')
    }
    expect(() => {
      renderToString(React.createElement(BadComponent))
    }).toThrow('useAuth must be used within an <AuthProvider>')
  })
})
