'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { TimePicker, formatTime } from '@refraction-ui/react-time-picker'

export type TimePickerExampleSection = 'meeting' | 'basic' | 'range' | 'locale' | 'invalid' | 'states' | 'branded'

interface TimePickerExamplesProps {
  section: TimePickerExampleSection
}

const MINUTES_PER_HOUR = 60
const at = (hours: number, minutes = 0) => hours * MINUTES_PER_HOUR + minutes

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'
const field = 'flex w-full max-w-[12rem] flex-col gap-1.5'
const labelClass = 'text-sm font-medium text-foreground'

export function TimePickerExamples({ section }: TimePickerExamplesProps) {
  switch (section) {
    case 'basic':
      return <BasicExample />
    case 'range':
      return <RangeExample />
    case 'meeting':
      return <MeetingExample />
    case 'locale':
      return <LocaleExample />
    case 'invalid':
      return <InvalidExample />
    case 'states':
      return <StatesExample />
    case 'branded':
      return <BrandedExample />
    default:
      return null
  }
}

function BasicExample() {
  const [value, setValue] = React.useState<number | null>(at(9, 30))
  return (
    <div className={`${frame} space-y-3`}>
      <div className={field}>
        <label htmlFor="tp-basic" className={labelClass}>
          Reminder
        </label>
        <TimePicker id="tp-basic" value={value} onValueChange={setValue} use24HourClock={false} />
      </div>
      <p className="text-sm text-muted-foreground">
        {value === null ? 'No reminder' : `The value is ${value}: minutes since midnight`}
      </p>
    </div>
  )
}

function RangeExample() {
  return (
    <div className={frame}>
      <div className={field}>
        <label htmlFor="tp-range" className={labelClass}>
          Office hours
        </label>
        <TimePicker
          id="tp-range"
          defaultValue={at(9)}
          min={at(9)}
          max={at(17)}
          step={30}
          use24HourClock={false}
          aria-describedby="tp-range-help"
        />
        <p id="tp-range-help" className="text-xs text-muted-foreground">
          Every half hour, 9 to 5
        </p>
      </div>
    </div>
  )
}

function MeetingExample() {
  const [start, setStart] = React.useState<number | null>(at(10))
  const [end, setEnd] = React.useState<number | null>(at(10, 30))
  const handleStart = (next: number | null) => {
    setStart(next)
    // An end at or before the new start is no longer a valid end, so clear it.
    if (next !== null && end !== null && end <= next) setEnd(null)
  }
  return (
    <div className={`${frame} space-y-3`}>
      <div className="flex flex-wrap items-end gap-4">
        <div className={field}>
          <label htmlFor="tp-start" className={labelClass}>
            Starts
          </label>
          <TimePicker id="tp-start" value={start} onValueChange={handleStart} use24HourClock={false} />
        </div>
        <div className={field}>
          <label htmlFor="tp-end" className={labelClass}>
            Ends
          </label>
          <TimePicker
            id="tp-end"
            value={end}
            onValueChange={setEnd}
            start={start ?? undefined}
            min={start === null ? undefined : start + 1}
            use24HourClock={false}
          />
        </div>
      </div>
      <p className="text-sm text-muted-foreground">
        {start !== null && end !== null
          ? `${formatTime(start, { hourCycle: 12 })} – ${formatTime(end, { hourCycle: 12 })}`
          : 'Pick a start and an end'}
      </p>
    </div>
  )
}

function LocaleExample() {
  return (
    <div className={`${frame} flex flex-wrap gap-4`}>
      {['en-US', 'en-GB', 'de-DE'].map((locale) => (
        <div key={locale} className={field}>
          <label htmlFor={`tp-${locale}`} className={labelClass}>
            {locale}
          </label>
          <TimePicker id={`tp-${locale}`} locale={locale} defaultValue={at(21, 30)} />
        </div>
      ))}
    </div>
  )
}

function InvalidExample() {
  const [isInvalid, setIsInvalid] = React.useState(false)
  return (
    <div className={frame}>
      <div className={field}>
        <label htmlFor="tp-invalid" className={labelClass}>
          Lunch
        </label>
        <TimePicker
          id="tp-invalid"
          min={at(11)}
          max={at(14)}
          use24HourClock={false}
          placeholder="Try 9:75, or 4pm"
          invalidMessage={(reason) =>
            reason === 'out-of-range'
              ? 'Lunch is between 11:00 AM and 2:00 PM.'
              : 'That is not a time. Try 12:30 or 1pm.'
          }
          onInvalidChange={(reason) => setIsInvalid(reason !== null)}
        />
        <Button size="sm" className="mt-2 self-start" disabled={isInvalid}>
          Save
        </Button>
      </div>
    </div>
  )
}

function StatesExample() {
  return (
    <div className={`${frame} flex flex-wrap gap-4`}>
      <div className={field}>
        <label htmlFor="tp-empty" className={labelClass}>
          Empty
        </label>
        <TimePicker id="tp-empty" use24HourClock={false} placeholder="e.g. 9:30" />
      </div>
      <div className={field}>
        <label htmlFor="tp-readonly" className={labelClass}>
          Read-only
        </label>
        <TimePicker id="tp-readonly" use24HourClock={false} readOnly defaultValue={at(18, 30)} />
      </div>
      <div className={field}>
        <label htmlFor="tp-disabled" className={labelClass}>
          Disabled
        </label>
        <TimePicker id="tp-disabled" use24HourClock={false} disabled defaultValue={at(17)} />
      </div>
    </div>
  )
}

const brand = {
  '--rfr-time-picker-radius': '999px',
  '--rfr-time-picker-bg': 'hsl(var(--muted))',
  '--rfr-time-picker-border': 'transparent',
  '--rfr-time-picker-padding-x': '1.25rem',
  '--rfr-time-picker-icon-fg': 'hsl(var(--primary))',
  '--rfr-time-picker-list-height': '11rem',
  '--rfr-menu-item-bg-active': 'hsl(var(--primary))',
  '--rfr-menu-item-fg-active': 'hsl(var(--primary-foreground))',
} as React.CSSProperties

function BrandedExample() {
  return (
    <div className={frame} style={brand}>
      <div className={field}>
        <label htmlFor="tp-branded" className={labelClass}>
          Table for two
        </label>
        <TimePicker id="tp-branded" use24HourClock={false} defaultValue={at(19, 30)} step={30} />
      </div>
    </div>
  )
}
