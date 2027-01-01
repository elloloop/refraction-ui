// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import {
  RefractionComposer,
  type ComposerHistoryEntry,
  type ComposerSubmission,
  type ComposerTrigger,
} from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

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

function textarea(): HTMLTextAreaElement {
  const el = container.querySelector('textarea')
  if (!el) throw new Error('textarea not rendered')
  return el
}

function searchField(): HTMLInputElement {
  const el = container.querySelector<HTMLInputElement>('[data-rfr-composer-history-search] input')
  if (!el) throw new Error('history search not open')
  return el
}

const nativeTextareaValue = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')!.set!
const nativeInputValue = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!

function setValue(el: HTMLTextAreaElement, next: string, caret: number = next.length) {
  act(() => {
    nativeTextareaValue.call(el, next)
    el.setSelectionRange(caret, caret)
    el.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

function typeText(el: HTMLTextAreaElement, text: string) {
  for (const ch of text) setValue(el, el.value + ch)
}

function typeQuery(el: HTMLInputElement, text: string) {
  act(() => {
    nativeInputValue.call(el, text)
    el.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

function keyDown(el: HTMLElement, key: string, init: KeyboardEventInit = {}): KeyboardEvent {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => {
    el.dispatchEvent(event)
  })
  return event
}

function firePaste(el: HTMLElement, text: string) {
  const event = new Event('paste', { bubbles: true, cancelable: true })
  Object.defineProperty(event, 'clipboardData', {
    value: { files: [], getData: (type: string) => (type === 'text/plain' ? text : ''), setData: () => undefined },
  })
  act(() => {
    el.dispatchEvent(event)
  })
}

const SHELL = { id: 'shell', symbol: '!', label: 'Shell command', placeholder: 'Run a command' }
const SENT: ComposerHistoryEntry[] = [{ text: 'npm test' }, { text: 'git status', prefixMode: 'shell' }, { text: 'npm run build' }]

describe('prefix modes', () => {
  it('a leading ! switches the box into the mode and Backspace on the empty field leaves it', () => {
    render(<RefractionComposer placeholder="Message" prefixModes={[SHELL]} />)
    const field = textarea()
    typeText(field, '!')
    const surface = container.querySelector('[data-prefix-mode]')
    expect(surface?.getAttribute('data-prefix-mode')).toBe('shell')
    expect(container.querySelector('[data-rfr-composer-prefix-mode]')?.textContent).toContain('Shell command')
    expect(field.placeholder).toBe('Run a command')
    expect(field.value).toBe('')
    typeText(field, 'l')
    expect(keyDown(field, 'Backspace').defaultPrevented).toBe(false)
    setValue(field, '', 0)
    expect(keyDown(field, 'Backspace').defaultPrevented).toBe(true)
    expect(container.querySelector('[data-prefix-mode]')).toBeNull()
    expect(field.placeholder).toBe('Message')
  })

  it('the badge\'s button leaves the mode; the submission names it', () => {
    const sent: ComposerSubmission[] = []
    render(<RefractionComposer prefixModes={[SHELL]} onSubmit={(s) => sent.push(s)} />)
    const field = textarea()
    typeText(field, '!')
    const leave = container.querySelector<HTMLButtonElement>('button[aria-label="Leave Shell command"]')
    act(() => leave?.click())
    expect(container.querySelector('[data-rfr-composer-prefix-mode]')).toBeNull()
    typeText(field, '!ls')
    keyDown(field, 'Enter')
    expect(sent[0]).toMatchObject({ plainText: 'ls', prefixMode: 'shell' })
  })
})

describe('history', () => {
  it('ArrowUp shows sent messages and ArrowDown brings the draft back', () => {
    render(<RefractionComposer history={SENT} prefixModes={[SHELL]} />)
    const field = textarea()
    typeText(field, 'draft')
    expect(keyDown(field, 'ArrowUp').defaultPrevented).toBe(true)
    expect(field.value).toBe('npm run build')
    keyDown(field, 'ArrowUp')
    expect(field.value).toBe('git status')
    expect(container.querySelector('[data-prefix-mode]')?.getAttribute('data-prefix-mode')).toBe('shell')
    keyDown(field, 'ArrowDown')
    keyDown(field, 'ArrowDown')
    expect(field.value).toBe('draft')
    expect(keyDown(field, 'ArrowDown').defaultPrevented).toBe(false)
    expect(keyDown(field, 'ArrowUp', { shiftKey: true }).defaultPrevented).toBe(false)
  })

  it('a new history list replaces the old one', () => {
    const { rerender } = { rerender: (h: ComposerHistoryEntry[]) => render(<RefractionComposer history={h} />) }
    rerender(SENT)
    rerender([{ text: 'only' }])
    keyDown(textarea(), 'ArrowUp')
    expect(textarea().value).toBe('only')
  })

  it('edit-last keeps its place on an empty field', () => {
    let asked = 0
    render(<RefractionComposer history={SENT} onEditLastRequested={() => (asked += 1)} />)
    keyDown(textarea(), 'ArrowUp')
    expect(asked).toBe(1)
    expect(textarea().value).toBe('')
  })
})

describe('reverse search', () => {
  it('Ctrl+R opens it; typing filters; arrows move; Enter takes the match', () => {
    render(<RefractionComposer history={SENT} prefixModes={[SHELL]} />)
    const field = textarea()
    expect(keyDown(field, 'r', { ctrlKey: true }).defaultPrevented).toBe(true)
    const search = searchField()
    expect(document.activeElement).toBe(search)
    expect(container.querySelectorAll('[data-rfr-composer-history-search] [role="option"]')).toHaveLength(3)
    typeQuery(search, 'npm')
    const options = () => Array.from(container.querySelectorAll('[data-rfr-composer-history-search] [role="option"]'))
    expect(options().map((o) => o.textContent)).toEqual(['npm run build', 'npm test'])
    keyDown(search, 'ArrowDown')
    expect(options()[1]?.getAttribute('aria-selected')).toBe('true')
    keyDown(search, 'ArrowUp')
    expect(options()[0]?.getAttribute('aria-selected')).toBe('true')
    keyDown(search, 'r', { ctrlKey: true })
    expect(options()[1]?.getAttribute('aria-selected')).toBe('true')
    keyDown(search, 'Enter')
    expect(container.querySelector('[data-rfr-composer-history-search]')).toBeNull()
    expect(field.value).toBe('npm test')
    expect(document.activeElement).toBe(field)
  })

  it('a click takes a match; a shell match names its mode and returns to it', () => {
    render(<RefractionComposer history={SENT} prefixModes={[SHELL]} />)
    keyDown(textarea(), 'R', { ctrlKey: true })
    const options = Array.from(container.querySelectorAll<HTMLButtonElement>('[data-rfr-composer-history-search] [role="option"]'))
    expect(options[1]?.textContent).toBe('git statusShell command')
    act(() => options[1]?.click())
    expect(textarea().value).toBe('git status')
    expect(container.querySelector('[data-prefix-mode]')?.getAttribute('data-prefix-mode')).toBe('shell')
  })

  it('Escape and blur close it unchanged; an empty list says so; other keys pass', () => {
    render(<RefractionComposer history={[]} />)
    const field = textarea()
    typeText(field, 'kept')
    keyDown(field, 'r', { ctrlKey: true })
    expect(container.querySelector('[data-rfr-composer-history-search]')?.textContent).toContain('Nothing sent yet')
    typeQuery(searchField(), 'x')
    expect(container.querySelector('[data-rfr-composer-history-search]')?.textContent).toContain('No sent message holds "x"')
    expect(keyDown(searchField(), 'a').defaultPrevented).toBe(false)
    keyDown(searchField(), 'Escape')
    expect(container.querySelector('[data-rfr-composer-history-search]')).toBeNull()
    expect(field.value).toBe('kept')
    keyDown(field, 'r', { ctrlKey: true })
    act(() => searchField().blur())
    expect(container.querySelector('[data-rfr-composer-history-search]')).toBeNull()
  })

  it('a disabled box does not open it, and Cmd+R is left to the browser', () => {
    render(<RefractionComposer history={SENT} disabled />)
    expect(keyDown(textarea(), 'r', { ctrlKey: true }).defaultPrevented).toBe(false)
    render(<RefractionComposer history={SENT} />)
    expect(keyDown(textarea(), 'r', { metaKey: true }).defaultPrevented).toBe(false)
  })
})

describe('argument hints and collapsed pastes', () => {
  const commands: ComposerTrigger = {
    id: 'command',
    symbol: '/',
    scope: 'startOfMessage',
    resolve: () => [{ id: 'review', display: 'review', hint: '<pull request>' }],
  }

  it('shows a committed command\'s hint as ghost text until its arguments are typed', () => {
    render(<RefractionComposer triggers={[commands]} />)
    const field = textarea()
    typeText(field, '/re')
    keyDown(field, 'Enter')
    const hint = () => container.querySelector('[data-rfr-composer-hint]')?.textContent
    expect(hint()).toBe(' <pull request>')
    typeText(field, ' ')
    expect(hint()).toBe('<pull request>')
    typeText(field, '42')
    expect(hint()).toBeUndefined()
  })

  it('a long paste shows as one label and is sent whole', () => {
    const sent: ComposerSubmission[] = []
    const long = Array.from({ length: 12 }, (_, i) => `row ${i}`).join('\n')
    render(<RefractionComposer collapsePastes onSubmit={(s) => sent.push(s)} />)
    const field = textarea()
    firePaste(field, long)
    expect(field.value).toBe('[Pasted text #1 +12 lines]')
    keyDown(field, 'Enter')
    expect(sent[0]?.plainText).toBe(long)
  })
})
