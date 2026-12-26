'use client'

import * as React from 'react'
import {
  addEventCalendarDays,
  EventCalendar,
  type EventCalendarColor,
  type EventCalendarCreateRange,
  type EventCalendarDateTime,
  type EventCalendarEvent,
  type EventCalendarLabels,
} from '@refraction-ui/react-event-calendar'

/** Always the same moment, so that the page is drawn the same everywhere. The page says how an app makes its own. */
const NOW: EventCalendarDateTime = { date: '2026-10-14', minutes: 11 * 60 + 45 }

/** `at(14, 9.5)` is half past nine on the fourteenth. */
const at = (day: number, hours: number): EventCalendarDateTime => ({
  date: `2026-10-${String(day).padStart(2, '0')}`,
  minutes: hours * 60,
})

type Rest = [color: EventCalendarColor, category?: string]

const timed = (title: string, day: number, from: number, to: number, ...[color, category]: Rest): EventCalendarEvent => ({
  id: `${title}-${day}-${from}`,
  title,
  start: at(day, from),
  end: at(day, to),
  color,
  category,
})

/** Days from the first up to and with the last. */
const allDay = (title: string, first: number, last: number, ...[color, category]: Rest): EventCalendarEvent => ({
  id: `${title}-${first}`,
  title,
  allDay: true,
  start: at(first, 0),
  end: at(last + 1, 0),
  color,
  category,
})

const WEEK: EventCalendarEvent[] = [
  allDay('Sprint 24', 12, 15, 'accent'),
  allDay('Grace is away', 16, 16, 'muted'),
  ...[12, 13, 14, 15, 16].map((day) => timed('Standup', day, 9, 9.5, 'info', 'Team')),
  timed('Sprint planning', 12, 10, 11.5, 'primary', 'Product'),
  timed('Interview', 12, 14, 15, 'warning', 'Hiring'),
  timed('One-to-one', 13, 11, 12, 'tertiary'),
  timed('Focus time', 13, 13, 15.5, 'accent', 'Focus'),
  timed('Design review', 14, 10, 11.5, 'primary', 'Product'),
  timed('Demo', 14, 13, 14.5, 'primary', 'Product'),
  timed('Sync', 14, 13.5, 15, 'info', 'Team'),
  timed('Focus time', 15, 10, 12, 'accent', 'Focus'),
  timed('Customer call', 15, 14, 15, 'success', 'Sales'),
  timed('Interview', 16, 11, 12, 'warning', 'Hiring'),
  timed('Retro', 16, 15, 16, 'info', 'Team'),
]

const MONTH: EventCalendarEvent[] = [
  timed('Kickoff', 1, 10, 11, 'primary', 'Product'),
  allDay('Conference', 5, 7, 'success', 'Travel'),
  timed('Board meeting', 8, 14, 16, 'warning'),
  ...WEEK.filter((event) => event.title !== 'Standup' && event.title !== 'Sprint 24'),
  timed('Roadmap', 19, 10, 12, 'primary', 'Product'),
  timed('Breakfast', 21, 8, 9, 'tertiary'),
  timed('Customer call', 21, 10, 11, 'success', 'Sales'),
  timed('Budget', 21, 11.5, 12, 'warning'),
  timed('Demo', 21, 14, 15, 'primary', 'Product'),
  timed('Retro', 23, 16, 17, 'info', 'Team'),
  allDay('Public holiday', 26, 26, 'muted'),
  timed('Launch', 28, 22, 25, 'destructive', 'On call'),
]

const DAY: EventCalendarEvent[] = [
  allDay('Sprint 24', 12, 15, 'accent'),
  timed('Standup', 14, 9, 9.25, 'info', 'Team'),
  timed('Interview', 14, 9.5, 10.5, 'warning', 'Hiring'),
  timed('Design review', 14, 9, 10.5, 'primary', 'Product'),
  timed('Lunch', 14, 12, 13, 'muted'),
  timed('One-to-one', 14, 13, 13.5, 'tertiary'),
]

