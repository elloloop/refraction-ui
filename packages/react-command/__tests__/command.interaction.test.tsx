// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Command, CommandGroup, CommandInput, CommandList, CommandEmpty, CommandItem } from '../src/command.js'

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

function key(k: string) {
  act(() => {
    input().dispatchEvent(new KeyboardEvent('keydown', { key: k, bubbles: true, cancelable: true }))
  })
}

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
