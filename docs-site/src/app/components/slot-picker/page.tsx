import { SlotPickerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const slotPickerProps = [
  {
    name: 'days',
    type: 'SlotDay[]',
    description: 'The days to choose from: `{ id, weekday, dayNum }`, with a short name for the weekday.',
  },
  {
    name: 'slotsByDay',
    type: 'Record<string, string[]>',
    description: 'The times of each day, under its `id`. They show as you write them.',
  },
  {
    name: 'value',
    type: 'SlotSelection',
    description: 'The chosen day and time, `{ dayId, slot }`, when your page holds it. In Astro, what is chosen at first.',
  },
  {
    name: 'defaultValue',
    type: 'SlotSelection',
    description: 'What is chosen at first, when the picker holds it. React only.',
  },
  {
    name: 'onChange',
    type: '(selection: SlotSelection) => void',
    description:
      'Called once there is a day and a time. In Astro, listen for `rfr-slot-change`: `event.detail` has the `dayId` and the `slot`.',
  },
  {
    name: 'selectedDayId',
    type: 'string',
    description: 'The day whose times show, when your page holds it. In Astro, the one at first.',
  },
  {
    name: 'defaultSelectedDayId',
    type: 'string',
    description: 'The day whose times show at first, when no time is chosen yet. React only.',
  },
  {
    name: 'onDaySelected',
    type: '(dayId: string) => void',
    description:
      'Called when another day is picked, before there is a time on it, to load its times. In Astro, listen for `rfr-slot-day-change`.',
  },
  {
    name: 'timezoneLabel',
    type: 'string',
    description: 'The time zone, beside the heading of the times.',
  },
  {
    name: 'disabledSlots',
    type: 'string[]',
    default: '[]',
    description: 'Times that show and cannot be chosen, on every day that has them.',
  },
  {
    name: 'labels',
    type: 'Partial<SlotPickerLabels>',
    default: "{ day: 'Pick a day', time: 'Pick a time', empty: 'No times on this day.' }",
    description: 'The words of the picker, for a page in another language.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: 'labels.time',
    description: 'The name of the whole picker for a screen reader.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes, such as a width. In Astro, `class`.',
  },
]

const usageCode = `import { useState } from 'react'
import { SlotPicker, type SlotDay, type SlotSelection } from '@refraction-ui/react'

const days: SlotDay[] = [
  { id: '2026-06-15', weekday: 'Mon', dayNum: 15 },
  { id: '2026-06-16', weekday: 'Tue', dayNum: 16 },
]

const slotsByDay = {
  '2026-06-15': ['9:00 AM', '10:00 AM', '2:00 PM'],
  '2026-06-16': ['11:00 AM', '3:00 PM'],
}

export function VisitTime() {
  const [visit, setVisit] = useState<SlotSelection>()

  return (
    <SlotPicker
      aria-label="Choose a time for your visit"
      days={days}
      slotsByDay={slotsByDay}
      value={visit}
      onChange={setVisit}
      timezoneLabel="Eastern Time"
    />
  )
}`

const astroCode = `---
import { SlotPicker } from '@refraction-ui/astro'

const days = [
  { id: '2026-06-15', weekday: 'Mon', dayNum: 15 },
  { id: '2026-06-16', weekday: 'Tue', dayNum: 16 },
]

const slotsByDay = {
  '2026-06-15': ['9:00 AM', '10:00 AM', '2:00 PM'],
  '2026-06-16': ['11:00 AM', '3:00 PM'],
}
---

<form>
  <SlotPicker
    aria-label="Choose a time for your visit"
    days={days}
    slotsByDay={slotsByDay}
    selectedDayId="2026-06-15"
    timezoneLabel="Eastern Time"
  />
  <input type="hidden" name="visit" />
</form>

<script>
  document.addEventListener('rfr-slot-change', (event) => {
    const { dayId, slot } = (event as CustomEvent).detail
    const visit = document.querySelector<HTMLInputElement>('[name=visit]')
    if (visit) visit.value = dayId + ' ' + slot
  })
</script>`

const brandCode = `:root {
  --rfr-slot-picker-day-radius: 999px;
  --rfr-slot-picker-slot-radius: 999px;
  --rfr-slot-picker-slot-height: 2.25rem;
  --rfr-slot-picker-border: transparent;
  --rfr-slot-picker-bg: hsl(var(--muted));
}`

export default function SlotPickerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Slot Picker</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          For booking: a row of days, and under it the times that are free on the chosen one. To pick any date at all, use a
          Calendar or a Date Picker.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Pick a day, then a time. The times change with the day, and a day without any, such as Wednesday here, says so.
        </p>
        <SlotPickerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a time zone</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">timezoneLabel</code> stands beside the heading of the times. It is
          only a label: give the times in that zone.
        </p>
        <SlotPickerExamples section="timezone" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Open on a day</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">defaultSelectedDayId</code> shows the times of a day before one is
          chosen, and <code className="text-xs bg-muted px-1 rounded">onDaySelected</code> tells which day is picked next,
          so that its times can be loaded. <code className="text-xs bg-muted px-1 rounded">labels</code> has the words for
          another language.
        </p>
        <SlotPickerExamples section="day" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Times that are taken</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">disabledSlots</code> keeps a time in view that nobody can choose,
          here 10:00 AM and 2:00 PM. To take a time away from one day alone, leave it out of that day.
        </p>
        <SlotPickerExamples section="disabled-slots" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour and size is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">slotPickerTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={slotPickerProps} />
      </section>
    </div>
  )
}
