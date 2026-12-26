// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { renderToString } from 'react-dom/server'
import { createRoot, hydrateRoot, type Root } from 'react-dom/client'
import { DatePicker, type DatePickerProps } from '../src/date-picker.js'
import { createDefaultDatePresets } from '../src/index.js'

// The field with our own calendar in a browser-like DOM: opening, choosing,
// typing, closing, and what reaches the caller and the form.

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const day = (date: number, month = 5) => new Date(2026, month, date)
/** Thursday, on its afternoon. */
const TODAY = new Date(2026, 5, 18, 15, 0)

let root: Root | undefined
let host: HTMLElement

async function show(element: React.ReactElement) {
  if (!root) {
    host = document.body.appendChild(document.createElement('div'))
    root = createRoot(host)
  }
  await act(async () => root!.render(element))
}

/** A picker in English that keeps its own date. */
const render = (props: DatePickerProps = {}) =>
  show(React.createElement(DatePicker, { today: TODAY, locale: 'en-US', ...props }))

afterEach(async () => {
  await act(async () => root?.unmount())
  root = undefined
  document.body.replaceChildren()
  vi.useRealTimers()
})

const field = () => host.querySelector<HTMLInputElement>('[role="combobox"]')!
const icon = () => host.querySelector<HTMLButtonElement>('button')!
const calendar = () => document.querySelector<HTMLElement>('[role="dialog"]')
const message = () => host.querySelector('p')!.textContent
const cells = () => [...calendar()!.querySelectorAll<HTMLButtonElement>('[role="gridcell"]')]
const cell = (name: string) => {
  const found = cells().find((button) => button.getAttribute('aria-label') === name)
  if (!found) throw new Error(`No day ${name}`)
  return found
}
const selected = () => cells().filter((button) => button.getAttribute('aria-selected') === 'true').map((button) => button.getAttribute('aria-label'))
const title = () => calendar()!.querySelector('[aria-live="polite"]')!.textContent
const timeField = () => calendar()!.querySelector<HTMLInputElement>('input')!
const focused = () => document.activeElement?.getAttribute('aria-label') ?? document.activeElement?.getAttribute('role')

/** A press as a browser reports it. */
async function press(target: Element, pointerType = 'mouse') {
  await act(async () => {
    const fire = (type: string) => {
      const event = new MouseEvent(type, { bubbles: true, cancelable: true, composed: true })
      if (type.startsWith('pointer')) Object.assign(event, { pointerType })
      return target.dispatchEvent(event)
    }
    fire('pointerdown')
    if (pointerType === 'touch') fire('pointerup')
    if (fire('mousedown')) (target.closest<HTMLElement>('input, button') ?? { focus: () => (document.activeElement as HTMLElement).blur() }).focus()
    if (pointerType === 'mouse') fire('pointerup')
    ;(target as HTMLElement).click()
  })
}

async function key(name: string, init: KeyboardEventInit = {}, target: Element = document.activeElement!) {
  const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...init })
  await act(async () => void target.dispatchEvent(event))
  return event
}

async function type(value: string, input = field()) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(input, value)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

/** Types into the field and leaves it. */
async function enter(value: string) {
  await act(async () => field().focus())
  await type(value)
  await act(async () => field().blur())
}

