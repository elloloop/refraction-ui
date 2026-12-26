// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from '../src/index.js'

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

const field = () => document.querySelector<HTMLInputElement>('input')!
const trigger = () => host.querySelector<HTMLButtonElement>('button')!

function open(props: Partial<React.ComponentProps<typeof DropdownMenuItem>>) {
  act(() =>
    root.render(
      <>
        <DropdownMenu>
          <DropdownMenuTrigger>Add</DropdownMenuTrigger>
          <DropdownMenuContent>
            <DropdownMenuItem {...props}>Note</DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>
        <input />
      </>,
    ),
  )
  act(() => trigger().click())
  const item = document.querySelector<HTMLElement>('[role="menuitem"]')!
  item.focus()
  return item
}

const press = (item: HTMLElement) =>
  act(() => void item.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true, cancelable: true })))

describe('the focus after a choice', () => {
  it.each([
    ['a click', (item: HTMLElement) => act(() => item.click())],
    ['Enter', press],
  ])('goes back to the trigger after %s', (_, choose) => {
    choose(open({}))
    expect(document.querySelector('[role="menu"]')).toBeNull()
    expect(document.activeElement).toBe(trigger())
  })

  it.each([
    ['a click', (item: HTMLElement) => act(() => item.click())],
    ['Enter', press],
  ])('stays where onSelect has put it after %s', (_, choose) => {
    choose(open({ onSelect: () => field().focus() }))
    expect(document.querySelector('[role="menu"]')).toBeNull()
    expect(document.activeElement).toBe(field())
  })

  it('stays where onClick has put it', () => {
    const item = open({ onClick: () => field().focus() })
    act(() => item.click())
    expect(document.activeElement).toBe(field())
  })
})
