// @vitest-environment jsdom
import { describe, expect, it, vi } from 'vitest'
import { createCalendar } from '@refraction-ui/calendar'
import { CALENDAR_REFRESH_EVENT, CALENDAR_SELECT_EVENT, initCalendars } from '../src/calendar-client.js'

// The browser half of the Astro Calendar: it changes the month, selects days
// and moves the focus between them.

const june = (day: number) => new Date(2026, 5, day)

interface Options {
  selected?: Date
  max?: Date
  disabled?: Date[]
}

/** The markup Calendar.astro renders, with only the attributes the script reads. */
function mount({ selected = june(18), max, disabled = [] }: Options = {}) {
  const { days } = createCalendar({ month: june(1) })
  const weeks = [0, 1, 2, 3, 4, 5].map((week) => {
    const cells = days
      .slice(week * 7, week * 7 + 7)
      .map(({ date }) => `<button type="button" role="gridcell" data-rfr-calendar-day>${date.getDate()}</button>`)
    return `<div role="row">${cells.join('')}</div>`
  })
  document.body.innerHTML = `
    <div data-rfr-calendar data-rfr-calendar-year="2026" data-rfr-calendar-month="5"
      data-rfr-calendar-selected="${selected.toISOString()}" data-rfr-calendar-min=""
      data-rfr-calendar-max="${max?.toISOString() ?? ''}"
      data-rfr-calendar-disabled-dates='${JSON.stringify(disabled)}'
      data-rfr-calendar-today="${june(10).toISOString()}">
      <button type="button" aria-label="Previous month" data-rfr-calendar-prev></button>
      <div data-rfr-calendar-label>June 2026</div>
      <button type="button" aria-label="Next month" data-rfr-calendar-next></button>
      ${'<div role="columnheader" data-rfr-calendar-column></div>'.repeat(7)}
      <div role="rowgroup" data-rfr-calendar-grid>${weeks.join('')}</div>
    </div>`
  initCalendars()
}

const calendar = () => document.querySelector<HTMLElement>('[data-rfr-calendar]')!
const days = () => [...document.querySelectorAll<HTMLButtonElement>('[data-rfr-calendar-day]')]
const day = (label: string) => days().find((cell) => cell.getAttribute('aria-label')!.includes(`${label}, 2026`))!
const title = () => document.querySelector('[data-rfr-calendar-label]')!.textContent
const focused = () => document.activeElement?.getAttribute('aria-label')
const labels = (cells: HTMLElement[]) => cells.map((cell) => cell.getAttribute('aria-label'))
const tabStops = () => labels(days().filter((cell) => cell.tabIndex === 0))

function press(key: string, init: KeyboardEventInit = {}) {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  document.activeElement!.dispatchEvent(event)
  return event
}

describe('the days', () => {
  it('are named and marked as the server renders them', () => {
    mount({ disabled: [june(19)] })
    expect(days()).toHaveLength(42)
    expect(day('June 18').getAttribute('aria-selected')).toBe('true')
    expect(day('June 18').dataset.date).toBe(june(18).toISOString())
    expect(day('June 19').disabled).toBe(true)
    expect(day('June 19').getAttribute('aria-disabled')).toBe('true')
    expect(day('June 10').getAttribute('aria-current')).toBe('date')
    expect(day('June 11').hasAttribute('aria-current')).toBe(false)
    expect(day('June 11').hasAttribute('data-current-month')).toBe(true)
    expect(day('July 1').hasAttribute('data-current-month')).toBe(false)
  })

  it('are selected by a press, which keeps the focus and tells the page', () => {
    const onSelect = vi.fn()
    mount()
    calendar().addEventListener(CALENDAR_SELECT_EVENT, (event) => onSelect((event as CustomEvent).detail))
    day('June 23').focus()
    day('June 23').click()
    expect(labels(days().filter((cell) => cell.getAttribute('aria-selected') === 'true'))).toEqual([
      'Tuesday, June 23, 2026',
    ])
    expect(focused()).toBe('Tuesday, June 23, 2026')
    expect(onSelect).toHaveBeenCalledExactlyOnceWith({ date: june(23), iso: june(23).toISOString() })
    expect(calendar().dataset.rfrCalendarSelected).toBe(june(23).toISOString())
  })

  it('follow the arrows of the month', () => {
    mount()
    document.querySelector<HTMLButtonElement>('[data-rfr-calendar-next]')!.click()
    expect([title(), tabStops()]).toEqual(['July 2026', ['Wednesday, July 1, 2026']])
    document.querySelector<HTMLButtonElement>('[data-rfr-calendar-prev]')!.click()
    expect([title(), tabStops()]).toEqual(['June 2026', ['Thursday, June 18, 2026']])
  })
})

