import { TimePicker } from '@refraction-ui/react-time-picker'
import type { Examples } from '../main'

const column = 'flex w-60 flex-col gap-4'
const at = (hours: number, minutes = 0) => hours * 60 + minutes

const examples: Examples = {
  states: () => (
    <div className={column}>
      <TimePicker aria-label="Starts" placeholder="Pick a time" />
      <TimePicker aria-label="Chosen" defaultValue={at(9, 30)} />
      <TimePicker aria-label="Invalid" defaultValue={at(9, 30)} aria-invalid />
      <TimePicker aria-label="Read only" defaultValue={at(9, 30)} readOnly />
      <TimePicker aria-label="Disabled" defaultValue={at(9, 30)} disabled />
      <TimePicker aria-label="Twenty four" defaultValue={at(21, 30)} use24HourClock />
      <TimePicker aria-label="Long" placeholder="Pick the time at which the meeting should start" />
    </div>
  ),
  single: () => (
    <div className={column}>
      <TimePicker aria-label="Starts" defaultValue={at(9, 30)} />
    </div>
  ),
  end: () => (
    <div className={column}>
      <TimePicker aria-label="Ends" start={at(9, 30)} step={30} defaultValue={at(11)} />
    </div>
  ),
  limits: () => (
    <div className={column}>
      <TimePicker aria-label="Starts" min={at(9)} max={at(10)} />
    </div>
  ),
  low: () => (
    <div className={column} style={{ marginTop: 600 }}>
      <TimePicker aria-label="Late" defaultValue={at(18)} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <TimePicker aria-label="Starts" start={at(9)} step={30} defaultValue={at(10)} />
    </div>
  ),
}
export default examples
