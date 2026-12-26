import * as React from 'react'
import {
  createCalendar,
  clearsChosenDay,
  getDayState,
  calendarVariants,
  dayVariants,
  dayCellVariants,
  calendarCustomDayStyles,
  calendarMarkersStyles,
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
  type CalendarRange,
} from '@refraction-ui/calendar'
import { cn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Calendar
// ---------------------------------------------------------------------------

export interface CalendarProps extends Omit<CoreCalendarProps, 'rangeStart' | 'onRangeStartChange'> {
  className?: string
  children?: React.ReactNode
  /** Names of the two arrows. Default: "Previous month" and "Next month". */
  labels?: Partial<CalendarLabels>
  /**
   * Draws the place of a day, a square as wide as its column. It can still be
   * chosen; where it has a button or a link of its own, set `selectionMode` to
   * `none`.
   */
  renderDay?: (day: CalendarDay) => React.ReactNode
  /** The markers under the number of a day, such as a dot for each event */
  renderEventMarkers?: (date: Date) => React.ReactNode
}

/** What is chosen: as given, or as chosen here where nothing is given. */
function useChosen<T>(given: T | undefined, initial: T | undefined) {
  const [own, setOwn] = React.useState<T | undefined>(initial)
  // What was given and is then taken away leaves nothing behind.
  const isGiven = given !== undefined
  React.useEffect(() => {
    if (isGiven) setOwn(undefined)
  }, [isGiven])
  return [given ?? own, setOwn] as const
}

const isSameRange = (a: CalendarRange, b: CalendarRange) =>
  a.start.toDateString() === b.start.toDateString() && a.end.toDateString() === b.end.toDateString()

/**
 * Calendar -- one month of days to look at or to choose from: one, several or a
 * range.
 *
 * The days are one stop for the Tab key. The arrow keys, Home, End, Page Up and
 * Page Down move between them, on into other months, and skip disabled days.
 */
export const Calendar = React.forwardRef<HTMLDivElement, CalendarProps>(
  function Calendar(
    {
      className,
      selectionMode = 'single',
      value,
      defaultValue,
      onSelect,
      selectedDate = value,
      defaultSelectedDate = defaultValue,
      onDateSelected,
      allowDeselect,
      selectedDates,
      defaultSelectedDates,
      onDatesSelected,
      selectedRange,
      defaultSelectedRange,
      onRangeSelected,
      month,
      defaultMonth,
      onMonthChange,
      showOutsideDays = true,
      minDate,
      maxDate,
      disabledDates,
      today,
      locale,
      weekStartsOn,
      labels,
      renderDay,
      renderEventMarkers,
    }: CalendarProps,
    ref,
  ) {
  const [chosenDate, setChosenDate] = useChosen(selectedDate, defaultSelectedDate)
  const [chosenDates, setChosenDates] = useChosen(selectedDates, defaultSelectedDates)
  const [chosenRange, setChosenRange] = useChosen(selectedRange, defaultSelectedRange)

  /** The first day of a range that has no last day yet. */
  const [rangeStart, setRangeStart] = React.useState<Date>()
  // Another range from outside ends the one that was begun.
  React.useEffect(() => {
    setRangeStart((start) =>
      start && selectedRange && isSameRange(selectedRange, { start, end: start }) ? start : undefined,
    )
  }, [selectedRange?.start.getTime(), selectedRange?.end.getTime()])

  const [uncontrolledMonth, setUncontrolledMonth] = React.useState<Date>(
    () => month ?? defaultMonth ?? chosenDate ?? chosenDates?.[0] ?? chosenRange?.start ?? today ?? new Date(),
  )
  const isMonthControlled = month !== undefined

  /** The day the focus is on, or was on last. */
  const [focusedDate, setFocusedDate] = React.useState<Date>()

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
    selectionMode,
    selectedDate: chosenDate,
    allowDeselect: clearsChosenDay({ allowDeselect, onSelect, onDateSelected }),
    onDateSelected: (date) => {
      if (selectedDate === undefined) setChosenDate(date)
      if (date) onSelect?.(date)
      onDateSelected?.(date)
    },
    selectedDates: chosenDates,
    onDatesSelected: (dates) => {
      if (selectedDates === undefined) setChosenDates(dates)
      onDatesSelected?.(dates)
    },
    selectedRange: chosenRange,
    onRangeSelected: (range) => {
      if (selectedRange === undefined) setChosenRange(range)
      onRangeSelected?.(range)
    },
    rangeStart,
    onRangeStartChange: setRangeStart,
    month: month ?? uncontrolledMonth,
    onMonthChange: handleMonthChange,
    showOutsideDays,
    minDate,
    maxDate,
    disabledDates,
    today,
    locale,
    weekStartsOn,
  })

  const focusInDays = React.useRef(false)
  const dayRefs = React.useRef<(HTMLButtonElement | null)[]>([])
  const tabStop = api.getTabStop(focusedDate)
  const shownMonth = api.state.currentMonth.getTime()
  const focusedIndex = api.days.findIndex((day) => day.date.getTime() === focusedDate?.getTime())

  // The focus goes with its day, which another month shows in another place.
  React.useEffect(() => {
    if (focusInDays.current) dayRefs.current[focusedIndex]?.focus()
  }, [focusedIndex, shownMonth])

  const handleKeyDown = (event: React.KeyboardEvent<HTMLButtonElement>, { date }: CalendarDay) => {
    if (event.altKey) return
    const next = api.getDayForKey(date, event.key, {
      shiftKey: event.shiftKey,
      ctrlKey: event.ctrlKey || event.metaKey,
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

  const drawDay = (day: CalendarDay, index: number) => {
    if (day.isOutsideMonth && !showOutsideDays) {
      return <div key={index} role="gridcell" className={dayCellVariants()} />
    }
    const markers = renderDay ? undefined : renderEventMarkers?.(day.date)
    const shown = {
      className: renderDay ? calendarCustomDayStyles : dayVariants({ state: getDayState(day) }),
      children: renderDay ? (
        renderDay(day)
      ) : (
        <>
          {day.date.getDate()}
          {markers && <span className={calendarMarkersStyles}>{markers}</span>}
        </>
      ),
      ...api.getDayAriaProps(day),
    }
    return (
      <div key={index} role="none" className={dayCellVariants({ band: renderDay ? 'none' : api.getDayBand(day) })}>
        {selectionMode === 'none' ? (
          <div {...shown} />
        ) : (
          <button
            type="button"
            ref={(node) => {
              dayRefs.current[index] = node
            }}
            disabled={day.isDisabled}
            tabIndex={day.date === tabStop ? 0 : -1}
            onClick={() => {
              // A press does not focus a button in every browser.
              setFocusedDate(day.date)
              api.select(day.date)
            }}
            onKeyDown={(event) => handleKeyDown(event, day)}
            onFocus={() => {
              focusInDays.current = true
              setFocusedDate(day.date)
            }}
            {...shown}
          />
        )}
      </div>
    )
  }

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
        className: calendarWeeksStyles,
        role: 'rowgroup',
        onBlur: () => {
          focusInDays.current = false
        },
      },
      Array.from({ length: api.days.length / 7 }, (_, week) => (
        <div key={week} role="row" className={calendarGridStyles}>
          {api.days.slice(week * 7, week * 7 + 7).map((day, i) => drawDay(day, week * 7 + i))}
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
