import type { AccessibilityProps } from '@refraction-ui/shared'
import { generateId, Keys } from '@refraction-ui/shared'

/** How many days a person can choose. */
export type CalendarSelectionMode = 'none' | 'single' | 'multiple' | 'range'

/** The first and the last day of a range, both in it. */
export interface CalendarRange {
  start: Date
  end: Date
}

export interface CalendarProps {
  /** How many days can be chosen: one by default, none, several, or a range. */
  selectionMode?: CalendarSelectionMode
  /** The chosen day (controlled) */
  selectedDate?: Date
  /** The day chosen at first (uncontrolled) */
  defaultSelectedDate?: Date
  /** Called with the day that was chosen, and with nothing when it is pressed again and cleared */
  onDateSelected?: (date: Date | undefined) => void
  /** Whether a press on the chosen day clears it. Default true; false for a day that must not be missing. */
  allowDeselect?: boolean
  /** The chosen days where `selectionMode` is `multiple` (controlled) */
  selectedDates?: Date[]
  /** The days chosen at first where `selectionMode` is `multiple` (uncontrolled) */
  defaultSelectedDates?: Date[]
  /** Called with all chosen days, in the order they were chosen in */
  onDatesSelected?: (dates: Date[]) => void
  /** The chosen range where `selectionMode` is `range` (controlled) */
  selectedRange?: CalendarRange
  /** The range chosen at first where `selectionMode` is `range` (uncontrolled) */
  defaultSelectedRange?: CalendarRange
  /** Called with the first day as both ends, and then with the whole range */
  onRangeSelected?: (range: CalendarRange) => void
  /** @deprecated Use `selectedDate`. */
  value?: Date
  /** @deprecated Use `defaultSelectedDate`. */
  defaultValue?: Date
  /** @deprecated Use `onDateSelected`, which is also called when the day is cleared. With this alone a day is never cleared. */
  onSelect?: (date: Date) => void
  /** Displayed month (controlled) */
  month?: Date
  /** The month displayed at first (uncontrolled). Without it that of the chosen day, or of today. */
  defaultMonth?: Date
  /** Callback when the displayed month changes */
  onMonthChange?: (month: Date) => void
  /** Whether the days of the months before and after fill the first and the last weeks. Default true. */
  showOutsideDays?: boolean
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
  /** The first day of a range whose last day is still to come; an adapter keeps it. */
  rangeStart?: Date
  /** Called when a range is begun, with its first day, and when it is complete, with nothing */
  onRangeStartChange?: (start: Date | undefined) => void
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
  /** Whether the date belongs to the month before or after */
  isOutsideMonth: boolean
  /** Whether the date is disabled */
  isDisabled: boolean
  /** Whether a range starts here */
  isRangeStart: boolean
  /** Whether a range ends here */
  isRangeEnd: boolean
  /** Whether the date is between both ends of a range */
  isRangeMiddle: boolean
}

/** How a day looks: the first of these that is true of it. */
export type CalendarDayState = 'selected' | 'range' | 'today' | 'disabled' | 'outside' | 'default'

/** Where the band behind a range runs in a day's cell: not at all, from its middle, through it, or up to its middle. */
export type CalendarDayBand = 'none' | 'start' | 'middle' | 'end'

export interface CalendarKeyOptions {
  /** Whether Shift is held: Page Up and Page Down then move by a year */
  shiftKey?: boolean
  /** Whether Control or Command is held: Home and End then go to the ends of the month */
  ctrlKey?: boolean
  /** Whether the page runs from right to left: the left and right arrows change places */
  rtl?: boolean
}

export interface CalendarState {
  /** The currently displayed month */
  currentMonth: Date
  /** The currently selected date, if any */
  selectedDate: Date | undefined
  /** The selected dates where several can be chosen */
  selectedDates: Date[]
  /** The selected range where one can be chosen. While it is begun its first day is both ends. */
  selectedRange: CalendarRange | undefined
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
  /** What a press on a date does: selects it, or clears it, or begins or ends a range */
  select(date: Date): void
  /**
   * The one day that the Tab key stops at: `focused`, the selected day, today or
   * the first day of the displayed month that can be chosen, in this order.
   */
  getTabStop(focused?: Date): Date | undefined
  /**
   * The day that a key moves the focus to from `date`: the arrows by a day or a
   * week, Home and End to the ends of the week, with Control of the month, Page
   * Up and Page Down by a month, with Shift by a year. Disabled days are
   * skipped, and it is `date` where no day is left. Undefined for every other key.
   */
  getDayForKey(date: Date, key: string, options?: CalendarKeyOptions): Date | undefined
  /** ARIA attributes for the calendar grid */
  ariaProps: Partial<AccessibilityProps> & Record<string, string | number | boolean>
  /** Where the band behind a range runs in the cell of a day */
  getDayBand(day: CalendarDay): CalendarDayBand
  /** Get ARIA attributes for a specific day cell */
  getDayAriaProps(day: CalendarDay): Partial<AccessibilityProps> & Record<string, string | number | boolean>
  /** Generated IDs */
  ids: {
    grid: string
    label: string
  }
}

