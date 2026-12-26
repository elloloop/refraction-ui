import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { initCalendars } from '../../astro-calendar/src/calendar-client.js'
import type { DateFieldOptions } from '../src/date-field-client.js'
import { DATE_CHANGE_EVENT, initDatePickers } from '../src/date-picker-client.js'

// The browser half of the Astro DatePicker as it is by default: a field that
// dates are typed into, with our calendar under it.

const PRESETS = `
  <button type="button" data-rfr-datepicker-preset="today" data-rfr-datepicker-preset-days="0">Today</button>
  <button type="button" data-rfr-datepicker-preset="tomorrow" data-rfr-datepicker-preset-days="1">Tomorrow</button>
  <button type="button" data-rfr-datepicker-preset="next-week" data-rfr-datepicker-preset-weekday="1">Next week</button>`

const CALENDAR = `
  <div role="grid" data-rfr-calendar data-rfr-calendar-year="2020" data-rfr-calendar-month="0">
    <button type="button" data-rfr-calendar-prev></button>
    <div data-rfr-calendar-label></div>
    <button type="button" data-rfr-calendar-next></button>
    ${'<div role="columnheader" data-rfr-calendar-column></div>'.repeat(7)}
    <div data-rfr-calendar-grid>${'<button type="button" role="gridcell" data-rfr-calendar-day></button>'.repeat(42)}</div>
  </div>`

interface FieldMarkup extends Partial<DateFieldOptions> {
  value?: string
  attrs?: string
}

/** The markup DatePicker.astro renders, with only the attributes the script reads. */
function field(id: string, { value = '', attrs = '', ...options }: FieldMarkup = {}): string {
  const all: DateFieldOptions = { locale: 'en-GB', showTime: false, hasPlaceholder: false, ...options }
  return `<div data-rfr-datepicker data-rfr-datepicker-value="${value}" data-rfr-datepicker-options='${JSON.stringify(all)}'>
    <input id="${id}" type="text" role="combobox" aria-expanded="false" data-rfr-datepicker-field ${attrs} />
    <button type="button" tabindex="-1" aria-expanded="false" data-rfr-datepicker-button></button>
    <input type="hidden" name="${id}" value="${value}" data-rfr-datepicker-submitted />
    <p id="${id}-message" data-rfr-datepicker-message></p>
    <div id="${id}-calendar" role="dialog" tabindex="-1" hidden data-rfr-datepicker-popover>
      <div role="group" data-rfr-datepicker-presets>${PRESETS}</div>
      ${CALENDAR}
      ${all.showTime ? '<input type="text" data-rfr-datepicker-time />' : ''}
    </div>
  </div>`
}

function mount(html: string): void {
  document.body.innerHTML = html
  initDatePickers()
  initCalendars()
}

const input = (id = 'due') => document.getElementById(id) as HTMLInputElement
const root = (id = 'due') => input(id).closest('div')!
const popover = (id = 'due') => document.getElementById(`${id}-calendar`)!
const button = (id = 'due') => root(id).querySelector<HTMLButtonElement>('[data-rfr-datepicker-button]')!
const time = () => root().querySelector<HTMLInputElement>('[data-rfr-datepicker-time]')!
const message = () => document.getElementById('due-message')!
const submitted = (id = 'due') => root(id).querySelector<HTMLInputElement>('[type="hidden"]')!.value
const title = () => popover().querySelector('[data-rfr-calendar-label]')!.textContent
const day = (label: string, id = 'due') => popover(id).querySelector<HTMLButtonElement>(`[data-current-month][aria-label*="${label}"]`)!
const preset = (name: string, id = 'due') => popover(id).querySelector<HTMLButtonElement>(`[data-rfr-datepicker-preset="${name}"]`)!

function press(key: string, target: Element = document.activeElement!, init: KeyboardEventInit = {}): KeyboardEvent {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  target.dispatchEvent(event)
  return event
}

function type(text: string, target = input()): void {
  target.focus()
  target.value = text
  target.dispatchEvent(new Event('input', { bubbles: true }))
}

