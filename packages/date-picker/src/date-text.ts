import {
  formatTime,
  parseTime,
  resolveHourCycle,
  stepTime,
  TIME_PICKER_DEFAULT_LOCALE,
  type TimePickerMeridiemLabels,
} from '@refraction-ui/time-picker'
import { formatDate, isDateOutOfRange, withTimeOf } from './date-picker.js'

/** Language of a field on the server, which cannot know the reader's. */
export const DATE_PICKER_DEFAULT_LOCALE = TIME_PICKER_DEFAULT_LOCALE

/** Why a typed entry was rejected. */
export type DatePickerInvalidReason = 'unparseable' | 'out-of-range'

export interface DateTextOptions {
  /** BCP 47 language: the order of day, month and year, the names of the months, the clock. Default `en-US`. */
  locale?: string
  /** Your own form of the date, such as `DD/MM/YYYY`, in place of the locale's. */
  format?: string
  /** Writes a date in place of `format`, such as "18 juin 2026": `format`, or else the locale, then only says how it is typed. */
  formatDate?: (date: Date) => string
  /** Whether a time follows the date. */
  showTime?: boolean
}

export interface DateTextContext {
  /** The reader's current date: the year of an entry that has none. */
  today: Date
  /** The date chosen now, whose time an entry without a time keeps. */
  value?: Date
  minDate?: Date
  maxDate?: Date
}

export type DateTextResult =
  | { status: 'empty' }
  | { status: 'valid'; date: Date }
  | { status: 'invalid'; reason: DatePickerInvalidReason }

export interface DateText {
  /** What an empty field shows: `DD/MM/YYYY`, in the letters of the language. */
  placeholder: string
  /** A date as the field shows it. */
  format(date: Date): string
  /** The date a person typed. Never a guess: what is not a real date is rejected. */
  parse(text: string, context: DateTextContext): DateTextResult
  /** Whether a text is all of `date`, as the field or a native one writes it: nothing more is to come. */
  isWhole(text: string, date: Date): boolean
  /** A date followed by what was typed for its time and is no time, so that the field shows what was rejected. */
  withTypedTime(date: Date, typed: string): string
  /** English words for a rejected entry. */
  invalidMessage(reason: DatePickerInvalidReason, context: DateTextContext): string
  /** The time of a date alone, for the field under the days. */
  time: {
    placeholder: string
    format(date: Date): string
    /** Whole minutes since midnight, or null when it is not a time. */
    parse(text: string): number | null
    /** The next or the previous quarter of an hour, from what the field says or else from the time of `value`. */
    step(text: string, direction: 1 | -1, value?: Date): number
  }
}

type Field = 'YYYY' | 'MM' | 'DD'

const LATIN = { calendar: 'gregory', numberingSystem: 'latn' }

/** The date of a locale in digits: `DD.MM.YYYY`. */
function localePattern(locale: string): string {
  const field: Partial<Record<string, Field>> = { year: 'YYYY', month: 'MM', day: 'DD' }
  return new Intl.DateTimeFormat(locale, { year: 'numeric', month: '2-digit', day: '2-digit', ...LATIN })
    .formatToParts(new Date(2000, 0, 1))
    .map(({ type, value }) => field[type] ?? value)
    .join('')
    // Marks for the direction of writing, and what follows the last number.
    .replace(/\p{Cf}/gu, '')
    .replace(/[^YMD]+$/, '')
}

/** The order of the three fields in a pattern. */
function fieldOrder(pattern: string): Field[] {
  const fields: Field[] = ['YYYY', 'MM', 'DD']
  return fields.filter((field) => pattern.includes(field)).sort((a, b) => pattern.indexOf(a) - pattern.indexOf(b))
}

/** The letters a language writes for day, month and year: TT.MM.JJJJ, jj/mm/aaaa. */
function localLetters(pattern: string, locale: string): string {
  const names = new Intl.DisplayNames(locale, { type: 'dateTimeField' })
  const letters = (['year', 'month', 'day'] as const).map((name) => names.of(name)?.[0] ?? '')
  // Elsewhere one letter is a whole word, or no sign for a field.
  if (!letters.every((letter) => /[\p{Script=Latin}\p{Script=Cyrillic}\p{Script=Greek}]/u.test(letter))) return pattern
  const [year, month, day] = letters.map((letter) => letter.toLocaleUpperCase(locale))
  return pattern.replace(/YYYY|MM|DD/g, (field) => (field === 'YYYY' ? year : field === 'MM' ? month : day).repeat(field.length))
}

function meridiemLabels(locale: string): TimePickerMeridiemLabels {
  const clock = new Intl.DateTimeFormat(locale, { hour: 'numeric', hour12: true })
  const period = (hour: number) =>
    clock.formatToParts(new Date(2000, 0, 1, hour)).find(({ type }) => type === 'dayPeriod')?.value ?? (hour < 12 ? 'AM' : 'PM')
  return { am: period(9), pm: period(21) }
}

