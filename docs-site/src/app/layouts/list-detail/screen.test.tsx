// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import ListDetailScreen from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const STATES = ['ready', 'loading', 'empty', 'error'] as const
const FIRST = 'Maya Lindqvist'
const SECOND = 'Tomás Rivera'
const LAST = 'Noah Fischer'

let root: Root

async function show(props: React.ComponentProps<typeof ListDetailScreen> = {}) {
  await act(async () => root.render(<ListDetailScreen {...props} />))
}

beforeEach(() => {
  vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
  // jsdom has no layout, so nothing to scroll to.
  Element.prototype.scrollIntoView ??= () => {}
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  vi.useRealTimers()
})

const region = (name: string) => document.querySelector<HTMLElement>(`[aria-label="${name}"]`)
const openItem = () => region('Open request')
const rows = () => [...document.querySelectorAll<HTMLElement>('[role=option]')]
const row = (person: string) => rows().find((element) => element.textContent!.includes(person))!
const people = () => [FIRST, SECOND, LAST, 'Grace Mbeki', 'Liam Doyle'].filter((person) => row(person))
const selected = () => rows().filter((element) => element.getAttribute('aria-selected') === 'true')
const openPerson = () => openItem()?.querySelector('h2')?.textContent
const replyField = () => openItem()!.querySelector('textarea')!

function button(name: string): HTMLButtonElement {
  const found = [...document.querySelectorAll('button')].find(
    (element) => (element.getAttribute('aria-label') ?? element.textContent)!.trim() === name,
  )
  if (!found) throw new Error(`No button called "${name}"`)
  return found
}

async function press(element: HTMLElement) {
  await act(async () => element.click())
}

async function key(element: Element, name: string, init: KeyboardEventInit = {}) {
  await act(async () => {
    element.dispatchEvent(new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...init }))
  })
}