/** Presses a pointer and clicks, as a browser does. */
function tap(target: HTMLElement, pointerType = 'mouse'): void {
  for (const name of ['pointerdown', 'pointerup']) {
    target.dispatchEvent(Object.assign(new Event(name, { bubbles: true, composed: true }), { pointerType }))
  }
  const wantsFocus = target.dispatchEvent(new MouseEvent('mousedown', { bubbles: true, cancelable: true }))
  if (wantsFocus) target.focus()
  target.click()
}

/** Every event the field dispatches, in the order a page sees them. */
function recordEvents(target = input()): string[] {
  const seen: string[] = []
  for (const name of ['input', 'change', DATE_CHANGE_EVENT]) target.addEventListener(name, () => seen.push(name))
  return seen
}

beforeEach(() => {
  vi.useFakeTimers({ toFake: ['Date'] })
  // Saturday 17 October 2026, mid-afternoon.
  vi.setSystemTime(new Date(2026, 9, 17, 15, 0))
})

afterEach(() => {
  vi.useRealTimers()
  vi.restoreAllMocks()
  document.body.replaceChildren()
})

describe('the field', () => {
  it('writes the date and its placeholder in the language of the reader', () => {
    mount(field('due', { value: '2026-12-24' }) + field('empty', { locale: 'de-DE' }))
    expect(input().value).toBe('24/12/2026')
    expect(input().hasAttribute('data-empty')).toBe(false)
    expect(input('empty').placeholder).toBe('TT.MM.JJJJ')
    expect(input('empty').hasAttribute('data-empty')).toBe(true)
  })

  it('takes that language from the browser when none is given', () => {
    const own = new Intl.DateTimeFormat(undefined, { year: 'numeric', month: '2-digit', day: '2-digit' })
    mount(field('due', { value: '2026-12-24', locale: undefined }))
    expect(input().value).toBe(own.format(new Date(2026, 11, 24)))
  })

  it('keeps a given placeholder', () => {
    mount(field('due', { hasPlaceholder: true, attrs: 'placeholder="Any day"' }))
    expect(input().placeholder).toBe('Any day')
  })

  it('takes a typed date at once when it is whole, and reports it once', () => {
    mount(field('due'))
    const events = recordEvents()
    const changes: CustomEvent[] = []
    document.addEventListener(DATE_CHANGE_EVENT, (event) => changes.push(event as CustomEvent), { once: true })
    type('24/12/2026')
    expect(submitted()).toBe('2026-12-24')
    expect(root().dataset.rfrDatepickerValue).toBe('2026-12-24')
    expect(changes[0].detail).toEqual({ date: new Date('2026-12-24'), iso: new Date('2026-12-24').toISOString() })
    // The browser's own change, as the focus leaves, has nothing new.
    input().dispatchEvent(new Event('change', { bubbles: true }))
    input().blur()
    expect(events.filter((name) => name !== 'input')).toEqual([DATE_CHANGE_EVENT, 'change'])
  })

  it('takes a short form when the focus leaves, or with Enter', () => {
    mount(field('due') + field('other'))
    type('24.12')
    expect(submitted()).toBe('')
    input().blur()
    expect(submitted()).toBe('2026-12-24')
    expect(input().value).toBe('24/12/2026')

    type('3 nov', input('other'))
    expect(press('Enter').defaultPrevented).toBe(true)
    expect(submitted('other')).toBe('2026-11-03')
    // The next one sends the form.
    expect(press('Enter').defaultPrevented).toBe(false)
  })

  it('takes a date from a script that fills the field', () => {
    mount(field('due'))
    input().value = '2026-12-24'
    input().dispatchEvent(new Event('change', { bubbles: true }))
    expect(submitted()).toBe('2026-12-24')
    expect(input().value).toBe('24/12/2026')
  })

  it('reports an emptied field as a change without a date', () => {
    mount(field('due', { value: '2026-12-24' }))
    const events = recordEvents()
    type('')
    input().blur()
    expect(submitted()).toBe('')
    expect(events).toEqual(['input', 'change'])
  })

  it('puts back the date with Escape while something else is typed', () => {
    mount(field('due', { value: '2026-12-24' }))
    type('some')
    expect(press('Escape').defaultPrevented).toBe(true)
    expect(input().value).toBe('24/12/2026')
    expect(press('Escape').defaultPrevented).toBe(false)
  })

  it('goes back to its first date when the form is reset', async () => {
    mount(`<form>${field('due', { value: '2026-12-24' })}</form>`)
    type('01/11/2026')
    expect(submitted()).toBe('2026-11-01')
    input().form!.reset()
    await new Promise((done) => setTimeout(done))
    expect(input().value).toBe('24/12/2026')
    expect(submitted()).toBe('2026-12-24')
  })

  it('is wired once however often the script runs, as after a view transition', () => {
    mount(field('due'))
    initDatePickers()
    initDatePickers(document.body)
    tap(input())
    const events = recordEvents()
    preset('tomorrow').click()
    expect(events).toEqual(['input', DATE_CHANGE_EVENT, 'change'])
  })
})