/** The names of the twelve months, long and short, as they stand alone and beside a day. */
function monthNames(locale: string): string[][] {
  const written = [{ month: 'long' }, { month: 'short' }, { month: 'long', day: 'numeric' }, { month: 'short', day: 'numeric' }] as const
  const formats = written.map((options) => new Intl.DateTimeFormat(locale, { ...options, ...LATIN }))
  return Array.from({ length: 12 }, (_, month) =>
    formats.map((format) => {
      const name = format.formatToParts(new Date(2000, month, 1)).find(({ type }) => type === 'month')?.value ?? ''
      return name.toLocaleLowerCase(locale).replace(/\.$/, '')
    }),
  )
}

/** The day of that number, or undefined when there is none such as 31 June. */
function realDate(year: number, month: number, day: number): Date | undefined {
  const date = new Date(year, month - 1, day)
  const isReal = year >= 1000 && date.getFullYear() === year && date.getMonth() === month - 1 && date.getDate() === day
  return isReal ? date : undefined
}

/** How far ahead of today a year of two digits may lie: '40 is 2040, '80 is 1980. */
const YEARS_AHEAD = 20

function fullYear(digits: string, today: Date): number | undefined {
  if (digits.length === 4) return Number(digits)
  if (digits.length !== 2) return undefined
  const thisYear = today.getFullYear()
  const year = thisYear - (thisYear % 100) + Number(digits)
  return year > thisYear + YEARS_AHEAD ? year - 100 : year
}

/** The digits of a day in its three fields, or two of them when the year is left out. */
function readFields(groups: string[], order: Field[], today: Date): Date | undefined {
  const fields: Partial<Record<Field, string>> = {}
  // Four digits are the year wherever they stand.
  const yearAt = groups.length === 3 ? groups.findIndex((group) => group.length === 4) : -1
  if (yearAt === 1) return undefined
  const rest = order.filter((field) => field !== 'YYYY')
  if (groups.length === 2 || yearAt !== -1) {
    if (yearAt !== -1) fields.YYYY = groups[yearAt]
    const dayAndMonth = groups.filter((_, i) => i !== yearAt)
    // A year in front is always followed by the month.
    const read: Field[] = yearAt === 0 ? ['MM', 'DD'] : rest
    read.forEach((field, i) => (fields[field] = dayAndMonth[i]))
  } else if (groups.length === 3) order.forEach((field, i) => (fields[field] = groups[i]))
  const { YYYY, MM = '', DD = '' } = fields
  if (!/^\d{1,2}$/.test(MM) || !/^\d{1,2}$/.test(DD)) return undefined
  const year = YYYY === undefined ? today.getFullYear() : fullYear(YYYY, today)
  return year === undefined ? undefined : realDate(year, Number(MM), Number(DD))
}

/** `24122026` and `241226`, in the order of the fields; else `20261224`. */
function readCompact(digits: string, order: Field[], today: Date): Date | undefined {
  if (digits.length !== 6 && digits.length !== 8) return undefined
  const cut = (fields: Field[]) => {
    let from = 0
    return fields.map((field) => digits.slice(from, (from += field === 'YYYY' ? digits.length - 4 : 2)))
  }
  const read = readFields(cut(order), order, today)
  return read ?? (digits.length === 8 ? readFields(cut(['YYYY', 'MM', 'DD']), ['YYYY', 'MM', 'DD'], today) : undefined)
}

/**
 * How a date is written and read in one language.
 *
 * What is typed is taken in the order of the locale, with any separator, a year
 * of two digits or none, no separators at all, or the name of the month; ISO
 * 8601 is understood everywhere.
 */
