// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import {
  Command,
  CommandGroup,
  CommandInput,
  CommandList,
  CommandEmpty,
  CommandItem,
  CommandShortcut,
} from '../src/command.js'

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
const input = () => container.querySelector('input') as HTMLInputElement
const options = () => Array.from(container.querySelectorAll<HTMLElement>('[role="option"]'))
const empty = () => container.textContent?.includes('No results') ?? false

function type(value: string) {
  act(() => {
    const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!
    setter.call(input(), value)
    input().dispatchEvent(new Event('input', { bubbles: true }))
  })
}

function key(k: string, init: KeyboardEventInit = {}) {
  const event = new KeyboardEvent('keydown', { key: k, bubbles: true, cancelable: true, ...init })
  act(() => {
    input().dispatchEvent(event)
  })
  return event
}

/** What a screen reader is told outside of the palette. */
const said = () => [...document.querySelectorAll('body > [role="status"]')].map((region) => region.textContent).join()

function Palette({ onSelect }: { onSelect: (v: string) => void }) {
  return (
    <Command>
      <CommandInput placeholder="Search" />
      <CommandList>
        <CommandEmpty>No results</CommandEmpty>
        <CommandItem onSelect={() => onSelect('new')}>New file</CommandItem>
        <CommandItem onSelect={() => onSelect('open')}>Open file</CommandItem>
        <CommandItem value="settings" onSelect={() => onSelect('settings')}>Settings</CommandItem>
      </CommandList>
    </Command>
  )
}

describe('Command interaction', () => {
  it('does not show the empty state while items exist, and highlights the first item', () => {
    render(<Palette onSelect={() => {}} />)
    expect(empty()).toBe(false)
    expect(options().map((o) => o.getAttribute('aria-selected'))).toEqual(['true', 'false', 'false'])
    expect(input().getAttribute('aria-activedescendant')).toBe(options()[0].id)
  })

  it('filters items by the search and shows the empty state when nothing matches', () => {
    render(<Palette onSelect={() => {}} />)
    type('file')
    expect(options().map((o) => o.textContent)).toEqual(['New file', 'Open file'])
    type('zzz')
    expect(options()).toHaveLength(0)
    expect(empty()).toBe(true)
  })

  it('moves the highlight with arrows and selects with Enter', () => {
    const onSelect = vi.fn()
    render(<Palette onSelect={onSelect} />)
    key('ArrowDown')
    expect(options()[1].getAttribute('aria-selected')).toBe('true')
    key('Enter')
    expect(onSelect).toHaveBeenCalledWith('open')
    key('ArrowUp')
    key('ArrowUp')
    expect(options()[2].getAttribute('aria-selected')).toBe('true')
  })

  it('Enter selects the first match after filtering', () => {
    const onSelect = vi.fn()
    render(<Palette onSelect={onSelect} />)
    type('sett')
    key('Enter')
    expect(onSelect).toHaveBeenCalledWith('settings')
  })

  it('click selects an item', () => {
    const onSelect = vi.fn()
    render(<Palette onSelect={onSelect} />)
    act(() => options()[2].dispatchEvent(new MouseEvent('click', { bubbles: true })))
    expect(onSelect).toHaveBeenCalledWith('settings')
  })

  it('steps over disabled items, starting at the first one that can be chosen', () => {
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandItem disabled>One</CommandItem>
          <CommandItem>Two</CommandItem>
          <CommandItem disabled>Three</CommandItem>
          <CommandItem>Four</CommandItem>
        </CommandList>
      </Command>,
    )
    const highlighted = () => options().map((o) => o.hasAttribute('data-selected'))
    expect(highlighted()).toEqual([false, true, false, false])
    key('ArrowDown')
    expect(highlighted()).toEqual([false, false, false, true])
    key('ArrowDown')
    expect(highlighted()).toEqual([false, true, false, false])
  })

  it('goes from row to row as they stand, also through items inside a component', () => {
    const Files = () => (
      <>
        <CommandItem>Open</CommandItem>
        <CommandItem>Close</CommandItem>
      </>
    )
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandItem>Search</CommandItem>
          <CommandGroup heading="Files">
            <Files />
          </CommandGroup>
          <CommandItem>Settings</CommandItem>
        </CommandList>
      </Command>,
    )
    const highlighted = () => options().find((o) => o.hasAttribute('data-selected'))?.textContent
    const walked = [highlighted()]
    for (let i = 0; i < 4; i++) {
      key('ArrowDown')
      walked.push(highlighted())
    }
    expect(walked).toEqual(['Search', 'Open', 'Close', 'Settings', 'Search'])
  })

  it('highlights nothing when every item is disabled', () => {
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandItem disabled>One</CommandItem>
        </CommandList>
      </Command>,
    )
    key('ArrowDown')
    expect(options()[0].hasAttribute('data-selected')).toBe(false)
    expect(input().hasAttribute('aria-activedescendant')).toBe(false)
  })

  it('scrolls to the row the keyboard moves to, never to the one a pointer moves to', () => {
    const scrolled: string[] = []
    Element.prototype.scrollIntoView = function (this: Element) {
      scrolled.push(this.textContent ?? '')
    }
    try {
      render(<Palette onSelect={() => {}} />)
      expect(scrolled).toEqual([])
      act(() => options()[2].dispatchEvent(new MouseEvent('mousemove', { bubbles: true, movementX: 0, movementY: 6 })))
      expect(options()[2].hasAttribute('data-selected')).toBe(true)
      expect(scrolled).toEqual([])
      key('ArrowUp')
      expect(scrolled).toEqual(['Open file'])
    } finally {
      delete (Element.prototype as Partial<Element>).scrollIntoView
    }
  })

  it('leaves the field the keys that select, jump or compose', () => {
    const onSelect = vi.fn()
    render(<Palette onSelect={onSelect} />)
    for (const init of [{ shiftKey: true }, { altKey: true }, { isComposing: true }]) {
      expect(key('ArrowDown', init).defaultPrevented).toBe(false)
      expect(key('Enter', init).defaultPrevented).toBe(false)
    }
    expect(options()[0].getAttribute('aria-selected')).toBe('true')
    expect(onSelect).not.toHaveBeenCalled()
  })

  it('takes Escape only when somebody is told of it', () => {
    const onOpenChange = vi.fn()
    render(<Command><CommandInput /></Command>)
    expect(key('Escape').defaultPrevented).toBe(false)
    render(<Command onOpenChange={onOpenChange}><CommandInput /></Command>)
    expect(key('Escape', { isComposing: true }).defaultPrevented).toBe(false)
    expect(onOpenChange).not.toHaveBeenCalled()
    expect(key('Escape').defaultPrevented).toBe(true)
    expect(onOpenChange).toHaveBeenCalledWith(false)
  })

  it('tells a screen reader that a search found nothing, unless the page does', () => {
    render(<Palette onSelect={() => {}} />)
    expect(said()).toBe('')
    type('zzz')
    expect(said()).toBe('No results')
    type('')
    expect(said()).toBe('')

    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandEmpty aria-live="off">No results</CommandEmpty>
          <CommandItem>Open</CommandItem>
        </CommandList>
      </Command>,
    )
    type('zzz')
    expect(empty()).toBe(true)
    expect(said()).toBe('')
  })

  it('has a hint in its field, and room for the keys of a row', () => {
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandItem value="open">
            Open <CommandShortcut className="own">⌘O</CommandShortcut>
          </CommandItem>
        </CommandList>
      </Command>,
    )
    expect(input().placeholder).toBe('Type a command or search...')
    const keys = options()[0].querySelector('span')!
    expect(keys.textContent).toBe('⌘O')
    expect(keys.classList.contains('ms-auto')).toBe(true)
    expect(keys.classList.contains('own')).toBe(true)
  })

  it('says when a search is on, so a group without matches can leave with its heading', () => {
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandGroup heading="Files">
            <CommandItem>Open file</CommandItem>
          </CommandGroup>
          <CommandGroup heading="Go to">
            <CommandItem>Settings</CommandItem>
          </CommandGroup>
        </CommandList>
      </Command>,
    )
    const palette = container.querySelector('[role="combobox"]')!
    const groups = () =>
      [...container.querySelectorAll('[role="group"]')].map(
        (group) => group.querySelector(':scope > :not([data-slot=command-heading])') !== null,
      )
    expect(palette.hasAttribute('data-searching')).toBe(false)
    expect(groups()).toEqual([true, true])
    type('sett')
    expect(palette.hasAttribute('data-searching')).toBe(true)
    expect(groups()).toEqual([false, true])
  })
})

