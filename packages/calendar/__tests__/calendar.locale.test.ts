import { afterEach, describe, expect, it, vi } from 'vitest'
import { createCalendar, resolveWeekStart, type CalendarProps } from '../src/index.js'

// The words of a calendar and the day its weeks start on.

const june = (day: number) => new Date(2026, 5, day)
const calendar = (props: CalendarProps = {}) => createCalendar({ month: june(1), today: june(10), ...props })
const shown = (props: CalendarProps) => calendar(props).columns.map(({ shortName }) => shortName)

describe('the words', () => {
  it('are English without a locale', () => {
    const api = calendar()
    expect(api.title).toBe('June 2026')
    expect(api.columns[0]).toEqual({ name: 'Sunday', shortName: 'Su' })
    expect(shown({})).toEqual(['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'])
    expect(api.getDayAriaProps(api.days[18])['aria-label']).toBe('Thursday, June 18, 2026')
  })

  it('are those of the locale', () => {
    const api = calendar({ locale: 'de' })
    expect(api.title).toBe('Juni 2026')
    expect(api.columns[1]).toEqual({ name: 'Montag', shortName: 'Mo' })
    expect(api.getDayAriaProps(api.days[18])['aria-label']).toBe('Donnerstag, 18. Juni 2026')
  })

  it('stay short enough for a column of days', () => {
    for (const locale of ['fr', 'sv', 'lv', 'vi', 'he', 'bn', 'ja', 'ru', 'en-GB'])
      for (const name of shown({ locale })) expect(name.length, `${locale}: ${name}`).toBeLessThanOrEqual(4)
  })

  it('count the years as the days do, also where another calendar is usual', () => {
    expect(calendar({ locale: 'th-TH' }).title).toContain('2026')
    expect(calendar({ locale: 'fa-IR' }).title).toContain('2026')
  })
})

describe('the first day of the week', () => {
  it('is Sunday unless another is asked for', () => {
    expect(calendar().days[0].date).toEqual(new Date(2026, 4, 31))
    expect(calendar({ weekStartsOn: 1 }).days[0].date).toEqual(june(1))
    expect(calendar({ weekStartsOn: 6 }).days[0].date).toEqual(new Date(2026, 4, 30))
  })

  it('heads the columns', () => {
    expect(shown({ weekStartsOn: 1 })).toEqual(['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
  })

  it('is where Home and End go', () => {
    // 18 June 2026 is a Thursday, the 21st a Sunday.
    const api = calendar({ weekStartsOn: 1 })
    expect(api.getDayForKey(june(18), 'Home')).toEqual(june(15))
    expect(api.getDayForKey(june(18), 'End')).toEqual(june(21))
    expect(api.getDayForKey(june(21), 'Home')).toEqual(june(15))
  })
})

describe('the first day of the week of a region', () => {
  const REGIONS = [
    ['en-US', 0],
    ['en-GB', 1],
    ['de', 1],
    ['pt-BR', 0],
    ['ja', 0],
    ['ar-EG', 6],
    ['fa', 6],
    ['dv-MV', 5],
  ] as const

  afterEach(() => vi.restoreAllMocks())

  it.each(REGIONS)('%s: %i', (locale, day) => {
    expect(resolveWeekStart(locale)).toBe(day)
  })

  it('is the same in a browser that cannot tell', () => {
    const { prototype } = Intl.Locale as unknown as { prototype: { getWeekInfo?: unknown } }
    const known = Object.getOwnPropertyDescriptors(prototype) as Record<string, PropertyDescriptor>
    for (const name of ['getWeekInfo', 'weekInfo']) delete (prototype as Record<string, unknown>)[name]
    try {
      for (const [locale, day] of REGIONS) expect(resolveWeekStart(locale), locale).toBe(day)
    } finally {
      for (const name of ['getWeekInfo', 'weekInfo']) if (known[name]) Object.defineProperty(prototype, name, known[name])
    }
  })

  it('is one of the seven for the language of the reader', () => {
    expect([0, 1, 2, 3, 4, 5, 6]).toContain(resolveWeekStart())
  })
})
