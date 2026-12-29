import { LogViewer } from '@refraction-ui/react-log-viewer'
import type { Examples } from '../main'

const at = (second: number) => new Date(2026, 0, 15, 9, 5, second)
const logs = [
  { id: '1', level: 'debug' as const, message: 'Reading the settings', timestamp: at(0) },
  { id: '2', level: 'info' as const, message: 'Server started on port 8080', timestamp: at(1) },
  { id: '3', level: 'warning' as const, message: 'The cache is nearly full', timestamp: at(7), data: { used: 92, limit: 100 } },
  { id: '4', level: 'error' as const, message: 'Could not reach the database', timestamp: at(12), data: { attempt: 3, hosts: ['primary', 'replica'] } },
]

const examples: Examples = {
  all: () => <LogViewer logs={logs} />,
  plain: () => <LogViewer logs={logs.slice(0, 2)} showFilters={false} showCopy={false} />,
  long: () => (
    <LogViewer
      logs={[
        { id: 'a', level: 'error', message: 'The request from Ada Lovelace for the report of the whole year could not be finished because the service that draws the charts did not answer in time', timestamp: at(20) },
        { id: 'b', level: 'info', message: 'https://example.com/a/very/long/address/without/any/space/at/all/that/has/to/break/somewhere', timestamp: at(21), data: { startedAt: new Date(2026, 0, 15, 9, 0, 0), note: 'two\nlines' } },
      ]}
    />
  ),
  many: () => (
    <LogViewer
      logs={Array.from({ length: 20 }, (_, index) => ({ id: String(index), level: 'info' as const, message: `Step ${index + 1} of 20`, timestamp: at(index) }))}
    />
  ),
  'tall-parent': () => (
    <div style={{ height: 500 }}>
      <LogViewer logs={logs} />
    </div>
  ),
  height: () => <LogViewer logs={logs} height={200} />,
  empty: () => <LogViewer logs={[]} />,
  rtl: () => (
    <div dir="rtl">
      <LogViewer logs={logs} />
    </div>
  ),
}
export default examples
