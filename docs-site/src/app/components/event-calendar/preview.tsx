'use client'

import type * as React from 'react'
import { EventCalendar, type EventCalendarColor, type EventCalendarEvent } from '@refraction-ui/react-event-calendar'

const event = (
  title: string,
  day: number,
  from: number,
  to: number,
  color: EventCalendarColor,
): EventCalendarEvent => ({
  id: `${day}-${title}`,
  title,
  start: { date: `2026-10-${day}`, minutes: from * 60 },
  end: { date: `2026-10-${day}`, minutes: to * 60 },
  color,
})

const events: EventCalendarEvent[] = [
  event('Planning', 12, 9, 10.75, 'primary'),
  event('Lunch', 12, 12, 12.75, 'success'),
  event('Call', 12, 13.5, 14.25, 'info'),
  event('Interview', 13, 10, 11.75, 'info'),
  event('Roadmap', 13, 12.75, 14.75, 'primary'),
  event('1:1', 14, 9.25, 10, 'warning'),
  event('QA', 14, 9.5, 10.25, 'success'),
  event('Design', 14, 10.75, 12.5, 'primary'),
  event('Focus', 14, 13, 14.75, 'accent'),
  event('Coffee', 15, 9.5, 10.25, 'warning'),
  event('Release', 15, 11, 12.75, 'destructive'),
  event('Demo', 15, 13.5, 14.25, 'info'),
  event('Retro', 16, 9.25, 11, 'success'),
  event('Review', 16, 12, 13.75, 'primary'),
  event('Hike', 17, 10, 13, 'tertiary'),
  event('Brunch', 18, 11, 12.75, 'warning'),
]

/** What the components page shows for EventCalendar: a full week on a wide stage, one day on a narrow one. */
export default function Preview() {
  return (
    <div
      className="w-full"
      style={
        {
          '--rfr-event-calendar-gutter-width': '3.25rem',
          '--rfr-event-calendar-hour-height': '2.75rem',
          '--rfr-event-calendar-event-font-size': '0.6875rem',
        } as React.CSSProperties
      }
    >
      <EventCalendar
        className="stage-lift hidden @md:flex [&>:first-child>:last-child]:shrink-0"
        events={events}
        now={{ date: '2026-10-14', minutes: 10 * 60 + 30 }}
        locale="en-GB"
        defaultView="week"
        weekStartsOn={1}
        dayStartHour={9}
        dayEndHour={15}
      />
      <EventCalendar
        className="stage-lift @md:hidden [&>:first-child]:hidden"
        // Without the afternoon, which would make the day longer.
        events={events.filter((event) => event.title !== 'Focus')}
        now={{ date: '2026-10-14', minutes: 10 * 60 + 30 }}
        locale="en-GB"
        defaultView="day"
        dayStartHour={9}
        dayEndHour={13}
      />
    </div>
  )
}
