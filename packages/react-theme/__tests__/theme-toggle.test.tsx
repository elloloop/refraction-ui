// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { ThemeProvider, ThemeToggle, themeToggleTokens, type ThemeToggleProps } from '../src/index.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  localStorage.clear()
  vi.stubGlobal('matchMedia', () => ({ matches: false, addEventListener() {}, removeEventListener() {} }))
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.unstubAllGlobals()
})

function show(props: ThemeToggleProps = {}) {
  act(() =>
    root.render(
      <ThemeProvider defaultMode="light">
        <ThemeToggle {...props} />
      </ThemeProvider>,
    ),
  )
}

const all = (role: string) => Array.from(container.querySelectorAll<HTMLElement>(`[role="${role}"]`))
const chosen = (role: string) => all(role).filter((el) => el.getAttribute('aria-checked') === 'true').map((el) => el.getAttribute('aria-label') ?? el.textContent)
const press = (key: string) =>
  act(() => {
    document.activeElement!.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true }))
  })
const click = (el: HTMLElement) => act(() => el.click())

describe('ThemeToggle, segmented', () => {
  it('is a radio group with the present mode chosen', () => {
    show({ className: 'ml-auto' })
    const [group] = all('radiogroup')
    expect(group.getAttribute('aria-label')).toBe('Theme')
    expect(group.className).toContain('ml-auto')
    expect(all('radio').map((el) => el.getAttribute('aria-label'))).toEqual(['Light', 'Dark', 'System'])
    expect(chosen('radio')).toEqual(['Light'])
  })

  it('chooses with a click', () => {
    show()
    click(all('radio')[1])
    expect(chosen('radio')).toEqual(['Dark'])
    expect(document.documentElement.classList.contains('dark')).toBe(true)
  })

  it('is one tab stop, and the arrow keys move the choice with the focus', () => {
    show()
    expect(all('radio').map((el) => el.tabIndex)).toEqual([0, -1, -1])
    all('radio')[0].focus()
    press('ArrowLeft')
    expect(chosen('radio')).toEqual(['System'])
    expect(document.activeElement).toBe(all('radio')[2])
    expect(all('radio').map((el) => el.tabIndex)).toEqual([-1, -1, 0])
    press('Home')
    expect(chosen('radio')).toEqual(['Light'])
  })
})

describe('ThemeProvider', () => {
  it('tells of each new choice, once', () => {
    const onModeChange = vi.fn()
    act(() =>
      root.render(
        <ThemeProvider defaultMode="light" onModeChange={onModeChange}>
          <ThemeToggle />
        </ThemeProvider>,
      ),
    )
    expect(onModeChange).not.toHaveBeenCalled()
    click(all('radio')[1])
    click(all('radio')[1])
    expect(onModeChange.mock.calls).toEqual([['dark']])
  })
})

describe('ThemeToggle, in another language', () => {
  const labels = { theme: 'Thema', toggle: 'Thema wechseln', light: 'Hell', dark: 'Dunkel', system: 'System' }

  it('says the words it is given', () => {
    show({ labels })
    expect(all('radiogroup')[0].getAttribute('aria-label')).toBe('Thema')
    expect(all('radio').map((el) => el.getAttribute('aria-label'))).toEqual(['Hell', 'Dunkel', 'System'])
  })

  it('writes them in its menu, and keeps its own for those left out', () => {
    show({ variant: 'dropdown', labels: { toggle: labels.toggle, dark: labels.dark } })
    click(container.querySelector<HTMLElement>('[aria-label="Thema wechseln"]')!)
    expect(all('menu')[0].getAttribute('aria-label')).toBe('Theme')
    expect(all('menuitemradio').map((el) => el.textContent)).toEqual(['Light', 'Dunkel', 'System'])
  })
})

describe('ThemeToggle, dropdown', () => {
  const trigger = () => container.querySelector<HTMLElement>('[aria-label="Toggle theme"]')!

  it('opens a menu at the chosen row', () => {
    show({ variant: 'dropdown' })
    expect(trigger().getAttribute('aria-haspopup')).toBe('menu')
    expect(trigger().getAttribute('aria-expanded')).toBe('false')
    expect(all('menu')).toHaveLength(0)
    click(trigger())
    expect(trigger().getAttribute('aria-expanded')).toBe('true')
    expect(trigger().getAttribute('aria-controls')).toBe(all('menu')[0].id)
    expect(chosen('menuitemradio')).toEqual(['Light'])
    expect(document.activeElement).toBe(all('menuitemradio')[0])
  })

  it('moves with the arrow keys, round the ends, and with the pointer', () => {
    show({ variant: 'dropdown' })
    click(trigger())
    press('ArrowUp')
    expect(document.activeElement?.textContent).toBe('System')
    press('ArrowDown')
    expect(document.activeElement?.textContent).toBe('Light')
    press('End')
    expect(document.activeElement?.textContent).toBe('System')
    act(() => {
      all('menuitemradio')[1].dispatchEvent(new Event('pointermove', { bubbles: true }))
    })
    expect(document.activeElement?.textContent).toBe('Dark')
    expect(chosen('menuitemradio')).toEqual(['Light'])
  })

  it('chooses, closes and gives the focus back', () => {
    show({ variant: 'dropdown' })
    click(trigger())
    click(all('menuitemradio')[1])
    expect(all('menu')).toHaveLength(0)
    expect(document.activeElement).toBe(trigger())
    click(trigger())
    expect(chosen('menuitemradio')).toEqual(['Dark'])
  })

  it('leaves the arrow keys that point sideways alone', () => {
    show({ variant: 'dropdown' })
    click(trigger())
    press('ArrowRight')
    expect(document.activeElement).toBe(all('menuitemradio')[0])
  })

  it.each(['Escape', 'Tab'])('%s closes it and goes back to the button', (key) => {
    show({ variant: 'dropdown' })
    click(trigger())
    press(key)
    expect(all('menu')).toHaveLength(0)
    expect(document.activeElement).toBe(trigger())
  })

  it('closes on a press anywhere else, not on one in the menu', () => {
    show({ variant: 'dropdown' })
    click(trigger())
    act(() => {
      all('menu')[0].dispatchEvent(new Event('pointerdown', { bubbles: true }))
    })
    expect(all('menu')).toHaveLength(1)
    act(() => {
      document.body.dispatchEvent(new Event('pointerdown', { bubbles: true }))
    })
    expect(all('menu')).toHaveLength(0)
  })

  it('stays inside the window', () => {
    show({ variant: 'dropdown' })
    vi.spyOn(HTMLElement.prototype, 'offsetWidth', 'get').mockReturnValue(160)
    vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(110)
    const at = vi.spyOn(trigger(), 'getBoundingClientRect')
    at.mockReturnValue(new DOMRect(8, window.innerHeight - 40, 32, 32))
    click(trigger())
    const [menu] = all('menu')
    expect(menu.dataset.side).toBe('top')
    expect(parseFloat(menu.style.left)).toBeGreaterThanOrEqual(8)
    expect(parseFloat(menu.style.top)).toBe(window.innerHeight - 40 - 4 - 110)
    vi.restoreAllMocks()
  })
})

it('gives a brand the custom properties of the toggle', () => {
  expect(themeToggleTokens.name).toBe('theme-toggle')
})
