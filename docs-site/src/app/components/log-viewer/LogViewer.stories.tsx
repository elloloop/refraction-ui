import type * as React from 'react'
import { LogViewer } from '@refraction-ui/react-log-viewer'
import { LogViewerExamples, logs } from './examples'

const meta = { title: 'Editors & IDE/Log Viewer' }
export default meta

export const Basic = {
  render: () => <LogViewerExamples section="basic" />,
}

export const YourOwnEntries = {
  render: () => <LogViewerExamples section="custom" />,
}

const long = {
  level: 'warning' as const,
  message:
    'https://example.com/almanac/winter/2031?edition=pocket&paper=thin&language=en answered after 12 seconds,\nwhich is longer than a reader waits',
  timestamp: '2026-01-05T09:15:00Z',
  data: { address: { host: 'example.com', path: '/almanac/winter/2031' }, tries: [1, 2, 3] },
}

/** Every level, long words, a narrow one, one with nothing in it, and one from right to left. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-6 lg:grid-cols-2">
      <LogViewer logs={[...logs, long]} aria-label="Wide" />
      <div className="max-w-xs">
        <LogViewer logs={[...logs, long]} aria-label="Narrow" />
      </div>
      <LogViewer logs={[]} height={160} aria-label="Nothing yet" />
      <div dir="rtl">
        <LogViewer logs={logs} height={220} aria-label="From right to left" />
      </div>
    </div>
  ),
}

/** A brand's own log, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-xl"
      style={
        {
          '--rfr-log-viewer-bg': 'hsl(var(--muted))',
          '--rfr-log-viewer-border-width': '0px',
          '--rfr-log-viewer-radius': '1rem',
          '--rfr-log-viewer-padding': '1.25rem',
          '--rfr-log-viewer-toolbar-padding-x': '1.25rem',
          '--rfr-log-viewer-toolbar-padding-y': '0.75rem',
          '--rfr-log-viewer-row-gap': '0.625rem',
          '--rfr-log-viewer-font-size': '0.8125rem',
          '--rfr-log-viewer-info': 'hsl(var(--primary-text,var(--primary)))',
          '--rfr-log-viewer-filter-bg': 'hsl(var(--background))',
          '--rfr-log-viewer-filter-fg': 'hsl(var(--foreground))',
          '--rfr-log-viewer-filter-radius': '9999px',
        } as React.CSSProperties
      }
    >
      <LogViewer logs={logs} aria-label="Branded" />
    </div>
  ),
}
