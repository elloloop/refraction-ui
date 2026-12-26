// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Select, SelectTrigger, SelectContent, SelectItem, SelectValue } from '../src/select.js'

// React 19 expects this flag when running outside a browser bundler.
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
  act(() => root.unmount())
  container.remove()
})

const render = (ui: React.ReactElement) => act(() => root.render(ui))
const send = (el: Element, event: Event) => act(() => void el.dispatchEvent(event))
const click = (el: Element) => send(el, new MouseEvent('click', { bubbles: true, cancelable: true }))
const key = (el: Element, name: string) => {
  const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true })
  send(el, event)
  return event
}
const move = (el: Element) => send(el, new MouseEvent('pointermove', { bubbles: true }))
const trigger = () => container.querySelector<HTMLButtonElement>('[role="combobox"]')!
const listbox = () => container.querySelector<HTMLElement>('[role="listbox"]')
const option = (label: string) =>
  Array.from(container.querySelectorAll<HTMLElement>('[role="option"]')).find((el) => el.textContent?.includes(label))!
const focused = () => document.activeElement as HTMLElement

const ui = (value?: string, onValueChange?: (value: string) => void) => (
  <Select value={value} onValueChange={onValueChange}>
    <SelectTrigger>
      <SelectValue placeholder="Choose a fruit" />
    </SelectTrigger>
    <SelectContent>
      <SelectItem value="apple">Apple</SelectItem>
      <SelectItem value="banana">Banana</SelectItem>
      <SelectItem value="cherry">Cherry</SelectItem>
    </SelectContent>
  </Select>
)

describe('the open list', () => {
  it('starts at the chosen option', () => {
    render(ui('banana'))
    click(trigger())
    expect(focused()).toBe(option('Banana'))
  })

  it('starts at the first option when none is chosen', () => {
    render(ui())
    click(trigger())
    expect(focused()).toBe(option('Apple'))
  })

  it('goes to the ends with Home and End', () => {
    render(ui('banana'))
    click(trigger())
    expect(key(focused(), 'End').defaultPrevented).toBe(true)
    expect(focused()).toBe(option('Cherry'))
    key(focused(), 'Home')
    expect(focused()).toBe(option('Apple'))
  })

  it('has one highlight, which the pointer moves too', () => {
    render(ui())
    click(trigger())
    move(option('Cherry').firstElementChild ?? option('Cherry'))
    expect(focused()).toBe(option('Cherry'))
    key(focused(), 'ArrowUp')
    expect(focused()).toBe(option('Banana'))
  })

  it('closes on Tab and lets the focus go on from the trigger', () => {
    render(ui())
    click(trigger())
    expect(key(focused(), 'Tab').defaultPrevented).toBe(false)
    expect(listbox()).toBeNull()
    expect(focused()).toBe(trigger())
  })

  it('closes on Escape and gives the focus back', () => {
    render(ui())
    click(trigger())
    key(focused(), 'Escape')
    expect(listbox()).toBeNull()
    expect(focused()).toBe(trigger())
  })

  it('opens above when there is no room below', () => {
    vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(300)
    render(ui())
    vi.spyOn(trigger(), 'getBoundingClientRect').mockReturnValue(new DOMRect(0, window.innerHeight - 60, 200, 40))
    click(trigger())
    expect(listbox()!.dataset.side).toBe('top')
    expect(listbox()!.style.getPropertyValue('--list-available-height')).toBe(`${window.innerHeight - 72}px`)
    vi.restoreAllMocks()
  })

  it('marks the chosen option with a check and nothing else with one', () => {
    render(ui('banana'))
    click(trigger())
    expect(option('Banana').querySelector('svg')).not.toBeNull()
    expect(option('Apple').querySelector('svg')).toBeNull()
  })
})

describe('ids of the consumer', () => {
  it('gives the focus back to a trigger with its own id, and names the list after it', () => {
    render(
      <Select>
        <SelectTrigger id="fruit">Fruit</SelectTrigger>
        <SelectContent>
          <SelectItem value="apple">Apple</SelectItem>
        </SelectContent>
      </Select>,
    )
    click(trigger())
    expect(listbox()!.getAttribute('aria-labelledby')).toBe('fruit')
    click(option('Apple'))
    expect(focused()).toBe(trigger())
  })
})

describe('long text in the trigger', () => {
  it('is cut with an ellipsis, whether plain text or a SelectValue', () => {
    render(
      <Select>
        <SelectTrigger>A very long name</SelectTrigger>
      </Select>,
    )
    expect(trigger().firstElementChild!.className).toContain('truncate')
    render(ui())
    expect(trigger().firstElementChild!.className).toContain('truncate')
  })
})
