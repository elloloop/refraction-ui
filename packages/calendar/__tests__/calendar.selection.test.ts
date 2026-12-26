import { describe, expect, it, vi } from 'vitest'
import { createCalendar, dayCellVariants, getDayState, type CalendarProps } from '../src/index.js'

const june = (day: number) => new Date(2026, 5, day)
const calendar = (props: CalendarProps) => createCalendar({ today: june(10), month: june(1), ...props })
const chosen = (props: CalendarProps) =>
  calendar(props)
    .days.filter((day) => day.isSelected)
    .map((day) => day.date.getDate())

describe('one day', () => {
  it('is cleared by a press on it', () => {
    const onDateSelected = vi.fn()
    calendar({ selectedDate: june(18), onDateSelected }).select(june(18))
    calendar({ selectedDate: june(18), onDateSelected }).select(june(19))
    expect(onDateSelected.mock.calls).toEqual([[undefined], [june(19)]])
  })

  it('stays where it must not be missing, and where the caller could not be told', () => {
    const onDateSelected = vi.fn()
    const onSelect = vi.fn()
    calendar({ selectedDate: june(18), allowDeselect: false, onDateSelected }).select(june(18))
    calendar({ value: june(18), onSelect }).select(june(18))
    expect(onDateSelected.mock.calls).toEqual([[june(18)]])
    expect(onSelect.mock.calls).toEqual([[june(18)]])
  })
})

describe('several days', () => {
  it('are added and taken away by a press', () => {
    const onDatesSelected = vi.fn()
    const api = calendar({ selectionMode: 'multiple', selectedDates: [june(18), june(4)], onDatesSelected })
    api.select(june(9))
    api.select(june(18))
    expect(onDatesSelected.mock.calls).toEqual([[[june(18), june(4), june(9)]], [[june(4)]]])
    expect(api.ariaProps['aria-multiselectable']).toBe(true)
    expect(chosen({ selectionMode: 'multiple', selectedDates: [june(18), june(4)] })).toEqual([4, 18])
  })
})

describe('a range', () => {
  it('begins with one day and ends with another', () => {
    const onRangeSelected = vi.fn()
    const onRangeStartChange = vi.fn()
    const props = { selectionMode: 'range', onRangeSelected, onRangeStartChange } as const
    calendar(props).select(june(9))
    calendar({ ...props, rangeStart: june(9) }).select(june(12))
    expect(onRangeSelected.mock.calls).toEqual([
      [{ start: june(9), end: june(9) }],
      [{ start: june(9), end: june(12) }],
    ])
    expect(onRangeStartChange.mock.calls).toEqual([[june(9)], [undefined]])
  })

  it('begins anew with a day before the first', () => {
    const onRangeSelected = vi.fn()
    const onRangeStartChange = vi.fn()
    calendar({ selectionMode: 'range', rangeStart: june(9), onRangeSelected, onRangeStartChange }).select(june(4))
    expect(onRangeSelected).toHaveBeenCalledExactlyOnceWith({ start: june(4), end: june(4) })
    expect(onRangeStartChange).toHaveBeenCalledExactlyOnceWith(june(4))
  })

  it('marks both ends, what is between them and the band behind', () => {
    const { days, getDayBand } = calendar({
      selectionMode: 'range',
      // The hours of the ends do not matter.
      selectedRange: { start: new Date(2026, 5, 9, 18), end: new Date(2026, 5, 12, 8) },
    })
    const range = days.filter((day) => day.isSelected)
    expect(range.map((day) => day.date.getDate())).toEqual([9, 10, 11, 12])
    expect(range.map(getDayState)).toEqual(['selected', 'range', 'range', 'selected'])
    expect(range.map(getDayBand)).toEqual(['start', 'middle', 'middle', 'end'])
    expect(getDayBand(days[0])).toBe('none')
  })

  it('has no band behind one day alone', () => {
    const oneDay = calendar({ selectionMode: 'range', selectedRange: { start: june(9), end: june(9) } })
    const begun = calendar({ selectionMode: 'range', rangeStart: june(9) })
    for (const { days, getDayBand } of [oneDay, begun]) {
      expect(days.filter((day) => day.isSelected).map(getDayBand)).toEqual(['none'])
    }
  })

  it('draws the band from the middle of the first to the middle of the last day', () => {
    expect(dayCellVariants({ band: 'start' })).toContain('before:start-1/2')
    expect(dayCellVariants({ band: 'end' })).toContain('before:end-1/2')
    expect(dayCellVariants()).not.toContain('before:')
  })
})

describe('days that are only shown', () => {
  it('cannot be chosen or reached, and are not said to be selected', () => {
    const onDateSelected = vi.fn()
    const api = calendar({ selectionMode: 'none', selectedDate: june(18), onDateSelected })
    api.select(june(18))
    expect(onDateSelected).not.toHaveBeenCalled()
    expect(api.getTabStop()).toBeUndefined()
    expect(api.getDayAriaProps(api.days[0])).not.toHaveProperty('aria-selected')
  })
})

describe('the month shown first', () => {
  const monthOf = (props: CalendarProps) => createCalendar({ today: june(10), ...props }).state.currentMonth.getMonth()

  it('is the one asked for, then that of what is chosen, then that of today', () => {
    const august = new Date(2026, 7, 3)
    expect(monthOf({ defaultMonth: august, selectedDate: june(1) })).toBe(7)
    expect(monthOf({ selectionMode: 'multiple', selectedDates: [august] })).toBe(7)
    expect(monthOf({ selectionMode: 'range', selectedRange: { start: august, end: august } })).toBe(7)
    expect(monthOf({})).toBe(5)
  })
})

it('does not stop at a day beside the month where those are not shown', () => {
  const props = { minDate: new Date(2026, 6, 2) }
  expect(calendar(props).getTabStop()).toEqual(new Date(2026, 6, 2))
  expect(calendar({ ...props, showOutsideDays: false }).getTabStop()).toBeUndefined()
})