export function createDateText({
  locale = DATE_PICKER_DEFAULT_LOCALE,
  format,
  formatDate: writeDate,
  showTime = false,
}: DateTextOptions = {}): DateText {
  const local = localePattern(locale)
  const pattern = format ?? local
  const written = fieldOrder(pattern)
  const order = written.length === 3 ? written : fieldOrder(local)

  const hourCycle = resolveHourCycle(locale)
  const labels = meridiemLabels(locale)
  const minutesOf = (date: Date) => date.getHours() * 60 + date.getMinutes()
  const time: DateText['time'] = {
    placeholder: hourCycle === 12 ? `h:mm ${labels.am}` : 'HH:mm',
    format: (date) => formatTime(minutesOf(date), { hourCycle, labels }),
    parse: (text) => parseTime(plain(text), { labels }),
    step: (text, direction, value) => stepTime(time.parse(text) ?? (value ? minutesOf(value) : null), direction),
  }

  let months: string[][] | undefined
  /** The number of the one month that a word names or starts, from three letters on. */
  function monthOf(word: string): number | undefined {
    months ??= monthNames(locale)
    const exact = months.findIndex((names) => names.includes(word))
    if (exact !== -1) return exact + 1
    if (word.length < 3) return undefined
    const started = months.flatMap((names, month) => (names.some((name) => name.startsWith(word)) ? [month + 1] : []))
    return started.length === 1 ? started[0] : undefined
  }

  /** Digits and letters as they are compared: one width, European digits, no marks, lower case. */
  function plain(text: string): string {
    return text
      .normalize('NFKC')
      .replace(/\p{Cf}/gu, '')
      .replace(/[٠-٩۰-۹]/g, (digit) => String(digit.charCodeAt(0) & 0xf))
      .toLocaleLowerCase(locale)
      .trim()
  }

  function readDay(text: string, today: Date): Date | undefined {
    // A colon stands between hours and minutes only.
    if (text.includes(':')) return undefined
    const groups = text.match(/\d+/g) ?? []
    const words = text.match(/[\p{L}\p{M}]+/gu) ?? []
    const [month, ...others] = words.flatMap((word) => monthOf(word) ?? [])
    if (month !== undefined) {
      if (others.length > 0 || groups.length > 2) return undefined
      const [day = '', ...year] = groups[0]?.length === 4 ? [...groups].reverse() : groups
      return readFields([day, String(month), ...year], ['DD', 'MM', 'YYYY'], today)
    }
    // Short words are part of a date in digits: 24.12.2026 г., 2026年12月24日.
    if (words.some((word) => word.length > 2)) return undefined
    return groups.length === 1 ? readCompact(groups[0], order, today) : readFields(groups, order, today)
  }

  /** The day and time in a text, tried at each gap from the end: a date has gaps of its own. */
  function readDayAndTime(text: string, { today, value }: DateTextContext): Date | undefined {
    const day = readDay(text, today)
    if (day) return withTimeOf(day, value)
    // 2026-12-24T09:30
    const spaced = text.replace(/(\d)t(\d)/, '$1 $2')
    const gaps = [...spaced.matchAll(/[\s,]+/g)].reverse()
    for (const gap of gaps) {
      const before = readDay(spaced.slice(0, gap.index), today)
      const minutes = time.parse(spaced.slice(gap.index + gap[0].length))
      if (before && minutes !== null) return withMinutes(before, minutes)
    }
    return undefined
  }

  const write = (date: Date): string => {
    if (writeDate) return writeDate(date)
    if (format || !showTime) return formatDate(date, pattern, showTime)
    return `${formatDate(date, pattern, false)} ${time.format(date)}`
  }

  return {
    placeholder: `${localLetters(pattern, locale)}${showTime && !format ? ` ${time.placeholder}` : ''}`,
    format: write,
    parse(text, context) {
      const entry = plain(text)
      if (!entry) return { status: 'empty' }
      const date = showTime ? readDayAndTime(entry, context) : readDay(entry, context.today)
      if (!date) return { status: 'invalid', reason: 'unparseable' }
      if (isDateOutOfRange(date, context.minDate, context.maxDate)) return { status: 'invalid', reason: 'out-of-range' }
      return { status: 'valid', date }
    },
    isWhole: (text, date) => [write(date), toDateFieldValue(date, showTime)].includes(text.trim()),
    withTypedTime(date, typed) {
      const hours = pattern.indexOf('HH')
      let end = hours === -1 ? pattern.length : hours
      if (hours !== -1) while (/[\s,T]/.test(pattern.charAt(end - 1))) end--
      const dayPattern = pattern.slice(0, end) || local
      return `${formatDate(date, dayPattern, false)} ${typed.trim()}`
    },
    invalidMessage(reason, { today, minDate, maxDate }) {
      // No day can be taken for a month in the example.
      if (reason === 'unparseable') return `Enter a date like ${write(new Date(today.getFullYear(), 11, 31, 9, 30))}.`
      const day = (date: Date) => (writeDate && !showTime ? writeDate(date) : formatDate(date, format ?? local, false))
      if (minDate && maxDate) return `Choose a date between ${day(minDate)} and ${day(maxDate)}.`
      return minDate ? `Choose a date from ${day(minDate)} on.` : `Choose a date up to ${day(maxDate as Date)}.`
    },
    time,
  }
}

/** `date` at a time given in whole minutes since midnight. */
export function withMinutes(date: Date, minutes: number): Date {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 0, minutes)
}

/** The value of a native date field, which a form submits: `YYYY-MM-DD`, or `YYYY-MM-DDTHH:mm` with a time. */
export function toDateFieldValue(date: Date | undefined, showTime: boolean): string {
  // A year before 1000 has four digits here too.
  const filled = date ? String(date.getFullYear()).padStart(4, '0') : ''
  return formatDate(date, showTime ? `${filled}-MM-DDTHH:mm` : `${filled}-MM-DD`, showTime)
}

/** The local date in such a value. */
export function fromDateFieldValue(value: string): Date | undefined {
  const match = /^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?/.exec(value)
  if (!match) return undefined
  const [year, month, day, hours, minutes] = match.slice(1).map((digits) => Number(digits ?? 0))
  return new Date(year, month - 1, day, hours, minutes)
}

/** The day of the range nearest to `date`: what an empty calendar opens on. */
export function clampToRange(date: Date, minDate?: Date, maxDate?: Date): Date {
  if (minDate && date < minDate) return minDate
  return maxDate && date > maxDate ? maxDate : date
}
