import {
  createCalendar,
  dayCellVariants,
  dayVariants,
  getDayState,
  type CalendarAPI,
  type CalendarRange,
  type CalendarSelectionMode,
  type CalendarWeekday,
} from '@refraction-ui/calendar'

/**
 * Dispatched from the calendar, bubbling, whenever a day is pressed. Its
 * `detail` has the day as `date` and `iso`, both missing when it was cleared;
 * where several days can be chosen all of them as `dates`, and where a range
 * can be chosen its ends as `range`.
 */
export const CALENDAR_SELECT_EVENT = 'rfr-calendar-select'

/** Dispatch this on a calendar after a change of its data attributes, and it shows what they say. */
export const CALENDAR_REFRESH_EVENT = 'rfr-calendar-refresh'

const INIT = 'data-rfr-calendar-init'

function readDate(value: string | undefined): Date | undefined {
  return value ? new Date(value) : undefined
}

function readDates(value: string | undefined): Date[] {
  return (JSON.parse(value || '[]') as string[]).map((date) => new Date(date))
}

function readRange({ rfrCalendarRangeStart, rfrCalendarRangeEnd }: DOMStringMap): CalendarRange | undefined {
  const start = readDate(rfrCalendarRangeStart)
  const end = readDate(rfrCalendarRangeEnd)
  return start && end && { start, end }
}

/** The calendar that the data attributes of `root` describe. */
function readCalendar(root: HTMLElement): CalendarAPI {
  const { dataset } = root
  return createCalendar({
    selectionMode: (dataset.rfrCalendarMode || 'single') as CalendarSelectionMode,
    allowDeselect: dataset.rfrCalendarAllowDeselect !== undefined,
    showOutsideDays: dataset.rfrCalendarHideOutsideDays === undefined,
    selectedDate: readDate(dataset.rfrCalendarSelected),
    selectedDates: readDates(dataset.rfrCalendarSelectedDates),
    selectedRange: readRange(dataset),
    rangeStart: readDate(dataset.rfrCalendarRangeBegun),
    month: new Date(Number(dataset.rfrCalendarYear), Number(dataset.rfrCalendarMonth), 1),
    minDate: readDate(dataset.rfrCalendarMin),
    maxDate: readDate(dataset.rfrCalendarMax),
    disabledDates: readDates(dataset.rfrCalendarDisabledDates),
    today: readDate(dataset.rfrCalendarToday),
    locale: dataset.rfrCalendarLocale || undefined,
    weekStartsOn: Number(dataset.rfrCalendarWeekStart ?? 0) as CalendarWeekday,
    onMonthChange: (month) => {
      dataset.rfrCalendarYear = String(month.getFullYear())
      dataset.rfrCalendarMonth = String(month.getMonth())
    },
    onDateSelected: (date) => {
      dataset.rfrCalendarSelected = date?.toISOString() ?? ''
    },
    onDatesSelected: (dates) => {
      dataset.rfrCalendarSelectedDates = JSON.stringify(dates)
    },
    onRangeSelected: ({ start, end }) => {
      dataset.rfrCalendarRangeStart = start.toISOString()
      dataset.rfrCalendarRangeEnd = end.toISOString()
    },
    onRangeStartChange: (start) => {
      dataset.rfrCalendarRangeBegun = start?.toISOString() ?? ''
    },
  })
}

