import { describe, expect, it } from 'vitest'
import { formatClockTime } from '../src/index.js'

describe('formatClockTime', () => {
  it.each([
    [0, '0:00'],
    [9.9, '0:09'],
    [75, '1:15'],
    [3599, '59:59'],
    [3600, '1:00:00'],
    [3725, '1:02:05'],
  ])('writes %d as %s', (seconds, text) => expect(formatClockTime(seconds)).toBe(text))

  it('reads 0:00 for a length nobody knows', () => {
    for (const seconds of [-5, Number.NaN, Number.POSITIVE_INFINITY]) expect(formatClockTime(seconds)).toBe('0:00')
  })
})
