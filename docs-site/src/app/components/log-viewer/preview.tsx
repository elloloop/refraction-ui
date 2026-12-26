import type * as React from 'react'
import { LogViewer } from '@refraction-ui/react-log-viewer'

/** What the components page shows for LogViewer: one of each level. */
export default function Preview() {
  return (
    <LogViewer
      height="auto"
      aria-label="Example log"
      className="stage-lift w-full"
      logs={[
        { level: 'info', message: 'Ferry service started', timestamp: '2026-01-05T06:00:00Z' },
        { level: 'debug', message: 'Read 14 timetables', timestamp: '2026-01-05T06:00:02Z' },
        { level: 'warning', message: 'High wind at Oban', timestamp: '2026-01-05T07:41:10Z', data: { knots: 38 } },
        { level: 'error', message: 'No signal from the Isle of Mull', timestamp: '2026-01-05T07:52:33Z' },
      ]}
    />
  )
}
