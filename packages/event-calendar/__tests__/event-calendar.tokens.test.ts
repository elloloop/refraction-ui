import { describe, expect, it } from 'vitest'
import * as styles from '../src/event-calendar.styles.js'

const { eventCalendarTokens } = styles

const colors = ['primary', 'secondary', 'tertiary', 'accent', 'success', 'warning', 'info', 'destructive', 'muted'] as const

const classes = [
  ...Object.values(styles).filter((value) => typeof value === 'string'),
  styles.eventCalendarVariants(),
  styles.eventCalendarColumnHeaderVariants(),
  styles.eventCalendarColumnHeaderVariants({ today: 'true', layout: 'row' }),
  styles.eventCalendarDayNumberVariants({ today: 'true' }),
  styles.eventCalendarAllDayCellVariants({ preview: 'true' }),
  styles.eventCalendarSlotVariants(),
  styles.eventCalendarSlotVariants({ creates: 'false' }),
  styles.eventCalendarSlotVariants({ hour: 'true' }),
  styles.eventCalendarMonthCellVariants(),
  styles.eventCalendarMonthCellVariants({ outside: 'true', preview: 'true' }),
  ...colors.map((color) => styles.eventCalendarEventVariants({ color })),
].join(' ')

describe('eventCalendarTokens', () => {
  it.each(Object.entries(eventCalendarTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-event-calendar-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads nothing it does not declare', () => {
    const declared = new Set(Object.values(eventCalendarTokens.tokens).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[\w-]+)/g)].map(([, name]) => name)
    expect(read.filter((name) => !declared.has(name!))).toEqual([])
  })

  it('draws the time it is now in the red a theme keeps for its page, not in that of its buttons', () => {
    expect(eventCalendarTokens.tokens['now-color']!.fallback).toBe('hsl(var(--destructive-text,var(--destructive)))')
  })

  it('lights up only what a press does something to', () => {
    const quiet = [
      styles.eventCalendarSlotVariants({ creates: 'false' }),
      styles.eventCalendarAllDayCellVariants({ creates: 'false' }),
      styles.eventCalendarMonthCellVariants({ creates: 'false' }),
      styles.eventCalendarEventVariants({ opens: 'false' }),
    ].join(' ')
    expect(quiet).not.toMatch(/hover:|cursor-pointer/)
    expect(styles.eventCalendarAllDayCellVariants()).toContain('hover:bg-[var(--rfr-event-calendar-slot-bg-hover')
    expect(styles.eventCalendarMonthCellVariants({ preview: 'true' })).not.toContain('hover:')
  })

  it('has no side that is always the left one', () => {
    expect(classes).not.toMatch(/(?:^|[\s:])-?(?:pl|pr|ml|mr|left|right|border-l|border-r|rounded-l|rounded-r|text-left|text-right)-?/)
  })

  it('leaves the time out of an event too narrow for it, and never shows it again when that event is tall', () => {
    const meta = styles.eventCalendarEventMetaClass
    expect(meta).toContain('[@container_(max-width:3.49rem)]:hidden')
    expect(meta.match(/\S+:line-clamp-2/g)).toEqual(['[@container_(min-height:4rem)_and_(min-width:3.5rem)]:line-clamp-2'])
  })
})
