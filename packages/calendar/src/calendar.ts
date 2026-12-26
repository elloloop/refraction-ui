import type { AccessibilityProps } from '@refraction-ui/shared'
import { generateId, Keys } from '@refraction-ui/shared'

export interface CalendarProps {
  /** Selected date (controlled) */
  value?: Date
  /** Default selected date (uncontrolled) */
  defaultValue?: Date
  /** Callback when a date is selected */
  onSelect?: (date: Date) => void
  /** Displayed month (controlled) */
  month?: Date
  /** Callback when the displayed month changes */
  onMonthChange?: (month: Date) => void
  /** Minimum selectable date */
  minDate?: Date
  /** Maximum selectable date */
  maxDate?: Date
  /** Specific dates to disable */
  disabledDates?: Date[]
  /** Reference "today" for isToday/aria-current. Default: ambient `new Date()` — inject to avoid SSR/CSR hydration mismatch. */
  today?: Date
  /** BCP 47 language of the names of months and days. Default `en-US`. */
  locale?: string
  /** First column, numbered as `getDay()` does: 0 is Sunday. Default 0; `resolveWeekStart(locale)` gives the one of a region. */
  weekStartsOn?: CalendarWeekday
  /** Prefix for generated ids; an adapter passes a stable one for hydration. */
  idPrefix?: string
}

/** A day of the week as `Date.prototype.getDay()` numbers it: 0 is Sunday. */
export type CalendarWeekday = 0 | 1 | 2 | 3 | 4 | 5 | 6

/** A column of the calendar. */
export interface CalendarColumn {
  /** The whole name, for screen readers */
  name: string
  /** The name as shown above the column */
  shortName: string
}

/** Names of the arrows, for translation. */
export interface CalendarLabels {
  previousMonth: string
  nextMonth: string
}

export const DEFAULT_CALENDAR_LABELS: Readonly<CalendarLabels> = Object.freeze({
  previousMonth: 'Previous month',
  nextMonth: 'Next month',
})

export interface CalendarDay {
  /** The date this cell represents */
  date: Date
  /** Whether the date is today */
  isToday: boolean
  /** Whether the date is currently selected */
  isSelected: boolean
  /** Whether the date belongs to the currently displayed month */
  isCurrentMonth: boolean
  /** Whether the date is disabled */
  isDisabled: boolean
}

/** How a day looks: the first of these that is true of it. */
export type CalendarDayState = 'selected' | 'today' | 'disabled' | 'outside' | 'default'

export interface CalendarKeyOptions {
  /** Whether Shift is held: Page Up and Page Down then move by a year */
  shiftKey?: boolean
  /** Whether the page runs from right to left: the left and right arrows change places */
  rtl?: boolean
}

export interface CalendarState {
  /** The currently displayed month */
  currentMonth: Date
  /** The currently selected date, if any */
  selectedDate: Date | undefined
}

export interface CalendarAPI {
  /** Current calendar state */
  state: CalendarState
  /** Array of day objects for the current month grid (always 42: 6 weeks x 7 days) */
  days: CalendarDay[]
  /** The displayed month and its year, in words */
  title: string
  /** The seven columns, from the first day of the week */
  columns: CalendarColumn[]
  /** Navigate to the previous month */
  prevMonth(): void
  /** Navigate to the next month */
  nextMonth(): void
  /** Select a date */
  select(date: Date): void
  /**
   * The one day that the Tab key stops at: `focused`, the selected day, today or
   * the first day of the displayed month that can be chosen, in this order.
   */
  getTabStop(focused?: Date): Date | undefined
  /**
   * The day that a key moves the focus to from `date`: the arrows by a day or a
   * week, Home and End to the ends of the week, Page Up and Page Down by a
   * month, with Shift by a year. Disabled days are skipped, and it is `date`
   * where no day is left. Undefined for every other key.
   */
  getDayForKey(date: Date, key: string, options?: CalendarKeyOptions): Date | undefined
  /** ARIA attributes for the calendar grid */
  ariaProps: Partial<AccessibilityProps> & Record<string, string | number | boolean>
  /** Get ARIA attributes for a specific day cell */
  getDayAriaProps(day: CalendarDay): Partial<AccessibilityProps> & Record<string, string | number | boolean>
  /** Generated IDs */
  ids: {
    grid: string
    label: string
  }
}

/** Check if two dates represent the same calendar day */
function isSameDay(a: Date, b: Date): boolean {
  return (
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate()
  )
}

/** Get the first day of a month */
function startOfMonth(date: Date): Date {
  return new Date(date.getFullYear(), date.getMonth(), 1)
}

/** The day `days` after a date, by number: a day of a clock change is not 24 hours long */
function addDays(date: Date, days: number): Date {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days)
}

