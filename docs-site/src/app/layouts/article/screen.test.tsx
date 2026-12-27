// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import ArticleLayout from './screen'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const TITLE = 'Receive events with webhooks'
const HEADINGS = [
  'Before you start',
  'How an event reaches you',
  'Create an endpoint',
  'Answer within five seconds',
  'Verify the signature',
  'Retries and order',
  'Handle the same event twice',
  'Test on your computer',
  'Go live',
]

let root: Root
const writeText = vi.fn<(text: string) => Promise<void>>()

async function show(props: React.ComponentProps<typeof ArticleLayout> = {}) {
  await act(async () => root.render(<ArticleLayout {...props} />))
}

beforeEach(() => {
  // jsdom has no layout, so nothing ever comes into view.
  vi.stubGlobal(
    'IntersectionObserver',
    class {
      observe() {}
      disconnect() {}
    },
  )
  writeText.mockReset().mockResolvedValue(undefined)
  // jsdom has no clipboard.
  Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText } })
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(async () => {
  await act(async () => root.unmount())
  document.body.replaceChildren()
  window.history.replaceState(null, '', '/')
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

const textOf = (element: Element | null) => (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** What a control is called: its label, or else its text without the parts that are only drawn. */
function nameOf(element: Element): string {
  const spoken = element.cloneNode(true) as Element
  spoken.querySelectorAll('[aria-hidden="true"]').forEach((drawn) => drawn.remove())
  return element.getAttribute('aria-label') ?? textOf(spoken)
}

function all(selector: string, name: string, within: ParentNode = document): HTMLElement[] {
  return [...within.querySelectorAll<HTMLElement>(selector)].filter((element) => nameOf(element) === name)
}

function one(selector: string, name: string, within: ParentNode = document): HTMLElement {
  const found = all(selector, name, within)
  if (found.length !== 1) throw new Error(`${found.length} of ${selector} called "${name}"`)
  return found[0]
}

const press = (element: HTMLElement) => act(async () => element.click())

async function type(input: HTMLInputElement, text: string) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(input, text)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

const headings = (level: string) => [...document.querySelectorAll(level)].map(textOf)
const dialog = () => document.querySelector<HTMLElement>('[role="dialog"]')

describe('Article', () => {
  it('has the title once and headings that the contents link to', async () => {
    await show()
    expect(headings('h1')).toEqual([TITLE])

    const contents = one('nav', 'On this page')
    const links = [...contents.querySelectorAll('a')]
    expect(links.map(textOf)).toEqual(HEADINGS)
    for (const link of links) expect(textOf(document.querySelector(link.getAttribute('href')!))).toBe(textOf(link))
  })

  it('marks the page that is open in the navigation', async () => {
    await show()
    const current = one('[role="navigation"]', 'Documentation').querySelectorAll('[aria-current="page"]')
    expect([...current].map(textOf)).toEqual([TITLE])
  })

  it('names the pages before and after', async () => {
    await show()
    const links = one('nav', 'Previous and next page').querySelectorAll('a')
    expect([...links].map((link) => link.getAttribute('href'))).toEqual(['#/payments/refund', '#/payments/payouts'])
    expect([...links].map(textOf)).toEqual(['PreviousRefund a payment', 'NextMatch payouts to orders'])
  })

  it('links only to headings that exist', async () => {
    await show()
    const inPage = [...document.querySelectorAll('main a[href^="#"]')]
      .map((link) => link.getAttribute('href')!)
      .filter((href) => !href.startsWith('#/'))
    expect(inPage).toEqual(['#verify-the-signature'])
    expect(document.querySelector(inPage[0])).not.toBeNull()
  })
})

describe('Was this page helpful?', () => {
  it('says thanks after Yes, and moves the focus there', async () => {
    await show()
    await press(one('button', 'Yes'))
    expect(textOf(document.activeElement)).toBe('Thank you. We read every answer.')
    expect(all('button', 'Yes')).toHaveLength(0)
  })

  it('asks what was missing after No, and takes an empty answer', async () => {
    await show()
    await press(one('button', 'No'))
    const field = document.activeElement as HTMLTextAreaElement
    expect(field.tagName).toBe('TEXTAREA')
    expect(textOf(document.querySelector(`label[for="${field.id}"]`))).toBe('What was missing or wrong?')

    await press(one('button', 'Send'))
    expect(textOf(document.activeElement)).toBe('Thank you. We read every answer.')
    expect(document.querySelector('textarea')).toBeNull()
  })
})

describe('Code', () => {
  it('copies the whole sample and says so for a moment', async () => {
    vi.useFakeTimers()
    await show()
    const sample = one('[role="group"]', 'server.js')
    await press(one('button', 'Copy server.js'))
    expect(writeText).toHaveBeenCalledWith(sample.textContent)
    expect(all('button', 'Copied server.js')).toHaveLength(1)

    await act(async () => vi.advanceTimersByTime(2000))
    expect(all('button', 'Copy server.js')).toHaveLength(1)
  })

  it('says when the browser does not allow copying', async () => {
    writeText.mockRejectedValue(new Error('not allowed'))
    await show()
    await press(one('button', 'Copy Terminal'))
    expect(all('button', 'Couldn’t copy Terminal')).toHaveLength(1)
  })
})

describe('Search', () => {
  it('finds headings and pages, and goes to the one chosen', async () => {
    await show()
    await press(one('button', 'Search the docs'))
    const input = dialog()!.querySelector('input')!
    expect([...dialog()!.querySelectorAll('[role="option"]')]).toHaveLength(10)

    await type(input, 'signature')
    const options = [...dialog()!.querySelectorAll<HTMLElement>('[role="option"]')]
    expect(options.map(textOf)).toEqual(['Verify the signature'])

    await press(options[0])
    // jsdom follows a link on the page in a later task.
    await vi.waitFor(() => expect(window.location.hash).toBe('#verify-the-signature'))
    expect(dialog()).toBeNull()
  })

  it('repeats the words that found nothing', async () => {
    await show()
    await press(one('button', 'Search the docs'))
    await type(dialog()!.querySelector('input')!, 'invoice colours')
    expect(dialog()!.textContent).toContain('Nothing found for “invoice colours”.')
  })
})

describe('Folded away on a small screen', () => {
  it('opens the navigation from the menu button, and closes it when a page is chosen', async () => {
    await show()
    await press(one('button', 'Open the navigation'))
    const links = [...dialog()!.querySelectorAll('a')]
    expect(links).toHaveLength(10)
    await press(links[0])
    expect(dialog()).toBeNull()
  })

  it('opens the contents in a sheet, and closes it when a heading is chosen', async () => {
    await show()
    await press(one('button', 'On this page'))
    const links = [...dialog()!.querySelectorAll('a')]
    expect(links.map(textOf)).toEqual(HEADINGS)
    await press(links[4])
    expect(dialog()).toBeNull()
    // jsdom follows a link on the page in a later task.
    await vi.waitFor(() => expect(window.location.hash).toBe('#verify-the-signature'))
  })
})

describe('States', () => {
  it('keeps the title and the navigation while the text loads', async () => {
    await show({ state: 'loading' })
    expect(headings('h1')).toEqual([TITLE])
    expect(document.querySelector('main')!.getAttribute('aria-busy')).toBe('true')
    expect(textOf(document.querySelector('main [role="status"]'))).toBe('Loading the page')
    expect(all('[role="navigation"]', 'Documentation')).toHaveLength(1)
    expect(all('nav', 'On this page')).toHaveLength(0)
  })

  it('offers the search and other pages when there is no such page', async () => {
    await show({ state: 'empty' })
    expect(headings('h1')).toEqual(['We can’t find that page'])
    expect(document.querySelector('[aria-current="page"]')).toBeNull()
    expect(document.querySelectorAll('main li a')).toHaveLength(3)

    await press(one('button', 'Search for it'))
    expect(dialog()).not.toBeNull()
    // The headings of an article that is not there are not among the results.
    await type(dialog()!.querySelector('input')!, 'signature')
    expect(dialog()!.querySelectorAll('[role="option"]')).toHaveLength(0)
  })

  it('loads the text again after an error', async () => {
    vi.useFakeTimers()
    await show({ state: 'error' })
    expect(headings('h1')).toEqual([TITLE])
    expect(textOf(document.querySelector('main [role="alert"]'))).toContain('The text of this page didn’t load')

    await press(one('button', 'Try again'))
    expect(document.activeElement).toBe(document.querySelector('main'))
    expect(document.querySelector('main')!.getAttribute('aria-busy')).toBe('true')

    await act(async () => vi.advanceTimersByTime(1000))
    expect(headings('h2')).toContain('Before you start')
    expect(all('nav', 'On this page')).toHaveLength(1)
  })

  it('follows the state it is given', async () => {
    await show({ state: 'loading' })
    await show({ state: 'ready' })
    expect(headings('h2')).toContain('Go live')
  })
})