describe('opening', () => {
  it('opens for a click and leaves the focus in the field, which can still be typed into', async () => {
    await render()
    await press(field())
    expect(calendar()?.getAttribute('aria-label')).toBe('Choose date')
    expect(field().getAttribute('aria-expanded')).toBe('true')
    expect(field().getAttribute('aria-controls')).toBe(calendar()!.id)
    expect(document.activeElement).toBe(field())
    await press(field())
    expect(calendar()).not.toBeNull()
  })

  it('stands on top of the page but in its own place there, where a brand reaches it', async () => {
    const calls: string[] = []
    Object.assign(HTMLElement.prototype, {
      showPopover: () => calls.push('show'),
      hidePopover: () => calls.push('hide'),
    })
    try {
      await render()
      await press(field())
      expect(field().parentElement!.contains(calendar())).toBe(true)
      expect(calendar()!.getAttribute('popover')).toBe('manual')
      expect(calendar()!.style.position).toBe('fixed')
      await key('Escape')
      expect(calls[0]).toBe('show')
      expect(calls.filter((call) => call === 'show')).toHaveLength(1)
    } finally {
      for (const name of ['showPopover', 'hidePopover']) Reflect.deleteProperty(HTMLElement.prototype, name)
    }
  })

  it('stands over its place in a browser that has no such layer', async () => {
    await render()
    await press(field())
    expect(calendar()!.hasAttribute('popover')).toBe(false)
    expect(calendar()!.style.position).toBe('absolute')
  })

  it('opens with the down arrow and goes to the chosen day, or to today', async () => {
    await render({ defaultValue: day(10) })
    await act(async () => field().focus())
    expect((await key('ArrowDown')).defaultPrevented).toBe(true)
    expect(focused()).toBe('Wednesday, June 10, 2026')
    await act(async () => root!.unmount())
    root = undefined
    await render()
    await act(async () => field().focus())
    await key('ArrowDown', { altKey: true })
    expect(focused()).toBe('Thursday, June 18, 2026')
  })

  it('goes into the days from a calendar that is already open', async () => {
    await render()
    await press(field())
    await key('ArrowDown')
    expect(focused()).toBe('Thursday, June 18, 2026')
  })

  it('opens and closes with its button', async () => {
    await render()
    await press(icon())
    expect(calendar()).not.toBeNull()
    expect(document.activeElement).toBe(field())
    await press(icon())
    expect(calendar()).toBeNull()
  })

  it('goes into the days for the button of a screen reader', async () => {
    await render()
    await act(async () => icon().click())
    expect(focused()).toBe('Thursday, June 18, 2026')
  })

  it('opens on the nearest day that can be chosen', async () => {
    await render({ minDate: day(5, 7), maxDate: day(20, 7) })
    await act(async () => field().focus())
    await key('ArrowDown')
    expect(focused()).toBe('Wednesday, August 5, 2026')
  })

  it.each([{ disabled: true }, { readOnly: true }])('stays closed for %o', async (props) => {
    await render(props)
    await press(field())
    await key('ArrowDown', {}, field())
    await press(icon())
    expect(calendar()).toBeNull()
  })

  it('leaves out what a caller has handled', async () => {
    await render({ onClick: (event) => event.preventDefault(), onKeyDown: (event) => event.preventDefault() })
    await press(field())
    await key('ArrowDown', {}, field())
    expect(calendar()).toBeNull()
  })
})

describe('a finger', () => {
  it('opens the calendar without the keyboard of the phone, and gives the focus to the button after', async () => {
    const onChange = vi.fn()
    await render({ onChange })
    await press(field(), 'touch')
    expect(focused()).toBe('Thursday, June 18, 2026')
    await press(cell('Friday, June 19, 2026'), 'touch')
    expect(onChange).toHaveBeenCalledWith(day(19))
    expect(document.activeElement).toBe(icon())
  })

  it('can type with the calendar open', async () => {
    await render()
    await press(field(), 'touch')
    await press(field(), 'touch')
    expect(calendar()).not.toBeNull()
    expect(document.activeElement).toBe(field())
  })
})

