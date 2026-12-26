// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { AppShell, useAppShell } from '../src/app-shell.js'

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

  it('gives the drawer the focus, so that the next Tab goes to what is in it', async () => {
    await open()
    expect(document.activeElement).toBe(document.querySelector('aside'))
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

describe('AppShell with a second sidebar on a phone (jsdom)', () => {
  const RightToggle = () => {
    const { api } = useAppShell()
    return <button onClick={api.toggleRightSidebar}>Details</button>
  }

  it('opens it as a drawer, and the overlay closes it', async () => {
    const onRightSidebarOpenChange = vi.fn()
    const host = document.body.appendChild(document.createElement('div'))
    root = createRoot(host)
    await act(async () => {
      root!.render(
        <AppShell onRightSidebarOpenChange={onRightSidebarOpenChange}>
          <AppShell.Main>
            <AppShell.Header><RightToggle /></AppShell.Header>
            <AppShell.Body>
              <AppShell.Content>Page</AppShell.Content>
              <AppShell.RightSidebar aria-label="Details">Customer</AppShell.RightSidebar>
            </AppShell.Body>
          </AppShell.Main>
          <AppShell.Overlay />
        </AppShell>,
      )
    })
    const drawer = document.querySelector('[data-shell-right-sidebar]')!
    const toggle = document.querySelector('button')!
    expect(drawer.getAttribute('aria-label')).toBe('Details')
    expect(drawer.classList).toContain('invisible')
    toggle.focus()
    await act(async () => toggle.click())
    expect(drawer.classList).not.toContain('invisible')
    expect(document.activeElement).toBe(drawer)
    await act(async () => document.querySelector<HTMLElement>('[data-shell-overlay]')!.click())
    expect(drawer.classList).toContain('invisible')
    expect(document.activeElement).toBe(toggle)
    expect(onRightSidebarOpenChange.mock.calls).toEqual([[true], [false]])
  })
})

describe('AppShell whose state the app keeps (jsdom)', () => {
  const show = async (shell: React.ReactElement) => {
    if (!root) root = createRoot(document.body.appendChild(document.createElement('div')))
    await act(async () => root!.render(shell))
  }

  it('asks to open, and opens when it is told', async () => {
    const onSidebarOpenChange = vi.fn()
    const shell = (open: boolean) => (
      <AppShell sidebarOpen={open} onSidebarOpenChange={onSidebarOpenChange}>
        <AppShell.Sidebar>Orders</AppShell.Sidebar>
        <AppShell.Header toggleLabel="Menu">Title</AppShell.Header>
      </AppShell>
    )
    await show(shell(false))
    const drawer = document.querySelector('aside')!
    await act(async () => document.querySelector<HTMLElement>('button[aria-label="Menu"]')!.click())
    expect(onSidebarOpenChange.mock.calls).toEqual([[true]])
    expect(drawer.hasAttribute('data-open')).toBe(false)
    await show(shell(true))
    expect(drawer.hasAttribute('data-open')).toBe(true)
    await show(shell(false))
    expect(drawer.hasAttribute('data-open')).toBe(false)
    expect(onSidebarOpenChange).toHaveBeenCalledTimes(1)
  })

  it('collapses the sidebar beside the page when it is told', async () => {
    vi.stubGlobal('innerWidth', 1280)
    const onSidebarCollapsedChange = vi.fn()
    const Toggle = () => {
      const { api } = useAppShell()
      return <button onClick={api.toggleSidebar}>Sidebar</button>
    }
    const shell = (collapsed: boolean) => (
      <AppShell sidebarCollapsed={collapsed} onSidebarCollapsedChange={onSidebarCollapsedChange}>
        <AppShell.Sidebar><Toggle /></AppShell.Sidebar>
      </AppShell>
    )
    await show(shell(true))
    const width = () => document.querySelector<HTMLElement>('[data-shell]')!.style.getPropertyValue('--shell-sidebar-width')
    expect(width()).toBe('4rem')
    await act(async () => document.querySelector('button')!.click())
    expect(onSidebarCollapsedChange.mock.calls).toEqual([[false]])
    expect(width()).toBe('4rem')
    await show(shell(false))
    expect(width()).toBe('16rem')
  })
})
