import { describe, expect, it } from 'vitest'
import {
  clampToRange,
  createDateText,
  fromDateFieldValue,
  toDateFieldValue,
  withMinutes,
  type DateTextContext,
  type DateTextOptions,
} from '../src/index.js'

// How a date is written and read: what a person types, in any language.

const TODAY = new Date(2026, 5, 18, 15, 0)

/** What a text is read as: a date as a form gets it, or why it was rejected. */
function read(text: string, options: DateTextOptions = {}, context: Partial<DateTextContext> = {}): string {
  const result = createDateText(options).parse(text, { today: TODAY, ...context })
  if (result.status === 'invalid') return result.reason
  return result.status === 'empty' ? 'empty' : toDateFieldValue(result.date, options.showTime ?? false)
}

const show = (options: DateTextOptions, date = new Date(2026, 11, 24, 21, 5)) => createDateText(options).format(date)

describe('how a date is written', () => {
  it.each([
    ['en-US', '12/24/2026'],
    ['en-GB', '24/12/2026'],
    ['de', '24.12.2026'],
    ['sv', '2026-12-24'],
    ['ko', '2026. 12. 24'],
    ['bg', '24.12.2026'],
    ['ja', '2026/12/24'],
    ['ar-EG', '24/12/2026'],
    ['th-TH', '24/12/2026'],
  ])('%s: %s', (locale, text) => {
    expect(show({ locale })).toBe(text)
  })

  it('takes the clock of the locale for the time', () => {
    expect(show({ showTime: true })).toBe('12/24/2026 9:05 PM')
    expect(show({ locale: 'de', showTime: true })).toBe('24.12.2026 21:05')
  })

  it('takes a form of your own', () => {
    expect(show({ format: 'DD/MM/YYYY' })).toBe('24/12/2026')
    expect(show({ format: 'YYYY-MM-DD HH:mm', showTime: true })).toBe('2026-12-24 21:05')
  })

  it('takes a function of yours, and is still typed in the form of the locale', () => {
    const formatDate = (date: Date) => date.toLocaleDateString('en-GB', { dateStyle: 'long' })
    expect(show({ formatDate })).toBe('24 December 2026')
    expect(show({ formatDate, format: 'DD/MM/YYYY', showTime: true })).toBe('24 December 2026')
    const text = createDateText({ formatDate })
    expect(text.placeholder).toBe('MM/DD/YYYY')
    expect(read('12/24/2026', { formatDate })).toBe('2026-12-24')
    expect(text.isWhole('24 December 2026', new Date(2026, 11, 24))).toBe(true)
    expect(text.invalidMessage('out-of-range', { today: TODAY, minDate: TODAY })).toBe('Choose a date from 18 June 2026 on.')
  })

  it('is asked for in the letters of the language', () => {
    const placeholder = (options: DateTextOptions) => createDateText(options).placeholder
    expect(placeholder({})).toBe('MM/DD/YYYY')
    expect(placeholder({ locale: 'de' })).toBe('TT.MM.JJJJ')
    expect(placeholder({ locale: 'fr' })).toBe('JJ/MM/AAAA')
    expect(placeholder({ locale: 'ru' })).toBe('ДД.ММ.ГГГГ')
    expect(placeholder({ locale: 'ja' })).toBe('YYYY/MM/DD')
    expect(placeholder({ showTime: true })).toBe('MM/DD/YYYY h:mm AM')
    expect(placeholder({ locale: 'de', showTime: true })).toBe('TT.MM.JJJJ HH:mm')
    expect(placeholder({ format: 'DD/MM/YYYY HH:mm', showTime: true })).toBe('DD/MM/YYYY HH:mm')
  })
})

