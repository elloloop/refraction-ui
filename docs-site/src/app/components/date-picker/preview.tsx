'use client'

import { DatePicker, createDefaultDatePresets } from '@refraction-ui/react-date-picker'

const today = new Date(2026, 5, 10)
const presets = createDefaultDatePresets()

/** What the components page shows for DatePicker. */
export default function Preview() {
  return (
    <div className="w-60">
      <label htmlFor="date-picker-preview" className="mb-1.5 block text-sm font-medium text-foreground">
        Due date
      </label>
      <DatePicker
        id="date-picker-preview"
        className="w-full"
        value={new Date(2026, 5, 18)}
        today={today}
        presets={presets}
      />
    </div>
  )
}
