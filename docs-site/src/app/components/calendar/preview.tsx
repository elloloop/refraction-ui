'use client'

import type { CSSProperties } from 'react'
import { Calendar } from '@refraction-ui/react-calendar'

/** What the components page shows for Calendar. */
export default function Preview() {
  return (
    <div
      style={{
        '--rfr-calendar-day-size': '1.5rem',
        '--rfr-calendar-day-font-size': '0.75rem',
        '--rfr-calendar-padding': '0.5rem',
        '--rfr-calendar-gap': '1px',
      } as CSSProperties}
    >
      <Calendar today={new Date(2026, 5, 10)} defaultSelectedDate={new Date(2026, 5, 18)} />
    </div>
  )
}
