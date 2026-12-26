import { DatePickerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const datePickerProps = [
  { name: 'value', type: 'Date', description: 'The chosen date. Pass `undefined` for none. Leave it out and the picker keeps the date itself.' },
  { name: 'defaultValue', type: 'Date', description: 'The date a picker without `value` starts with, and goes back to when its form is reset.' },
  { name: 'onChange', type: '(date: Date) => void', description: 'Called with every new date, chosen or typed.' },
  { name: 'onClear', type: '() => void', description: 'Called when the date is deleted from the field.' },
  { name: 'name', type: 'string', description: 'Submits `YYYY-MM-DD` with a form, or `YYYY-MM-DDTHH:mm` with `showTime`, however the date is written in the field.' },
  { name: 'locale', type: 'string', default: "the browser's", description: 'BCP 47 language of the calendar and of what is typed. ISO 8601 is understood in all of them.' },
  { name: 'weekStartsOn', type: '0 | 1 | 2 | 3 | 4 | 5 | 6', default: "the region's", description: 'First day of the week, 0 for Sunday.' },
  { name: 'format', type: 'string', description: 'How the date is written, such as `DD/MM/YYYY`, in place of the form of the locale. With `native` it is shown beside the field.' },
  { name: 'formatDate', type: '(date: Date) => string', description: 'Writes the date in place of `format`, such as "18 juin 2026". It is still typed in the form of `format`, or of the locale. React only: a function cannot reach the browser from Astro.' },
  { name: 'placeholder', type: 'string', default: 'the form of the date', description: 'Shown while there is no date.' },
  { name: 'minDate', type: 'Date', description: 'Earliest day that can be chosen. Presets that fall before it are disabled.' },
  { name: 'maxDate', type: 'Date', description: 'Latest day that can be chosen. Presets that fall after it are disabled.' },
  { name: 'showTime', type: 'boolean', default: 'false', description: 'Asks for a time as well, under the days. A preset keeps the time already chosen.' },
  { name: 'presets', type: 'readonly DatePreset[]', description: 'One-click dates above the days, in order; with `native` under the field. `createDefaultDatePresets()` gives Today, Tomorrow and Next week.' },
  { name: 'presetsLabel', type: 'string', default: "'Date shortcuts'", description: 'Accessible name of the group of presets. Pass it translated.' },
  { name: 'today', type: 'Date', default: 'the current date', description: 'The date the calendar marks and presets resolve against. Pass it when server-rendering presets with `minDate` or `maxDate`, so the server and the browser agree on which are disabled.' },
  { name: 'labels', type: 'Partial<{ chooseDate, time, previousMonth, nextMonth }>', default: 'English', description: 'The words that are not part of a date, translated.' },
  { name: 'invalidMessage', type: 'string | ((reason) => string)', default: 'an English hint', description: 'Shown under the field when what was typed cannot be taken: the reason is `unparseable` or `out-of-range`. Empty text shows none. In Astro, one text or one for each reason.' },
  { name: 'onInvalidChange', type: "(reason: 'unparseable' | 'out-of-range' | null) => void", description: 'Called when what was typed is rejected, and with `null` once that is over. The text stays in the field and `value` stays the date before, so hold a save back meanwhile. A form is held back by itself. In Astro, the event `rfr-date-invalid` with the `reason` in its `detail`.' },
  { name: 'native', type: 'boolean', default: 'false', description: "Uses the browser's own date field and calendar, which look the same in every brand." },
  { name: 'className', type: 'string', description: 'Additional CSS classes, for the box around the field. All other attributes go to the input.' },
]

const datePresetFields = [
  { name: 'id', type: 'string', description: 'Stable identifier, unique within one picker.' },
  { name: 'label', type: 'string', description: 'Visible text, already in the reader\'s language.' },
  { name: 'weekday', type: '0 | 1 | 2 | 3 | 4 | 5 | 6', description: 'Move first to the next occurrence of this weekday (0 is Sunday). Today itself never counts.' },
  { name: 'days', type: 'number', default: '0', description: 'Whole days to add, after moving to the weekday if one is given.' },
]

const defaultPresetOptions = [
  { name: 'labels', type: 'Partial<{ today, tomorrow, nextWeek }>', default: 'English', description: 'Translated labels. Any label left out keeps its English default.' },
  { name: 'weekStartsOn', type: '0 | 1 | 2 | 3 | 4 | 5 | 6', default: '1', description: 'First day of the week in the reader\'s locale, 1 for Monday. Next week is the next one of these.' },
]

const usageCode = `import { useState } from 'react'
import { DatePicker } from '@refraction-ui/react'

export function StartDate() {
  const [date, setDate] = useState<Date>()
  return (
    <>
      <label htmlFor="start">Start date</label>
      <DatePicker id="start" value={date} onChange={setDate} onClear={() => setDate(undefined)} />
    </>
  )
}`

const presetsCode = `import { useState } from 'react'
import { DatePicker, createDefaultDatePresets, type DatePreset } from '@refraction-ui/react'

const presets: DatePreset[] = [
  // Today, Tomorrow and Next week, with labels from your translations.
  ...createDefaultDatePresets({
    labels: { today: t('today'), tomorrow: t('tomorrow'), nextWeek: t('nextWeek') },
    weekStartsOn: 1,
  }),
  // Your own: the next Friday, and two weeks from today.
  { id: 'next-friday', label: t('nextFriday'), weekday: 5 },
  { id: 'in-two-weeks', label: t('inTwoWeeks'), days: 14 },
]

export function DueDate() {
  const [date, setDate] = useState<Date>()
  return (
    <DatePicker
      value={date}
      onChange={setDate}
      presets={presets}
      presetsLabel={t('dateShortcuts')}
    />
  )
}`

const presetsAstroCode = `---
import { DatePicker, createDefaultDatePresets } from '@refraction-ui/astro'

const presets = [
  ...createDefaultDatePresets({ labels: { today: 'Hoy', tomorrow: 'Mañana', nextWeek: 'La próxima semana' } }),
  { id: 'in-two-weeks', label: 'En dos semanas', days: 14 },
]
---

<!-- Presets resolve in the browser, so a statically built page stays correct. -->
<DatePicker name="due" presets={presets} presetsLabel="Atajos de fecha" />

<script>
  // Every new date fires input and change on the input, and this event with the date.
  document.addEventListener('rfr-date-change', (event) => console.log(event.detail.date))
</script>`

const usageAstroCode = `---
import { DatePicker } from '@refraction-ui/astro'
---

<label for="start">Start date</label>
<DatePicker id="start" name="start" minDate="2026-06-01" />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-date-picker-radius: 9999px;
  --rfr-date-picker-bg: hsl(var(--muted));
  --rfr-date-picker-placeholder: hsl(var(--muted-foreground));
  --rfr-date-picker-border: transparent;
  --rfr-date-picker-icon-fg: hsl(var(--primary));
  /* The surface that opens, and its days. */
  --rfr-popover-radius: 1.5rem;
  --rfr-calendar-day-radius: 9999px;
}`

function Code({ children }: { children: React.ReactNode }) {
  return <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
}

export default function DatePickerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Date Picker</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A date that is typed or chosen in a calendar, with an optional time and one-click dates.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Type a date as you would write it: <Code>24.12.</Code>, <Code>24 dec</Code> and <Code>2026-12-24</Code> all do. A click
          opens the calendar and leaves the field ready for typing; the down arrow goes into the days, where the arrow
          keys, Home, End, Page Up and Page Down move. Choosing a day, Escape and a press outside close it.
        </p>
        <DatePickerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: usageAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Presets</h2>
        <p className="text-sm text-muted-foreground">
          One-click dates above the days. Labels are shown as given: pass them translated.
          A preset outside <Code>minDate</Code> or{' '}
          <Code>maxDate</Code> is disabled, and each
          resolves again when chosen, so a page left open past midnight still picks the right day.
        </p>
        <DatePickerExamples section="presets" />
        <CodeBlock frameworks={{ react: presetsCode, astro: presetsAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The browser&apos;s own field</h2>
        <p className="text-sm text-muted-foreground">
          With <Code>native</Code>, the field and the
          calendar are those of the browser, which no brand can change: useful where a phone&apos;s own date wheel is
          wanted. Presets are then buttons after the input in the tab order, so Tab reaches them and Enter or Space
          chooses one.
        </p>
        <DatePickerExamples section="native" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, corners and sizes of the field are custom properties. What opens is a Popover with a Calendar,
          and presets are outline Buttons: each reads its own. Each one left out follows the theme;{' '}
          <Code>datePickerTokens</Code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={datePickerProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DatePreset</h2>
        <p className="text-sm text-muted-foreground">
          A preset is data, not a function, so a server can render it and the browser resolves it against the
          reader&apos;s own date: start from today, move to the next <Code>weekday</Code> if
          one is given, then add <Code>days</Code>.
        </p>
        <PropsTable props={datePresetFields} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">createDefaultDatePresets(options)</h2>
        <PropsTable props={defaultPresetOptions} />
      </section>
    </div>
  )
}
