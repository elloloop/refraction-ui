// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { AppShell } from '../src/app-shell.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

// A phone-width viewport, below the default 768px mobile breakpoint, so the
// header renders its sidebar toggle.
const MOBILE_WIDTH = 375

let root: Root | undefined

beforeEach(() => {
  vi.stubGlobal('innerWidth', MOBILE_WIDTH)
  vi.stubGlobal('matchMedia', (query: string) => ({
    matches: false,
    media: query,
    addEventListener: () => {},
    removeEventListener: () => {},
  }))
})

afterEach(async () => {
  if (root) await act(async () => { root!.unmount() })
  root = undefined
  document.body.replaceChildren()
  vi.unstubAllGlobals()
})

describe('AppShell sidebar toggle focus (jsdom)', () => {
  it('is keyboard focusable and carries a focus ring', async () => {
    const host = document.createElement('div')
    document.body.appendChild(host)
    root = createRoot(host)
    await act(async () => {
      root!.render(
        <AppShell>
          <AppShell.Sidebar>Orders</AppShell.Sidebar>
          <AppShell.Main>
            <AppShell.Header>Title</AppShell.Header>
          </AppShell.Main>
        </AppShell>,
      )
    })

    const toggle = document.querySelector<HTMLButtonElement>('button[aria-label="Toggle sidebar"]')
    expect(toggle).not.toBeNull()
    expect(toggle!.className.split(/\s+/)).toEqual(
      expect.arrayContaining(['focus-visible:[outline:2px_solid_var(--rfr-app-shell-ring,hsl(var(--ring)))]']),
    )
    toggle!.focus()
    expect(document.activeElement).toBe(toggle)
  })
})

describe('AppShell drawer on a phone (jsdom)', () => {
  const toggle = () => document.querySelector<HTMLButtonElement>('button[aria-label="Toggle sidebar"]')!
  const isOpen = () => document.querySelector('aside')!.hasAttribute('data-open')
  const press = (element: Element, init: KeyboardEventInit) =>
    act(async () => {
      element.dispatchEvent(new KeyboardEvent('keydown', { bubbles: true, cancelable: true, ...init }))
    })
  const open = async () => {
    toggle().focus()
    await act(async () => toggle().click())
    expect(isOpen()).toBe(true)
  }

  beforeEach(async () => {
    const host = document.body.appendChild(document.createElement('div'))
    root = createRoot(host)
    await act(async () => {
      root!.render(
        <AppShell>
          <AppShell.Sidebar><a href="#orders">Orders</a></AppShell.Sidebar>
          <AppShell.Main>
            <AppShell.Header>Title</AppShell.Header>
            <AppShell.Content><input aria-label="Search" /></AppShell.Content>
          </AppShell.Main>
        </AppShell>,
      )
    })
  })

  it('closes on Escape and gives the focus back to what opened it', async () => {
    await open()
    const link = document.querySelector<HTMLElement>('aside a')!
    link.focus()
    await press(link, { key: 'Escape', isComposing: true })
    expect(isOpen()).toBe(true)
    await press(link, { key: 'Escape' })
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(toggle())
  })

  it('leaves the focus with what a person moved to, and Escape to a dialog over it', async () => {
    await open()
    const dialog = document.body.appendChild(document.createElement('button'))
    await press(dialog, { key: 'Escape' })
    expect(isOpen()).toBe(true)
    const field = document.querySelector('input')!
    field.focus()
    await press(field, { key: 'Escape' })
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(field)
  })
})

describe('AppShell on a phone (jsdom)', () => {
  const show = async (shell: React.ReactElement) => {
    const host = document.body.appendChild(document.createElement('div'))
    root = createRoot(host)
    await act(async () => root!.render(shell))
  }
  const toggle = () => document.querySelector('button[aria-label="Toggle sidebar"]')

  it('has a button for the drawer only where there is a drawer, and none when it is left out', async () => {
    const shell = (sidebar: boolean, hideToggle?: boolean) => (
      <AppShell>
        {sidebar && <AppShell.Sidebar>Orders</AppShell.Sidebar>}
        <AppShell.Header hideToggle={hideToggle}>Title</AppShell.Header>
      </AppShell>
    )
    await show(shell(false))
    expect(toggle()).toBeNull()
    await act(async () => root!.render(shell(true)))
    expect(toggle()).not.toBeNull()
    await act(async () => root!.render(shell(true, true)))
    expect(toggle()).toBeNull()
    await act(async () => root!.render(shell(false)))
    expect(toggle()).toBeNull()
  })

  it('leaves the landmark to a navigation inside the mobile nav', async () => {
    const shell = (tabs: React.ReactNode) => (
      <AppShell>
        <AppShell.MobileNav>{tabs}</AppShell.MobileNav>
      </AppShell>
    )
    const bar = () => document.querySelector('[data-shell-mobile-nav]')!
    await show(shell(<nav aria-label="Main">Orders</nav>))
    expect(bar().getAttribute('role')).toBe('none')
    expect(bar().hasAttribute('aria-label')).toBe(false)
    await act(async () => root!.render(shell('Orders')))
    expect(bar().getAttribute('role')).toBe('navigation')
    expect(bar().getAttribute('aria-label')).toBe('Mobile navigation')
  })

  it('scrolls at the edge of the shell, with the narrow content inside', async () => {
    await show(
      <AppShell>
        <AppShell.Content maxWidth="6xl" className="space-y-4">Page</AppShell.Content>
      </AppShell>,
    )
    const main = document.querySelector('main')!
    expect(main.className).toContain('overflow-y-auto')
    expect(main.className).not.toContain('max-w-')
    expect(main.firstElementChild!.classList).toContain('max-w-6xl')
    expect(main.firstElementChild!.classList).toContain('space-y-4')
  })

  it('ends the content above its mobile nav, and hides the closed drawer', async () => {
    const host = document.body.appendChild(document.createElement('div'))
    root = createRoot(host)
    await act(async () => {
      root!.render(
        <AppShell>
          <AppShell.Sidebar>Orders</AppShell.Sidebar>
          <AppShell.Main>
            <AppShell.Content>Page</AppShell.Content>
          </AppShell.Main>
          <AppShell.MobileNav>Tabs</AppShell.MobileNav>
        </AppShell>,
      )
    })
    expect(document.querySelector('[data-shell]')!.className).toContain('has-[[data-shell-mobile-nav]]:[--shell-bottom-inset:')
    expect(document.querySelector('[data-shell-mobile-nav]')!.textContent).toBe('Tabs')
    expect(document.querySelector('main')!.className).toContain('var(--shell-bottom-inset,0px)')
    expect(document.querySelector('aside')!.classList).toContain('invisible')
  })
})
