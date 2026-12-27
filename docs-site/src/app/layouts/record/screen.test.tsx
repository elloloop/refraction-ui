// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import RecordScreen, { type RecordState } from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let root: Root

async function show(state?: RecordState) {
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => root.render(<RecordScreen state={state} />))
}

beforeEach(() => {
  vi.stubGlobal('matchMedia', (query: string) => ({
    matches: false,
    media: query,
    addEventListener: () => {},
    removeEventListener: () => {},
  }))
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  vi.unstubAllGlobals()
})

/** What a control is called: its label, or else its text. */
const nameOf = (element: Element) => (element.getAttribute('aria-label') ?? element.textContent ?? '').trim()

const query = (selector: string, name: string) =>
  [...document.querySelectorAll<HTMLElement>(selector)].find((element) => nameOf(element).startsWith(name))

function find(selector: string, name: string): HTMLElement {
  const found = query(selector, name)
  if (!found) throw new Error(`No ${selector} called "${name}"`)
  return found
}

const press = (element: HTMLElement) => act(async () => element.click())

async function type(element: HTMLElement, value: string) {
  const set = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(element), 'value')?.set
  await act(async () => {
    set?.call(element, value)
    element.dispatchEvent(new Event(element instanceof HTMLSelectElement ? 'change' : 'input', { bubbles: true }))
  })
}

const field = () => find('dd input, dd select', '') as HTMLInputElement
const text = () => document.body.textContent ?? ''

describe('Record layout', () => {
  it.each<RecordState>(['ready', 'loading', 'empty', 'error'])('has the name of the object once as the heading: %s', async (state) => {
    await show(state)
    const headings = [...document.querySelectorAll('h1')]
    expect(headings.map((heading) => heading.textContent)).toEqual(['Order 10482'])
    expect(find('nav a', 'Orders').getAttribute('href')).toBe('#orders')
  })

  it('takes the order to its next step, notes it, and offers no step after the last', async () => {
    await show()
    await press(find('button', 'Mark as packed'))
    expect(text()).toContain('You marked the order as packed')
    await press(find('button', 'Mark as shipped'))
    expect(text()).toContain('You marked the order as shipped')
    expect(query('button', 'Mark as')).toBeUndefined()
    expect(document.activeElement).toBe(document.querySelector('main'))
    // Nobody changes an order that has left.
    expect(query('button', 'Edit')).toBeUndefined()
  })

  it('takes a step back with Undo', async () => {
    await show()
    await press(find('button', 'Mark as packed'))
    await press(find('button', 'Undo'))
    expect(query('button', 'Mark as packed')).toBeDefined()
    expect(text()).not.toContain('You marked the order as packed')
  })

  it('changes one fact where it stands', async () => {
    await show()
    await press(find('button', 'Edit Delivery: Standard'))
    expect(document.activeElement).toBe(field())
    await type(field(), 'express')
    await press(find('button', 'Save'))
    expect(document.activeElement).toBe(find('button', 'Edit Delivery: Express'))
    expect(text()).toContain('From Standard to Express')
    expect(text()).toContain('$275.86')
  })

  it('says what is wrong with a date and keeps the field open', async () => {
    await show()
    await press(find('button', 'Edit Ship by: May 8, 2026'))
    await type(field(), '2026-05-01')
    await press(find('button', 'Save'))
    expect(find('[role=alert]', 'Choose May 4, 2026').id).toBe(field().getAttribute('aria-describedby'))
    await act(async () => field().dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true })))
    expect(document.activeElement).toBe(find('button', 'Edit Ship by: May 8, 2026'))
  })

  it('saves a fact when the person goes elsewhere, and leaves the keyboard there', async () => {
    await show()
    await press(find('button', 'Edit Customer reference'))
    await type(field(), 'PO-7715')
    await act(async () => find('textarea', '').focus())
    expect(query('button', 'Edit Customer reference: PO-7715')).toBeDefined()
    expect(document.activeElement?.tagName).toBe('TEXTAREA')
  })

  it('adds a note to the history, and asks for one when there is none', async () => {
    await show()
    await press(find('button', 'Add note'))
    expect(text()).toContain('Write the note first.')
    await type(find('textarea', ''), 'Pack the thermometers on top')
    await press(find('button', 'Add note'))
    expect(find('ul[aria-label^=History] li', 'Just now').textContent).toContain('Pack the thermometers on top')
  })

  it('asks before it cancels, as that cannot be undone', async () => {
    await show()
    await press(find('button', 'More actions'))
    await press(find('[role=menuitem]', 'Cancel order'))
    expect(find('[role=alertdialog] h2', 'Cancel order 10482?')).toBeDefined()
    await press(find('[role=alertdialog] button', 'Cancel order'))
    expect(document.querySelector('[role=alertdialog]')).toBeNull()
    expect(text()).toContain('You canceled the order')
    expect(query('button', 'Mark as')).toBeUndefined()
  })

  it('keeps headings and labels while it loads, without anything to press', async () => {
    await show('loading')
    expect(find('[role=status]', 'Loading order 10482')).toBeDefined()
    expect([...document.querySelectorAll('h2')].map(nameOf)).toEqual([
      'Items',
      'Details',
      'Contact',
      'Related',
      'Activity',
    ])
    expect(document.querySelectorAll('button')).toHaveLength(0)
  })

  it('starts empty, with the one main action where the items will be', async () => {
    await show('empty')
    expect(find('h3', 'No items yet')).toBeDefined()
    expect(query('button', 'Mark as')).toBeUndefined()
    await press(find('button', 'Add items'))
    expect(document.querySelectorAll('tbody tr')).toHaveLength(3)
    expect(query('button', 'Mark as packed')).toBeDefined()
  })

  it('says that the order could not be loaded, and tries again', async () => {
    await show('error')
    expect(find('[role=alert]', 'This order could not be loaded')).toBeDefined()
    await press(find('button', 'Try again'))
    expect(query('button', 'Mark as packed')).toBeDefined()
  })
})