async function type(field: HTMLInputElement | HTMLTextAreaElement, text: string) {
  await act(async () => {
    const { set } = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(field), 'value')!
    set!.call(field, text)
    field.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

const search = (text: string) => type(document.querySelector<HTMLInputElement>('input[role=searchbox]')!, text)

describe('list and detail layout', () => {
  it.each(STATES)('has one main heading when %s', async (state) => {
    await show({ state })
    expect([...document.querySelectorAll('h1')].map((heading) => heading.textContent)).toEqual(['Requests'])
  })

  it('opens the first item, and marks its row', async () => {
    await show()
    expect(openPerson()).toBe(FIRST)
    expect(selected()).toEqual([row(FIRST)])
    expect(openItem()!.textContent).toContain('1 of 6 in To answer')
    expect(region('Details')!.textContent).toContain('48213')
  })

  describe('the reply', () => {
    it('sends, and opens the next item', async () => {
      await show()
      await type(replyField(), 'A new shade is on its way.')
      await press(button('Send reply'))
      expect(document.querySelector('[role=status]')!.textContent).toContain(`Reply sent to ${FIRST}`)
      expect(row(FIRST)).toBeUndefined()
      expect(openPerson()).toBe(SECOND)
      expect(openItem()!.contains(document.activeElement)).toBe(true)

      await press(button('Waiting'))
      await press(row(FIRST))
      expect(openItem()!.textContent).toContain('A new shade is on its way.')
    })

    it('comes back as a draft on Undo', async () => {
      await show()
      await type(replyField(), 'Wrong person')
      await key(replyField(), 'Enter', { ctrlKey: true })
      await press(button('Undo'))
      expect(openPerson()).toBe(FIRST)
      expect(replyField().value).toBe('Wrong person')
      expect(openItem()!.querySelectorAll('li')).toHaveLength(3)
    })

    it('says what is missing when it is empty', async () => {
      await show()
      await press(button('Send reply'))
      expect(openItem()!.querySelector('[role=alert]')!.textContent).toBe('Write a reply before you send it.')
      expect(document.activeElement).toBe(replyField())
      expect(openPerson()).toBe(FIRST)
    })

    it('stays with its item as a draft', async () => {
      await show()
      await type(replyField(), 'Half a sentence')
      await press(button('Next request'))
      expect(replyField().value).toBe('')
      expect(row(FIRST).textContent).toContain('Draft')
      await press(button('Previous request'))
      expect(replyField().value).toBe('Half a sentence')
    })
  })

  describe('by keyboard', () => {
    it('opens what the arrow keys come to, and leaves the focus in the list', async () => {
      await show()
      await act(async () => row(FIRST).focus())
      await key(row(FIRST), 'ArrowDown')
      expect(document.activeElement).toBe(row(SECOND))
      expect(openPerson()).toBe(SECOND)
    })

    it('goes into the item on Enter, and back to its row on Escape', async () => {
      await show()
      await act(async () => row(SECOND).focus())
      await key(row(SECOND), 'Enter')
      expect(openItem()!.contains(document.activeElement)).toBe(true)
      await key(document.activeElement!, 'Escape')
      expect(document.activeElement).toBe(row(SECOND))
    })

    it('steps with j and k, except while someone types', async () => {
      await show()
      await key(openItem()!, 'j')
      expect(openPerson()).toBe(SECOND)
      await key(replyField(), 'j')
      expect(openPerson()).toBe(SECOND)
      await key(openItem()!, 'k')
      await key(openItem()!, 'k')
      expect(openPerson()).toBe(FIRST)
    })
  })

  it('marks an item as read once it has been open for a second', async () => {
    await show()
    await press(row(SECOND))
    // On a phone it is on the screen from here on.
    expect(row(SECOND).textContent).toContain('Unread')
    await act(async () => vi.advanceTimersByTime(1000))
    expect(row(SECOND).textContent).not.toContain('Unread')
    expect(row(LAST).textContent).toContain('Unread')
  })

  it('keeps the open item while the list is searched', async () => {
    await show()
    await search('sofa')
    expect(people()).toEqual([LAST])
    expect(openPerson()).toBe(FIRST)
    expect(selected()).toEqual([])
    await press(button('Next request'))
    expect(openPerson()).toBe(LAST)

    await search('piano')
    expect(region('Request list')!.textContent).toContain('No requests match “piano”')
    await press([...document.querySelectorAll('button')].find(({ textContent }) => textContent === 'Clear search')!)
    expect(rows()).toHaveLength(6)
  })

  it('comes to an end when every item is closed', async () => {
    await show()
    for (let left = 6; left > 0; left--) await press(button('Close request'))
    expect(region('Request list')!.textContent).toContain('You’re all caught up')
    expect(openItem()).toBeNull()

    await press(button('Closed'))
    expect(rows()).toHaveLength(7)
    expect(document.body.textContent).toContain('No request is open')
  })

  it('hides the details, and shows them again', async () => {
    await show()
    await press(button('Details beside the request'))
    expect(region('Details')).toBeNull()
    await press(button('Details beside the request'))
    expect(region('Details')).not.toBeNull()
  })

  it('shows the details in a sheet where there is no room beside the item', async () => {
    await show()
    await press(button('Show details'))
    expect(document.querySelector('[role=dialog]')!.textContent).toContain('maya.lindqvist@example.com')
    await key(document.activeElement!, 'Escape')
    expect(document.querySelector('[role=dialog]')).toBeNull()
    expect(document.activeElement).toBe(button('Show details'))
  })

  it('says that it is loading', async () => {
    await show({ state: 'loading' })
    expect(region('Request list')!.getAttribute('aria-busy')).toBe('true')
    expect(document.querySelector('[role=status]')!.textContent).toBe('Loading requests')
    expect(rows()).toEqual([])
  })

  it('says that nothing is left to answer', async () => {
    await show({ state: 'empty' })
    expect(region('Request list')!.textContent).toContain('You’re all caught up')
    expect(openItem()).toBeNull()
  })

  it('loads again after an error', async () => {
    await show({ state: 'error' })
    expect(document.querySelector('[role=alert]')!.textContent).toContain('Requests could not be loaded')
    await press(button('Try again'))
    expect(rows()).toHaveLength(6)
  })
})

/** What a phone shows, told by the classes that Tailwind turns into styles below 768 px. */
describe('in one column', () => {
  let style: HTMLStyleElement

  beforeEach(() => {
    style = document.createElement('style')
    style.textContent = '.max-md\\:invisible { visibility: hidden }'
    document.head.appendChild(style)
  })
  afterEach(() => style.remove())

  const isOnScreen = (element: Element | null) => element !== null && getComputedStyle(element).visibility !== 'hidden'

  it('starts with the list, goes to an item and comes back to its row', async () => {
    await show()
    expect(isOnScreen(region('Request list'))).toBe(true)
    expect(isOnScreen(openItem())).toBe(false)

    await press(row(SECOND))
    expect(isOnScreen(region('Request list'))).toBe(false)
    expect(isOnScreen(openItem())).toBe(true)
    expect(openPerson()).toBe(SECOND)
    expect(openItem()!.contains(document.activeElement)).toBe(true)

    await press(button('Back to requests'))
    expect(isOnScreen(region('Request list'))).toBe(true)
    expect(document.activeElement).toBe(row(SECOND))
  })

  it('leaves an item unread that nobody has seen', async () => {
    await show()
    await act(async () => row(SECOND).focus())
    await act(async () => vi.advanceTimersByTime(1000))
    expect(row(SECOND).textContent).toContain('Unread')
  })
})