describe('choosing', () => {
  it('gives the day at midnight, closes, and returns the focus', async () => {
    const onChange = vi.fn()
    await render({ onChange })
    await act(async () => field().focus())
    await key('ArrowDown')
    await key('ArrowRight')
    await act(async () => (document.activeElement as HTMLElement).click())
    expect(onChange.mock.calls).toEqual([[day(19)]])
    expect(calendar()).toBeNull()
    expect(document.activeElement).toBe(field())
    expect(field().value).toBe('06/19/2026')
  })

  it('leaves the date to a caller that has it', async () => {
    const onChange = vi.fn()
    await render({ value: day(10), onChange })
    await press(field())
    await press(cell('Friday, June 19, 2026'))
    expect(onChange).toHaveBeenCalledWith(day(19))
    expect(field().value).toBe('06/10/2026')
    await render({ value: undefined, onChange })
    expect(field().value).toBe('')
  })

  it('tells nothing for the day that is already chosen', async () => {
    const onChange = vi.fn()
    await render({ defaultValue: TODAY, onChange })
    await press(field())
    await press(cell('Thursday, June 18, 2026'))
    expect(onChange).not.toHaveBeenCalled()
    expect(calendar()).toBeNull()
  })

  it('has the days, the language and the week of the locale', async () => {
    await render({ locale: 'de', labels: { chooseDate: 'Datum wählen', previousMonth: 'Voriger Monat', nextMonth: 'Nächster Monat' } })
    await press(field())
    expect(title()).toBe('Juni 2026')
    expect(calendar()!.getAttribute('aria-label')).toBe('Datum wählen')
    expect(calendar()!.querySelector('[role="columnheader"]')!.getAttribute('aria-label')).toBe('Montag')
    expect([...calendar()!.querySelectorAll('button')].slice(0, 2).map((button) => button.getAttribute('aria-label'))).toEqual(['Voriger Monat', 'Nächster Monat'])
    await render({ locale: 'de', weekStartsOn: 0 })
    expect(calendar()!.querySelector('[role="columnheader"]')!.getAttribute('aria-label')).toBe('Sonntag')
  })

  it('disables the days out of the range', async () => {
    await render({ minDate: new Date(2026, 5, 17, 12), maxDate: new Date(2026, 5, 19, 12) })
    await press(field())
    expect(cells().filter((button) => !button.disabled).map((button) => button.textContent)).toEqual(['17', '18', '19'])
  })
})

describe('closing', () => {
  it('Escape closes the calendar and nothing around it', async () => {
    await render()
    await act(async () => field().focus())
    await key('ArrowDown')
    expect((await key('Escape')).defaultPrevented).toBe(true)
    expect(calendar()).toBeNull()
    expect(document.activeElement).toBe(field())
    expect((await key('Escape')).defaultPrevented).toBe(false)
  })

  it('a press outside closes it, and the focus goes where the browser puts it', async () => {
    await render()
    const other = document.body.appendChild(document.createElement('button'))
    await act(async () => field().focus())
    await key('ArrowDown')
    await press(other)
    expect(calendar()).toBeNull()
    expect(document.activeElement).toBe(other)
  })

  it('a press outside a calendar opened with the keyboard gives the focus back', async () => {
    await render()
    await act(async () => field().focus())
    await key('ArrowDown')
    await act(async () => void document.body.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true, composed: true })))
    expect(calendar()).toBeNull()
    expect(document.activeElement).toBe(field())
  })

  it('Tab goes round in the calendar, and on from the field', async () => {
    await render()
    await act(async () => field().focus())
    await key('ArrowDown')
    const [first] = calendar()!.querySelectorAll('button')
    expect((await key('Tab')).defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(first)
    await key('Tab', { shiftKey: true })
    expect(focused()).toBe('Thursday, June 18, 2026')
    await act(async () => field().focus())
    expect((await key('Tab')).defaultPrevented).toBe(false)
    expect(calendar()).toBeNull()
  })
})