function setUpCalendar(root: HTMLElement): void {
  const buttons = [...root.querySelectorAll<HTMLButtonElement>('[data-rfr-calendar-day]')]
  const label = root.querySelector<HTMLElement>('[data-rfr-calendar-label]')
  const columns = [...root.querySelectorAll<HTMLElement>('[data-rfr-calendar-column]')]
  let api = readCalendar(root)
  /** The day the focus is on, or was on last. */
  let focused: Date | undefined

  const dayOf = (event: Event) => {
    const button = (event.target as Element).closest<HTMLButtonElement>('[data-rfr-calendar-day]')
    return button ? api.days[buttons.indexOf(button)] : undefined
  }

  /** Whether the days are only to be looked at; they are no buttons then. */
  const isStill = root.dataset.rfrCalendarMode === 'none'

  const markTabStop = () => {
    if (isStill) return
    const tabStop = api.getTabStop(focused)
    buttons.forEach((button, i) => {
      button.tabIndex = api.days[i].date === tabStop ? 0 : -1
    })
  }

  // The buttons stay and only change their day, so the focus is not lost.
  const render = () => {
    api = readCalendar(root)
    // The label is read out when its text is set, so not without a change.
    if (label && label.textContent !== api.title) label.textContent = api.title
    columns.forEach((column, i) => {
      column.textContent = api.columns[i].shortName
      column.setAttribute('aria-label', api.columns[i].name)
    })
    buttons.forEach((button, i) => {
      const day = api.days[i]
      button.className = dayVariants({ state: getDayState(day) })
      button.hidden = day.isOutsideMonth && root.dataset.rfrCalendarHideOutsideDays !== undefined
      if (button.parentElement?.matches('[role="none"]')) {
        button.parentElement.className = dayCellVariants({ band: button.hidden ? 'none' : api.getDayBand(day) })
      }
      button.disabled = day.isDisabled
      button.dataset.date = day.date.toISOString()
      button.toggleAttribute('data-current-month', day.isCurrentMonth)
      button.textContent = String(day.date.getDate())
      for (const name of ['aria-selected', 'aria-disabled', 'aria-current', 'aria-label'] as const) {
        const value = api.getDayAriaProps(day)[name]
        if (value === undefined) button.removeAttribute(name)
        else button.setAttribute(name, String(value))
      }
    })
    markTabStop()
  }

  root.querySelector('[data-rfr-calendar-prev]')?.addEventListener('click', () => {
    api.prevMonth()
    render()
  })
  root.querySelector('[data-rfr-calendar-next]')?.addEventListener('click', () => {
    api.nextMonth()
    render()
  })

  const grid = root.querySelector<HTMLElement>('[data-rfr-calendar-grid]')
  grid?.addEventListener('click', (event) => {
    const day = dayOf(event)
    if (!day || day.isDisabled || isStill) return
    focused = day.date
    api.select(day.date)
    render()
    const { selectedDate, selectedDates, selectedRange } = api.state
    const mode = root.dataset.rfrCalendarMode
    const date = mode === 'multiple' || mode === 'range' ? day.date : selectedDate
    root.dispatchEvent(
      new CustomEvent(CALENDAR_SELECT_EVENT, {
        detail: {
          date,
          iso: date?.toISOString(),
          ...(mode === 'multiple' && { dates: selectedDates }),
          ...(mode === 'range' && { range: selectedRange }),
        },
        bubbles: true,
      }),
    )
  })
  grid?.addEventListener('focusin', (event) => {
    focused = dayOf(event)?.date ?? focused
    markTabStop()
  })
  grid?.addEventListener('keydown', (event) => {
    if (event.altKey) return
    const day = dayOf(event)
    const next =
      day &&
      api.getDayForKey(day.date, event.key, {
        shiftKey: event.shiftKey,
        ctrlKey: event.ctrlKey || event.metaKey,
        rtl: getComputedStyle(grid).direction === 'rtl',
      })
    if (!next) return
    event.preventDefault()
    const { currentMonth } = api.state
    if (next.getMonth() !== currentMonth.getMonth() || next.getFullYear() !== currentMonth.getFullYear()) {
      root.dataset.rfrCalendarYear = String(next.getFullYear())
      root.dataset.rfrCalendarMonth = String(next.getMonth())
      render()
    }
    buttons[api.days.findIndex(({ date }) => date.getTime() === next.getTime())]?.focus()
  })

  root.addEventListener(CALENDAR_REFRESH_EVENT, () => {
    focused = undefined
    render()
  })

  // The server may be in another time zone, where a day starts at another time.
  render()
}

/** Set up every calendar below `parent` that is not set up yet. */
export function initCalendars(parent: ParentNode = document): void {
  for (const root of parent.querySelectorAll<HTMLElement>(`[data-rfr-calendar]:not([${INIT}])`)) {
    root.setAttribute(INIT, '')
    setUpCalendar(root)
  }
}
