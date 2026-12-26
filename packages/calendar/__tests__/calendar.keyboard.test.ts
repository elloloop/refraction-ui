import { describe, it, expect } from 'vitest'
import { createCalendar, getDayState, type CalendarProps } from '../src/index.js'

const june = (day: number) => new Date(2026, 5, day)

/** Where a key goes, written as month/day. */
function go(from: Date, key: string, props: CalendarProps = {}, options = {}): string | undefined {
  const to = createCalendar({ month: from, today: june(10), ...props }).getDayForKey(from, key, options)
  return to && `${to.getFullYear() === 2026 ? '' : `${to.getFullYear()}/`}${to.getMonth() + 1}/${to.getDate()}`
}

describe('the day a key goes to', () => {
  // 18 June 2026 is a Thursday.
  it.each([
    ['ArrowLeft', '6/17'],
    ['ArrowRight', '6/19'],
    ['ArrowUp', '6/11'],
    ['ArrowDown', '6/25'],
    ['Home', '6/14'],
    ['End', '6/20'],
    ['PageUp', '5/18'],
    ['PageDown', '7/18'],
  ])('%s goes from 18 June to %s', (key, day) => {
    expect(go(june(18), key)).toBe(day)
  })

  it('goes on into the months before and after', () => {
    expect(go(june(1), 'ArrowLeft')).toBe('5/31')
    expect(go(june(30), 'ArrowRight')).toBe('7/1')
    expect(go(june(3), 'ArrowUp')).toBe('5/27')
    expect(go(june(28), 'ArrowDown')).toBe('7/5')
    expect(go(june(2), 'Home')).toBe('5/31')
    expect(go(june(30), 'End')).toBe('7/4')
  })

  it('goes by a year with Shift', () => {
    expect(go(june(18), 'PageUp', {}, { shiftKey: true })).toBe('2025/6/18')
    expect(go(june(18), 'PageDown', {}, { shiftKey: true })).toBe('2027/6/18')
  })

  it('takes the last day of a month that is shorter', () => {
    expect(go(new Date(2026, 0, 31), 'PageDown')).toBe('2/28')
    expect(go(new Date(2028, 1, 29), 'PageUp', {}, { shiftKey: true })).toBe('2027/2/28')
  })

  it('goes the other way with the left and right arrows from right to left', () => {
    expect(go(june(18), 'ArrowLeft', {}, { rtl: true })).toBe('6/19')
    expect(go(june(18), 'ArrowRight', {}, { rtl: true })).toBe('6/17')
    expect(go(june(18), 'Home', {}, { rtl: true })).toBe('6/14')
  })

  it('skips disabled days', () => {
    const disabledDates = [14, 19, 20, 21, 25].map(june)
    expect(go(june(18), 'ArrowRight', { disabledDates })).toBe('6/22')
    expect(go(june(22), 'ArrowLeft', { disabledDates })).toBe('6/18')
    expect(go(june(18), 'ArrowDown', { disabledDates })).toBe('7/2')
    expect(go(june(18), 'Home', { disabledDates })).toBe('6/15')
    expect(go(june(18), 'End', { disabledDates })).toBe('6/18')
    expect(go(new Date(2026, 4, 20), 'PageDown', { disabledDates })).toBe('6/18')
  })

  it('stays within the range, and where it is when no day is left', () => {
    const range = { minDate: june(16), maxDate: new Date(2026, 6, 10) }
    expect(go(june(16), 'ArrowLeft', range)).toBe('6/16')
    expect(go(june(18), 'ArrowUp', range)).toBe('6/18')
    expect(go(june(18), 'Home', range)).toBe('6/16')
    expect(go(june(18), 'PageUp', range)).toBe('6/18')
    expect(go(june(18), 'PageDown', range)).toBe('7/10')
    expect(go(new Date(2026, 6, 10), 'ArrowRight', range)).toBe('7/10')
  })

  it('goes to the ends of the month with Control, and leaves its other keys alone', () => {
    const range = { minDate: june(3), disabledDates: [june(30)] }
    expect(go(june(18), 'Home', {}, { ctrlKey: true })).toBe('6/1')
    expect(go(june(18), 'End', {}, { ctrlKey: true })).toBe('6/30')
    expect(go(june(18), 'Home', range, { ctrlKey: true })).toBe('6/3')
    expect(go(june(18), 'End', range, { ctrlKey: true })).toBe('6/29')
    expect(go(june(18), 'ArrowRight', {}, { ctrlKey: true })).toBeUndefined()
  })

  it('leaves every other key alone', () => {
    for (const key of ['Enter', ' ', 'Tab', 'Escape', 'a']) expect(go(june(18), key)).toBeUndefined()
  })
})

describe('the day the Tab key stops at', () => {
  const stop = (props: CalendarProps, focused?: Date) =>
    createCalendar({ month: june(1), today: june(10), ...props }).getTabStop(focused)

  it('is the focused day, then the selected one, then today, then the first', () => {
    expect(stop({ value: june(18) }, june(3))).toEqual(june(3))
    expect(stop({ value: june(18) })).toEqual(june(18))
    expect(stop({})).toEqual(june(10))
    expect(stop({ today: new Date(2026, 8, 1) })).toEqual(june(1))
  })

  it('is a day of the displayed month that can be chosen', () => {
    expect(stop({ value: new Date(2026, 6, 2) }, new Date(2026, 6, 3))).toEqual(june(10))
    expect(stop({ value: june(18), disabledDates: [june(18), june(10)] })).toEqual(june(1))
    expect(stop({ minDate: june(16) })).toEqual(june(16))
  })

  it('is a day beside the month when the month has none, or none at all', () => {
    expect(stop({ minDate: new Date(2026, 6, 2) })).toEqual(new Date(2026, 6, 2))
    expect(stop({ minDate: new Date(2027, 0, 1) })).toBeUndefined()
  })
})

it('names the look of a day', () => {
  const { days } = createCalendar({
    month: june(1),
    today: june(10),
    value: june(18),
    disabledDates: [june(19)],
  })
  const look = (date: Date) => getDayState(days.find((day) => day.date.getTime() === date.getTime())!)
  expect([18, 19, 10, 11].map((day) => look(june(day)))).toEqual(['selected', 'disabled', 'today', 'default'])
  expect(look(new Date(2026, 6, 1))).toBe('outside')
  // Today is today beside the month as well.
  const july = createCalendar({ month: new Date(2026, 6, 1), today: june(30) })
  expect(getDayState(july.days.find((day) => day.isToday)!)).toBe('today')
})
