// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import {
  DropdownMenu,
  DropdownMenuCheckboxItem,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuShortcut,
  DropdownMenuSub,
  DropdownMenuSubContent,
  DropdownMenuSubTrigger,
  DropdownMenuTrigger,
  dropdownMenuIndicatorClass,
  menuInsetClass,
} from '../src/index.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLDivElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

const trigger = () => host.querySelector<HTMLButtonElement>('button')!
const menus = () => Array.from(document.querySelectorAll<HTMLElement>('[role="menu"]'))
const row = (name: string) =>
  Array.from(document.querySelectorAll<HTMLElement>('[role^="menuitem"]')).find((el) => el.textContent?.startsWith(name))!
const key = (name: string) =>
  act(() => void document.activeElement!.dispatchEvent(new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true })))

/** `detail` is how many times a pointer has pressed; none for the keyboard. */
const click = (el: Element, detail = 0) =>
  act(() => void el.dispatchEvent(new MouseEvent('click', { detail, bubbles: true, cancelable: true })))

function open(rows: React.ReactNode, detail = 0) {
  act(() =>
    root.render(
      <DropdownMenu>
        <DropdownMenuTrigger>Actions</DropdownMenuTrigger>
        <DropdownMenuContent>{rows}</DropdownMenuContent>
      </DropdownMenu>,
    ),
  )
  click(trigger(), detail)
}

const ROWS = ['Copy', 'Cut', 'Paste'].map((name) => <DropdownMenuItem key={name}>{name}</DropdownMenuItem>)

describe('what has the focus when it opens', () => {
  it('is the first row after a key', () => {
    open(ROWS)
    expect(document.activeElement).toBe(row('Copy'))
  })

  it('is the menu itself after a press, and the arrows then enter it', () => {
    open(ROWS, 1)
    expect(document.activeElement).toBe(menus()[0])
    key('ArrowDown')
    expect(document.activeElement).toBe(row('Copy'))
    key('Escape')
    expect(menus()).toEqual([])
    expect(document.activeElement).toBe(trigger())
  })

  it('is the first row again when a key opens it after a press', () => {
    open(ROWS, 1)
    key('Escape')
    click(trigger())
    expect(document.activeElement).toBe(row('Copy'))
  })
})

describe('typing', () => {
  it('finds the row that starts with it', () => {
    open(ROWS)
    key('p')
    expect(document.activeElement).toBe(row('Paste'))
  })

  it('reads textValue in place of the text', () => {
    open([...ROWS, <DropdownMenuItem key="x" textValue="Zip">Compress</DropdownMenuItem>])
    key('z')
    expect(document.activeElement).toBe(row('Compress'))
  })

  it('stays in a field that is in the menu', () => {
    open([<input key="field" />, ...ROWS])
    const field = document.querySelector('input')!
    field.focus()
    key('p')
    key('Home')
    expect(document.activeElement).toBe(field)
    key('ArrowDown')
    expect(document.activeElement).toBe(row('Copy'))
  })
})