/** How a day looks */
export function getDayState(day: CalendarDay): CalendarDayState {
  if (day.isDisabled) return 'disabled'
  if (day.isSelected) return 'selected'
  if (!day.isCurrentMonth) return 'outside'
  if (day.isToday) return 'today'
  return 'default'
}

const DEFAULT_LOCALE = 'en-US'

/** The days are those of the Gregorian calendar in every language, and so are their names. */
const GREGORIAN = { calendar: 'gregory', numberingSystem: 'latn' }

/** The longest name that fits over a column of days. */
const SHORT_NAME_LENGTH = 4

// Where a week does not start on Monday, for browsers that cannot tell (CLDR `weekData`).
const SUNDAY_REGIONS =
  'AG AS BD BR BS BT BU BW BZ CA CO DM DO ET GT GU HK HN ID IL IN IS JM JP KE KH KR LA MH MM MO MT MX MZ NI NP PA PE PH PK PR PT PY RH SA SG SV TH TT TW UM US VE VI WS YD YE ZA ZW'
const SATURDAY_REGIONS = 'AF BH DJ DZ EG IQ IR JO KW LY OM QA SD SY'

interface LocaleWithWeek extends Intl.Locale {
  getWeekInfo?(): { firstDay: number }
  weekInfo?: { firstDay: number }
}

/** The day a week starts on where `locale` is spoken; without one, where the reader is. */
export function resolveWeekStart(locale?: string): CalendarWeekday {
  const place: LocaleWithWeek = new Intl.Locale(locale ?? new Intl.DateTimeFormat().resolvedOptions().locale)
  const info = place.getWeekInfo?.() ?? place.weekInfo
  if (info) return (info.firstDay % 7) as CalendarWeekday
  const region = place.maximize().region ?? '001'
  if (region === 'MV') return 5
  if (SATURDAY_REGIONS.includes(region)) return 6
  return SUNDAY_REGIONS.includes(region) ? 0 : 1
}

/** The names of the seven columns. */
function buildColumns(locale: string, weekStartsOn: number): CalendarColumn[] {
  const [long, short, narrow] = (['long', 'short', 'narrow'] as const).map(
    (weekday) => new Intl.DateTimeFormat(locale, { weekday, ...GREGORIAN }),
  )
  const isEnglish = locale.toLowerCase().split('-')[0] === 'en'
  return Array.from({ length: 7 }, (_, column) => {
    // 1 January 2023 was a Sunday.
    const day = new Date(2023, 0, 1 + weekStartsOn + column)
    const name = long.format(day)
    const abbreviation = short.format(day).replace(/\.$/, '')
    const fitting = abbreviation.length <= SHORT_NAME_LENGTH ? abbreviation : narrow.format(day)
    return { name, shortName: isEnglish ? name.slice(0, 2) : fitting }
  })
}

