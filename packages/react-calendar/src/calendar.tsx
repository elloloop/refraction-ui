import * as React from 'react'
import {
  createCalendar,
  getDayState,
  calendarVariants,
  dayVariants,
  calendarNavButtonStyles,
  calendarHeaderStyles,
  calendarTitleStyles,
  calendarGridStyles,
  calendarWeeksStyles,
  calendarWeekdayStyles,
  DEFAULT_CALENDAR_LABELS,
  type CalendarProps as CoreCalendarProps,
  type CalendarDay,
  type CalendarLabels,
} from '@refraction-ui/calendar'
import { cn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Calendar
// ---------------------------------------------------------------------------

export interface CalendarProps extends CoreCalendarProps {
  className?: string
  children?: React.ReactNode
  /** Names of the two arrows. Default: "Previous month" and "Next month". */
  labels?: Partial<CalendarLabels>
}

/**
 * Calendar -- one month of days to choose from.
 *
 * The days are one stop for the Tab key. The arrow keys, Home, End, Page Up and
 * Page Down move between them, on into other months, and skip disabled days.
 */
export const Calendar = React.forwardRef<HTMLDivElement, CalendarProps>(
  function Calendar(
    { className, value, defaultValue, onSelect, month, onMonthChange, minDate, maxDate, disabledDates, today, locale, weekStartsOn, labels }: CalendarProps,
    ref,
  ) {
  const [uncontrolledValue, setUncontrolledValue] = React.useState<Date | undefined>(defaultValue)
  // A day that was given and is then taken away leaves none behind.
  React.useEffect(() => {
    if (value !== undefined) setUncontrolledValue(undefined)
  }, [value])
  const [uncontrolledMonth, setUncontrolledMonth] = React.useState<Date>(
    () => month ?? value ?? defaultValue ?? today ?? new Date(),
  )

  const isValueControlled = value !== undefined
  const isMonthControlled = month !== undefined

  const selectedValue = isValueControlled ? value : uncontrolledValue
  const displayMonth = isMonthControlled ? month : uncontrolledMonth

  /** The day the focus is on, or was on last. */
  const [focusedDate, setFocusedDate] = React.useState<Date>()

  const handleSelect = React.useCallback(
    (date: Date) => {
      // A press does not focus a button in every browser.
      setFocusedDate(date)
      if (!isValueControlled) {
        setUncontrolledValue(date)
      }
      onSelect?.(date)
    },
    [isValueControlled, onSelect],
  )

  const handleMonthChange = React.useCallback(
    (m: Date) => {
      if (!isMonthControlled) {
        setUncontrolledMonth(m)
      }
      onMonthChange?.(m)
    },
    [isMonthControlled, onMonthChange],
  )

  const idPrefix = `rfr-calendar-${React.useId()}`
  const api = createCalendar({
    idPrefix,
    value: selectedValue,
    month: displayMonth,
    onSelect: handleSelect,
    onMonthChange: handleMonthChange,
    minDate,
    maxDate,
    disabledDates,
    today,
    locale,
    weekStartsOn,
  })

  const focusInDays = React.useRef(false)
  const daysRef = React.useRef<HTMLDivElement>(null)
  const tabStop = api.getTabStop(focusedDate)
  const shownMonth = api.state.currentMonth.getTime()
  const focusedIndex = api.days.findIndex((day) => day.date.getTime() === focusedDate?.getTime())

  // The focus goes with its day, which another month shows in another place.
  React.useEffect(() => {
    if (focusInDays.current) daysRef.current?.querySelectorAll('button')[focusedIndex]?.focus()
  }, [focusedIndex, shownMonth])

  const handleKeyDown = (event: React.KeyboardEvent<HTMLButtonElement>, { date }: CalendarDay) => {
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const next = api.getDayForKey(date, event.key, {
      shiftKey: event.shiftKey,
      rtl: getComputedStyle(event.currentTarget).direction === 'rtl',
    })
    if (!next) return
    event.preventDefault()
    setFocusedDate(next)
    const { currentMonth } = api.state
    if (next.getMonth() !== currentMonth.getMonth() || next.getFullYear() !== currentMonth.getFullYear()) {
      handleMonthChange(new Date(next.getFullYear(), next.getMonth(), 1))
    }
  }

  const renderDay = (day: CalendarDay, index: number) => (
    <button
      key={index}
      type="button"
      className={dayVariants({ state: getDayState(day) })}
      disabled={day.isDisabled}
      tabIndex={day.date === tabStop ? 0 : -1}
      onClick={() => api.select(day.date)}
      onKeyDown={(event) => handleKeyDown(event, day)}
      onFocus={() => {
        focusInDays.current = true
        setFocusedDate(day.date)
      }}
      {...api.getDayAriaProps(day)}
    >
      {day.date.getDate()}
    </button>
  )

  return React.createElement(
    'div',
    {
      ref,
      className: cn(calendarVariants(), className),
      ...api.ariaProps,
    },
    // Header row: prev, month label, next
    React.createElement(CalendarHeader, {
      label: api.title,
      labelId: api.ids.label,
      onPrevMonth: api.prevMonth,
      onNextMonth: api.nextMonth,
      labels,
    }),
    // Day-of-week headers
    React.createElement(
      'div',
      {
        className: calendarGridStyles,
        role: 'row',
      },
      api.columns.map(({ name, shortName }) =>
        React.createElement(
          'div',
          {
            key: name,
            className: calendarWeekdayStyles,
            role: 'columnheader',
            'aria-label': name,
          },
          shortName,
        ),
      ),
    ),
    // Day grid
    React.createElement(
      'div',
      {
        ref: daysRef,
        className: calendarWeeksStyles,
        role: 'rowgroup',
        onBlur: () => {
          focusInDays.current = false
        },
      },
      Array.from({ length: api.days.length / 7 }, (_, week) => (
        <div key={week} role="row" className={calendarGridStyles}>
          {api.days.slice(week * 7, week * 7 + 7).map(renderDay)}
        </div>
      )),
    ),
  )
  },
)

// ---------------------------------------------------------------------------
// CalendarHeader
// ---------------------------------------------------------------------------

function Chevron({ d }: { d: string }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d={d} />
    </svg>
  )
}

export interface CalendarHeaderProps {
  label: string
  labelId: string
  onPrevMonth: () => void
  onNextMonth: () => void
  className?: string
  /** Names of the two arrows. Default: "Previous month" and "Next month". */
  labels?: Partial<CalendarLabels>
}

export const CalendarHeader = React.forwardRef<HTMLDivElement, CalendarHeaderProps>(
  function CalendarHeader({ label, labelId, onPrevMonth, onNextMonth, className, labels }, ref) {
  return React.createElement(
    'div',
    {
      ref,
      className: cn(calendarHeaderStyles, className),
    },
    React.createElement(
      'button',
      {
        type: 'button',
        'aria-label': labels?.previousMonth ?? DEFAULT_CALENDAR_LABELS.previousMonth,
        onClick: onPrevMonth,
        className: calendarNavButtonStyles,
      },
      React.createElement(Chevron, { d: 'm15 18-6-6 6-6' }),
    ),
    React.createElement(
      'div',
      {
        id: labelId,
        className: calendarTitleStyles,
        'aria-live': 'polite',
      },
      label,
    ),
    React.createElement(
      'button',
      {
        type: 'button',
        'aria-label': labels?.nextMonth ?? DEFAULT_CALENDAR_LABELS.nextMonth,
        onClick: onNextMonth,
        className: calendarNavButtonStyles,
      },
      React.createElement(Chevron, { d: 'm9 18 6-6-6-6' }),
    ),
  )
  },
)
