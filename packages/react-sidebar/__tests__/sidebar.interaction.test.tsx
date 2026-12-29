// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Sidebar } from '../src/sidebar.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const sections = [
  {
    title: 'Main',
    items: [
      { label: 'Dashboard', href: '/dashboard', icon: 'D' },
      { label: 'Settings', href: '/settings' },
    ],
  },
  {
    title: 'Help',
    items: [{ label: 'Docs', href: '/docs' }],
  },
]

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => {
    root.unmount()
  })
  container.remove()
})

function render(ui: React.ReactElement) {
  act(() => {
    root.render(ui)
  })
}

function aside(): HTMLElement {
  const el = container.querySelector('aside')
  if (!el) throw new Error('sidebar not rendered')
  return el
}

function activeLinks(): HTMLAnchorElement[] {
  return Array.from(container.querySelectorAll<HTMLAnchorElement>('a[aria-current="page"]'))
}

describe('Sidebar interaction – collapse toggle', () => {
  it('switches between expanded and collapsed layouts', () => {
    render(React.createElement(Sidebar, { sections, collapsed: false }))

    expect(aside().className).toContain('w-[var(--rfr-sidebar-width,16rem)]')
    expect(container.textContent).toContain('Dashboard')
    expect(container.textContent).toContain('Main')

    // Collapsed is controlled — the consumer flips the prop.
    act(() => {
      root.render(React.createElement(Sidebar, { sections, collapsed: true }))
    })

    expect(aside().className).toContain('w-[var(--rfr-sidebar-width-collapsed,4rem)]')
    expect(container.textContent).not.toContain('Dashboard')
    expect(container.textContent).not.toContain('Main')
    // Icons stay visible while collapsed.
    expect(container.textContent).toContain('D')

    act(() => {
      root.render(React.createElement(Sidebar, { sections, collapsed: false }))
    })

    expect(aside().className).toContain('w-[var(--rfr-sidebar-width,16rem)]')
    expect(container.textContent).toContain('Dashboard')
  })
})

describe('Sidebar interaction – active item', () => {
  it('moves aria-current when the path changes', () => {
    render(
      React.createElement(Sidebar, { sections, currentPath: '/dashboard' }),
    )

    expect(activeLinks()).toHaveLength(1)
    expect(activeLinks()[0].getAttribute('href')).toBe('/dashboard')

    act(() => {
      root.render(
        React.createElement(Sidebar, { sections, currentPath: '/settings' }),
      )
    })

    expect(activeLinks()).toHaveLength(1)
    expect(activeLinks()[0].getAttribute('href')).toBe('/settings')
  })
})

describe('Sidebar interaction – keyboard navigation', () => {
  it('exposes a navigation landmark', () => {
    render(React.createElement(Sidebar, { sections }))

    const nav = container.querySelector('[role="navigation"]')
    expect(nav).toBeTruthy()
    expect(nav!.getAttribute('aria-label')).toBe('Sidebar')
  })

  it('renders every item as a focusable link in document order', () => {
    render(React.createElement(Sidebar, { sections }))

    const links = Array.from(container.querySelectorAll<HTMLAnchorElement>('a'))
    expect(links.map((link) => link.getAttribute('href'))).toEqual([
      '/dashboard',
      '/settings',
      '/docs',
    ])

    // Native anchors with href are keyboard-focusable (Tab navigation).
    for (const link of links) {
      act(() => {
        link.focus()
      })
      expect(document.activeElement).toBe(link)
    }
  })
})

describe('Sidebar interaction – mobile behavior', () => {
  it('keeps the hidden-until-md classes in the DOM', () => {
    render(React.createElement(Sidebar, { sections }))

    expect(aside().className).toContain('hidden')
    expect(aside().className).toContain('md:flex')
  })
})