describe('the days and the keyboard', () => {
  it('are one Tab stop, which goes with the focus', () => {
    mount()
    expect(tabStops()).toEqual(['Thursday, June 18, 2026'])
    day('June 18').focus()
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(focused()).toBe('Thursday, June 25, 2026')
    expect(tabStops()).toEqual(['Thursday, June 25, 2026'])
    expect(day('June 18').getAttribute('aria-selected')).toBe('true')
  })

  it('go on into other months, which are then shown', () => {
    mount({ selected: june(30) })
    day('June 30').focus()
    press('ArrowRight')
    expect([title(), focused()]).toEqual(['July 2026', 'Wednesday, July 1, 2026'])
    press('PageUp', { shiftKey: true })
    expect([title(), focused()]).toEqual(['July 2025', 'Tuesday, July 1, 2025'])
  })

  it('skip disabled days and stop at the end of the range', () => {
    mount({ disabled: [june(19), june(20)], max: june(21) })
    day('June 18').focus()
    press('ArrowRight')
    expect(focused()).toBe('Sunday, June 21, 2026')
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(focused()).toBe('Sunday, June 21, 2026')
  })

  it('mirror the arrows on a page from right to left, and leave shortcuts alone', () => {
    mount()
    document.querySelector<HTMLElement>('[data-rfr-calendar-grid]')!.style.direction = 'rtl'
    day('June 18').focus()
    press('ArrowLeft')
    expect(focused()).toBe('Friday, June 19, 2026')
    expect(press('ArrowLeft', { metaKey: true }).defaultPrevented).toBe(false)
    expect(focused()).toBe('Friday, June 19, 2026')
  })
})

it('sets up a calendar once', () => {
  const onSelect = vi.fn()
  mount()
  initCalendars()
  calendar().addEventListener(CALENDAR_SELECT_EVENT, onSelect)
  day('June 23').click()
  expect(onSelect).toHaveBeenCalledOnce()
})

describe('other ways to choose', () => {
  const chosen = () => days().filter((cell) => cell.getAttribute('aria-selected') === 'true').map((cell) => cell.textContent)
  const listen = () => {
    const details: unknown[] = []
    calendar().addEventListener(CALENDAR_SELECT_EVENT, (event) => details.push((event as CustomEvent).detail))
    return details
  }

  it('clears the day where that is allowed', () => {
    mount()
    calendar().dataset.rfrCalendarAllowDeselect = ''
    calendar().dispatchEvent(new Event(CALENDAR_REFRESH_EVENT))
    const details = listen()
    day('June 23').click()
    day('June 23').click()
    expect(chosen()).toEqual([])
    expect(details[1]).toEqual({ date: undefined, iso: undefined })
  })

  it('takes several days', () => {
    mount()
    calendar().dataset.rfrCalendarMode = 'multiple'
    calendar().dispatchEvent(new Event(CALENDAR_REFRESH_EVENT))
    const details = listen()
    day('June 23').click()
    day('June 4').click()
    day('June 23').click()
    expect(chosen()).toEqual(['4'])
    expect(details.at(-1)).toEqual({ date: june(23), iso: june(23).toISOString(), dates: [june(4)] })
  })

  it('takes a range', () => {
    mount()
    calendar().dataset.rfrCalendarMode = 'range'
    calendar().dispatchEvent(new Event(CALENDAR_REFRESH_EVENT))
    const details = listen()
    day('June 9').click()
    expect(chosen()).toEqual(['9'])
    day('June 11').click()
    expect(chosen()).toEqual(['9', '10', '11'])
    expect(details.at(-1)).toMatchObject({ range: { start: june(9), end: june(11) } })
  })

  it('hides the days beside the month where they are not wanted', () => {
    mount()
    calendar().dataset.rfrCalendarHideOutsideDays = ''
    calendar().dispatchEvent(new Event(CALENDAR_REFRESH_EVENT))
    expect(days().filter((cell) => !cell.hidden)).toHaveLength(30)
  })
})

describe('a change from outside', () => {
  it('shows after a refresh what the attributes say', () => {
    mount()
    Object.assign(calendar().dataset, {
      rfrCalendarMonth: '6',
      rfrCalendarSelected: new Date(2026, 6, 14).toISOString(),
      rfrCalendarLocale: 'fr',
      rfrCalendarWeekStart: '1',
    })
    calendar().dispatchEvent(new Event(CALENDAR_REFRESH_EVENT))
    expect(title()).toBe('juillet 2026')
    const [first] = document.querySelectorAll('[data-rfr-calendar-column]')
    expect(first.getAttribute('aria-label')).toBe('lundi')
    expect(first.textContent).toBe('lun')
    expect(days()[0].getAttribute('aria-label')).toBe('lundi 29 juin 2026')
    expect(tabStops()).toEqual(['mardi 14 juillet 2026'])
  })
})
