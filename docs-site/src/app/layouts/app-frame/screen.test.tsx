// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import AppFrameScreen from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let root: Root

async function show(props: React.ComponentProps<typeof AppFrameScreen> = {}, width = 1280) {
  vi.stubGlobal('innerWidth', width)
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => root.render(<AppFrameScreen {...props} />))
}

beforeEach(() => {
  vi.stubGlobal('matchMedia', (query: string) => ({
    matches: false,
    media: query,
    addEventListener: () => {},
    removeEventListener: () => {},
  }))
  // jsdom has no layout, so nothing to scroll to.
  Element.prototype.scrollIntoView ??= () => {}
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  window.history.replaceState(null, '', '/')
  vi.unstubAllGlobals()
})

/** What a control is called: its label, or else its text. */
const nameOf = (element: Element) => (element.getAttribute('aria-label') ?? element.textContent ?? '').trim()

function find(selector: string, name: string, within: ParentNode = document): HTMLElement {
  const found = [...within.querySelectorAll<HTMLElement>(selector)].find((element) => nameOf(element).startsWith(name))
  if (!found) throw new Error(`No ${selector} called "${name}"`)
  return found
}

/** Presses, and lets jsdom follow a link (one task) and tell of the new address (another). */
async function press(element: HTMLElement) {
  await act(async () => {
    element.click()
    for (let task = 0; task < 2; task++) await new Promise((resolve) => setTimeout(resolve))
  })
}

async function type(input: HTMLInputElement, text: string) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(input, text)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

const sidebar = () => document.querySelector('aside')!
const bottomBar = () => document.querySelector('nav[aria-label="Main navigation"]')!
const headings = () => [...document.querySelectorAll('h1')].map((heading) => heading.textContent)
const rows = () => [...document.querySelectorAll('main li [data-slot="list-item-title"]')].map((row) => row.textContent)

describe('App frame', () => {
  it('has one main heading, which names the area', async () => {
    await show()
    expect(headings()).toEqual(['Jobs'])
    expect(rows()).toContain('Boiler service')
  })

  it('switches the area from the sidebar and marks it as current', async () => {
    await show()
    await press(find('a', 'Customers', sidebar()))
    expect(headings()).toEqual(['Customers'])
    expect(rows()).toEqual(['Linden House', 'Rowan Court'])
    expect([...sidebar().querySelectorAll('[aria-current="page"]')].map(nameOf)).toEqual(['Customers'])
  })

  it('opens the area in the address', async () => {
    window.history.replaceState(null, '', '#invoices')
    await show()
    expect(headings()).toEqual(['Invoices'])
  })

  it('adds a job with the main action', async () => {
    await show()
    await press(find('main button', 'New job'))
    const dialog = document.querySelector<HTMLElement>('[role="dialog"]')!
    await type(dialog.querySelector('input')!, 'Replace kitchen tap')
    await press(find('button', 'Save', dialog))
    expect(document.querySelector('[role="dialog"]')).toBeNull()
    expect(rows()[0]).toBe('Replace kitchen tap')
  })

  it('finds an entry of another area and opens its area', async () => {
    await show()
    await press(find('header button', 'Search or jump to'))
    const dialog = document.querySelector<HTMLElement>('[role="dialog"]')!
    await type(dialog.querySelector('input')!, 'shelf b4')
    await press(find('[role="option"]', 'Kitchen tap, chrome', dialog))
    expect(headings()).toEqual(['Parts'])
    expect(document.querySelector('main li[aria-current]')?.textContent).toContain('Kitchen tap, chrome')
  })

  it('marks every notification as read', async () => {
    await show()
    await press(find('button', 'Notifications, 2 unread'))
    await press(find('button', 'Mark all read'))
    expect(find('header button', 'Notifications').getAttribute('aria-label')).toBe('Notifications')
  })

  it('shows the entries of the workspace that is chosen', async () => {
    await show()
    await press(find('aside button', 'Maple Row Repairs'))
    await press(find('[role="menuitem"]', 'Oak Lane Lettings'))
    expect(find('aside button', 'Oak Lane Lettings')).toBeTruthy()
    expect(rows()).toEqual(['Change of locks'])
  })

  it('has settings at the foot of the sidebar and the own account in the menu', async () => {
    await show()
    await press(find('a', 'Settings', sidebar()))
    expect(headings()).toEqual(['Settings'])
    await press(find('header button', 'Account of'))
    expect([...document.querySelectorAll('[role="menuitem"]')].map(nameOf)).toEqual(['Your account', 'Sign out'])
    await press(find('[role="menuitem"]', 'Your account'))
    expect(headings()).toEqual(['Your account'])
  })

  it('leaves the frame on signing out', async () => {
    await show()
    await press(find('header button', 'Account of'))
    await press(find('[role="menuitem"]', 'Sign out'))
    expect(document.querySelector('aside')).toBeNull()
    expect(headings()).toEqual(['You are signed out'])
  })
})

describe('App frame on small screens', () => {
  it('becomes a rail on a tablet, which opens again', async () => {
    await show({}, 900)
    expect(sidebar().textContent).not.toContain('Customers')
    expect(find('a', 'Customers', sidebar())).toBeTruthy()
    await press(find('button', 'Expand sidebar'))
    expect(sidebar().textContent).toContain('Customers')
  })

  it('has every area in the bottom bar of a phone', async () => {
    await show({}, 390)
    expect([...bottomBar().querySelectorAll('a')].map(nameOf)).toEqual(['Jobs', 'Schedule', 'Customers', 'Invoices', 'Parts'])
    await press(find('a', 'Parts', bottomBar()))
    expect(headings()).toEqual(['Parts'])
    expect([...bottomBar().querySelectorAll('[aria-current="page"]')].map(nameOf)).toEqual(['Parts'])
  })

  it('has settings in the account menu of a phone, and the workspaces in its top bar', async () => {
    await show({}, 390)
    await press(find('header button', 'Account of'))
    await press(find('[role="menuitem"]', 'Settings'))
    expect(headings()).toEqual(['Settings'])
    await press(find('a', 'Jobs', bottomBar()))
    await press(find('header button', 'Maple Row Repairs'))
    await press(find('[role="menuitem"]', 'Oak Lane Lettings'))
    expect(rows()).toEqual(['Change of locks'])
  })
})

describe('App frame states', () => {
  it.each(['loading', 'empty', 'error'] as const)('keeps the frame and the heading while %s', async (state) => {
    await show({ state })
    expect(headings()).toEqual(['Jobs'])
    expect(sidebar().querySelectorAll('a')).toHaveLength(6)
    expect(rows()).toEqual([])
  })

  it('says what is loading', async () => {
    await show({ state: 'loading' })
    expect(document.querySelector('main [role="status"]')?.getAttribute('aria-label')).toBe('Loading jobs')
  })

  it('offers the main action once where there is nothing yet', async () => {
    await show({ state: 'empty' })
    expect(document.querySelector('main')!.textContent).toContain('No jobs yet')
    expect([...document.querySelectorAll('main button')].map(nameOf)).toEqual(['New job'])
  })

  it('loads again after an error', async () => {
    await show({ state: 'error' })
    expect(document.querySelector('main [role="alert"]')?.textContent).toContain('Jobs could not be loaded')
    await press(find('main button', 'Try again'))
    expect(rows()).toContain('Boiler service')
  })
})
