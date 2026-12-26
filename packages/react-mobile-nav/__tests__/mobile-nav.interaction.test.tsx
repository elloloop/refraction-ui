// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { MobileNav, MobileNavContent, MobileNavLink, MobileNavTrigger } from '../src/index.js'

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
})

const press = (key: string) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true })
  act(() => void document.activeElement!.dispatchEvent(event))
  return event.defaultPrevented
}

const focused = () => document.activeElement!.textContent

describe('MobileNav with the keyboard', () => {
  beforeEach(() => {
    act(() =>
      root.render(
        <MobileNav defaultOpen>
          <MobileNavTrigger />
          <MobileNavContent>
            <MobileNavLink href="#home">Home</MobileNavLink>
            <MobileNavLink href="#pricing">Pricing</MobileNavLink>
            <input aria-label="Search" />
            <MobileNavLink href="#help">Help</MobileNavLink>
          </MobileNavContent>
        </MobileNav>,
      ),
    )
    host.querySelector('button')!.focus()
  })

  it('moves through its menu with the arrow keys, Home and End', () => {
    expect(press('ArrowDown')).toBe(true)
    expect(focused()).toBe('Home')
    press('ArrowUp')
    expect(focused()).toBe('Help')
    press('ArrowDown')
    expect(focused()).toBe('Home')
    press('End')
    expect(focused()).toBe('Help')
    press('Home')
    expect(focused()).toBe('Home')
    expect(press('a')).toBe(false)
  })

  it('leaves the arrow keys to a field in the menu', () => {
    const field = host.querySelector('input')!
    field.focus()
    expect(press('ArrowDown')).toBe(false)
    expect(document.activeElement).toBe(field)
  })

  it('closes when a link is chosen, not on a press beside the links', () => {
    const click = (element: Element) =>
      act(() => void element.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true })))
    const isOpen = () => host.querySelector('button')!.getAttribute('aria-expanded') === 'true'
    click(host.querySelector('input')!)
    expect(isOpen()).toBe(true)
    click(host.querySelector('a')!)
    expect(isOpen()).toBe(false)
  })

  it('closes on Escape and gives the focus back to its button', () => {
    press('End')
    press('Escape')
    expect(host.querySelector('[role="menu"]')!.getAttribute('data-state')).toBe('closed')
    expect(document.activeElement).toBe(host.querySelector('button'))
    expect(press('ArrowDown')).toBe(false)
  })
})
