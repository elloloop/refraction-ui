import { EventCalendar, type EventCalendarColor, type EventCalendarEvent } from '@refraction-ui/react-event-calendar'
import type { Examples } from '../main'

const now = { date: '2026-10-14', minutes: 11 * 60 + 45 }

const at = (day: number, hours: number) => ({ date: `2026-10-${String(day).padStart(2, '0')}`, minutes: hours * 60 })

const timed = (id: string, title: string, day: number, from: number, to: number, color: EventCalendarColor, category?: string): EventCalendarEvent => ({
  id, title, start: at(day, from), end: at(day, to), color, category,
})

const allDay = (id: string, title: string, first: number, last: number, color: EventCalendarColor): EventCalendarEvent => ({
  id, title, allDay: true, start: at(first, 0), end: at(last + 1, 0), color,
})

const week = [
  allDay('conference', 'Conference', 12, 14, 'success'),
  allDay('away', 'Grace is away', 16, 16, 'muted'),
  timed('planning', 'Planning', 12, 9, 10.5, 'primary', 'Product'),
  timed('review', 'Design review', 14, 9, 10.5, 'primary'),
  timed('pairing', 'Pairing', 14, 9.5, 11, 'warning', 'Focus time'),
  timed('lunch', 'Lunch', 14, 12, 13, 'muted'),
  timed('call', 'Call with Ada', 15, 15, 15.5, 'info'),
  timed('retro', 'Retro', 16, 11, 12, 'destructive'),
  timed('demo', 'Demo', 13, 13, 14.5, 'accent'),
  timed('sync', 'Sync', 15, 10, 11, 'secondary'),
  timed('talk', 'Talk', 12, 13, 14, 'tertiary'),
]

const month = [
  ...week,
  timed('a', 'Breakfast', 21, 8, 9, 'tertiary'),
  timed('b', 'Customer call', 21, 10, 11, 'success'),
  timed('c', 'Budget', 21, 11.5, 12, 'warning'),
  timed('d', 'Demo', 21, 14, 15, 'primary'),
  allDay('holiday', 'Public holiday', 26, 26, 'muted'),
]

const long = [
  allDay('l0', 'Company offsite in the mountains with every team and their guests', 14, 14, 'success'),
  timed('l1', 'Quarterly planning with everybody who works on the analytical engine', 14, 9, 11, 'primary', 'Product and research'),
  timed('l2', 'A short call that has a very long name indeed', 14, 11, 11.25, 'info'),
  timed('l3', 'Interview', 14, 13, 13.5, 'warning', 'Hiring'),
]

const busy = [
  timed('o1', 'Design review', 14, 9, 11, 'primary'),
  timed('o2', 'Pairing', 14, 9, 10.5, 'warning'),
  timed('o3', 'Interview', 14, 9.5, 11, 'info'),
  timed('o4', 'Standup', 14, 9, 9.5, 'success'),
  timed('o5', 'Demo', 14, 13, 14, 'accent'),
]

const open = () => {}

const examples: Examples = {
  week: () => <EventCalendar now={now} events={week} onSelectEvent={open} onCreate={open} />,
  month: () => <EventCalendar now={now} events={month} defaultView="month" onSelectEvent={open} onCreate={open} />,
  day: () => <EventCalendar now={now} events={busy} defaultView="day" onSelectEvent={open} onCreate={open} />,
  long: () => <EventCalendar now={now} events={long} defaultView="day" dayStartHour={8} dayEndHour={15} />,
  cascade: () => <EventCalendar now={now} events={busy} eventOverlap="cascade" eventAppearance="tint" onSelectEvent={open} />,
  loading: () => <EventCalendar now={now} events={[]} loading />,
  empty: () => <EventCalendar now={now} events={[]} defaultView="month" weekStartsOn={1} />,
  rtl: () => (
    <div dir="rtl">
      <EventCalendar now={now} events={week} onSelectEvent={open} onCreate={open} />
    </div>
  ),
}

export default examples
