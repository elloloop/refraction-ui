'use client'

import { SlotPicker } from '@refraction-ui/react-slot-picker'

const days = [
  { id: 'tue', weekday: 'Tue', dayNum: 16 },
  { id: 'wed', weekday: 'Wed', dayNum: 17 },
  { id: 'thu', weekday: 'Thu', dayNum: 18 },
]

const slots = { tue: ['9:30 AM', '11:00 AM', '3:00 PM', '4:30 PM'] }

/** What the components page shows for SlotPicker: a day's free times. */
export default function Preview() {
  return (
    <SlotPicker
      className="w-60"
      days={days}
      slotsByDay={slots}
      defaultValue={{ dayId: 'tue', slot: '11:00 AM' }}
    />
  )
}