describe('typing', () => {
  it('takes a date in the order of the locale when the field is left', async () => {
    const onChange = vi.fn()
    await render({ onChange, locale: 'en-GB' })
    await enter('24.12.26')
    expect(onChange.mock.calls).toEqual([[day(24, 11)]])
    expect(field().value).toBe('24/12/2026')
  })

  it('takes a whole date at once, also as a native field writes it', async () => {
    const onChange = vi.fn()
    await render({ onChange })
    await type('06/20/2026')
    expect(onChange).toHaveBeenLastCalledWith(day(20))
    await type('2026-06-21')
    expect(onChange).toHaveBeenLastCalledWith(day(21))
    expect(field().value).toBe('06/21/2026')
    await type('6/2')
    expect(onChange).toHaveBeenCalledTimes(2)
  })

  it('moves the open calendar along', async () => {
    await render()
    await press(field())
    await type('12/24')
    expect(title()).toBe('December 2026')
    expect(selected()).toEqual(['Thursday, December 24, 2026'])
    await type('')
    expect(selected()).toEqual([])
  })

  it('takes Enter for the date, and only then for the form', async () => {
    await render()
    await act(async () => field().focus())
    await type('6/20')
    expect((await key('Enter')).defaultPrevented).toBe(true)
    expect(field().value).toBe('06/20/2026')
    expect((await key('Enter')).defaultPrevented).toBe(false)
  })

  it('goes back with Escape', async () => {
    const onChange = vi.fn()
    await render({ defaultValue: day(10), onChange })
    await act(async () => field().focus())
    await type('6/2')
    expect((await key('Escape')).defaultPrevented).toBe(true)
    expect(field().value).toBe('06/10/2026')
    await act(async () => field().blur())
    expect(onChange).not.toHaveBeenCalled()
  })

  it('tells when the date is deleted', async () => {
    const [onChange, onClear] = [vi.fn(), vi.fn()]
    await render({ defaultValue: day(10), onChange, onClear, name: 'due' })
    await enter('')
    expect(onClear).toHaveBeenCalledTimes(1)
    expect(onChange).not.toHaveBeenCalled()
    expect(host.querySelector<HTMLInputElement>('[name="due"]')!.value).toBe('')
    await enter('')
    expect(onClear).toHaveBeenCalledTimes(1)
  })

  it('keeps what is typed while the focus is in the calendar, and takes it after', async () => {
    const onChange = vi.fn()
    await render({ onChange })
    await act(async () => field().focus())
    await type('6/20')
    await key('ArrowDown')
    expect(focused()).toBe('Saturday, June 20, 2026')
    expect(onChange).not.toHaveBeenCalled()
    await press(document.body)
    expect(onChange).toHaveBeenCalledWith(day(20))
  })
})

describe('a date that cannot be taken', () => {
  it('stays, says why, and holds the form back until it is right', async () => {
    const onChange = vi.fn()
    await render({ onChange, name: 'due', defaultValue: day(10), 'aria-describedby': 'hint' })
    await enter('31/31/2026')
    expect(field().value).toBe('31/31/2026')
    expect(field().getAttribute('aria-invalid')).toBe('true')
    expect(message()).toBe('Enter a date like 12/31/2026.')
    expect(field().getAttribute('aria-describedby')).toBe(`hint ${host.querySelector('p')!.id}`)
    expect(field().validationMessage).toBe('Enter a date like 12/31/2026.')
    expect(host.querySelector<HTMLInputElement>('[name="due"]')!.value).toBe('')
    expect(onChange).not.toHaveBeenCalled()
    await enter('6/20')
    expect(field().hasAttribute('aria-invalid')).toBe(false)
    expect(message()).toBe('')
    expect(field().checkValidity()).toBe(true)
  })

  it('is told to the page, and so is its end', async () => {
    const onInvalidChange = vi.fn()
    await render({ onInvalidChange, defaultValue: day(10) })
    expect(onInvalidChange).not.toHaveBeenCalled()
    await enter('soon')
    expect(onInvalidChange.mock.calls).toEqual([['unparseable']])
    await enter('6/20')
    expect(onInvalidChange.mock.calls).toEqual([['unparseable'], [null]])
  })

  it('names the range', async () => {
    await render({ minDate: day(1), maxDate: day(30) })
    await enter('7/1')
    expect(message()).toBe('Choose a date between 06/01/2026 and 06/30/2026.')
  })

  it('uses the words of the caller, or none', async () => {
    await render({ invalidMessage: (reason) => `Nope: ${reason}` })
    await enter('soon')
    expect(message()).toBe('Nope: unparseable')
    await render({ invalidMessage: '' })
    expect(message()).toBe('')
    expect(field().getAttribute('aria-invalid')).toBe('true')
    expect(field().checkValidity()).toBe(false)
  })

  it('is required and in range as a native field is', async () => {
    await render({ required: true, minDate: day(10) })
    expect(field().validity.valueMissing).toBe(true)
    await render({ required: true, minDate: day(10), value: day(1) })
    expect(field().validity.customError).toBe(true)
    expect(message()).toBe('')
    await render({ required: true, minDate: day(10), value: day(11) })
    expect(field().checkValidity()).toBe(true)
  })

  it('gives way to a date from the caller', async () => {
    await render({ value: day(10) })
    await enter('soon')
    await render({ value: day(12) })
    expect(field().value).toBe('06/12/2026')
    expect(message()).toBe('')
  })
})

