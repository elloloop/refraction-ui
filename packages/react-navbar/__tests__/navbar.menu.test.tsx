// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { navbarLinksCompactVariants, navbarLinksOpenClass } from '@refraction-ui/navbar'
import { Navbar, type NavbarProps } from '../src/navbar.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const links = [
  { label: 'Trips', href: '/trips' },
  { label: 'Guides', href: '/guides' },
]

let root: Root | undefined

async function show(props: NavbarProps = {}) {
  const host = document.body.appendChild(document.createElement('div'))
  await act(async () => {
    root = createRoot(host)
    root.render(<Navbar links={links} {...props} />)
  })
  // The browser of these tests cannot leave the page.
  host.addEventListener('click', (event) => event.preventDefault())
}

afterEach(async () => {
  await act(async () => root?.unmount())
  root = undefined
  document.body.replaceChildren()
})

const button = () => document.querySelector<HTMLButtonElement>('nav > button')
const list = () => document.querySelector('ul')!
const send = (el: Element, event: Event) =>
  act(async () => {
    el.dispatchEvent(event)
  })
const press = (el: Element) => send(el, new MouseEvent('click', { bubbles: true, cancelable: true }))
/** Drawn below the bar on a phone, and said to be so. */
const isOpen = () => {
  const says = button()!.getAttribute('aria-expanded') === 'true'
  expect(navbarLinksOpenClass.split(' ').every((name) => list().classList.contains(name))).toBe(says)
  return says
}

describe('Navbar menu', () => {
  it('has a named button for the links, just before them', async () => {
    await show()
    expect(button()!.getAttribute('aria-label')).toBe('Menu')
    expect(button()!.getAttribute('aria-controls')).toBe(list().id)
    expect(button()!.nextElementSibling).toBe(list())
    expect(isOpen()).toBe(false)
    await press(button()!)
    expect(isOpen()).toBe(true)
    await press(button()!)
    expect(isOpen()).toBe(false)
  })

  it('closes with Escape and gives the focus back', async () => {
    await show()
    await press(button()!)
    const link = document.querySelector<HTMLElement>('a')!
    link.focus()
    await send(link, new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }))
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(button())
  })

  it('closes when a link is chosen and on a press beside it, not on one inside', async () => {
    await show({ logo: <b>Logo</b> })
    await press(button()!)
    await press(document.querySelector('a span')!)
    expect(isOpen()).toBe(false)
    await press(button()!)
    await send(document.querySelector('b')!, new Event('pointerdown', { bubbles: true }))
    expect(isOpen()).toBe(true)
    await send(document.body, new Event('pointerdown', { bubbles: true }))
    expect(isOpen()).toBe(false)
  })

  it('is there only for links, can be named, and can be left out', async () => {
    await show({ links: [] })
    expect(button()).toBeNull()
    await act(async () => root!.render(<Navbar links={links} hideMenu />))
    expect(button()).toBeNull()
    await act(async () => root!.render(<Navbar links={links} menuLabel="Menü" />))
    expect(button()!.getAttribute('aria-label')).toBe('Menü')
  })
})

describe('Navbar forceMobileLayout', () => {
  it('has the menu in every window', async () => {
    await show({ forceMobileLayout: true })
    expect(button()!.className).not.toContain('md:hidden')
    expect(list().className).toBe(navbarLinksCompactVariants({ open: 'false' }))
    await press(button()!)
    expect(button()!.getAttribute('aria-expanded')).toBe('true')
    expect(list().className).toBe(navbarLinksCompactVariants({ open: 'true' }))
  })
})

describe('Navbar renderLink', () => {
  it('draws the link of a router with everything a link has', async () => {
    const renderLink = vi.fn(({ href, ...props }: React.ComponentPropsWithoutRef<'a'> & { href: string }) => (
      <a data-router="" href={`/en${href}`} {...props} />
    ))
    await show({ renderLink, currentPath: '/guides' })
    const drawn = [...document.querySelectorAll('a')]
    expect(drawn.map((link) => link.getAttribute('href'))).toEqual(['/en/trips', '/en/guides'])
    expect(drawn.every((link) => link.hasAttribute('data-router') && link.className !== '')).toBe(true)
    expect(drawn.map((link) => link.textContent)).toEqual(['Trips', 'Guides'])
    expect(drawn.map((link) => link.getAttribute('aria-current'))).toEqual([null, 'page'])
  })
})

describe('Navbar by the width of the window', () => {
  /** A window that starts narrow and can be widened. */
  function narrowWindow() {
    let wide = false
    const listeners = new Set<() => void>()
    vi.stubGlobal('matchMedia', () => ({
      get matches() {
        return wide
      },
      addEventListener: (_: string, listener: () => void) => listeners.add(listener),
      removeEventListener: (_: string, listener: () => void) => listeners.delete(listener),
    }))
    return () =>
      act(async () => {
        wide = true
        listeners.forEach((listener) => listener())
      })
  }

  afterEach(() => vi.unstubAllGlobals())

  it('takes the actions before the menu button on a phone, as they are drawn', async () => {
    const widen = narrowWindow()
    await show({ actions: <a href="/in">Sign in</a> })
    const action = document.querySelector('a[href="/in"]')!
    expect(action.compareDocumentPosition(button()!)).toBe(Node.DOCUMENT_POSITION_FOLLOWING)
    await widen()
    expect(list().compareDocumentPosition(document.querySelector('a[href="/in"]')!)).toBe(
      Node.DOCUMENT_POSITION_FOLLOWING,
    )
  })

  it('closes the menu when the window has room for the links', async () => {
    const widen = narrowWindow()
    await show()
    await press(button()!)
    expect(isOpen()).toBe(true)
    await widen()
    expect(isOpen()).toBe(false)
  })

  it('draws both of two links that lead to one place, and cuts a long logo', async () => {
    const error = vi.spyOn(console, 'error')
    await show({
      links: [
        { label: 'One', href: '/same' },
        { label: 'Two', href: '/same' },
      ],
      logo: 'A very long name',
    })
    expect(list().querySelectorAll('a')).toHaveLength(2)
    expect(error).not.toHaveBeenCalled()
    expect(document.querySelector('nav > div')!.className).toContain('truncate')
    error.mockRestore()
  })
})
