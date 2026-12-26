import * as React from 'react'
import { LogViewer, type LogEntry } from '@refraction-ui/react-log-viewer'

const logs: LogEntry[] = [
  { id: 'start', level: 'debug', message: 'Reading the timetable', timestamp: '2026-01-05T10:00:00Z' },
  { id: 'ready', level: 'info', message: 'Ready', timestamp: '2026-01-05T10:05:00Z', data: { stops: 12, lines: ['A', 'B'] } },
  { id: 'slow', level: 'warning', message: 'The server was slow to answer', timestamp: '2026-01-05T10:15:00Z' },
  { id: 'lost', level: 'error', message: 'No answer\nfrom the <server>', timestamp: '2026-01-05T10:20:00Z', data: { code: 504 } },
]

export const filtered = <LogViewer logs={logs} />

export const bare = (
  <LogViewer logs={logs} showFilters={false} showCopy={false} height={160} aria-label="Log of the timetable" />
)

export const copyOnly = <LogViewer logs={logs} showFilters={false} height="50vh" />

export const empty = <LogViewer logs={[]} />
