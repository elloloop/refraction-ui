import { resolveWeekStart, type CalendarWeekday } from '@refraction-ui/calendar'
import {
  clampToRange,
  createDateText,
  datePickerMessageStyles,
  focusDays,
  fromDateFieldValue,
  holdBesideField,
  isDateOutOfRange,
  keepTabInside,
  onPressOutside,
  toDateFieldValue,
  withMinutes,
  withTimeOf,
  type DatePickerInvalidReason,
} from '@refraction-ui/date-picker'
import { dispatchDateChange, dispatchDateInvalid } from './date-change-event.js'
import { dayOfPreset } from './date-presets-client.js'

/** What DatePicker.astro was given, for the browser. Dates are local, as in the browser's own field. */
export interface DateFieldOptions {
  min?: string
  max?: string
  showTime: boolean
  format?: string
  locale?: string
  weekStartsOn?: CalendarWeekday
  hasPlaceholder: boolean
  invalidMessage?: string | Partial<Record<DatePickerInvalidReason, string>>
}

/** The events of the Astro calendar. */
const CALENDAR_SELECT_EVENT = 'rfr-calendar-select'
const CALENDAR_REFRESH_EVENT = 'rfr-calendar-refresh'

/**
 * Brings a field that dates are typed into, and the calendar under it, to life.
 * The chosen date is in `data-rfr-datepicker-value`, and in the hidden input
 * that a form sends.
 */
