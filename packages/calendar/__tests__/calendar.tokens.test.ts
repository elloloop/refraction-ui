import { describe, expect, it } from 'vitest'
import {
  calendarGridStyles,
  calendarHeaderStyles,
  calendarNavButtonStyles,
  calendarTitleStyles,
  calendarTokens,
  calendarVariants,
  calendarWeekdayStyles,
  dayCellVariants,
  dayVariants,
} from '../src/index.js'

const classes = [
  calendarVariants(),
  calendarHeaderStyles,
  calendarNavButtonStyles,
  calendarTitleStyles,
  calendarGridStyles,
  calendarWeekdayStyles,
  ...(['default', 'selected', 'range', 'today', 'disabled', 'outside'] as const).map((state) => dayVariants({ state })),
  dayCellVariants({ band: 'middle' }),
].join(' ')

describe('calendarTokens', () => {
  it.each(Object.entries(calendarTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-calendar-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
