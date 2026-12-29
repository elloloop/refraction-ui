// @vitest-environment jsdom
import { describe, it, expect, vi, afterAll } from 'vitest'
import { initNavbars } from '../src/navbar-client.js'

const change: Array<() => void> = []
const wide = {
  matches: false,
  addEventListener: vi.fn((_: string, listener: () => void) => change.push(listener)),
}
vi.stubGlobal('matchMedia', () => wide)
afterAll(() => vi.unstubAllGlobals())

const navbar = `
  <header data-rfr-navbar="">
    <nav>
      <button data-rfr-navbar-menu aria-expanded="false"></button>
      <div><a href="#a">A</a></div>
      <div data-rfr-navbar-actions></div>
    </nav>
  </header>`

const button = () => document.querySelector<HTMLButtonElement>('button')!
const actionsFirst = () =>
  button().previousElementSibling?.hasAttribute('data-rfr-navbar-actions') ?? false

describe('initNavbars', () => {
  it('listens to the window once, for the navbars that are on the page', () => {
    document.body.innerHTML = navbar
    initNavbars()
    const replaced = document.querySelector('header')!
    expect(actionsFirst()).toBe(true)

    // A view transition puts another navbar in its place.
    document.body.innerHTML = navbar
    initNavbars()
    expect(wide.addEventListener).toHaveBeenCalledTimes(1)

    button().click()
    wide.matches = true
    change.forEach((listener) => listener())
    expect(button().getAttribute('aria-expanded')).toBe('false')
    expect(actionsFirst()).toBe(false)
    // The one that is gone is left as it was.
    expect(replaced.querySelector('button')!.previousElementSibling).not.toBeNull()
  })

  it('closes the open menu on a press beside it', () => {
    wide.matches = false
    document.body.innerHTML = navbar
    initNavbars()
    button().click()
    expect(button().getAttribute('aria-expanded')).toBe('true')
    document.body.dispatchEvent(new Event('pointerdown', { bubbles: true }))
    expect(button().getAttribute('aria-expanded')).toBe('false')
  })
})
