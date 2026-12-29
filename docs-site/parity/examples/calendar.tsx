import { Calendar } from '@refraction-ui/react-calendar'
import type { Examples } from '../main'

const june = (day: number) => new Date(2026, 5, day)
const today = june(10)

const examples: Examples = {
  single: () => <Calendar today={today} defaultSelectedDate={june(18)} />,
  limits: () => (
    <Calendar today={today} minDate={june(4)} maxDate={june(26)} disabledDates={[june(16), june(17)]} />
  ),
  multiple: () => <Calendar today={today} selectionMode="multiple" defaultSelectedDates={[june(9), june(10), june(18)]} />,
  range: () => <Calendar today={today} selectionMode="range" defaultSelectedRange={{ start: june(9), end: june(24) }} />,
  markers: () => (
    <Calendar
      today={today}
      weekStartsOn={1}
      renderEventMarkers={(date) =>
        date.getMonth() === 5 && [4, 10, 18].includes(date.getDate()) && <span className="size-1 rounded-full bg-primary" />
      }
    />
  ),
  rtl: () => (
    <div dir="rtl" className="w-max">
      <Calendar today={today} selectionMode="range" defaultSelectedRange={{ start: june(9), end: june(24) }} />
    </div>
  ),
}
export default examples
