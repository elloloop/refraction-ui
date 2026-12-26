'use client'

import * as React from 'react'
import { SlotPicker } from '@refraction-ui/react-slot-picker'
import type { SlotDay, SlotSelection } from '@refraction-ui/react-slot-picker'

const DAYS: SlotDay[] = [
  { id: '2026-06-15', weekday: 'Mon', dayNum: 15 },
  { id: '2026-06-16', weekday: 'Tue', dayNum: 16 },
  { id: '2026-06-17', weekday: 'Wed', dayNum: 17 },
  { id: '2026-06-18', weekday: 'Thu', dayNum: 18 },
  { id: '2026-06-19', weekday: 'Fri', dayNum: 19 },
]

const SLOTS_BY_DAY: Record<string, string[]> = {
  '2026-06-15': ['9:00 AM', '10:00 AM', '11:00 AM', '2:00 PM', '3:00 PM'],
  '2026-06-16': ['9:30 AM', '11:00 AM', '1:00 PM', '3:00 PM', '4:30 PM'],
  '2026-06-17': [],
  '2026-06-18': ['9:00 AM', '11:00 AM', '3:00 PM', '5:00 PM'],
  '2026-06-19': ['10:00 AM', '2:00 PM'],
}

const longDay = new Intl.DateTimeFormat('en-US', { weekday: 'long', month: 'long', day: 'numeric', timeZone: 'UTC' })

interface SlotPickerExamplesProps {
  section: 'basic' | 'timezone' | 'day' | 'disabled-slots'
}

export function SlotPickerExamples({ section }: SlotPickerExamplesProps) {
  if (section === 'basic') {
    return <BasicExample />
  }

  if (section === 'timezone') {
    return <TimezoneExample />
  }

  if (section === 'day') {
    return <DayExample />
  }

  if (section === 'disabled-slots') {
    return <DisabledSlotsExample />
  }

  return null
}

const box = 'rounded-xl border border-border bg-card p-4 sm:p-8'

function BasicExample() {
  const [selection, setSelection] = React.useState<SlotSelection>({ dayId: '2026-06-16', slot: '11:00 AM' })
  return (
    <div className={box}>
      <div className="mx-auto max-w-md space-y-6">
        <SlotPicker
          days={DAYS}
          slotsByDay={SLOTS_BY_DAY}
          value={selection}
          onChange={setSelection}
          aria-label="Choose a time for your visit"
        />
        <p aria-live="polite" className="border-t border-border pt-4 text-sm text-muted-foreground">
          Your visit is on{' '}
          <span className="font-medium text-foreground">
            {longDay.format(new Date(selection.dayId))} at {selection.slot}
          </span>
          .
        </p>
      </div>
    </div>
  )
}

function TimezoneExample() {
  return (
    <div className={box}>
      <SlotPicker
        className="mx-auto max-w-md"
        days={DAYS}
        slotsByDay={SLOTS_BY_DAY}
        defaultValue={{ dayId: '2026-06-18', slot: '3:00 PM' }}
        timezoneLabel="Eastern Time"
        aria-label="Choose a time for a call"
      />
    </div>
  )
}

function DayExample() {
  return (
    <div className={box}>
      <SlotPicker
        className="mx-auto max-w-md"
        days={DAYS}
        slotsByDay={SLOTS_BY_DAY}
        defaultSelectedDayId="2026-06-15"
        labels={{ day: 'Tag wählen', time: 'Uhrzeit wählen', empty: 'Keine Zeiten an diesem Tag.' }}
        lang="de"
      />
    </div>
  )
}

function DisabledSlotsExample() {
  return (
    <div className={box}>
      <SlotPicker
        className="mx-auto max-w-md"
        days={DAYS}
        slotsByDay={SLOTS_BY_DAY}
        defaultValue={{ dayId: '2026-06-15', slot: '9:00 AM' }}
        disabledSlots={['10:00 AM', '2:00 PM']}
        aria-label="Choose a time that is still free"
      />
    </div>
  )
}