describe('a time', () => {
  it('is kept when another day is chosen, and the calendar stays open for it', async () => {
    const onChange = vi.fn()
    await render({ showTime: true, defaultValue: new Date(2026, 5, 10, 14, 30), onChange })
    await press(field())
    await press(cell('Friday, June 19, 2026'))
    expect(onChange).toHaveBeenLastCalledWith(new Date(2026, 5, 19, 14, 30))
    expect(calendar()).not.toBeNull()
    expect(timeField().value).toBe('2:30 PM')
    expect(calendar()!.querySelector('label')!.htmlFor).toBe(timeField().id)
  })

  it('is typed, or stepped with the arrow keys', async () => {
    const onChange = vi.fn()
    await render({ showTime: true, defaultValue: day(10), onChange })
    await press(field())
    await press(timeField())
    expect(document.activeElement).toBe(timeField())
    await type('930', timeField())
    await key('ArrowUp')
    expect(onChange).toHaveBeenLastCalledWith(new Date(2026, 5, 10, 9, 45))
    await key('ArrowDown')
    expect(field().value).toBe('06/10/2026 9:30 AM')
    await type('4pm', timeField())
    await key('Enter')
    expect(onChange).toHaveBeenLastCalledWith(new Date(2026, 5, 10, 16, 0))
    expect(calendar()).toBeNull()
    expect(document.activeElement).toBe(field())
  })

  it('that is none is not dropped for the one before: the field shows it, and the page is told', async () => {
    const onChange = vi.fn()
    const onInvalidChange = vi.fn()
    await render({ showTime: true, name: 'due', defaultValue: new Date(2026, 5, 10, 14, 30), onChange, onInvalidChange })
    const submitted = () => host.querySelector<HTMLInputElement>('[name="due"]')!.value
    await press(field())
    await press(timeField())
    await type('later', timeField())
    await key('Enter')
    expect(calendar()).toBeNull()
    expect(field().value).toBe('06/10/2026 later')
    expect(field().getAttribute('aria-invalid')).toBe('true')
    expect(message()).toBe('Enter a date like 12/31/2026 9:30 AM.')
    expect(submitted()).toBe('')
    expect(onInvalidChange).toHaveBeenLastCalledWith('unparseable')
    await press(icon())
    expect(timeField().value).toBe('later')
    expect(timeField().getAttribute('aria-invalid')).toBe('true')
    expect(selected()).toEqual(['Wednesday, June 10, 2026'])
    await press(timeField())
    await type('4pm', timeField())
    expect(field().value).toBe('06/10/2026 2:30 PM')
    expect(onInvalidChange).toHaveBeenLastCalledWith(null)
    await key('Enter')
    expect(submitted()).toBe('2026-06-10T16:00')
    expect(onChange).toHaveBeenCalledExactlyOnceWith(new Date(2026, 5, 10, 16, 0))
    expect(onInvalidChange).toHaveBeenCalledTimes(2)
  })

  it('that is none gives way to another day', async () => {
    await render({ showTime: true, defaultValue: new Date(2026, 5, 10, 14, 30) })
    await press(field())
    await press(timeField())
    await type('later', timeField())
    await act(async () => timeField().blur())
    await press(cell('Friday, June 19, 2026'))
    expect(timeField().value).toBe('2:30 PM')
    expect(field().value).toBe('06/19/2026 2:30 PM')
    expect(message()).toBe('')
  })

  it('goes back with Escape and when it is emptied', async () => {
    const onChange = vi.fn()
    await render({ showTime: true, defaultValue: new Date(2026, 5, 10, 14, 30), onChange })
    await press(field())
    await press(timeField())
    await type('', timeField())
    await act(async () => timeField().blur())
    expect(timeField().value).toBe('2:30 PM')
    await act(async () => timeField().focus())
    await type('9:00', timeField())
    await key('Escape')
    expect(calendar()).toBeNull()
    expect(onChange).not.toHaveBeenCalled()
  })

  it('takes today when there is no day yet', async () => {
    const onChange = vi.fn()
    await render({ showTime: true, onChange })
    await press(field())
    await press(timeField())
    await type('9:00', timeField())
    await press(document.body)
    expect(onChange).toHaveBeenCalledWith(new Date(2026, 5, 18, 9, 0))
  })

  it('is read after the date', async () => {
    const onChange = vi.fn()
    await render({ showTime: true, onChange })
    await enter('6/20 4:15 pm')
    expect(onChange).toHaveBeenCalledWith(new Date(2026, 5, 20, 16, 15))
  })
})

