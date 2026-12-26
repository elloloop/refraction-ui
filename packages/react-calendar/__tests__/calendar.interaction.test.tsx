// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Calendar, type CalendarProps } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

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

const june = (day: number) => new Date(2026, 5, day)

function render(props: CalendarProps = {}) {
  act(() => root.render(<Calendar today={june(10)} defaultValue={june(18)} {...props} />))
}

const days = () => [...container.querySelectorAll<HTMLButtonElement>('[role="gridcell"]')]
const day = (label: string) => days().find((cell) => cell.getAttribute('aria-label')!.includes(`${label}, 2026`))!
const title = () => container.querySelector('[aria-live]')!.textContent
const focused = () => document.activeElement?.getAttribute('aria-label')
const tabStops = () => days().filter((cell) => cell.tabIndex === 0).map((cell) => cell.getAttribute('aria-label'))

function press(key: string, init: KeyboardEventInit = {}) {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => {
    document.activeElement!.dispatchEvent(event)
  })
  return event
}

describe('the days and the keyboard', () => {
  it('are one Tab stop: the selected day, in rows of a week', () => {
    render()
    expect(days()).toHaveLength(42)
    expect(tabStops()).toEqual(['Thursday, June 18, 2026'])
    const weeks = container.querySelectorAll('[role="rowgroup"] > [role="row"]')
    expect([...weeks].map((week) => week.children.length)).toEqual([7, 7, 7, 7, 7, 7])
  })

  it('move the focus and the Tab stop, and select nothing by it', () => {
    const onSelect = vi.fn()
    render({ onSelect })
    act(() => day('June 18').focus())
    expect(press('ArrowRight').defaultPrevented).toBe(true)
    expect(focused()).toBe('Friday, June 19, 2026')
    expect(tabStops()).toEqual(['Friday, June 19, 2026'])
    press('Home')
    expect(focused()).toBe('Sunday, June 14, 2026')
    expect(onSelect).not.toHaveBeenCalled()
  })

  it('go on into other months, which are then shown', () => {
    const onMonthChange = vi.fn()
    render({ onMonthChange })
    act(() => day('June 18').focus())
    press('PageDown')
    expect([title(), focused()]).toEqual(['July 2026', 'Saturday, July 18, 2026'])
    press('PageUp', { shiftKey: true })
    expect([title(), focused()]).toEqual(['July 2025', 'Friday, July 18, 2025'])
    expect(onMonthChange.mock.calls.map(([month]) => month)).toEqual([new Date(2026, 6, 1), new Date(2025, 6, 1)])
  })

  it('go over the edge of the month by an arrow', () => {
    render({ defaultValue: june(30) })
    act(() => day('June 30').focus())
    press('ArrowRight')
    expect([title(), focused()]).toEqual(['July 2026', 'Wednesday, July 1, 2026'])
    press('ArrowLeft')
    expect([title(), focused()]).toEqual(['June 2026', 'Tuesday, June 30, 2026'])
  })

  it('skip disabled days and stop at the end of the range', () => {
    render({ disabledDates: [june(19), june(20)], maxDate: june(21) })
    act(() => day('June 18').focus())
    press('ArrowRight')
    expect(focused()).toBe('Sunday, June 21, 2026')
    // The page does not scroll instead.
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(focused()).toBe('Sunday, June 21, 2026')
  })

  it('follow the month of a parent, also when it answers later', () => {
    const onMonthChange = vi.fn()
    render({ month: june(1), onMonthChange })
    act(() => day('June 18').focus())
    press('PageDown')
    expect(title()).toBe('June 2026')
    render({ month: onMonthChange.mock.calls[0][0], onMonthChange })
    expect([title(), focused()]).toEqual(['July 2026', 'Saturday, July 18, 2026'])
  })

  it('leave the focus on the arrows of the month', () => {
    render()
    act(() => day('June 18').focus())
    const next = container.querySelector<HTMLButtonElement>('[aria-label="Next month"]')!
    act(() => next.focus())
    act(() => next.click())
    expect(document.activeElement).toBe(next)
    expect(tabStops()).toEqual(['Wednesday, July 1, 2026'])
  })

  it('mirror the arrows on a page from right to left', () => {
    container.style.direction = 'rtl'
    render()
    act(() => day('June 18').focus())
    press('ArrowLeft')
    expect(focused()).toBe('Friday, June 19, 2026')
  })

  it('leave the shortcuts of the browser alone', () => {
    render()
    act(() => day('June 18').focus())
    expect(press('ArrowLeft', { altKey: true }).defaultPrevented).toBe(false)
    expect(press('Enter').defaultPrevented).toBe(false)
    expect(focused()).toBe('Thursday, June 18, 2026')
  })

  it('stop at the day that was selected last', () => {
    render()
    act(() => day('June 23').click())
    expect(tabStops()).toEqual(['Tuesday, June 23, 2026'])
  })
})

describe('a day from outside', () => {
  const selected = () => days().filter((cell) => cell.getAttribute('aria-selected') === 'true').map((cell) => cell.textContent)

  it('that is taken away leaves none, also after one was chosen here', () => {
    render({ defaultValue: undefined })
    act(() => day('June 11').click())
    expect(selected()).toEqual(['11'])
    render({ value: june(11) })
    render({ value: undefined })
    expect(selected()).toEqual([])
  })
})