describe('rows that look alike', () => {
  const selected = () => options().map((row) => row.getAttribute('aria-selected'))

  it('highlights and chooses one of two rows with the same value', () => {
    const chosen: string[] = []
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandItem value="copy" onSelect={() => chosen.push('first')}>Copy</CommandItem>
          <CommandItem value="copy" onSelect={() => chosen.push('second')}>Copy</CommandItem>
        </CommandList>
      </Command>,
    )
    expect(selected()).toEqual(['true', 'false'])
    key('ArrowDown')
    expect(selected()).toEqual(['false', 'true'])
    expect(input().getAttribute('aria-activedescendant')).toBe(options()[1].id)
    key('Enter')
    expect(chosen).toEqual(['second'])
  })

  it('takes the value of a row from its words, without its keys', () => {
    render(
      <Command>
        <CommandInput />
        <CommandList>
          <CommandItem>
            <svg aria-hidden="true" />
            <span>Open settings</span>
            <CommandShortcut>Ctrl+Q</CommandShortcut>
          </CommandItem>
        </CommandList>
      </Command>,
    )
    expect(options()[0].dataset.value).toBe('Open settings')
    type('sett')
    expect(options()).toHaveLength(1)
    type('ctrl')
    expect(options()).toHaveLength(0)
  })

  it('narrows to the value of a controlled field, and only to that', () => {
    const list = (value: string) => (
      <Command>
        <CommandInput value={value} onChange={() => {}} />
        <CommandList>
          <CommandItem>One</CommandItem>
          <CommandItem>Two</CommandItem>
        </CommandList>
      </Command>
    )
    render(list('tw'))
    expect(options().map((row) => row.textContent)).toEqual(['Two'])
    type('one')
    expect(options().map((row) => row.textContent)).toEqual(['Two'])
    render(list('on'))
    expect(options().map((row) => row.textContent)).toEqual(['One'])
  })
})

describe('CommandInput with a value from the start', () => {
  it('does not scroll the page to the list', () => {
    const scrolled = vi.fn()
    Element.prototype.scrollIntoView = scrolled
    render(
      <Command>
        <CommandInput value="set" onChange={() => {}} />
        <CommandList>
          <CommandItem value="settings">Settings</CommandItem>
        </CommandList>
      </Command>,
    )
    expect(options()).toHaveLength(1)
    expect(scrolled).not.toHaveBeenCalled()
    delete (Element.prototype as Partial<Element>).scrollIntoView
  })
})