export function setUpDateField(root: HTMLElement): void {
  const part = <T extends HTMLElement>(name: string) => root.querySelector<T>(`[data-rfr-datepicker-${name}]`)
  const input = part<HTMLInputElement>('field')
  const button = part<HTMLButtonElement>('button')
  const popover = part('popover')
  const calendar = root.querySelector<HTMLElement>('[data-rfr-calendar]')
  const message = part('message')
  if (!input || !button || !popover || !calendar || !message) return
  const submitted = part<HTMLInputElement>('submitted')
  const timeInput = part<HTMLInputElement>('time')
  const presets = [...popover.querySelectorAll<HTMLButtonElement>('[data-rfr-datepicker-preset]')]

  const options = JSON.parse(root.dataset.rfrDatepickerOptions ?? '{}') as DateFieldOptions
  const { showTime, format, invalidMessage } = options
  const locale = options.locale ?? new Intl.DateTimeFormat().resolvedOptions().locale
  const text = createDateText({ locale, format, showTime })
  const minDate = fromDateFieldValue(options.min ?? '')
  const maxDate = fromDateFieldValue(options.max ?? '')
  const context = () => ({ today: new Date(), value, minDate, maxDate })

  let value = fromDateFieldValue(root.dataset.rfrDatepickerValue ?? '')
  const initialValue = value
  let rejected: DatePickerInvalidReason | null = null
  /** Whether the text in the field is still being typed. */
  let isTyping = false
  let isTypingTime = false
  /** Whether it is the time under the days that was rejected. */
  let isTimeRejected = false
  /** The reason the page was told last. */
  let toldReason: DatePickerInvalidReason | null = null

  const isMarkedInvalid = input.getAttribute('aria-invalid')
  const describedBy = input.getAttribute('aria-describedby')

  const canChange = () => !input.disabled && !input.readOnly
  const written = () => (value ? text.format(value) : '')
  const writtenTime = () => (value ? text.time.format(value) : '')

  const setAttribute = (element: HTMLElement, name: string, to: string | null) => {
    if (to === null) element.removeAttribute(name)
    else element.setAttribute(name, to)
  }

  /** Shows the state in everything but the text of the field. */
  const showState = () => {
    const isOutOfRange = value !== undefined && isDateOutOfRange(value, minDate, maxDate)
    const reason = rejected ?? (isOutOfRange ? 'out-of-range' : null)
    const hint = reason ? text.invalidMessage(reason, context()) : ''
    const shown = rejected ? ((typeof invalidMessage === 'string' ? invalidMessage : invalidMessage?.[rejected]) ?? hint) : ''
    message.textContent = shown
    message.className = shown ? datePickerMessageStyles : ''
    setAttribute(input, 'aria-invalid', rejected ? 'true' : isMarkedInvalid)
    setAttribute(input, 'aria-describedby', [describedBy, shown && message.id].filter(Boolean).join(' ') || null)
    // A form is not sent with it, as with a date field of the browser.
    input.setCustomValidity(shown || hint)
    input.toggleAttribute('data-empty', !input.value)
    if (submitted) submitted.value = rejected ? '' : toDateFieldValue(value, showTime)
    if (timeInput) {
      setAttribute(timeInput, 'aria-invalid', isTimeRejected ? 'true' : null)
      setAttribute(timeInput, 'aria-describedby', isTimeRejected ? message.id : null)
    }
    if (rejected === toldReason) return
    toldReason = rejected
    dispatchDateInvalid(input, rejected)
  }

  /** Writes the value in the field, in place of what was typed. */
  const showValue = () => {
    isTyping = false
    rejected = null
    isTimeRejected = false
    if (input.value !== written()) input.value = written()
    if (timeInput && !isTypingTime) timeInput.value = writtenTime()
    showState()
  }

  /** The date the calendar marks: it follows what is typed. */
  const shownDate = () => {
    if (!isTyping) return value
    const entry = text.parse(input.value, context())
    return entry.status === 'valid' ? entry.date : undefined
  }

  const refreshCalendar = (month?: Date) => {
    const { dataset } = calendar
    dataset.rfrCalendarSelected = shownDate()?.toISOString() ?? ''
    dataset.rfrCalendarMin = minDate?.toISOString() ?? ''
    dataset.rfrCalendarMax = maxDate?.toISOString() ?? ''
    if (month) {
      dataset.rfrCalendarYear = String(month.getFullYear())
      dataset.rfrCalendarMonth = String(month.getMonth())
    }
    calendar.dispatchEvent(new CustomEvent(CALENDAR_REFRESH_EVENT))
  }

  /* ─── Calendar ─────────────────────────────────────────────────── */

  let letGo: (() => void)[] = []
  const isOpen = () => !popover.hidden
  /** How the pointer was pressed that a click ends, and whether a finger opened the calendar. */
  let press: string | undefined
  let isByTouch = false
  /** Whether the focus is on its way into the calendar, which is no end of typing. */
  let isMovingInside = false

  const markOpen = (open: boolean) => {
    popover.hidden = !open
    for (const element of [input, button]) element.setAttribute('aria-expanded', String(open))
    setAttribute(input, 'aria-controls', open ? popover.id : null)
  }

  const focusCalendar = () => {
    isMovingInside = true
    focusDays(popover)
    isMovingInside = false
  }

  const openCalendar = (focus: 'field' | 'days', byTouch = false) => {
    if (!isOpen()) {
      isByTouch = byTouch
      for (const preset of presets) preset.disabled = isDateOutOfRange(dayOfPreset(preset), minDate, maxDate)
      refreshCalendar(clampToRange(shownDate() ?? new Date(), minDate, maxDate))
      markOpen(true)
      letGo = [
        holdBesideField(popover, input, root),
        onPressOutside(root, () => {
          // The browser moves the focus on to what was pressed.
          if (popover.contains(document.activeElement)) closeCalendar()
          else hideCalendar()
        }),
      ]
    }
    if (focus === 'field') input.focus({ preventScroll: true })
    else focusCalendar()
  }

  const hideCalendar = () => {
    letGo.forEach((end) => end())
    letGo = []
    if (isOpen()) markOpen(false)
  }

  const closeCalendar = () => {
    // The field would bring up the keyboard of a phone.
    const target = isByTouch ? button : input
    target.focus({ preventScroll: true })
    hideCalendar()
  }

  /* ─── Value ────────────────────────────────────────────────────── */

  /** Whether an event of the field is one from here. */
  let isOwnEvent = false
  const dispatch = (type: 'input' | 'change') => {
    isOwnEvent = true
    input.dispatchEvent(new Event(type, { bubbles: true }))
    isOwnEvent = false
  }

  /** Takes a date, and says so when it is another one. */
  const setValue = (date: Date | undefined, isTyped: boolean) => {
    const next = toDateFieldValue(date, showTime)
    const isNew = next !== toDateFieldValue(value, showTime)
    value = date
    root.dataset.rfrDatepickerValue = next
    showValue()
    if (isOpen()) refreshCalendar(date)
    if (!isNew) return
    if (!isTyped) dispatch('input')
    if (next) dispatchDateChange(input, next)
    dispatch('change')
  }

  const chooseDay = (day: Date) => {
    setValue(showTime ? withTimeOf(day, value) : day, false)
    // The time is still to come.
    if (!showTime) closeCalendar()
  }

  /** Takes what was typed, or says why not. */
  const commit = () => {
    if (!isTyping) return
    const entry = text.parse(input.value, context())
    if (entry.status === 'invalid') {
      rejected = entry.reason
      showState()
    } else setValue(entry.status === 'valid' ? entry.date : undefined, true)
  }

  input.addEventListener('input', () => {
    if (isOwnEvent) return
    isTyping = true
    rejected = null
    if (isTimeRejected && timeInput) timeInput.value = writtenTime()
    isTimeRejected = false
    const entry = text.parse(input.value, context())
    if (entry.status === 'valid' && text.isWhole(input.value, entry.date)) return setValue(entry.date, true)
    showState()
    if (isOpen()) refreshCalendar(entry.status === 'valid' ? entry.date : undefined)
  })

  // The browser sends one when the focus leaves, for any text. Here it stands for another date.
  input.addEventListener(
    'change',
    (event) => {
      if (isOwnEvent) return
      event.stopImmediatePropagation()
      // A script that fills the field sends no input event.
      isTyping ||= input.value !== written()
      if (!isMovingInside) commit()
    },
    true,
  )

  root.addEventListener('focusout', (event) => {
    if (event.relatedTarget instanceof Node && root.contains(event.relatedTarget)) return
    // The window went to the back, and the focus will be here again.
    if (document.activeElement === event.target) return
    if (canChange()) commit()
  })

  input.addEventListener('keydown', (event) => {
    if (event.defaultPrevented || event.isComposing || !canChange()) return
    if (event.key === 'ArrowDown') {
      event.preventDefault()
      openCalendar('days')
    } else if (event.key === 'Tab') {
      hideCalendar()
    } else if (event.key === 'Escape' && (isOpen() || isTyping || rejected)) {
      event.preventDefault()
      if (isOpen()) hideCalendar()
      else showValue()
    } else if (event.key === 'Enter') {
      // Only an Enter that has nothing to do here sends the form.
      if (isOpen() || input.value !== written()) event.preventDefault()
      commit()
      hideCalendar()
    }
  })

  /* ─── Pointer ──────────────────────────────────────────────────── */

  const takePress = () => {
    const last = press
    press = undefined
    return last
  }
  for (const element of [input, button]) {
    element.addEventListener('pointerdown', (event) => {
      press = (event as PointerEvent).pointerType
    })
  }

  input.addEventListener('mousedown', (event) => {
    // A finger that opens the calendar leaves the keyboard of the phone away; the next one can type.
    if (press === 'touch' && canChange() && !isOpen()) event.preventDefault()
  })
  input.addEventListener('click', (event) => {
    const last = takePress()
    if (!event.defaultPrevented && canChange() && !isOpen()) openCalendar(last === 'touch' ? 'days' : 'field', last === 'touch')
  })

  // The focus stays where it is.
  button.addEventListener('mousedown', (event) => event.preventDefault())
  button.addEventListener('click', () => {
    const last = takePress()
    if (isOpen()) closeCalendar()
    else if (canChange()) openCalendar(last === 'mouse' ? 'field' : 'days', last === 'touch')
  })

  /* ─── In the calendar ──────────────────────────────────────────── */

  // The focus stays in the field for a pointer, which can type on.
  popover.addEventListener('mousedown', (event) => {
    if (!(event.target instanceof HTMLInputElement)) event.preventDefault()
  })
  popover.addEventListener('keydown', (event) => {
    if (event.defaultPrevented) return
    if (event.key === 'Escape') {
      // One press closes one thing: not also the dialog this stands in.
      event.preventDefault()
      closeCalendar()
    } else if (event.key === 'Tab') {
      keepTabInside(event, popover)
    }
  })
  calendar.addEventListener(CALENDAR_SELECT_EVENT, (event) => {
    // The page hears of the date once, from the field.
    event.stopPropagation()
    chooseDay((event as CustomEvent<{ date: Date }>).detail.date)
  })
  for (const preset of presets) {
    preset.addEventListener('click', () => {
      // And again when chosen: a page left open past midnight must not pick yesterday's "Tomorrow".
      const day = dayOfPreset(preset)
      if (isDateOutOfRange(day, minDate, maxDate)) preset.disabled = true
      else chooseDay(day)
    })
  }

  if (timeInput) {
    /** The day that a time alone belongs to. */
    const timeDay = () => value ?? clampToRange(new Date(), minDate, maxDate)
    const setTime = (minutes: number) => {
      isTypingTime = false
      setValue(withMinutes(timeDay(), minutes), false)
    }
    const commitTime = () => {
      if (!isTypingTime) return
      const minutes = text.time.parse(timeInput.value)
      if (minutes !== null) return setTime(minutes)
      isTypingTime = false
      if (!timeInput.value.trim()) {
        timeInput.value = writtenTime()
        return
      }
      // It stands in the field as typed, which so also says so with the calendar closed.
      isTyping = false
      isTimeRejected = true
      rejected = 'unparseable'
      input.value = text.withTypedTime(timeDay(), timeInput.value)
      showState()
    }

    timeInput.addEventListener('input', (event) => {
      // No news for the page yet.
      event.stopPropagation()
      isTypingTime = true
      if (isTimeRejected) showValue()
    })
    timeInput.addEventListener('change', (event) => {
      event.stopPropagation()
      // A script that fills the field sends no input event.
      isTypingTime = true
      commitTime()
    })
    // The browser sends no change event for the text it had when the focus came.
    timeInput.addEventListener('blur', commitTime)
    timeInput.addEventListener('keydown', (event) => {
      if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
        event.preventDefault()
        setTime(text.time.step(timeInput.value, event.key === 'ArrowUp' ? 1 : -1, value))
      } else if (event.key === 'Enter') {
        event.preventDefault()
        closeCalendar()
      } else if (event.key === 'Escape') {
        // Before the focus leaves, which would take what was typed.
        isTypingTime = false
        timeInput.value = writtenTime()
        if (isTimeRejected) showValue()
      }
    })
  }

  // A field can move to another form, and the browser empties it after this event.
  document.addEventListener('reset', function reset(event) {
    if (!root.isConnected) return document.removeEventListener('reset', reset)
    if (event.target !== input.form) return
    setTimeout(() => {
      if (event.defaultPrevented) return
      isTypingTime = false
      value = initialValue
      root.dataset.rfrDatepickerValue = toDateFieldValue(value, showTime)
      showValue()
    })
  })

  /* ─── What the server could not know: the language of the reader ─ */

  if (!options.hasPlaceholder) input.placeholder = text.placeholder
  if (timeInput) timeInput.placeholder = text.time.placeholder
  calendar.dataset.rfrCalendarLocale = locale
  calendar.dataset.rfrCalendarWeekStart = String(options.weekStartsOn ?? resolveWeekStart(locale))
  showValue()
}
