// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { versionSelectorVariants } from '@refraction-ui/version-selector'
import { VersionSelector } from '../src/version-selector.js'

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

const versions = [
  { value: '3', label: 'v3', isLatest: true },
  { value: '2', label: 'v2' },
  { value: '1', label: 'v1' },
]
const ui = (value?: string, onValueChange?: (value: string) => void) => (
  <VersionSelector versions={versions} value={value} onValueChange={onValueChange} />
)

describe('the open list', () => {
  it('starts at the chosen option', () => {
    render(ui('2'))
    click(trigger())
    expect(focused()).toBe(option('v2'))
  })

  it('starts at the first option when none is chosen', () => {
    render(ui())
    click(trigger())
    expect(focused()).toBe(option('v3'))
  })

  it('goes to the ends with Home and End', () => {
    render(ui('2'))
    click(trigger())
    expect(key(focused(), 'End').defaultPrevented).toBe(true)
    expect(focused()).toBe(option('v1'))
    key(focused(), 'Home')
    expect(focused()).toBe(option('v3'))
  })

  it('has one highlight, which the pointer moves too', () => {
    render(ui())
    click(trigger())
    move(option('v1').firstElementChild ?? option('v1'))
    expect(focused()).toBe(option('v1'))
    key(focused(), 'ArrowUp')
    expect(focused()).toBe(option('v2'))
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
    render(ui('2'))
    click(trigger())
    expect(option('v2').querySelector('svg')).not.toBeNull()
    expect(option('v3').querySelector('svg')).toBeNull()
  })
})

describe('its name', () => {
  it.each([
    ['Version by itself', {}, 'aria-label', 'Version'],
    ['the one it is given', { 'aria-label': 'API version' }, 'aria-label', 'API version'],
    ['its visible label', { 'aria-labelledby': 'heading' }, 'aria-labelledby', 'heading'],
  ])('is %s, on the field and its list', (_, props, attribute, name) => {
    render(<VersionSelector versions={versions} {...props} />)
    click(trigger())
    expect(trigger().getAttribute(attribute)).toBe(name)
    expect(listbox()!.getAttribute(attribute)).toBe(name)
  })
})

describe('choosing with the keyboard', () => {
  it.each(['Enter', ' '])('takes the highlighted version on %j', (name) => {
    const onValueChange = vi.fn()
    render(ui(undefined, onValueChange))
    key(trigger(), 'ArrowDown')
    key(focused(), 'ArrowDown')
    key(focused(), name)
    expect(onValueChange).toHaveBeenCalledWith('2')
    expect(listbox()).toBeNull()
    expect(focused()).toBe(trigger())
  })
})

describe('the field', () => {
  const chosen = () => trigger().textContent

  it('keeps the choice itself, from the one it starts at', () => {
    render(<VersionSelector versions={versions} defaultValue="2" />)
    expect(chosen()).toBe('v2')
    click(trigger())
    click(option('v1'))
    expect(chosen()).toBe('v1')
    render(<VersionSelector versions={versions} defaultValue="3" />)
    expect(chosen()).toBe('v1')
  })

  it('follows a value set from outside after a choice was made here', () => {
    render(ui('2'))
    click(trigger())
    click(option('v1'))
    // The owner has not taken the choice over.
    expect(chosen()).toBe('v2')
    render(ui('3'))
    expect(chosen()).toBe('v3Latest')
  })

  it('has a small and a large size', () => {
    render(<VersionSelector versions={versions} size="sm" />)
    expect(trigger().className).toBe(versionSelectorVariants({ size: 'sm' }))
    render(<VersionSelector versions={versions} />)
    expect(trigger().className).toBe(versionSelectorVariants({ size: 'default' }))
  })

  it('stays closed while disabled, also when it was open', () => {
    render(ui())
    click(trigger())
    render(<VersionSelector versions={versions} disabled />)
    expect(listbox()).toBeNull()
    expect(trigger().disabled).toBe(true)
    render(ui())
    expect(listbox()).toBeNull()
  })

  it('says that the choice is wrong, and why', () => {
    render(<VersionSelector versions={versions} aria-invalid aria-describedby="why" />)
    expect(trigger().getAttribute('aria-invalid')).toBe('true')
    expect(trigger().getAttribute('aria-describedby')).toBe('why')
  })

  it('opens and chooses nothing while Enter is held', () => {
    const told = vi.fn()
    render(<VersionSelector versions={versions} onValueChange={told} />)
    key(trigger(), 'Enter')
    const held = () => new KeyboardEvent('keydown', { key: 'Enter', repeat: true, bubbles: true, cancelable: true })
    send(trigger(), held())
    expect(listbox()).not.toBeNull()
    send(focused(), held())
    expect(listbox()).not.toBeNull()
    expect(told).not.toHaveBeenCalled()
    key(focused(), 'Enter')
    expect(told).toHaveBeenCalledTimes(1)
    expect(listbox()).toBeNull()
  })

  it('opens at its last option with the up arrow', () => {
    render(ui())
    key(trigger(), 'ArrowUp')
    expect(focused()).toBe(option('v1'))
  })

  it('writes its badge in your own words', () => {
    render(<VersionSelector versions={versions} value="3" latestLabel="Neueste" />)
    expect(chosen()).toBe('v3Neueste')
    click(trigger())
    expect(option('v3').textContent).toBe('v3Neueste')
  })
})