describe('rows', () => {
  it('lines up an inset row and label', () => {
    open(
      <DropdownMenuGroup>
        <DropdownMenuLabel inset>File</DropdownMenuLabel>
        <DropdownMenuItem inset>Rename</DropdownMenuItem>
        <DropdownMenuItem>Move</DropdownMenuItem>
      </DropdownMenuGroup>,
    )
    expect(document.querySelector('[role="group"]')!.firstElementChild!.className).toContain(menuInsetClass)
    expect(row('Rename').className).toContain(menuInsetClass)
    expect(row('Move').className).not.toContain(menuInsetClass)
  })

  it('shows the keys of a row at its end', () => {
    open(
      <DropdownMenuItem>
        Copy<DropdownMenuShortcut>Ctrl C</DropdownMenuShortcut>
      </DropdownMenuItem>,
    )
    expect(row('Copy').querySelector('span')!.className).toContain('ms-auto')
  })

  it('checks one row, and one of a set, in the colour of this menu', () => {
    const onCheckedChange = vi.fn()
    const onValueChange = vi.fn()
    const rows = (
      <>
        <DropdownMenuCheckboxItem checked onCheckedChange={onCheckedChange}>
          Ruler
        </DropdownMenuCheckboxItem>
        <DropdownMenuRadioGroup value="100" onValueChange={onValueChange}>
          <DropdownMenuRadioItem value="100">Whole</DropdownMenuRadioItem>
          <DropdownMenuRadioItem value="50">Half</DropdownMenuRadioItem>
        </DropdownMenuRadioGroup>
      </>
    )
    open(rows)
    expect(document.activeElement).toBe(row('Ruler'))
    expect(row('Ruler').getAttribute('aria-checked')).toBe('true')
    expect(row('Ruler').firstElementChild!.className).toBe(dropdownMenuIndicatorClass)
    key('Enter')
    expect(onCheckedChange).toHaveBeenCalledWith(false)
    expect(menus()).toEqual([])
    expect(document.activeElement).toBe(trigger())

    click(trigger())
    key('End')
    key('Enter')
    expect(onValueChange).toHaveBeenCalledWith('50')
  })
})

describe('a submenu', () => {
  const onSelect = vi.fn()
  const rows = (
    <>
      {ROWS}
      <DropdownMenuSub>
        <DropdownMenuSubTrigger>Move to</DropdownMenuSubTrigger>
        <DropdownMenuSubContent>
          <DropdownMenuItem onSelect={onSelect}>Archive</DropdownMenuItem>
        </DropdownMenuSubContent>
      </DropdownMenuSub>
    </>
  )

  it('opens with the arrow, closes with the other, and a choice in it closes everything', () => {
    open(rows)
    key('End')
    key('ArrowRight')
    expect(menus()).toHaveLength(2)
    expect(document.activeElement).toBe(row('Archive'))
    key('ArrowLeft')
    expect(menus()).toHaveLength(1)
    expect(document.activeElement).toBe(row('Move to'))
    key('ArrowRight')
    key('Enter')
    expect(onSelect).toHaveBeenCalledOnce()
    expect(menus()).toEqual([])
    expect(document.activeElement).toBe(trigger())
  })

  it('is part of the menu for a press', () => {
    open(rows)
    key('End')
    key('ArrowRight')
    act(() => void row('Archive').dispatchEvent(new Event('pointerdown', { bubbles: true })))
    expect(menus()).toHaveLength(2)
    act(() => void document.body.dispatchEvent(new Event('pointerdown', { bubbles: true })))
    expect(menus()).toEqual([])
  })
})

it('lines the right edges up where the text runs from right to left', () => {
  act(() =>
    root.render(
      <DropdownMenu>
        <DropdownMenuTrigger style={{ direction: 'rtl' }}>Actions</DropdownMenuTrigger>
        <DropdownMenuContent>{ROWS}</DropdownMenuContent>
      </DropdownMenu>,
    ),
  )
  trigger().getBoundingClientRect = () => new DOMRect(300, 100, 40, 40)
  click(trigger())
  expect(menus()[0].style.left).toBe('340px')
})

describe('under a trigger whose text runs from right to left', () => {
  it('runs that way too', () => {
    act(() =>
      root.render(
        <DropdownMenu>
          <DropdownMenuTrigger style={{ direction: 'rtl' }}>Actions</DropdownMenuTrigger>
          <DropdownMenuContent>{ROWS}</DropdownMenuContent>
        </DropdownMenu>,
      ),
    )
    click(trigger())
    expect(menus()[0].getAttribute('dir')).toBe('rtl')
  })
})

describe('the focus the pointer brings', () => {
  it('marks the row, so that it shows no ring', () => {
    open(ROWS)
    act(() => void row('Cut').dispatchEvent(new PointerEvent('pointermove', { bubbles: true })))
    expect(row('Cut').hasAttribute('data-pointer')).toBe(true)
    key('ArrowDown')
    expect(row('Cut').hasAttribute('data-pointer')).toBe(false)
  })
})
