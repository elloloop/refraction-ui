// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Calendar, type CalendarProps, type CalendarRange } from '../src/index.js'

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
const render = (props: CalendarProps = {}) =>
  act(() => root.render(<Calendar today={june(10)} defaultMonth={june(1)} {...props} />))
const cells = () => [...container.querySelectorAll<HTMLElement>('[role="gridcell"]')]
const day = (label: string) => cells().find((cell) => cell.getAttribute('aria-label')?.includes(`${label}, 2026`))!
const press = (label: string) => act(() => day(label).click())
const chosen = () =>
  cells()
    .filter((cell) => cell.getAttribute('aria-selected') === 'true')
    .map((cell) => cell.textContent)
const bands = () => cells().filter((cell) => cell.parentElement!.className.includes('before:')).map((cell) => cell.textContent)

describe('one day', () => {
  it('is chosen and cleared by a press', () => {
    const onDateSelected = vi.fn()
    render({ onDateSelected })
    press('June 18')
    expect(chosen()).toEqual(['18'])
    press('June 18')
    expect(chosen()).toEqual([])
    expect(onDateSelected.mock.calls).toEqual([[june(18)], [undefined]])
  })

  it('stays with a parent that does not clear it, and without a way to say so', () => {
    render({ defaultSelectedDate: june(18), allowDeselect: false })
    press('June 18')
    expect(chosen()).toEqual(['18'])
    const onSelect = vi.fn()
    render({ onSelect })
    press('June 18')
    expect(chosen()).toEqual(['18'])
    expect(onSelect).toHaveBeenCalledExactlyOnceWith(june(18))
  })

  it('is what the parent says', () => {
    render({ selectedDate: june(18) })
    press('June 19')
    expect(chosen()).toEqual(['18'])
  })
})

describe('several days', () => {
  it('are kept until they are pressed again', () => {
    const onDatesSelected = vi.fn()
    render({ selectionMode: 'multiple', defaultSelectedDates: [june(4)], onDatesSelected })
    press('June 18')
    expect(chosen()).toEqual(['4', '18'])
    press('June 4')
    expect(chosen()).toEqual(['18'])
    expect(onDatesSelected).toHaveBeenLastCalledWith([june(18)])
  })
})

describe('a range', () => {
  it('is its first day, then all days up to the last, with a band behind them', () => {
    render({ selectionMode: 'range' })
    press('June 9')
    expect([chosen(), bands()]).toEqual([['9'], []])
    press('June 12')
    expect([chosen(), bands()]).toEqual([
      ['9', '10', '11', '12'],
      ['9', '10', '11', '12'],
    ])
    press('June 20')
    expect(chosen()).toEqual(['20'])
  })

  it('goes on with a parent that keeps it, until it gives another', () => {
    const calls: CalendarRange[] = []
    function Parent({ given }: { given?: CalendarRange }) {
      const [range, setRange] = React.useState<CalendarRange>()
      const onRangeSelected = (next: CalendarRange) => {
        calls.push(next)
        setRange(next)
      }
      return (
        <Calendar
          defaultMonth={june(1)}
          selectionMode="range"
          selectedRange={given ?? range}
          onRangeSelected={onRangeSelected}
        />
      )
    }
    act(() => root.render(<Parent />))
    press('June 9')
    press('June 12')
    expect(chosen()).toEqual(['9', '10', '11', '12'])
    press('June 16')
    act(() => root.render(<Parent given={{ start: june(1), end: june(2) }} />))
    expect(chosen()).toEqual(['1', '2'])
    // The range that was begun is gone: this day begins one.
    press('June 18')
    expect(calls.at(-1)).toEqual({ start: june(18), end: june(18) })
  })
})

describe('a calendar to look at', () => {
  it('has no day that can be pressed or reached', () => {
    render({ selectionMode: 'none' })
    expect(cells()).toHaveLength(42)
    expect(container.querySelectorAll('[role="rowgroup"] button, [role="rowgroup"] [tabindex]')).toHaveLength(0)
    expect(day('June 10').getAttribute('aria-current')).toBe('date')
  })
})

describe('the days of the months before and after', () => {
  it('leave their places empty where they are not wanted, and the focus still finds its day', () => {
    // June 2026 begins on a Monday.
    render({ showOutsideDays: false })
    expect(cells()).toHaveLength(42)
    expect(cells().filter((cell) => cell.textContent)).toHaveLength(30)
    act(() => day('June 18').focus())
    act(() => {
      day('June 18').dispatchEvent(new KeyboardEvent('keydown', { key: 'End', ctrlKey: true, bubbles: true }))
    })
    expect(document.activeElement).toBe(day('June 30'))
  })
})

describe('what the app draws', () => {
  it('fills the place of a day, which can still be chosen', () => {
    const onDateSelected = vi.fn()
    render({
      defaultSelectedDate: june(18),
      onDateSelected,
      renderDay: ({ date, isSelected, isOutsideMonth }) =>
        isOutsideMonth ? null : <b>{`${date.getDate()}${isSelected ? '!' : ''}`}</b>,
    })
    expect(day('June 18').innerHTML).toBe('<b>18!</b>')
    press('June 19')
    expect(day('June 19').innerHTML).toBe('<b>19!</b>')
    expect(onDateSelected).toHaveBeenCalledExactlyOnceWith(june(19))
  })

  it('goes under the number as markers', () => {
    render({ renderEventMarkers: (date) => (date.getTime() === june(18).getTime() ? <i /> : null) })
    expect(day('June 18').querySelectorAll('i')).toHaveLength(1)
    expect(container.querySelectorAll('i')).toHaveLength(1)
  })
})