describe('Sidebar interaction – the children of an item', () => {
  const nested = [
    {
      items: [
        {
          label: 'Projects',
          href: '/projects',
          icon: 'P',
          children: [
            { label: 'Archive', href: '/projects/archive' },
            { label: 'Templates', href: '/templates' },
          ],
        },
        { label: 'People', href: '/people', icon: 'M' },
      ],
    },
  ]
  const button = () => container.querySelector<HTMLButtonElement>('button')!
  const list = () => document.getElementById(button().getAttribute('aria-controls')!)!
  const at = (currentPath: string) => render(<Sidebar sections={nested} currentPath={currentPath} />)
  const press = () => act(() => button().click())

  it('shows and hides them with a button named after the item', () => {
    at('/people')
    expect(button().getAttribute('aria-label')).toBe('Projects')
    expect(button().getAttribute('aria-expanded')).toBe('false')
    expect(list().hidden).toBe(true)
    press()
    expect(button().getAttribute('aria-expanded')).toBe('true')
    expect(list().hidden).toBe(false)
    expect(Array.from(list().querySelectorAll('a'), (link) => link.getAttribute('href'))).toEqual(['/projects/archive', '/templates'])
    press()
    expect(list().hidden).toBe(true)
  })

  it('shows them when the page is among them, and marks the child and not the item', () => {
    at('/people')
    at('/templates')
    expect(list().hidden).toBe(false)
    expect(activeLinks().map((link) => link.getAttribute('href'))).toEqual(['/templates'])
    press()
    at('/projects/archive')
    // The reader hid them, and is still there.
    expect(list().hidden).toBe(true)
    at('/projects')
    expect(activeLinks().map((link) => link.getAttribute('href'))).toEqual(['/projects'])
  })

  it('has one icon for the item and its children while collapsed', () => {
    render(<Sidebar sections={nested} currentPath="/templates" collapsed />)
    expect(container.querySelector('button')).toBeNull()
    expect(container.querySelectorAll('a')).toHaveLength(2)
    expect(activeLinks().map((link) => link.getAttribute('aria-label'))).toEqual(['Projects'])
  })

  it('draws the links of a router with everything a link has', () => {
    render(
      <Sidebar
        sections={nested}
        currentPath="/people"
        renderLink={({ href, ...props }) => <a data-router="" href={`/en${href}`} {...props} />}
      />,
    )
    const links = Array.from(container.querySelectorAll('a'))
    expect(links.map((link) => link.getAttribute('href'))).toEqual(['/en/projects', '/en/projects/archive', '/en/templates', '/en/people'])
    expect(links.every((link) => link.hasAttribute('data-router') && link.className !== '')).toBe(true)
    expect(activeLinks().map((link) => link.textContent)).toEqual(['MPeople'])
  })
})

describe('Sidebar entries', () => {
  it('shows the label of a collapsed entry in a tooltip on keyboard focus', () => {
    render(React.createElement(Sidebar, { sections, collapsed: true }))
    const link = container.querySelector<HTMLAnchorElement>('a[href="/dashboard"]')!
    expect(link.getAttribute('aria-label')).toBe('Dashboard')
    expect(link.hasAttribute('title')).toBe(false)
    expect(document.querySelector('[data-slot="tooltip"]')).toBeNull()
    vi.useFakeTimers()
    // jsdom does not know that a focus from the keyboard shows its ring.
    const matches = link.matches.bind(link)
    link.matches = (selector: string) => selector === ':focus-visible' || matches(selector)
    act(() => {
      link.focus()
    })
    act(() => {
      vi.runAllTimers()
    })
    expect(document.querySelector('[data-slot="tooltip"]')?.textContent).toBe('Dashboard')
    // The name is said once: the tooltip does not describe the link with it again.
    expect(link.hasAttribute('aria-describedby')).toBe(false)
    vi.useRealTimers()
  })

  it('keeps entries with one address apart', () => {
    const errors: unknown[] = []
    const original = console.error
    console.error = (...args: unknown[]) => errors.push(args)
    render(
      React.createElement(Sidebar, {
        sections: [{ items: [{ label: 'Home', href: '/' }, { label: 'Start', href: '/' }] }],
      }),
    )
    console.error = original
    expect(errors).toEqual([])
    expect(container.querySelectorAll('a')).toHaveLength(2)
  })
})
