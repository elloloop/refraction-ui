'use client'

import * as React from 'react'
import { LogViewer, type LogEntry } from '@refraction-ui/react-log-viewer'

interface LogViewerExamplesProps {
  section: 'basic' | 'live' | 'bare' | 'custom'
}

export const logs: LogEntry[] = [
  { id: '1', level: 'info', message: 'Application started', timestamp: '2026-01-05T09:12:04Z' },
  { id: '2', level: 'debug', message: 'Connecting to the database', timestamp: '2026-01-05T09:12:05Z' },
  { id: '3', level: 'debug', message: 'Database ready', timestamp: '2026-01-05T09:12:06Z', data: { ms: 640 } },
  { id: '4', level: 'info', message: 'A guest signed in', timestamp: '2026-01-05T09:13:40Z', data: { provider: 'email', plan: 'free' } },
  { id: '5', level: 'warning', message: 'The mail server was slow to answer', timestamp: '2026-01-05T09:14:02Z', data: { ms: 1204 } },
  { id: '6', level: 'error', message: 'The receipt could not be sent', timestamp: '2026-01-05T09:14:09Z', data: { error: 'timeout', tries: 3 } },
]

function LiveLog() {
  const [entries, setEntries] = React.useState<LogEntry[]>([])
  const add = (level: LogEntry['level'], message: string) =>
    setEntries((before) => [...before, { id: String(before.length), level, message, timestamp: Date.now() }])
  const button = 'rounded-md border border-border px-3 py-1.5 text-sm hover:bg-accent hover:text-accent-foreground'
  return (
    <div className="space-y-4">
      <div className="flex flex-wrap gap-2">
        <button type="button" className={button} onClick={() => add('info', 'Saved a draft')}>
          Save
        </button>
        <button type="button" className={button} onClick={() => add('error', 'The network is away')}>
          Fail
        </button>
      </div>
      <LogViewer logs={entries} height={220} aria-label="What you did" />
    </div>
  )
}

export function LogViewerExamples({ section }: LogViewerExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      {section === 'basic' && <LogViewer logs={logs} aria-label="Log of the shop" />}
      {section === 'live' && <LiveLog />}
      {section === 'bare' && (
        <LogViewer
          logs={logs.filter(({ level }) => level === 'error')}
          showFilters={false}
          showCopy={false}
          height="auto"
          aria-label="Errors of the shop"
        />
      )}
      {section === 'custom' && (
        <LogViewer
          logs={logs}
          height={220}
          aria-label="Messages of the shop"
          renderItem={({ level, message }) => (
            <p className="m-0">
              {level === 'error' ? '✗' : '·'} {message}
            </p>
          )}
        />
      )}
    </div>
  )
}
