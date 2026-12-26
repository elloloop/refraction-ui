import { LogViewerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const logViewerProps = [
  {
    name: 'logs',
    type: 'LogEntry[]',
    description:
      'The entries, in the order they are shown. Each has a `level` (`debug`, `info`, `warning` or `error`), a `message`, a `timestamp` and, if you like, `data`. Give each an `id` too if entries are ever taken away at the start.',
  },
  {
    name: 'showFilters',
    type: 'boolean',
    default: 'true',
    description: 'Whether the reader can choose which levels are shown.',
  },
  {
    name: 'showCopy',
    type: 'boolean',
    default: 'true',
    description: 'Whether a button copies the entries that are shown.',
  },
  {
    name: 'height',
    type: 'number | string',
    description: 'The height, in px or as a CSS length. Without it, 20rem or what a class says.',
  },
  {
    name: 'renderItem',
    type: '(entry: LogEntry) => ReactNode',
    description: 'Draws an entry yourself (React). The filters and the copy button work as before.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Log'",
    description: 'What a screen reader calls the entries, such as `Log of the server`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the container.',
  },
]

const usageCode = `import { LogViewer, type LogEntry } from '@refraction-ui/react'

const logs: LogEntry[] = [
  { level: 'info', message: 'Application started', timestamp: '2026-01-05T09:12:04Z' },
  {
    level: 'warning',
    message: 'The mail server was slow to answer',
    timestamp: '2026-01-05T09:14:02Z',
    data: { ms: 1204 },
  },
]

export function ServerLog() {
  return <LogViewer logs={logs} height={300} aria-label="Log of the server" />
}`

const astroCode = `---
import { LogViewer } from '@refraction-ui/astro'
const logs = await readLogs()
---

<LogViewer logs={logs} height={300} aria-label="Log of the server" />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-log-viewer-bg: hsl(var(--muted));
  --rfr-log-viewer-radius: 1rem;
  --rfr-log-viewer-font-size: 0.8125rem;
  --rfr-log-viewer-info: hsl(var(--primary));
  --rfr-log-viewer-filter-radius: 9999px;
}`

export default function LogViewerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Log Viewer</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The entries of a log, for the people who look after an app. Each has its time, its level, its message and
          whatever else is known about it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A log</h2>
        <p className="text-sm text-muted-foreground">
          The buttons above the entries show or hide a level. The one at the end copies what is shown, with the data.
        </p>
        <LogViewerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">As it is written</h2>
        <p className="text-sm text-muted-foreground">
          Add entries at the end of <code className="text-xs bg-muted px-1 rounded-sm">logs</code>. Until there are any
          it says so.
        </p>
        <LogViewerExamples section="live" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The entries alone</h2>
        <p className="text-sm text-muted-foreground">
          Without <code className="text-xs bg-muted px-1 rounded-sm">showFilters</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">showCopy</code> there is no toolbar. A{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">height</code> of{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">auto</code> is as tall as the entries.
        </p>
        <LogViewerExamples section="bare" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own entries</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">renderItem</code> draws each entry. The rest stays as it
          is.
        </p>
        <LogViewerExamples section="custom" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          Tab reaches the entries and the arrow keys scroll them. New ones are not announced, as a log may write many a
          second: say the one that matters elsewhere on the page. Times are those of the reader&apos;s time zone. Like a
          terminal the entries run from left to right on every page.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The surface, the type, the filters and the colour of each level are custom properties. Each one left out
          follows the theme, and <code className="text-xs bg-muted px-1 rounded-sm">logViewerTokens</code> lists them
          all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={logViewerProps} />
      </section>
    </div>
  )
}
