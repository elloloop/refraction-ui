// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { selectorVariants } from '@refraction-ui/language-selector'
import { LanguageSelector } from '../src/language-selector.js'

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

const languages = [
  { value: 'en', label: 'English' },
  { value: 'es', label: 'Spanish' },
  { value: 'fr', label: 'French' },
]
const ui = (value?: string, onValueChange?: (value: string | string[]) => void) => (
  <LanguageSelector options={languages} value={value} onValueChange={onValueChange} />
)

describe('the open list', () => {
  it('starts at the chosen option', () => {
    render(ui('es'))
    click(trigger())
    expect(focused()).toBe(option('Spanish'))
  })

  it('starts at the first option when none is chosen', () => {
    render(ui())
    click(trigger())
    expect(focused()).toBe(option('English'))
  })

  it('goes to the ends with Home and End', () => {
    render(ui('es'))
    click(trigger())
    expect(key(focused(), 'End').defaultPrevented).toBe(true)
    expect(focused()).toBe(option('French'))
    key(focused(), 'Home')
    expect(focused()).toBe(option('English'))
  })

  it('has one highlight, which the pointer moves too', () => {
    render(ui())
    click(trigger())
    move(option('French').firstElementChild ?? option('French'))
    expect(focused()).toBe(option('French'))
    key(focused(), 'ArrowUp')
    expect(focused()).toBe(option('Spanish'))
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
    render(ui('es'))
    click(trigger())
    expect(option('Spanish').querySelector('svg')).not.toBeNull()
    expect(option('English').querySelector('svg')).toBeNull()
  })
})

describe('choosing with the keyboard', () => {
  it.each(['Enter', ' '])('takes the highlighted language on %j', (name) => {
    const onValueChange = vi.fn()
    render(ui(undefined, onValueChange))
    key(trigger(), 'ArrowDown')
    key(focused(), 'ArrowDown')
    key(focused(), name)
    expect(onValueChange).toHaveBeenCalledWith('es')
    expect(listbox()).toBeNull()
    expect(focused()).toBe(trigger())
  })

  it('stays open, with the highlight where it was, when several can be chosen', () => {
    const onValueChange = vi.fn()
    render(<LanguageSelector multiple options={languages} value={['en']} onValueChange={onValueChange} />)
    click(trigger())
    key(focused(), 'ArrowDown')
    key(focused(), 'Enter')
    expect(onValueChange).toHaveBeenCalledWith(['en', 'es'])
    expect(listbox()).not.toBeNull()
    expect(focused()).toBe(option('Spanish'))
  })
})

describe('groups', () => {
  it('are named once for assistive technology, and shown as written', () => {
    render(<LanguageSelector options={[{ value: 'en', label: 'English', group: 'Popular' }]} />)
    click(trigger())
    const group = container.querySelector('[role="group"]')!
    expect(group.getAttribute('aria-label')).toBe('Popular')
    const heading = group.previousElementSibling!
    expect(heading.getAttribute('aria-hidden')).toBe('true')
    expect(heading.className).not.toContain('uppercase')
  })
})

describe('its name and its value', () => {
  it('names the field and the list, or takes the name of a visible label', () => {
    render(ui())
    click(trigger())
    expect([trigger(), listbox()!].map((el) => el.getAttribute('aria-label'))).toEqual(['Language', 'Language'])
    render(<LanguageSelector options={languages} aria-labelledby="shown" />)
    expect([trigger(), listbox()!].map((el) => el.getAttribute('aria-labelledby'))).toEqual(['shown', 'shown'])
    expect(trigger().hasAttribute('aria-label')).toBe(false)
  })

  it('follows a value set from outside after a choice was made here', () => {
    render(ui('en'))
    click(trigger())
    click(option('French'))
    // The owner has not taken the choice over.
    expect(trigger().textContent).toBe('English')
    render(ui('es'))
    expect(trigger().textContent).toBe('Spanish')
  })
})

describe('the field', () => {
  const chosen = () => trigger().textContent

  it('keeps the choice itself, from the one it starts at', () => {
    render(<LanguageSelector options={languages} defaultValue="es" />)
    expect(chosen()).toBe('Spanish')
    click(trigger())
    click(option('French'))
    expect(chosen()).toBe('French')
    render(<LanguageSelector options={languages} defaultValue="en" />)
    expect(chosen()).toBe('French')
  })

  it('starts at several', () => {
    render(<LanguageSelector multiple options={languages} defaultValue={['en', 'fr']} />)
    expect(chosen()).toBe('English, French')
  })

  it('has a small and a large size', () => {
    render(<LanguageSelector options={languages} size="sm" />)
    expect(trigger().className).toBe(selectorVariants({ size: 'sm' }))
    render(<LanguageSelector options={languages} />)
    expect(trigger().className).toBe(selectorVariants({ size: 'default' }))
  })

  it('stays closed while disabled, also when it was open', () => {
    render(<LanguageSelector options={languages} />)
    click(trigger())
    render(<LanguageSelector options={languages} disabled />)
    expect(listbox()).toBeNull()
    expect(trigger().disabled).toBe(true)
    render(<LanguageSelector options={languages} />)
    expect(listbox()).toBeNull()
  })

  it('says that the choice is wrong, and why', () => {
    render(<LanguageSelector options={languages} aria-invalid aria-describedby="why" />)
    expect(trigger().getAttribute('aria-invalid')).toBe('true')
    expect(trigger().getAttribute('aria-describedby')).toBe('why')
  })

  it('opens and chooses nothing while Enter is held', () => {
    const told = vi.fn()
    render(<LanguageSelector options={languages} onValueChange={told} />)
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
    render(<LanguageSelector options={languages} />)
    key(trigger(), 'ArrowUp')
    expect(focused()).toBe(option('French'))
  })
})

describe('a given value', () => {
  it('stays the choice until the owner gives another', () => {
    const onValueChange = vi.fn()
    render(ui('es', onValueChange))
    click(trigger())
    click(option('French'))
    expect(onValueChange).toHaveBeenCalledWith('fr')
    expect(trigger().textContent).toContain('Spanish')
  })
})