describe('an entry that is no date to choose', () => {
  it('stays, with the reason under it, and is not sent', () => {
    mount(field('due', { value: '2026-12-24', attrs: 'aria-describedby="hint"' }))
    type('31/02/2026')
    input().blur()
    expect(input().value).toBe('31/02/2026')
    expect(input().getAttribute('aria-invalid')).toBe('true')
    expect(input().getAttribute('aria-describedby')).toBe('hint due-message')
    expect(message().textContent).toBe('Enter a date like 31/12/2026.')
    expect(input().validationMessage).toBe('Enter a date like 31/12/2026.')
    expect(submitted()).toBe('')

    type('3')
    expect(input().hasAttribute('aria-invalid')).toBe(false)
    expect(input().getAttribute('aria-describedby')).toBe('hint')
    expect(message().textContent).toBe('')
  })

  it('names the range, or says the given words', () => {
    mount(field('due', { min: '2026-10-18', max: '2026-10-31' }))
    type('01/11/2026')
    input().blur()
    expect(message().textContent).toBe('Choose a date between 18/10/2026 and 31/10/2026.')

    mount(field('due', { max: '2026-10-31', invalidMessage: { 'out-of-range': 'Too late.' } }))
    type('01/11/2026')
    input().blur()
    expect(message().textContent).toBe('Too late.')
    type('maybe')
    input().blur()
    expect(message().textContent).toBe('Enter a date like 31/12/2026.')
  })
})