const GERMAN_WEEK: EventCalendarEvent[] = [
  allDay('Messe', 12, 13, 'success', 'Reise'),
  ...[14, 15, 16].map((day) => timed('Teamrunde', day, 9, 9.5, 'info')),
  timed('Planung', 14, 10, 11.5, 'primary'),
  timed('Fokuszeit', 15, 10, 12.5, 'accent'),
  timed('Mittagessen', 16, 12, 13, 'muted'),
]

const GERMAN: Partial<EventCalendarLabels> = {
  calendar: 'Kalender',
  today: 'Heute',
  previous: (view) => ({ day: 'Vorheriger Tag', week: 'Vorherige Woche', month: 'Vorheriger Monat' })[view],
  next: (view) => ({ day: 'Nächster Tag', week: 'Nächste Woche', month: 'Nächster Monat' })[view],
  viewSwitch: 'Ansicht',
  views: { day: 'Tag', week: 'Woche', month: 'Monat' },
  allDay: 'Ganztägig',
  time: 'Uhrzeit',
  more: (count) => `+${count} weitere`,
  showMore: (count, day) => `${count} weitere am ${day} zeigen`,
  eventCount: (count) => (count === 0 ? 'Keine Termine' : count === 1 ? '1 Termin' : `${count} Termine`),
  loading: 'Wird geladen…',
}

interface EventCalendarExamplesProps {
  section: 'basic' | 'month' | 'day' | 'loading' | 'language'
}

export function EventCalendarExamples({ section }: EventCalendarExamplesProps) {
  if (section === 'basic') return <BasicExample />

  if (section === 'month') return <EventCalendar events={MONTH} now={NOW} defaultView="month" />

  if (section === 'day') {
    return (
      <EventCalendar events={DAY} now={NOW} defaultView="day" dayStartHour={9} dayEndHour={14} slotMinutes={15} />
    )
  }

  if (section === 'loading') {
    return <EventCalendar events={[]} now={NOW} loading weekStartsOn={1} dayStartHour={9} dayEndHour={14} />
  }

  if (section === 'language') {
    return (
      <EventCalendar
        events={GERMAN_WEEK}
        now={NOW}
        locale="de-DE"
        labels={GERMAN}
        weekStartsOn={1}
        dayStartHour={9}
        dayEndHour={14}
      />
    )
  }

  return null
}

const weekday = (date: string) =>
  new Intl.DateTimeFormat('en-US', { weekday: 'long', timeZone: 'UTC' }).format(new Date(`${date}T00:00:00Z`))

const clock = ({ minutes }: EventCalendarDateTime) =>
  new Intl.DateTimeFormat('en-US', { hour: 'numeric', minute: '2-digit', timeZone: 'UTC' }).format(minutes * 60_000)

/** "Thursday, 1:00 PM to 2:30 PM", or "Monday to Wednesday, all day". The end of a range is not part of it. */
function inWords({ start, end, allDay: whole }: EventCalendarCreateRange): string {
  if (!whole) return `${weekday(start.date)}, ${clock(start)} to ${end.date === start.date ? clock(end) : 'midnight'}`
  const last = addEventCalendarDays(end.date, -1)
  return last === start.date ? `${weekday(last)}, all day` : `${weekday(start.date)} to ${weekday(last)}, all day`
}

function BasicExample() {
  const [events, setEvents] = React.useState(WEEK)
  const [status, setStatus] = React.useState('Click an empty time, or drag over a few, to add an event.')
  const nextId = React.useRef(1)

  return (
    <div className="space-y-3">
      <EventCalendar
        events={events}
        now={NOW}
        weekStartsOn={1}
        dayStartHour={9}
        dayEndHour={17}
        onCreate={(range) => {
          const id = `new-${nextId.current++}`
          setEvents((current) => [...current, { ...range, id, title: 'New event', color: 'primary' }])
          setStatus(`Added on ${inWords(range)}.`)
        }}
        onSelectEvent={(event) => setStatus(`You chose “${event.title}” on ${weekday(event.start.date)}.`)}
      />
      <p role="status" className="text-sm text-muted-foreground">
        {status}
      </p>
    </div>
  )
}