export function createCalendar(props: CalendarProps = {}): CalendarAPI {
  const {
    value: controlledValue,
    defaultValue,
    onSelect,
    month: controlledMonth,
    onMonthChange,
    minDate,
    maxDate,
    disabledDates = [],
    today: injectedToday,
    locale = DEFAULT_LOCALE,
    weekStartsOn = 0,
  } = props

  // Injection boundary: ambient "today" is the default; inject `today` so SSR and client agree.
  const today = injectedToday ?? new Date()

  // Determine selected date
  const selectedDate = controlledValue ?? defaultValue

  // Determine current displayed month
  const currentMonth = controlledMonth
    ? startOfMonth(controlledMonth)
    : selectedDate
      ? startOfMonth(selectedDate)
      : startOfMonth(today)

  const gridId = props.idPrefix ? `${props.idPrefix}-grid` : generateId('rfr-calendar')
  const labelId = props.idPrefix ? `${props.idPrefix}-label` : generateId('rfr-calendar-label')

  const dayName = new Intl.DateTimeFormat(locale, { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric', ...GREGORIAN })
  const title = new Intl.DateTimeFormat(locale, { year: 'numeric', month: 'long', ...GREGORIAN }).format(currentMonth)

  /** How many days `date` is after the start of its week */
  function columnOf(date: Date): number {
    return (date.getDay() - weekStartsOn + 7) % 7
  }

  function isDateDisabled(date: Date): boolean {
    if (minDate && date < startOfDay(minDate)) return true
    if (maxDate && date > endOfDay(maxDate)) return true
    return disabledDates.some((d) => isSameDay(d, date))
  }

  function startOfDay(date: Date): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate())
  }

  function endOfDay(date: Date): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 23, 59, 59, 999)
  }

  /** Build the 42-cell grid for the current month view */
  function buildDays(): CalendarDay[] {
    const year = currentMonth.getFullYear()
    const month = currentMonth.getMonth()

    // Start from the first day of the week that the month starts in
    const gridStart = new Date(year, month, 1 - columnOf(new Date(year, month, 1)))

    const days: CalendarDay[] = []
    for (let i = 0; i < 42; i++) {
      const date = new Date(
        gridStart.getFullYear(),
        gridStart.getMonth(),
        gridStart.getDate() + i,
      )
      days.push({
        date,
        isToday: isSameDay(date, today),
        isSelected: selectedDate ? isSameDay(date, selectedDate) : false,
        isCurrentMonth: date.getMonth() === month,
        isDisabled: isDateDisabled(date),
      })
    }
    return days
  }

  function prevMonth(): void {
    const prev = new Date(currentMonth.getFullYear(), currentMonth.getMonth() - 1, 1)
    onMonthChange?.(prev)
  }

  function nextMonth(): void {
    const next = new Date(currentMonth.getFullYear(), currentMonth.getMonth() + 1, 1)
    onMonthChange?.(next)
  }

  function select(date: Date): void {
    if (!isDateDisabled(date)) {
      onSelect?.(date)
    }
  }

  const days = buildDays()

  function getTabStop(focused?: Date): Date | undefined {
    const open = days.filter((day) => !day.isDisabled)
    const inMonth = open.filter((day) => day.isCurrentMonth)
    const stop =
      inMonth.find((day) => focused && isSameDay(day.date, focused)) ??
      inMonth.find((day) => day.isSelected) ??
      inMonth.find((day) => day.isToday) ??
      inMonth[0] ??
      open[0]
    return stop?.date
  }

  /** The next enabled day in steps of `step` days, or `date` when there is none */
  function nextDay(date: Date, step: number): Date {
    // Within the range only a disabled date can be in the way, so no more steps than those.
    for (let i = 1; i <= disabledDates.length + 1; i++) {
      const next = addDays(date, i * step)
      if (!isDateDisabled(next)) return next
    }
    return date
  }

  /** The enabled day nearest to the same day `months` later, or `date` when that month has none */
  function sameDayIn(date: Date, months: number): Date {
    const year = date.getFullYear()
    const month = date.getMonth() + months
    const last = new Date(year, month + 1, 0).getDate()
    const wanted = Math.min(date.getDate(), last)
    for (let off = 0; off < last; off++) {
      for (const day of [wanted - off, wanted + off]) {
        const there = new Date(year, month, day)
        if (day >= 1 && day <= last && !isDateDisabled(there)) return there
      }
    }
    return date
  }

  /** The first enabled day from an end of the week of `date` towards it */
  function endOfWeek(date: Date, end: 0 | 6): Date {
    const step = end === 0 ? 1 : -1
    let day = addDays(date, end - columnOf(date))
    while (!isSameDay(day, date) && isDateDisabled(day)) day = addDays(day, step)
    return day
  }

  function getDayForKey(date: Date, key: string, { shiftKey = false, rtl = false }: CalendarKeyOptions = {}): Date | undefined {
    const forward = rtl ? -1 : 1
    const months = shiftKey ? 12 : 1
    switch (key) {
      case Keys.ArrowLeft:
        return nextDay(date, -forward)
      case Keys.ArrowRight:
        return nextDay(date, forward)
      case Keys.ArrowUp:
        return nextDay(date, -7)
      case Keys.ArrowDown:
        return nextDay(date, 7)
      case Keys.Home:
        return endOfWeek(date, 0)
      case Keys.End:
        return endOfWeek(date, 6)
      case Keys.PageUp:
        return sameDayIn(date, -months)
      case Keys.PageDown:
        return sameDayIn(date, months)
      default:
        return undefined
    }
  }

  const ariaProps: Partial<AccessibilityProps> & Record<string, string | number | boolean> = {
    role: 'grid',
    'aria-labelledby': labelId,
    id: gridId,
  }

  function getDayAriaProps(day: CalendarDay): Partial<AccessibilityProps> & Record<string, string | number | boolean> {
    return {
      role: 'gridcell',
      'aria-selected': day.isSelected,
      'aria-disabled': day.isDisabled,
      // Key absent (not undefined) when not today — the ARIA record type excludes undefined.
      ...(day.isToday ? { 'aria-current': 'date' as const } : {}),
      'aria-label': dayName.format(day.date),
    }
  }

  return {
    state: {
      currentMonth,
      selectedDate,
    },
    days,
    title,
    columns: buildColumns(locale, weekStartsOn),
    prevMonth,
    nextMonth,
    select,
    getTabStop,
    getDayForKey,
    ariaProps,
    getDayAriaProps,
    ids: {
      grid: gridId,
      label: labelId,
    },
  }
}
