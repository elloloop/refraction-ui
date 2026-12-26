// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
  computeMenuPosition,
} from '../src/dropdown-menu.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const rect = { top: 100, bottom: 132, left: 40, right: 140, width: 100 }

describe('computeMenuPosition', () => {
  it('places the menu under the trigger with the offset, aligned by edge', () => {
    expect(computeMenuPosition(rect, 200, 'start', 4)).toEqual({ position: 'fixed', top: 136, left: 40, minWidth: 100 })
    expect(computeMenuPosition(rect, 60, 'end', 4).left).toBe(80)
    expect(computeMenuPosition(rect, 60, 'center', 4).left).toBe(60)
  })

  it('never positions off the left edge of the viewport', () => {
    expect(computeMenuPosition(rect, 400, 'end', 4).left).toBe(0)
  })
})

describe('computeMenuPosition in a window', () => {
  const room = { contentHeight: 200, viewportWidth: 800, viewportHeight: 600 }

  it('stays under the trigger while there is space', () => {
    expect(computeMenuPosition(rect, 200, 'start', 4, room)).toEqual({
      position: 'fixed',
      top: 136,
      left: 40,
      minWidth: 100,
      transformOrigin: '50px 0',
    })
  })

  it('opens above when only there is space', () => {
    const low = { top: 500, bottom: 532, left: 40, right: 140, width: 100 }
    const place = computeMenuPosition(low, 200, 'start', 4, room)
    expect(place.top).toBe(500 - 4 - 200)
    expect(place.maxHeight).toBeUndefined()
    expect(place.transformOrigin).toBe('50px 100%')
  })

  it('scrolls when neither side has the space', () => {
    const place = computeMenuPosition(rect, 200, 'start', 4, { ...room, contentHeight: 900 })
    expect(place.top).toBe(136)
    expect(place.maxHeight).toBe(600 - 136 - 8)
  })

  it('keeps away from both side edges', () => {
    const right = { top: 100, bottom: 132, left: 700, right: 790, width: 90 }
    expect(computeMenuPosition(right, 200, 'start', 4, room).left).toBe(800 - 200 - 8)
    expect(computeMenuPosition(rect, 400, 'end', 4, room).left).toBe(8)
  })
})

describe('DropdownMenuContent anchoring and dismissal', () => {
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

  function renderMenu() {
    act(() =>
      root.render(
        <DropdownMenu>
          <DropdownMenuTrigger>Open</DropdownMenuTrigger>
          <DropdownMenuContent>
            <DropdownMenuItem>Rename</DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>,
      ),
    )
    const trigger = container.querySelector('button')!
    trigger.getBoundingClientRect = () => ({ ...rect, x: rect.left, y: rect.top, height: 32, toJSON: () => ({}) }) as DOMRect
    act(() => trigger.dispatchEvent(new MouseEvent('click', { bubbles: true })))
    return trigger
  }

  it('anchors the portalled menu under the trigger', () => {
    renderMenu()
    const menu = document.body.querySelector<HTMLElement>('[role="menu"]')!
    expect(menu.style.position).toBe('fixed')
    expect(menu.style.top).toBe('136px')
    expect(menu.style.left).toBe('40px')
  })

  it('measures its own width, not the page width, before aligning to the end edge', () => {
    // jsdom has no layout, so report what a browser would: a block in normal
    // flow is as wide as <body>, a fixed box shrinks to its content.
    const offsetWidth = Object.getOwnPropertyDescriptor(HTMLElement.prototype, 'offsetWidth')!
    Object.defineProperty(HTMLElement.prototype, 'offsetWidth', {
      configurable: true,
      get(this: HTMLElement) {
        return this.style.position === 'fixed' ? 60 : 1024
      },
    })
    try {
      act(() =>
        root.render(
          <DropdownMenu>
            <DropdownMenuTrigger>Open</DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              <DropdownMenuItem>Rename</DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>,
        ),
      )
      const trigger = container.querySelector('button')!
      trigger.getBoundingClientRect = () => ({ ...rect, x: rect.left, y: rect.top, height: 32, toJSON: () => ({}) }) as DOMRect
      act(() => trigger.dispatchEvent(new MouseEvent('click', { bubbles: true })))
      const menu = document.body.querySelector<HTMLElement>('[role="menu"]')!
      // trigger.right (140) - menu width (60). Measured in normal flow, the
      // page-wide box would have clamped it to 0.
      expect(menu.style.left).toBe('80px')
    } finally {
      Object.defineProperty(HTMLElement.prototype, 'offsetWidth', offsetWidth)
    }
  })

  it('moves the focus with the pointer, but not onto a disabled row', () => {
    act(() =>
      root.render(
        <DropdownMenu defaultOpen>
          <DropdownMenuTrigger>Open</DropdownMenuTrigger>
          <DropdownMenuContent>
            <DropdownMenuItem>Rename</DropdownMenuItem>
            <DropdownMenuItem>Copy link</DropdownMenuItem>
            <DropdownMenuItem disabled>Move</DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>,
      ),
    )
    const [first, second, disabled] = Array.from(document.body.querySelectorAll<HTMLElement>('[role="menuitem"]'))
    expect(document.activeElement).toBe(first)
    act(() => second.dispatchEvent(new Event('pointermove', { bubbles: true })))
    expect(document.activeElement).toBe(second)
    act(() => disabled.dispatchEvent(new Event('pointermove', { bubbles: true })))
    expect(document.activeElement).toBe(second)
  })

  it('closes on a pointer press outside, not inside', () => {
    renderMenu()
    const menu = document.body.querySelector<HTMLElement>('[role="menu"]')!
    act(() => menu.dispatchEvent(new Event('pointerdown', { bubbles: true })))
    expect(document.body.querySelector('[role="menu"]')).not.toBeNull()
    act(() => document.body.dispatchEvent(new Event('pointerdown', { bubbles: true })))
    expect(document.body.querySelector('[role="menu"]')).toBeNull()
  })
})