describe('the calendar', () => {
  it('opens under the field for a click, and the date can still be typed', () => {
    mount(field('due', { value: '2026-12-24' }))
    tap(input())
    expect(popover().hidden).toBe(false)
    expect(document.activeElement).toBe(input())
    expect(input().getAttribute('aria-expanded')).toBe('true')
    expect(input().getAttribute('aria-controls')).toBe('due-calendar')
    expect(title()).toBe('December 2026')
    expect(day('24').getAttribute('aria-selected')).toBe('true')
    type('3 nov')
    expect(title()).toBe('November 2026')
    expect(day('3 November').getAttribute('aria-selected')).toBe('true')
    expect(submitted()).toBe('2026-12-24')
  })

  it('starts the week as the region of the language does', () => {
    const firstColumn = () => popover().querySelector('[data-rfr-calendar-column]')!.getAttribute('aria-label')
    mount(field('due'))
    tap(input())
    expect(firstColumn()).toBe('Monday')
    mount(field('due', { locale: 'en-US' }))
    tap(input())
    expect(firstColumn()).toBe('Sunday')
    mount(field('due', { locale: 'en-US', weekStartsOn: 6 }))
    tap(input())
    expect(firstColumn()).toBe('Saturday')
  })

  it('is reached with the down arrow, walked with the arrow keys, and gives the focus back with the day', () => {
    mount(field('due'))
    input().focus()
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(day('17 October'))
    press('ArrowRight')
    expect(document.activeElement).toBe(day('18 October'))
    ;(document.activeElement as HTMLElement).click()
    expect(popover().hidden).toBe(true)
    expect(document.activeElement).toBe(input())
    expect(input().value).toBe('18/10/2026')
    expect(input().hasAttribute('aria-controls')).toBe(false)
  })

  it('tells the page of a chosen day once, from the field', () => {
    mount(field('due'))
    const events = recordEvents()
    const others: string[] = []
    root().addEventListener('rfr-calendar-select', () => others.push('select'))
    tap(input())
    day('20 October').click()
    expect(events).toEqual(['input', DATE_CHANGE_EVENT, 'change'])
    expect(others).toEqual([])
    // The same day again is no change.
    tap(input())
    day('20 October').click()
    expect(events).toHaveLength(3)
    expect(popover().hidden).toBe(true)
  })

  it('closes with Escape, which goes no further', () => {
    mount(field('due'))
    input().focus()
    press('ArrowDown')
    expect(press('Escape').defaultPrevented).toBe(true)
    expect(popover().hidden).toBe(true)
    expect(document.activeElement).toBe(input())
    expect(press('Escape').defaultPrevented).toBe(false)
  })

  it('keeps Tab in while the focus is inside, and closes when Tab leaves the field', () => {
    mount(field('due'))
    tap(input())
    press('Tab')
    expect(popover().hidden).toBe(true)
    press('ArrowDown')
    expect(press('Tab').defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(preset('today'))
    expect(press('Tab', undefined, { shiftKey: true }).defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(day('17 October'))
  })

  it('closes for a press outside, not for one inside', () => {
    mount(`${field('due')}<button id="outside"></button>`)
    tap(input())
    tap(popover().querySelector<HTMLElement>('[data-rfr-calendar-next]')!)
    expect(title()).toBe('November 2026')
    expect(popover().hidden).toBe(false)
    expect(document.activeElement).toBe(input())
    tap(document.getElementById('outside')!)
    expect(popover().hidden).toBe(true)
    expect(document.activeElement!.id).toBe('outside')
  })

  it('opens and closes with its button', () => {
    mount(field('due'))
    tap(button())
    expect(popover().hidden).toBe(false)
    expect(document.activeElement).toBe(input())
    tap(button())
    expect(popover().hidden).toBe(true)
    // A screen reader clicks without a pointer, and is taken to the days.
    button().click()
    expect(document.activeElement).toBe(day('17 October'))
  })

  it('leaves the keyboard of a phone away for a finger', () => {
    mount(field('due'))
    tap(input(), 'touch')
    expect(document.activeElement).toBe(day('17 October'))
    day('20 October').click()
    expect(document.activeElement).toBe(button())
  })

  it('does not take what is typed as ended when the focus goes in', () => {
    mount(field('due'))
    type('2')
    const events = recordEvents()
    // What a browser does when a field with new text loses the focus.
    input().addEventListener('blur', () => input().dispatchEvent(new Event('change', { bubbles: true })), { once: true })
    press('ArrowDown')
    expect(input().hasAttribute('aria-invalid')).toBe(false)
    expect(events).toEqual([])
  })

  it('stays closed when the field is disabled or read-only', () => {
    for (const attrs of ['disabled', 'readonly']) {
      mount(field('due', { attrs }))
      tap(input())
      press('ArrowDown', input())
      button().click()
      expect(popover().hidden).toBe(true)
    }
  })

  it('disables the days outside the range, and opens in it', () => {
    mount(field('due', { min: '2027-01-10', max: '2027-01-20' }))
    tap(input())
    expect(title()).toBe('January 2027')
    expect(day('9 January').disabled).toBe(true)
    expect(day('10 January').disabled).toBe(false)
    expect(day('21 January').disabled).toBe(true)
  })
})

describe('choosing a preset', () => {
  it('fills the field with that day and closes', () => {
    mount(field('due'))
    tap(input())
    preset('next-week').click()
    expect(input().value).toBe('19/10/2026')
    expect(popover().hidden).toBe(true)
  })

  it('fills only its own field when a page has two pickers', () => {
    mount(field('start') + field('end'))
    tap(input('end'))
    preset('tomorrow', 'end').click()
    expect(input('start').value).toBe('')
    expect(input('end').value).toBe('18/10/2026')
  })

  it('resolves against the date when chosen, not when it was opened', () => {
    vi.setSystemTime(new Date(2026, 9, 17, 23, 59))
    mount(field('due'))
    tap(input())
    vi.setSystemTime(new Date(2026, 9, 18, 0, 1))
    preset('today').click()
    expect(submitted()).toBe('2026-10-18')
  })

  it('is not possible outside min and max', () => {
    mount(field('due', { min: '2026-10-18', max: '2026-10-18' }))
    tap(input())
    expect(['today', 'tomorrow', 'next-week'].map((name) => preset(name).disabled)).toEqual([true, false, true])
  })

  it('does nothing, and becomes disabled, once the day has left the range since it was opened', () => {
    vi.setSystemTime(new Date(2026, 9, 17, 23, 59))
    mount(field('due', { max: '2026-10-17' }))
    tap(input())
    const events = recordEvents()
    vi.setSystemTime(new Date(2026, 9, 18, 0, 1))
    preset('today').click()
    expect(events).toEqual([])
    expect(preset('today').disabled).toBe(true)
  })
})

describe('with a time', () => {
  it('stays open for the time, and keeps the one chosen', () => {
    mount(field('due', { showTime: true, value: '2026-10-01T14:30' }))
    expect(input().value).toBe('01/10/2026 14:30')
    tap(input())
    expect(time().value).toBe('14:30')
    day('20 October').click()
    expect(popover().hidden).toBe(false)
    expect(submitted()).toBe('2026-10-20T14:30')
    preset('next-week').click()
    expect(submitted()).toBe('2026-10-19T14:30')
  })

  it('takes a typed time and steps with the arrow keys', () => {
    mount(field('due', { showTime: true, value: '2026-10-01T14:30' }))
    tap(input())
    const events = recordEvents()
    type('9.15', time())
    expect(events).toEqual([])
    time().dispatchEvent(new Event('change', { bubbles: true }))
    expect(submitted()).toBe('2026-10-01T09:15')
    expect(time().value).toBe('09:15')
    press('ArrowUp')
    expect(submitted()).toBe('2026-10-01T09:30')
    expect(events).toEqual(['input', DATE_CHANGE_EVENT, 'change', 'input', DATE_CHANGE_EVENT, 'change'])
    press('Enter')
    expect(popover().hidden).toBe(true)
    expect(document.activeElement).toBe(input())
  })

  it('keeps a time that is being typed while a day is chosen', () => {
    mount(field('due', { showTime: true, value: '2026-10-01T14:30' }))
    tap(input())
    type('9.15', time())
    day('20 October').click()
    expect(time().value).toBe('9.15')
    time().dispatchEvent(new Event('change', { bubbles: true }))
    expect(submitted()).toBe('2026-10-20T09:15')
  })

  it('keeps what is no time, shows it in the field, and tells the page', () => {
    mount(field('due', { showTime: true, value: '2026-10-01T14:30' }))
    const told: unknown[] = []
    root().addEventListener('rfr-date-invalid', (event) => told.push((event as CustomEvent).detail.reason))
    tap(input())
    type('noon-ish', time())
    press('Enter')
    expect(popover().hidden).toBe(true)
    expect(input().value).toBe('01/10/2026 noon-ish')
    expect(input().getAttribute('aria-invalid')).toBe('true')
    expect(message().textContent).not.toBe('')
    expect(submitted()).toBe('')
    expect(time().value).toBe('noon-ish')
    expect(time().getAttribute('aria-describedby')).toBe('due-message')
    expect(told).toEqual(['unparseable'])
    tap(input())
    type('9.15', time())
    expect(input().value).toBe('01/10/2026 14:30')
    press('Enter')
    expect(submitted()).toBe('2026-10-01T09:15')
    expect(time().hasAttribute('aria-invalid')).toBe(false)
    expect(told).toEqual(['unparseable', null])
  })

  it('lets go of what is no time for another day, or for a new text', () => {
    mount(field('due', { showTime: true, value: '2026-10-01T14:30' }))
    for (const isDay of [true, false]) {
      tap(input())
      type('noon-ish', time())
      time().blur()
      expect(submitted()).toBe('')
      if (isDay) day('20 October').click()
      else type('20/10/2026 14:30')
      expect(time().value).toBe('14:30')
      expect(submitted()).toBe('2026-10-20T14:30')
    }
  })

  it('drops an emptied time, and what Escape ends', () => {
    mount(field('due', { showTime: true, value: '2026-10-01T14:30' }))
    tap(input())
    type('', time())
    time().dispatchEvent(new Event('change', { bubbles: true }))
    expect(time().value).toBe('14:30')
    type('9.15', time())
    press('Escape')
    expect(time().value).toBe('14:30')
    expect(submitted()).toBe('2026-10-01T14:30')
  })
})
