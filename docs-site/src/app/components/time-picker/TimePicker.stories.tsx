import * as React from 'react'
import { TimePicker, type TimePickerProps } from '@refraction-ui/react-time-picker'
import { TimePickerExamples } from './examples'

const meta = { title: 'Inputs/TimePicker' }
export default meta

const at = (hours: number, minutes = 0) => hours * 60 + minutes

/** A picker with a label, and words under it when it has any. */
function Labelled({ label, error, ...props }: TimePickerProps & { label: string; error?: string }) {
  const id = React.useId()
  return (
    <div>
      <label htmlFor={id} className="mb-1.5 block text-sm font-medium text-foreground">{label}</label>
      <TimePicker
        id={id}
        use24HourClock={false}
        aria-invalid={error ? true : undefined}
        aria-describedby={error && `${id}-error`}
        {...props}
      />
      {error && (
        <p id={`${id}-error`} className="mt-1.5 text-xs text-[color:hsl(var(--destructive-text,var(--destructive)))]">
          {error}
        </p>
      )}
    </div>
  )
}

// In place, so that every picture has room for it.
const listInPlace =
  '[&_[role=listbox]]:!relative [&_[role=listbox]]:!inset-auto [&_[role=listbox]]:!mb-0 [&_[role=listbox]]:!mt-1'

/** One that opens itself. */
function Open(props: TimePickerProps & { label: string }) {
  const ref = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => ref.current?.querySelector('input')?.click(), [])
  return (
    <div ref={ref} className={listInPlace}>
      <Labelled {...props} />
    </div>
  )
}

const grid = 'grid max-w-3xl gap-x-6 gap-y-5 sm:grid-cols-3'

/** The list with a chosen time, with lengths of time and with few of them, then every state of the field. */
export const Everything = {
  render: () => (
    <div className={grid}>
      <Open label="Starts" defaultValue={at(9, 30)} />
      <Open label="Ends" defaultValue={at(11)} start={at(10)} />
      <Open label="Office hours" defaultValue={at(9)} min={at(9)} max={at(11)} step={60} use24HourClock />
      <Labelled label="Reminder" placeholder="e.g. 9:30" />
      <Labelled label="Standup" defaultValue={at(9, 45)} />
      <Labelled label="Lunch" defaultValue={at(16)} error="Lunch is between 11:00 AM and 2:00 PM." />
      <Labelled label="Doors open" readOnly defaultValue={at(18, 30)} />
      <Labelled label="Closed on Sundays" disabled defaultValue={at(17)} />
      <Labelled label="Always" className="w-28" locale="de-DE" use24HourClock={undefined} defaultValue={at(21, 30)} />
    </div>
  ),
}

/** A brand's own picker, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className={grid}
      style={{
        '--rfr-time-picker-radius': '999px',
        '--rfr-time-picker-bg': 'hsl(var(--muted))',
        '--rfr-time-picker-placeholder': 'hsl(var(--foreground) / 0.75)',
        '--rfr-time-picker-border': 'transparent',
        '--rfr-time-picker-shadow': 'none',
        '--rfr-time-picker-height': '2.75rem',
        '--rfr-time-picker-padding-x': '1.25rem',
        '--rfr-time-picker-icon-fg': 'hsl(var(--primary))',
        '--rfr-time-picker-list-height': '11rem',
        '--rfr-menu-radius': '1.25rem',
        '--rfr-menu-item-padding-x': '1rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--primary))',
        '--rfr-menu-item-fg-active': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <Open label="Starts" defaultValue={at(9, 30)} />
      <Labelled label="Ends" defaultValue={at(10)} />
      <Labelled label="Reminder" placeholder="e.g. 9:30" />
    </div>
  ),
}

export const Basic = { render: () => <TimePickerExamples section="basic" /> }
export const MinMaxAndStep = { render: () => <TimePickerExamples section="range" /> }
export const MeetingStartAndEnd = { render: () => <TimePickerExamples section="meeting" /> }
export const LocaleHourCycle = { render: () => <TimePickerExamples section="locale" /> }
export const Validation = { render: () => <TimePickerExamples section="invalid" /> }
export const States = { render: () => <TimePickerExamples section="states" /> }
