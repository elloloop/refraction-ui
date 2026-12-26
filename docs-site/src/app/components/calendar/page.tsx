import { CalendarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const calendarProps = [
  { name: 'value', type: 'Date', description: 'The selected day, when your state holds it. In Astro it is a string, as every date here: `2026-06-18T12:00:00`.' },
  { name: 'defaultValue', type: 'Date', description: 'The day selected at first, when the calendar keeps it. In Astro `value` does this.' },
  { name: 'onSelect', type: '(date: Date) => void', description: 'Called with the day that was chosen. In Astro listen for the event `rfr-calendar-select`; its `detail` has `date` and `iso`.' },
  { name: 'month', type: 'Date', description: 'Any day of the month to show, when your state holds it. Left out, the calendar opens on the selected day or on today. React only.' },
  { name: 'onMonthChange', type: '(month: Date) => void', description: 'Called with the first day of the month that the arrows or the keyboard went to. React only.' },
  { name: 'minDate', type: 'Date', description: 'The first day that can be chosen.' },
  { name: 'maxDate', type: 'Date', description: 'The last day that can be chosen.' },
  { name: 'disabledDates', type: 'Date[]', description: 'Single days that cannot be chosen.' },
  { name: 'today', type: 'Date', default: 'the current date', description: 'The day marked as today. Pass it when you render on a server, so the server and the browser agree.' },
  { name: 'locale', type: 'string', default: "'en-US'", description: 'The language of the month, the weekdays and the names read out for the days, such as `de-DE`.' },
  { name: 'weekStartsOn', type: '0 | 1 | 2 | 3 | 4 | 5 | 6', default: '0', description: 'The first day of the week: 0 is Sunday, 1 is Monday. `resolveWeekStart(locale)` gives the usual one of a place.' },
  { name: 'labels', type: '{ previousMonth?: string; nextMonth?: string }', default: 'English', description: 'The names of the two arrows for screen readers.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the calendar. It is `class` in Astro. `w-full` makes it as wide as its place.' },
]

const usageCode = `import { useState } from 'react'
import { Calendar } from '@refraction-ui/react'

export function DayOfTheCall() {
  const [day, setDay] = useState<Date>()

  return <Calendar value={day} onSelect={setDay} minDate={new Date()} />
}`

const astroCode = `---
import { Calendar } from '@refraction-ui/astro'
---

<Calendar id="call-day" value="2026-06-18T12:00:00" minDate="2026-06-10T12:00:00" />

<script>
  document.querySelector('#call-day')?.addEventListener('rfr-calendar-select', (event) => {
    const { date } = (event as CustomEvent<{ date: Date; iso: string }>).detail
    console.log(date.toLocaleDateString())
  })
</script>`

const limitsCode = `<Calendar
  minDate={new Date(2026, 5, 4)}
  maxDate={new Date(2026, 7, 21)}
  disabledDates={[new Date(2026, 5, 16), new Date(2026, 5, 17), new Date(2026, 5, 25)]}
/>`

const limitsAstroCode = `<Calendar
  value="2026-06-18T12:00:00"
  minDate="2026-06-04T12:00:00"
  maxDate="2026-08-21T12:00:00"
  disabledDates={['2026-06-16T12:00:00', '2026-06-17T12:00:00', '2026-06-25T12:00:00']}
/>`

const languageCode = `import { Calendar, resolveWeekStart } from '@refraction-ui/react'

<Calendar
  locale="de-DE"
  weekStartsOn={resolveWeekStart('de-DE')}
  labels={{ previousMonth: 'Voriger Monat', nextMonth: 'Nächster Monat' }}
/>`

const languageAstroCode = `---
import { Calendar, resolveWeekStart } from '@refraction-ui/astro'
---

<Calendar
  locale="de-DE"
  weekStartsOn={resolveWeekStart('de-DE')}
  labels={{ previousMonth: 'Voriger Monat', nextMonth: 'Nächster Monat' }}
/>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-calendar-border-width: 0px;
  --rfr-calendar-shadow: var(--shadow-lg);
  --rfr-calendar-radius: 1.25rem;
  --rfr-calendar-gap: 0.375rem;
  --rfr-calendar-day-radius: 9999px;
  --rfr-calendar-day-bg-selected: hsl(var(--foreground));
  --rfr-calendar-day-bg-selected-hover: hsl(var(--foreground) / 0.85);
  --rfr-calendar-day-fg-selected: hsl(var(--background));
}`

export default function CalendarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Calendar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One month of days, always in view, to choose a day from. For a date in a form that opens only when it is
          needed, use the date picker.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Book a day</h2>
        <p className="text-sm text-muted-foreground">
          Choose a day to see its free times. Today is tinted, the chosen day is filled, and the days before today cannot
          be chosen.
        </p>
        <CalendarExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Days that cannot be chosen</h2>
        <p className="text-sm text-muted-foreground">
          Set the first and the last day, and name the single days in between that are taken.
        </p>
        <CalendarExamples section="limits" />
        <CodeBlock frameworks={{ react: limitsCode, astro: limitsAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Languages and weeks</h2>
        <p className="text-sm text-muted-foreground">
          The names follow the language, the first column follows the place, and the arrows turn round where the page
          reads from right to left.
        </p>
        <CalendarExamples section="languages" />
        <CodeBlock frameworks={{ react: languageCode, astro: languageAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keyboard</h2>
        <p className="text-sm text-muted-foreground">
          The days are one stop for the Tab key. The arrow keys go to the next day or week, Home and End to the ends of
          the week, Page Up and Page Down to the same day of another month, with Shift of another year. The month
          follows, days that cannot be chosen are skipped, and Enter or Space selects.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The surface, the days and the arrows are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">calendarTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={calendarProps} />
      </section>
    </div>
  )
}
