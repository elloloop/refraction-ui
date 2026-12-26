import type * as React from 'react'
import { EventCalendarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const eventCalendarProps = [
  {
    name: 'events',
    type: 'EventCalendarEvent[]',
    description: 'What is in the calendar, in the time zone it shows. See “An event” below.',
  },
  {
    name: 'now',
    type: '{ date: string; minutes: number }',
    description:
      'What time it is there. It marks today, draws the line, and is where Today leads. The calendar reads no clock itself.',
  },
  {
    name: 'view',
    type: "'day' | 'week' | 'month'",
    description: 'The view, when your app holds it.',
  },
  {
    name: 'defaultView',
    type: "'day' | 'week' | 'month'",
    default: "'week'",
    description: 'The view it starts with, when the calendar holds it.',
  },
  {
    name: 'onViewChange',
    type: '(view: EventCalendarView) => void',
    description: 'Called when the reader changes the view, also with “+2 more”.',
  },
  {
    name: 'date',
    type: 'string',
    description: 'A day of the period on show, as `YYYY-MM-DD`, when your app holds it.',
  },
  {
    name: 'defaultDate',
    type: 'string',
    default: 'now.date',
    description: 'The day it starts with, when the calendar holds it.',
  },
  {
    name: 'onDateChange',
    type: '(date: string) => void',
    description: 'Called when the reader goes to another day, week or month.',
  },
  {
    name: 'onCreate',
    type: '(range: EventCalendarCreateRange) => void',
    description:
      'Called with `{ start, end, allDay }` when an empty time is clicked, dragged over, or chosen with Enter or Space. `end` is the first moment after it. Without it an empty time does nothing.',
  },
  {
    name: 'onSelectEvent',
    type: '(event: EventCalendarEvent, element: HTMLButtonElement) => void',
    description:
      'Called when an event is clicked, or chosen with Enter or Space. `element` is its button, to open something next to it. Without it the events are only read.',
  },
  {
    name: 'loading',
    type: 'boolean',
    default: 'false',
    description: 'The events are on their way. Blocks stand for them where there are none yet; those there are stay.',
  },
  {
    name: 'weekStartsOn',
    type: '0 | 1 | 2 | 3 | 4 | 5 | 6',
    default: '0',
    description: 'The day a week starts with. `0` is Sunday, `1` is Monday.',
  },
  {
    name: 'locale',
    type: 'string',
    default: "'en-US'",
    description: 'How dates and times are written, such as `de-DE`.',
  },
  {
    name: 'labels',
    type: 'Partial<EventCalendarLabels>',
    description: 'All other words, those for screen readers too.',
  },
  {
    name: 'dayStartHour',
    type: 'number',
    default: '0',
    description: 'The first hour of a day or week, from 0 to 23. It is earlier when an event would not be seen.',
  },
  {
    name: 'dayEndHour',
    type: 'number',
    default: '24',
    description: 'The hour a day or week ends at, from 1 to 24. It is later when an event would not be seen.',
  },
  {
    name: 'slotMinutes',
    type: 'number',
    default: '30',
    description: 'The minutes from line to line. A new event starts and ends on one.',
  },
  {
    name: 'maxEventsPerCell',
    type: 'number',
    default: '3',
    description: 'The rows a day of a month has. With more events than that, the last one says how many are left.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'More classes for the calendar. Any other attribute goes to the same element.',
  },
]

const eventShape = [
  { name: 'id', type: 'string', description: 'Its own, and always the same.' },
  { name: 'title', type: 'string', description: 'What it is called.' },
  {
    name: 'start',
    type: '{ date: string; minutes: number }',
    description: 'When it starts: a day as `YYYY-MM-DD`, and the minutes since its midnight.',
  },
  {
    name: 'end',
    type: '{ date: string; minutes: number }',
    description: 'The first moment after it. An event that ends at midnight is not on the next day.',
  },
  {
    name: 'allDay',
    type: 'boolean',
    description: 'Puts it in the row above the hours. A timed event of 24 hours or more goes there too.',
  },
  {
    name: 'color',
    type: "'primary' | 'secondary' | 'tertiary' | 'accent' | 'success' | 'warning' | 'info' | 'destructive' | 'muted'",
    default: "'primary'",
    description: 'A color of the theme, with the text color that belongs to it.',
  },
  {
    name: 'category',
    type: 'string',
    description: 'What the color means, such as “Hiring”. It is shown where there is room, and always read out.',
  },
]

const usageCode = `import {
  EventCalendar,
  type EventCalendarCreateRange,
  type EventCalendarDateTime,
} from '@refraction-ui/react'

interface Meeting {
  id: string
  title: string
  startsAt: string
  endsAt: string
}

interface TeamCalendarProps {
  meetings: Meeting[]
  now: Date
  timeZone: string
  onAdd: (range: EventCalendarCreateRange) => void
  onOpen: (id: string) => void
}

// A moment as the clocks of a time zone show it.
function inZone(moment: Date, timeZone: string): EventCalendarDateTime {
  const format = new Intl.DateTimeFormat('en-US', {
    timeZone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    hourCycle: 'h23',
  })
  const part = Object.fromEntries(format.formatToParts(moment).map(({ type, value }) => [type, value]))
  return {
    date: \`\${part.year}-\${part.month}-\${part.day}\`,
    minutes: Number(part.hour) * 60 + Number(part.minute),
  }
}

export function TeamCalendar({ meetings, now, timeZone, onAdd, onOpen }: TeamCalendarProps) {
  return (
    <EventCalendar
      events={meetings.map(({ id, title, startsAt, endsAt }) => ({
        id,
        title,
        start: inZone(new Date(startsAt), timeZone),
        end: inZone(new Date(endsAt), timeZone),
      }))}
      now={inZone(now, timeZone)}
      weekStartsOn={1}
      dayStartHour={9}
      dayEndHour={17}
      onCreate={onAdd}
      onSelectEvent={(event) => onOpen(event.id)}
    />
  )
}`

const loadingCode = `<EventCalendar events={meetings ?? []} now={now} loading={!meetings} />`

const besideCode = `<EventCalendar
  events={events}
  now={now}
  onSelectEvent={(event, element) => setDetails({ event, at: element.getBoundingClientRect() })}
/>`

const languageCode = `<EventCalendar
  events={events}
  now={now}
  weekStartsOn={1}
  locale="de-DE"
  labels={{
    today: 'Heute',
    views: { day: 'Tag', week: 'Woche', month: 'Monat' },
    allDay: 'Ganztägig',
    more: (count) => \`+\${count} weitere\`,
    // calendar, previous, next, viewSwitch, time, showMore, eventCount and loading are read out.
  }}
/>`

const brandCode = `/* On :root for every calendar, or on any element around one. */
:root {
  --rfr-event-calendar-radius: 1.5rem;
  --rfr-event-calendar-hour-height: 3rem;
  --rfr-event-calendar-grid-max-height: 32rem;
  --rfr-event-calendar-day-width: 7rem;
  --rfr-event-calendar-half-hour-border: transparent;
  --rfr-event-calendar-now-color: hsl(var(--primary));

  /* Events: a tint with a bar, in place of a full color. */
  --rfr-event-calendar-event-bar: hsl(var(--primary));
  --rfr-event-calendar-event-primary-bg: hsl(var(--primary) / 0.2);
  --rfr-event-calendar-event-primary-fg: hsl(var(--foreground));
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function EventCalendarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Event Calendar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The meetings of a day, a week or a month. Events at the same time stand side by side, and a new one is drawn
          with the pointer or the keyboard.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <EventCalendarExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          A time is a day and the minutes since its midnight, in the time zone you show. Your app does that step once, so
          the calendar is the same on the server, in the browser and on the day the clocks change.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Month</h2>
        <p className="text-sm text-muted-foreground">
          A day has room for three events, or for as many as <Code>maxEventsPerCell</Code> says. With more, the last row
          says how many are left, and opens that day.
        </p>
        <EventCalendarExamples section="month" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Day</h2>
        <p className="text-sm text-muted-foreground">
          <Code>dayStartHour</Code> and <Code>dayEndHour</Code> leave out the hours nobody works. An event in one of
          them brings back the hours it needs, so none is lost. <Code>slotMinutes</Code> is 15 here. On a phone, where a
          week scrolls sideways, this is the view to start with.
        </p>
        <EventCalendarExamples section="day" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While it loads</h2>
        <p className="text-sm text-muted-foreground">
          With <Code>loading</Code>, blocks stand for the events of a period that has none yet, and screen readers hear
          it. Nothing moves when the events come, and the reader can go on to another week meanwhile.
        </p>
        <EventCalendarExamples section="loading" />
        <CodeBlock frameworks={{ react: loadingCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Details next to an event</h2>
        <p className="text-sm text-muted-foreground">
          <Code>onSelectEvent</Code> also gets the button that was pressed. Place a card beside it, and give focus back to
          it when the card closes.
        </p>
        <CodeBlock frameworks={{ react: besideCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In another language</h2>
        <p className="text-sm text-muted-foreground">
          <Code>locale</Code> writes the dates and times, <Code>labels</Code> all other words.
        </p>
        <EventCalendarExamples section="language" />
        <CodeBlock frameworks={{ react: languageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The height of an hour, the lines, today, the line at the time it is now and both colors of every kind of event
          are custom properties. Each one left out follows the theme; <Code>eventCalendarTokens</Code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The grid is one Tab stop, and so is every event in it. In the grid the arrow keys move by a day, and by a slot
            or a week; Home and End go to the ends of the week, or of the day in the day view; Page Up and Page Down go a
            whole period back or on. Where the text runs from right to left, the days and the arrow keys do too.
          </li>
          <li>Enter or Space on an empty time adds an event there, as a click does.</li>
          <li>
            Every event is a button that reads out its title, time, day and category: “Standup, 9:00 AM – 9:30 AM,
            Wednesday, October 14, 2026, Team”. The arrow keys go from one to the next in order of time, and Escape goes
            back to the grid.
          </li>
          <li>
            Color is never alone: today has a circle, and an event has its title. Give events a <Code>category</Code> where
            their colors mean something.
          </li>
          <li>On a touch screen a tap adds an event, and a drag scrolls.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={eventCalendarProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">An event</h2>
        <PropsTable props={eventShape} />
      </section>
    </div>
  )
}