describe('presets', () => {
  const presets = createDefaultDatePresets()
  const preset = (id: string) => calendar()!.querySelector<HTMLButtonElement>(`[data-rfr-datepicker-preset="${id}"]`)!

  it('stand above the days, in order, and point at the field', async () => {
    await render({ presets, presetsLabel: 'Shortcuts', id: 'due' })
    await press(field())
    const group = calendar()!.firstElementChild!
    expect(group.getAttribute('role')).toBe('group')
    expect(group.getAttribute('aria-label')).toBe('Shortcuts')
    expect([...group.children].map((button) => button.textContent)).toEqual(['Today', 'Tomorrow', 'Next week'])
    expect(preset('today').getAttribute('aria-controls')).toBe('due')
  })

  it('choose a day and close', async () => {
    const onChange = vi.fn()
    await render({ presets, onChange })
    await press(field())
    await press(preset('next-week'))
    expect(onChange.mock.calls).toEqual([[day(22)]])
    expect(calendar()).toBeNull()
  })

  it('keep the time already chosen', async () => {
    const onChange = vi.fn()
    await render({ presets, showTime: true, defaultValue: new Date(2026, 5, 1, 14, 30), onChange })
    await press(field())
    await press(preset('tomorrow'))
    expect(onChange).toHaveBeenCalledWith(new Date(2026, 5, 19, 14, 30))
  })

  it('are disabled out of the range', async () => {
    const onChange = vi.fn()
    await render({ presets, minDate: day(19), onChange })
    await press(field())
    expect(preset('today').disabled).toBe(true)
    expect(preset('tomorrow').disabled).toBe(false)
  })

  it('go by the date when chosen, not when opened', async () => {
    vi.useFakeTimers({ toFake: ['Date'] })
    vi.setSystemTime(new Date(2026, 5, 18, 23, 59))
    const onChange = vi.fn()
    await render({ presets, today: undefined, onChange })
    await press(field())
    vi.setSystemTime(new Date(2026, 5, 19, 0, 1))
    await press(preset('today'))
    expect(onChange).toHaveBeenCalledWith(day(19))
  })
})

describe('around it', () => {
  it('goes back to the first date with its form', async () => {
    await show(
      React.createElement('form', null, React.createElement(DatePicker, { locale: 'en-US', today: TODAY, name: 'due', defaultValue: day(10) })),
    )
    await enter('6/20')
    expect(field().value).toBe('06/20/2026')
    await enter('soon')
    await act(async () => host.querySelector('form')!.reset())
    expect(field().value).toBe('06/10/2026')
    expect(new FormData(host.querySelector('form')!).get('due')).toBe('2026-06-10')
    expect(message()).toBe('')
  })

  it('gives the ref to the field', async () => {
    const ref = React.createRef<HTMLInputElement>()
    await show(React.createElement(DatePicker, { ref }))
    expect(ref.current).toBe(field())
  })

  it('takes the language of the browser right after hydration, without a mismatch', async () => {
    const element = React.createElement(DatePicker, { value: day(24, 11), presets: createDefaultDatePresets(), name: 'due' })
    host = document.body.appendChild(document.createElement('div'))
    host.innerHTML = renderToString(element)
    expect(field().value).toBe('12/24/2026')
    const language = vi.spyOn(Intl.DateTimeFormat.prototype, 'resolvedOptions').mockReturnValue({ locale: 'de' } as Intl.ResolvedDateTimeFormatOptions)
    const errors = vi.spyOn(console, 'error').mockImplementation(() => {})
    try {
      await act(async () => {
        root = hydrateRoot(host, element)
      })
      expect(errors.mock.calls).toEqual([])
      expect(field().value).toBe('24.12.2026')
    } finally {
      errors.mockRestore()
      language.mockRestore()
    }
  })
})
