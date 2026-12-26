'use client'

import { TimePicker } from '@refraction-ui/react-time-picker'

const label = 'w-12 shrink-0 text-sm font-medium text-foreground'

/** What the components page shows for TimePicker: a meeting's start and end. */
export default function Preview() {
  return (
    <div className="w-60 space-y-3">
      <div className="flex items-center gap-2">
        <label htmlFor="time-picker-preview-start" className={label}>Starts</label>
        <TimePicker id="time-picker-preview-start" defaultValue={10 * 60} use24HourClock={false} />
      </div>
      <div className="flex items-center gap-2">
        <label htmlFor="time-picker-preview-end" className={label}>Ends</label>
        <TimePicker id="time-picker-preview-end" defaultValue={11 * 60 + 30} start={10 * 60} use24HourClock={false} />
      </div>
    </div>
  )
}
