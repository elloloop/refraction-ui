import { SlotPicker } from '@refraction-ui/react-slot-picker'
import type { Examples } from '../main'

const days = [
  { id: '2026-06-15', weekday: 'Mon', dayNum: 15 },
  { id: '2026-06-16', weekday: 'Tue', dayNum: 16 },
  { id: '2026-06-17', weekday: 'Wed', dayNum: 17 },
  { id: '2026-06-18', weekday: 'Thu', dayNum: 18 },
  { id: '2026-06-19', weekday: 'Fri', dayNum: 19 },
]

const times = ['9:00 AM', '10:00 AM', '11:00 AM', '2:00 PM', '3:30 PM', '4:00 PM']

const slotsByDay: Record<string, string[]> = {
  '2026-06-15': times,
  '2026-06-16': times,
  '2026-06-17': ['9:00 AM', '11:00 AM'],
  '2026-06-18': [],
  '2026-06-19': times,
}

const examples: Examples = {
  basic: () => (
    <SlotPicker
      days={days}
      slotsByDay={slotsByDay}
      defaultValue={{ dayId: '2026-06-16', slot: '11:00 AM' }}
      disabledSlots={['10:00 AM']}
      timezoneLabel="London time"
    />
  ),
  unchosen: () => <SlotPicker days={days} slotsByDay={slotsByDay} />,
  none: () => <SlotPicker days={days} slotsByDay={slotsByDay} defaultSelectedDayId="2026-06-18" />,
  long: () => (
    <SlotPicker
      days={[
        ...days,
        { id: '2026-06-22', weekday: 'Mon', dayNum: 22 },
        { id: '2026-06-23', weekday: 'Tue', dayNum: 23 },
        { id: '2026-06-24', weekday: 'Wed', dayNum: 24 },
        { id: '2026-06-25', weekday: 'Thu', dayNum: 25 },
        { id: '2026-06-26', weekday: 'Fri', dayNum: 26 },
      ]}
      slotsByDay={{ '2026-06-15': ['9:00 AM to 10:30 AM', '11:00 AM to 12:30 PM', '2:00 PM to 3:30 PM'] }}
      defaultSelectedDayId="2026-06-15"
      timezoneLabel="Central European Summer Time, two hours ahead of Coordinated Universal Time"
      labels={{ day: 'Pick the day on which you would like to meet', time: 'Pick a time' }}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <SlotPicker
        days={days}
        slotsByDay={slotsByDay}
        defaultValue={{ dayId: '2026-06-16', slot: '11:00 AM' }}
        timezoneLabel="London time"
      />
    </div>
  ),
}

export default examples
