import { DatePicker, createDefaultDatePresets } from '@refraction-ui/react-date-picker'
import type { Examples } from '../main'

const june = (day: number, hours = 0, minutes = 0) => new Date(2026, 5, day, hours, minutes)
const today = june(10)

const column = 'flex w-[17.5rem] flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <DatePicker aria-label="Due date" today={today} />
      <DatePicker aria-label="Chosen" today={today} defaultValue={june(18)} />
      <DatePicker aria-label="Invalid" today={today} aria-invalid />
      <DatePicker aria-label="Read only" today={today} defaultValue={june(18)} readOnly />
      <DatePicker aria-label="Disabled" today={today} defaultValue={june(18)} disabled />
    </div>
  ),
  single: () => (
    <div className={column}>
      <DatePicker aria-label="Due date" today={today} defaultValue={june(18)} />
    </div>
  ),
  shortcuts: () => (
    <div className={column}>
      <DatePicker
        aria-label="Due date"
        today={today}
        minDate={june(4)}
        maxDate={june(12)}
        presets={createDefaultDatePresets()}
      />
    </div>
  ),
  time: () => (
    <div className={column}>
      <DatePicker aria-label="Starts" today={today} defaultValue={june(18, 9, 30)} showTime />
    </div>
  ),
  typed: () => (
    <div className={column}>
      <DatePicker aria-label="Due date" today={today} minDate={june(4)} maxDate={june(26)} />
    </div>
  ),
  long: () => (
    <div className={column}>
      <DatePicker
        aria-label="Due date"
        today={today}
        defaultValue={june(18)}
        formatDate={() => 'Thursday, the eighteenth of June 2026'}
      />
      <DatePicker aria-label="Start" today={today} placeholder="Pick the day on which the work should be finished" />
      <DatePicker aria-label="Written" today={today} defaultValue={june(18)} format="DD/MM/YYYY" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <DatePicker aria-label="Due date" today={today} defaultValue={june(18)} />
    </div>
  ),
}
export default examples
