import * as React from 'react'
import { SlotPicker, type SlotDay } from '@refraction-ui/react-slot-picker'
import { SlotPickerExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/SlotPicker' }
export default meta

const week: SlotDay[] = [
  { id: 'mon', weekday: 'Mon', dayNum: 15 },
  { id: 'tue', weekday: 'Tue', dayNum: 16 },
  { id: 'wed', weekday: 'Wed', dayNum: 17 },
  { id: 'thu', weekday: 'Thu', dayNum: 18 },
  { id: 'fri', weekday: 'Fri', dayNum: 19 },
]

const twoWeeks: SlotDay[] = [
  ...week,
  ...week.map((day) => ({ ...day, id: `${day.id}-next`, dayNum: Number(day.dayNum) + 7 })),
]

const slots = {
  mon: ['9:00 AM', '9:30 AM', '10:00 AM', '11:30 AM', '1:00 PM', '2:30 PM', '4:00 PM'],
  tue: ['10:00 AM', '1:00 PM', '4:00 PM'],
  wed: [],
  'thu-next': ['8:30 AM', '12:00 PM'],
}

/** Chosen, with taken times; nothing chosen yet; a day without times; and more days than fit. */
export const Everything = {
  render: () => (
    <div className="grid max-w-3xl items-start gap-x-10 gap-y-8 sm:grid-cols-2">
      <SlotPicker
        days={week}
        slotsByDay={slots}
        defaultValue={{ dayId: 'mon', slot: '10:00 AM' }}
        disabledSlots={['9:30 AM', '2:30 PM']}
        timezoneLabel="Eastern Time"
      />
      <SlotPicker days={week} slotsByDay={slots} />
      <SlotPicker days={week} slotsByDay={slots} defaultValue={{ dayId: 'wed', slot: '' }} timezoneLabel="Eastern Time" />
      <SlotPicker
        className="w-64"
        days={twoWeeks}
        slotsByDay={slots}
        defaultValue={{ dayId: 'tue', slot: '4:00 PM' }}
        disabledSlots={['4:00 PM']}
        timezoneLabel="Central European Summer Time"
      />
    </div>
  ),
}

/** A brand's own picker, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid max-w-3xl items-start gap-10 sm:grid-cols-2"
      style={{
        '--rfr-slot-picker-day-radius': '999px',
        '--rfr-slot-picker-day-padding-y': '0.875rem',
        '--rfr-slot-picker-slot-radius': '999px',
        '--rfr-slot-picker-slot-height': '2.25rem',
        '--rfr-slot-picker-border': 'transparent',
        '--rfr-slot-picker-bg': 'hsl(var(--muted))',
        '--rfr-slot-picker-bg-selected': 'hsl(var(--foreground))',
        '--rfr-slot-picker-bg-selected-hover': 'hsl(var(--foreground))',
        '--rfr-slot-picker-fg-selected': 'hsl(var(--background))',
        '--rfr-slot-picker-label-font-size': 'var(--font-size-xs,0.75rem)',
        '--rfr-slot-picker-label-font-weight': '500',
      } as React.CSSProperties}
    >
      <SlotPicker
        days={week}
        slotsByDay={slots}
        defaultValue={{ dayId: 'mon', slot: '10:00 AM' }}
        disabledSlots={['9:30 AM', '2:30 PM']}
        timezoneLabel="Eastern Time"
      />
    </div>
  ),
}

export const Basic = { render: () => <SlotPickerExamples section="basic" /> }
export const WithTimezoneLabel = {
  render: () => <SlotPickerExamples section="timezone" />,
}
export const OpenOnADay = { render: () => <SlotPickerExamples section="day" /> }
export const SomeSlotsDisabled = {
  render: () => <SlotPickerExamples section="disabled-slots" />,
}