describe('how a date is read', () => {
  it.each(['12/24/2026', '12-24-2026', '12.24.26', '12 24 2026', '12/24', '12242026', '122426', '2026-12-24', '20261224', 'Dec 24', '24 december 2026', 'December 24, 2026', 'Thursday, December 24, 2026', 'dec. 24th', '２０２６-１２-２４', ' 12/24/2026 '])(
    'takes "%s" for 24 December 2026',
    (text) => {
      expect(read(text)).toBe('2026-12-24')
    },
  )

  it.each([
    ['en-GB', '24/12/2026'],
    ['de', '24.12.'],
    ['de', '24. Dez 2026'],
    ['de', '241226'],
    ['es', '24 de diciembre de 2026'],
    ['sv', '24-12-2026'],
    ['ja', '2026年12月24日'],
    ['ja', '12月24日'],
    ['ar-EG', '٢٤/١٢/٢٠٢٦'],
    ['fa-IR', '۲۰۲۶/۱۲/۲۴'],
    ['bg', '24.12.2026 г.'],
  ])('takes the order and the words of %s: %s', (locale, text) => {
    // A day in front of the month is no date where the month comes first.
    expect(read(text, { locale })).toBe(locale === 'sv' ? 'unparseable' : '2026-12-24')
  })

  it.each(['12', 'soon', '31/31/2026', '02/29/2026', '24/12/2026', '12/24/202', '12/2026', '1/2/3/4', 'dec', 'dec 24 25 26', 'ju 24', '12/24/2026 9:30', '06/2026/18'])(
    'rejects "%s"',
    (text) => {
      expect(read(text)).toBe('unparseable')
    },
  )

  it('takes a year of two digits up to twenty years ahead', () => {
    expect(read('1/1/46')).toBe('2046-01-01')
    expect(read('1/1/47')).toBe('1947-01-01')
  })

  it('takes the order of your own form', () => {
    expect(read('24/12/2026', { format: 'DD/MM/YYYY' })).toBe('2026-12-24')
    expect(read('2/3', { format: 'DD/MM/YYYY' })).toBe('2026-03-02')
  })

  it('knows when nothing more is to come', () => {
    const { isWhole } = createDateText()
    expect(isWhole('12/24/2026', new Date(2026, 11, 24))).toBe(true)
    expect(isWhole('2026-12-24', new Date(2026, 11, 24))).toBe(true)
    expect(isWhole('12/24', new Date(2026, 11, 24))).toBe(false)
    expect(isWhole('1/2/20', new Date(2020, 0, 2))).toBe(false)
  })

  it('writes what is no time after its day', () => {
    const date = new Date(2026, 11, 24, 9, 30)
    expect(createDateText({ showTime: true }).withTypedTime(date, ' later ')).toBe('12/24/2026 later')
    expect(createDateText({ showTime: true, format: 'DD.MM.YYYY HH:mm' }).withTypedTime(date, '25:00')).toBe('24.12.2026 25:00')
  })

  it('takes nothing for no date', () => {
    expect(read('  ')).toBe('empty')
  })

  it('rejects a day out of the range, by whole days', () => {
    const range = { minDate: new Date(2026, 5, 18, 12), maxDate: new Date(2026, 5, 20, 12) }
    expect(read('6/18/2026', {}, range)).toBe('2026-06-18')
    expect(read('6/20/2026', {}, range)).toBe('2026-06-20')
    expect(read('6/17/2026', {}, range)).toBe('out-of-range')
    expect(read('6/21/2026', {}, range)).toBe('out-of-range')
  })

  it('reads back whatever it writes', () => {
    const date = new Date(2026, 1, 3, 21, 5)
    for (const locale of ['en-US', 'en-GB', 'de', 'fr', 'hu', 'ko', 'zh-TW', 'hi', 'ar', 'th', 'lv', 'vi'])
      expect(read(show({ locale, showTime: true }, date), { locale, showTime: true }), locale).toBe('2026-02-03T21:05')
  })
})

