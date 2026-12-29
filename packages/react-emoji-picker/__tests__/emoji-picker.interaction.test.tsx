// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { EMOJI_DATA, EmojiPicker } from '../src/index.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
  vi.restoreAllMocks()
})

const press = (key: string, init: KeyboardEventInit = {}) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => void document.activeElement!.dispatchEvent(event))
  return event.defaultPrevented
}

const tabs = () => [...host.querySelectorAll<HTMLElement>('[role="tab"]')]
const chosen = () => tabs().filter((tab) => tab.getAttribute('aria-selected') === 'true')
const names = (list: HTMLElement[]) => list.map((tab) => tab.getAttribute('aria-label'))

describe('the tabs of EmojiPicker', () => {
  it('are one stop of the Tab key and are walked with the arrow keys', () => {
    act(() => root.render(<EmojiPicker onStickerSelect={() => {}} />))
    const all = names(tabs())
    const stops = () => tabs().filter((tab) => tab.tabIndex === 0)
    expect(stops()).toEqual([tabs()[0]])

    tabs()[0].focus()
    expect(press('ArrowRight')).toBe(true)
    expect(document.activeElement).toBe(tabs()[1])
    expect(names(chosen())).toEqual([all[1]])
    expect(stops()).toEqual([tabs()[1]])

    press('Home')
    press('ArrowLeft')
    expect(names(chosen())).toEqual(['Stickers'])
    expect(host.querySelector('[role="grid"]')).toBeNull()
    press('ArrowRight')
    expect(names(chosen())).toEqual([all[0]])
    press('End')
    expect(document.activeElement).toBe(tabs().at(-1))
    expect(press('ArrowDown')).toBe(false)
    // Each tab draws hundreds of emoji, which takes a while on a busy machine.
  }, 20_000)
})

describe('the emoji of EmojiPicker', () => {
  const cells = () => [...host.querySelectorAll<HTMLElement>('[role="button"]')]
  const stops = () => cells().filter((cell) => cell.tabIndex === 0)
  const label = () => document.activeElement!.getAttribute('aria-label')
  const focus = (cell: HTMLElement) => act(() => cell.focus())
  const pick = () => act(() => (document.activeElement as HTMLElement).click())
  const recent = EMOJI_DATA.activities.slice(0, 3)

  // Every emoji is asked for its place on each key: count along the row once, until the row changes.
  const places = new Map<Element, number>()
  const placeOf = (element: Element) => {
    const siblings = element.parentElement!.children
    if (siblings[places.get(element) ?? -1] !== element)
      Array.from(siblings).forEach((sibling, index) => places.set(sibling, index))
    return places.get(element)!
  }

  beforeEach(() => {
    places.clear()
    // jsdom lays nothing out: six stand in a row, the ones used last in a row of their own.
    vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(function (this: Element) {
      const row = placeOf(this)
      const top = this.closest('[role="grid"]') ? 100 : 0
      return { top: top + Math.floor(row / 6) * 36, left: (row % 6) * 36 } as DOMRect
    })
  })

  it('are one stop of the Tab key and are walked with the arrow keys', () => {
    act(() => root.render(<EmojiPicker recentEmojis={recent} />))
    expect(stops()).toEqual([cells()[0]])

    focus(cells()[0])
    expect(press('ArrowRight')).toBe(true)
    expect(document.activeElement).toBe(cells()[1])
    press('ArrowDown')
    expect(document.activeElement).toBe(cells()[4])
    press('ArrowDown')
    expect(document.activeElement).toBe(cells()[10])
    expect(stops()).toEqual([cells()[10]])
    press('End')
    expect(document.activeElement).toBe(cells()[14])
    press('Home')
    expect(document.activeElement).toBe(cells()[9])
    press('End', { ctrlKey: true })
    expect(document.activeElement).toBe(cells().at(-1))
    press('Home', { ctrlKey: true })
    expect(document.activeElement).toBe(cells()[0])
    expect(press('ArrowUp')).toBe(true)
    expect(document.activeElement).toBe(cells()[0])
    expect(press('a')).toBe(false)
  }, 20_000)

  it('stay where they are as one is picked, which is first on the next tab', () => {
    const onSelect = vi.fn()
    act(() => root.render(<EmojiPicker recentEmojis={recent} maxRecent={3} onSelect={onSelect} />))
    const before = names(cells())
    focus(cells()[8])
    const picked = label()
    pick()
    expect(onSelect).toHaveBeenCalledWith(expect.objectContaining({ name: picked }))
    expect(names(cells())).toEqual(before)
    expect(document.activeElement).toBe(cells()[8])
    expect(stops()).toEqual([cells()[8]])

    act(() => tabs()[1].click())
    expect(names(cells()).slice(0, 3)).toEqual([picked, ...before.slice(0, 2)])
  }, 20_000)

  it('are those of the search it is given, until something else is typed or given', () => {
    const show = (search: string) => act(() => root.render(<EmojiPicker recentEmojis={recent} search={search} />))
    const field = () => host.querySelector('input')!
    show('fire engine')
    expect(field().value).toBe('fire engine')
    expect(names(cells())).toContain('fire engine')
    expect(tabs()).toEqual([])

    act(() => {
      Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(field(), 'no such emoji')
      field().dispatchEvent(new Event('input', { bubbles: true }))
    })
    expect(cells()).toEqual([])
    show('fire engine')
    expect(field().value).toBe('no such emoji')
    show('')
    expect(field().value).toBe('')
    expect(names(cells()).slice(0, 3)).toEqual(recent.map(({ name }) => name))

    // The colon that begins a shortcode asks for nothing yet.
    show(':')
    expect(tabs()).not.toEqual([])
    expect(names(cells()).slice(0, 3)).toEqual(recent.map(({ name }) => name))
  }, 20_000)

  it('start from the first again on another tab, stickers too', () => {
    act(() => root.render(<EmojiPicker onStickerSelect={() => {}} />))
    focus(cells()[5])
    act(() => tabs()[1].click())
    expect(stops()).toEqual([cells()[0]])

    act(() => tabs().at(-1)!.click())
    const stickers = () => [...host.querySelectorAll<HTMLElement>('button:not([role])')]
    const stickerStops = () => stickers().filter((sticker) => sticker.tabIndex === 0)
    expect(stickerStops()).toEqual([stickers()[0]])
    focus(stickers()[0])
    press('ArrowRight')
    expect(document.activeElement).toBe(stickers()[1])
    expect(stickerStops()).toEqual([stickers()[1]])
  }, 20_000)
})

describe('the search field of EmojiPicker', () => {
  const field = () => host.querySelector<HTMLInputElement>('input')!
  const clear = () => host.querySelector<HTMLButtonElement>('button[aria-label="Clear search"]')

  it('is emptied by its own button and by Escape', () => {
    act(() => root.render(<EmojiPicker search="pizza" />))
    act(() => clear()!.click())
    expect(field().value).toBe('')
    expect(clear()).toBeNull()
    expect(document.activeElement).toBe(field())

    act(() => root.render(<EmojiPicker search="heart" />))
    field().focus()
    expect(press('Escape')).toBe(true)
    expect(field().value).toBe('')
    expect(press('Escape')).toBe(false)
  })
})
