import type * as React from 'react'
import { EventCalendar, type EventCalendarEvent } from '@refraction-ui/react-event-calendar'
import { EventCalendarExamples } from './examples'

const meta = { title: 'Data Display/EventCalendar' }
export default meta

const now = { date: '2026-10-14', minutes: 11 * 60 + 10 }
const at = (day: number, hours: number, minutes = 0) => ({ date: `2026-10-${day}`, minutes: hours * 60 + minutes })

/** Every colour, from a quarter of an hour to three hours, side by side and over midnight. */
const events: EventCalendarEvent[] = [
  { id: 'offsite', title: 'Team offsite', allDay: true, start: at(12, 0), end: at(14, 0), color: 'success', category: 'Team' },
  { id: 'sprint', title: 'Sprint 24', allDay: true, start: at(13, 0), end: at(24, 0), color: 'secondary' },
  { id: 'holiday', title: 'Public holiday', allDay: true, start: at(16, 0), end: at(17, 0), color: 'muted' },
  { id: 'standup', title: 'Standup', start: at(12, 9), end: at(12, 9, 15), color: 'info', category: 'Team' },
  { id: 'interview', title: 'Interview', start: at(12, 10), end: at(12, 10, 45), color: 'warning', category: 'Hiring' },
  { id: 'research', title: 'Research read-out with the design team', start: at(13, 9, 30), end: at(13, 11), color: 'accent', category: 'Product' },
  { id: 'review', title: 'Design review', start: at(14, 9), end: at(14, 10, 30), color: 'primary', category: 'Product' },
  { id: 'sync', title: 'Sync', start: at(14, 9), end: at(14, 9, 30), color: 'info', category: 'Team' },
  { id: 'lunch', title: 'Lunch', start: at(14, 12), end: at(14, 13), color: 'muted' },
  { id: 'one-to-one', title: 'One-to-one', start: at(15, 9), end: at(15, 9, 30), color: 'tertiary' },
  { id: 'focus', title: 'Focus time', start: at(15, 10), end: at(15, 13), color: 'secondary', category: 'Focus' },
  { id: 'launch', title: 'Launch window', start: at(15, 22), end: at(16, 1), color: 'destructive', category: 'On call' },
]

/** The three views of the same events. The launch, late at night, makes the week longer than the hours it asks for. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <EventCalendar events={events} now={now} defaultView="week" weekStartsOn={1} dayStartHour={8} dayEndHour={14} />
      <EventCalendar events={events} now={now} defaultView="month" maxEventsPerCell={3} />
      <EventCalendar events={events} now={now} defaultView="day" dayStartHour={9} dayEndHour={13} />
    </div>
  ),
}

/** The three views with their first events on the way, and one with events that are being read again. */
export const Loading = {
  render: () => (
    <div className="space-y-6">
      <EventCalendar events={[]} now={now} loading defaultView="week" weekStartsOn={1} dayStartHour={8} dayEndHour={14} />
      <EventCalendar events={[]} now={now} loading defaultView="month" />
      <EventCalendar events={[]} now={now} loading defaultView="day" dayStartHour={9} dayEndHour={13} />
      <EventCalendar events={events} now={now} loading defaultView="month" />
    </div>
  ),
}

/** A brand's own calendar, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-event-calendar-radius': '1.5rem',
        '--rfr-event-calendar-border': 'transparent',
        '--rfr-event-calendar-bg': 'hsl(var(--card))',
        '--rfr-event-calendar-shadow': '0 8px 30px hsl(var(--foreground) / 0.08)',
        '--rfr-event-calendar-half-hour-border': 'transparent',
        '--rfr-event-calendar-hour-height': '3rem',
        '--rfr-event-calendar-event-radius': '0.625rem',
        '--rfr-event-calendar-event-bar': 'hsl(var(--primary))',
        '--rfr-event-calendar-event-primary-bg': 'hsl(var(--primary) / 0.2)',
        '--rfr-event-calendar-event-primary-fg': 'hsl(var(--foreground))',
        '--rfr-event-calendar-now-color': 'hsl(var(--primary))',
      } as React.CSSProperties}
    >
      <EventCalendar
        events={events.map((event) => ({ ...event, color: 'primary' as const }))}
        now={now}
        weekStartsOn={1}
        dayStartHour={8}
        dayEndHour={14}
      />
    </div>
  ),
}

export const Week = { render: () => <EventCalendarExamples section="basic" /> }
export const Month = { render: () => <EventCalendarExamples section="month" /> }
export const Day = { render: () => <EventCalendarExamples section="day" /> }
export const AnotherLanguage = { render: () => <EventCalendarExamples section="language" /> }