describe('how a time is read after the date', () => {
  it.each(['12/24/2026 9:30 PM', '12/24/2026, 9:30pm', '12/24/2026 21:30', '12/24 930p', '24 dec 2026 2130', '2026-12-24T21:30'])(
    'takes "%s"',
    (text) => {
      expect(read(text, { showTime: true })).toBe('2026-12-24T21:30')
    },
  )

  it('keeps the time chosen before, or takes midnight, when none is typed', () => {
    expect(read('12/24/2026', { showTime: true }, { value: new Date(2026, 0, 1, 14, 30) })).toBe('2026-12-24T14:30')
    expect(read('12/24/2026', { showTime: true })).toBe('2026-12-24T00:00')
  })

  it('rejects what is not a time', () => {
    expect(read('12/24/2026 25:00', { showTime: true })).toBe('unparseable')
    expect(read('9:30', { showTime: true })).toBe('unparseable')
  })

  it('reads and writes a time alone', () => {
    const { time } = createDateText({ locale: 'en-US', showTime: true })
    expect(time.placeholder).toBe('h:mm AM')
    expect(time.format(new Date(2026, 5, 18, 9, 30))).toBe('9:30 AM')
    expect(time.parse('1:15 pm')).toBe(13 * 60 + 15)
    expect(time.parse('noon')).toBeNull()
  })

  it('steps by a quarter of an hour, within the day', () => {
    const { time } = createDateText({ showTime: true })
    const value = new Date(2026, 5, 18, 9, 20)
    expect(time.step('10:10 AM', 1, value)).toBe(10 * 60 + 15)
    expect(time.step('10:', -1, value)).toBe(9 * 60 + 15)
    expect(time.step('', 1)).toBe(0)
    expect(time.step('12:00 AM', -1)).toBe(0)
  })
})

describe('the words for a rejected entry', () => {
  const words = (reason: 'unparseable' | 'out-of-range', context: Partial<DateTextContext> = {}, options: DateTextOptions = {}) =>
    createDateText(options).invalidMessage(reason, { today: TODAY, ...context })

  it('show how to write a date', () => {
    expect(words('unparseable')).toBe('Enter a date like 12/31/2026.')
    expect(words('unparseable', {}, { format: 'DD/MM/YYYY' })).toBe('Enter a date like 31/12/2026.')
    expect(words('unparseable', {}, { showTime: true })).toBe('Enter a date like 12/31/2026 9:30 AM.')
  })

  it('name the range', () => {
    const minDate = new Date(2026, 5, 1)
    const maxDate = new Date(2026, 5, 30)
    expect(words('out-of-range', { minDate, maxDate })).toBe('Choose a date between 06/01/2026 and 06/30/2026.')
    expect(words('out-of-range', { minDate })).toBe('Choose a date from 06/01/2026 on.')
    expect(words('out-of-range', { maxDate })).toBe('Choose a date up to 06/30/2026.')
  })
})

describe('the value a form submits', () => {
  it('is that of a native date field', () => {
    const date = new Date(2026, 1, 3, 4, 5, 6)
    expect(toDateFieldValue(date, false)).toBe('2026-02-03')
    expect(toDateFieldValue(date, true)).toBe('2026-02-03T04:05')
    expect(toDateFieldValue(undefined, true)).toBe('')
  })

  it('is read back as local time', () => {
    expect(fromDateFieldValue('2026-02-03')).toEqual(new Date(2026, 1, 3))
    expect(fromDateFieldValue('2026-02-03T04:05')).toEqual(new Date(2026, 1, 3, 4, 5))
    expect(fromDateFieldValue('')).toBeUndefined()
  })
})

describe('small helpers', () => {
  it('withMinutes sets the time of a day', () => {
    expect(withMinutes(new Date(2026, 5, 18, 15, 20, 30), 570)).toEqual(new Date(2026, 5, 18, 9, 30))
  })

  it('clampToRange gives the nearest day of the range', () => {
    const [min, max] = [new Date(2026, 5, 10), new Date(2026, 5, 20)]
    expect(clampToRange(new Date(2026, 5, 1), min, max)).toBe(min)
    expect(clampToRange(new Date(2026, 6, 1), min, max)).toBe(max)
    expect(clampToRange(TODAY, min, max)).toBe(TODAY)
    expect(clampToRange(TODAY)).toBe(TODAY)
  })
})