/** Check if two dates represent the same calendar day */
function isSameDay(a: Date, b: Date | undefined): boolean {
  return (
    b !== undefined &&
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate()
  )
}

function startOfDay(date: Date): Date {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate())
}

/** Get the first day of a month */
function startOfMonth(date: Date): Date {
  return new Date(date.getFullYear(), date.getMonth(), 1)
}

/** The day `days` after a date, by number: a day of a clock change is not 24 hours long */
function addDays(date: Date, days: number): Date {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days)
}

/** What `getDayState` reads of a day. */
type CalendarDayLook = Pick<CalendarDay, 'isDisabled' | 'isSelected' | 'isCurrentMonth' | 'isToday'> &
  Partial<Pick<CalendarDay, 'isRangeMiddle'>>

/** How a day looks */
export function getDayState(day: CalendarDayLook): CalendarDayState {
  if (day.isDisabled) return 'disabled'
  if (day.isRangeMiddle) return 'range'
  if (day.isSelected) return 'selected'
  if (day.isToday) return 'today'
  if (!day.isCurrentMonth) return 'outside'
  return 'default'
}

/**
 * Whether a press on the chosen day clears it. A caller that only has the older
 * `onSelect` cannot be told that the day is gone, so there it stays.
 */
export function clearsChosenDay({
  allowDeselect,
  onSelect,
  onDateSelected,
}: Pick<CalendarProps, 'allowDeselect' | 'onSelect' | 'onDateSelected'>): boolean {
  return allowDeselect ?? (onDateSelected !== undefined || onSelect === undefined)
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
    selectionMode = 'single',
    value,
    defaultValue,
    onSelect,
    selectedDate: givenDate = value,
    defaultSelectedDate = defaultValue,
    onDateSelected,
    selectedDates: givenDates,
    defaultSelectedDates = [],
    onDatesSelected,
    selectedRange: givenRange,
    defaultSelectedRange,
    onRangeSelected,
    rangeStart,
    onRangeStartChange,
    month: controlledMonth,
    defaultMonth,
    onMonthChange,
    showOutsideDays = true,
    minDate,
    maxDate,
    disabledDates = [],
    today: injectedToday,
    locale = DEFAULT_LOCALE,
    weekStartsOn = 0,
  } = props

  // Injection boundary: ambient "today" is the default; inject `today` so SSR and client agree.
  const today = injectedToday ?? new Date()

  // What is chosen, in the mode that there is
  const selectedDate = selectionMode === 'single' ? (givenDate ?? defaultSelectedDate) : undefined
  const selectedDates = selectionMode === 'multiple' ? (givenDates ?? defaultSelectedDates) : []
  const selectedRange =
    selectionMode !== 'range'
      ? undefined
      : rangeStart
        ? { start: rangeStart, end: rangeStart }
        : (givenRange ?? defaultSelectedRange)

  // Determine current displayed month
  const currentMonth = startOfMonth(
    controlledMonth ?? defaultMonth ?? selectedDate ?? selectedDates[0] ?? selectedRange?.start ?? today,
  )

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

  function endOfDay(date: Date): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 23, 59, 59, 999)
  }

  /** Where a date is in the chosen range */
  function rangeInfo(date: Date): Pick<CalendarDay, 'isRangeStart' | 'isRangeEnd' | 'isRangeMiddle'> {
    const isRangeStart = isSameDay(date, selectedRange?.start)
    // A range that is only begun has no last day yet.
    const isRangeEnd = !rangeStart && isSameDay(date, selectedRange?.end)
    const isRangeMiddle =
      selectedRange !== undefined &&
      !isRangeStart &&
      !isRangeEnd &&
      date > startOfDay(selectedRange.start) &&
      date < startOfDay(selectedRange.end)
    return { isRangeStart, isRangeEnd, isRangeMiddle }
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
      const range = rangeInfo(date)
      const isCurrentMonth = date.getMonth() === month
      days.push({
        date,
        isToday: isSameDay(date, today),
        isSelected:
          isSameDay(date, selectedDate) ||
          selectedDates.some((selected) => isSameDay(date, selected)) ||
          range.isRangeStart ||
          range.isRangeEnd ||
          range.isRangeMiddle,
        isCurrentMonth,
        isOutsideMonth: !isCurrentMonth,
        isDisabled: isDateDisabled(date),
        ...range,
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

  function selectInRange(date: Date): void {
    if (rangeStart && startOfDay(date) >= startOfDay(rangeStart)) {
      onRangeStartChange?.(undefined)
      onRangeSelected?.({ start: rangeStart, end: date })
    } else {
      // The first day, or one before it, which is then the first.
      onRangeStartChange?.(date)
      onRangeSelected?.({ start: date, end: date })
    }
  }

  function select(date: Date): void {
    if (isDateDisabled(date)) return
    switch (selectionMode) {
      case 'none':
        return
      case 'single':
        if (clearsChosenDay(props) && isSameDay(date, selectedDate)) {
          onDateSelected?.(undefined)
        } else {
          onSelect?.(date)
          onDateSelected?.(date)
        }
        return
      case 'multiple': {
        const others = selectedDates.filter((selected) => !isSameDay(date, selected))
        onDatesSelected?.(others.length < selectedDates.length ? others : [...selectedDates, date])
        return
      }
      case 'range':
        selectInRange(date)
    }
  }

  const days = buildDays()

  function getTabStop(focused?: Date): Date | undefined {
    if (selectionMode === 'none') return undefined
    const open = days.filter((day) => !day.isDisabled && (showOutsideDays || day.isCurrentMonth))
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

  /** The enabled day of the month `months` later that is nearest to its day `number`, or `date` when that month has none */
  function dayIn(date: Date, months: number, number = date.getDate()): Date {
    const year = date.getFullYear()
    const month = date.getMonth() + months
    const last = new Date(year, month + 1, 0).getDate()
    const wanted = Math.min(number, last)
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

  function getDayForKey(
    date: Date,
    key: string,
    { shiftKey = false, ctrlKey = false, rtl = false }: CalendarKeyOptions = {},
  ): Date | undefined {
    const forward = rtl ? -1 : 1
    const months = shiftKey ? 12 : 1
    if (ctrlKey && key !== Keys.Home && key !== Keys.End) return undefined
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
        return ctrlKey ? dayIn(date, 0, 1) : endOfWeek(date, 0)
      case Keys.End:
        return ctrlKey ? dayIn(date, 0, 31) : endOfWeek(date, 6)
      case Keys.PageUp:
        return dayIn(date, -months)
      case Keys.PageDown:
        return dayIn(date, months)
      default:
        return undefined
    }
  }

  const ariaProps: Partial<AccessibilityProps> & Record<string, string | number | boolean> = {
    role: 'grid',
    'aria-labelledby': labelId,
    id: gridId,
    ...(selectionMode === 'multiple' || selectionMode === 'range' ? { 'aria-multiselectable': true } : {}),
  }

  function getDayBand({ isRangeStart, isRangeEnd, isRangeMiddle }: CalendarDay): CalendarDayBand {
    if (isRangeMiddle) return 'middle'
    // One day alone has nothing to join.
    if (isRangeStart === isRangeEnd || rangeStart) return 'none'
    return isRangeStart ? 'start' : 'end'
  }

  function getDayAriaProps(day: CalendarDay): Partial<AccessibilityProps> & Record<string, string | number | boolean> {
    return {
      role: 'gridcell',
      ...(selectionMode === 'none' ? {} : { 'aria-selected': day.isSelected }),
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
      selectedDates,
      selectedRange,
    },
    days,
    title,
    columns: buildColumns(locale, weekStartsOn),
    prevMonth,
    nextMonth,
    select,
    getTabStop,
    getDayForKey,
    getDayBand,
    ariaProps,
    getDayAriaProps,
    ids: {
      grid: gridId,
      label: labelId,
    },
  }
}
