import { Terminal, type TerminalLine } from '@refraction-ui/react-terminal'
import type { Examples } from '../main'

const kinds: TerminalLine[] = [
  { id: '1', kind: 'command', text: 'pnpm build' },
  { id: '2', kind: 'stdout', text: 'Reading 214 files' },
  { id: '3', kind: 'success', text: 'Built 12 pages' },
  { id: '4', kind: 'info', text: 'Done in 2.4 s' },
  { id: '5', kind: 'command', text: 'python test_sort.py' },
  { id: '6', kind: 'stderr', text: 'AssertionError: expected [3, 2, 1] but got [1, 2, 3]' },
]

const stations = ['Aberdeen', 'Brest', 'Cork', 'Dover', 'Galway', 'Holyhead', 'Kirkwall', 'Lerwick', 'Oban', 'Stornoway']

const many: TerminalLine[] = [
  { id: 'command', kind: 'command', text: 'tide build --year 2027' },
  ...stations.map((name): TerminalLine => ({ id: name, kind: 'stdout', text: `Built the table of ${name}` })),
  { id: 'success', kind: 'success', text: 'Built 10 tables' },
]

const long: TerminalLine[] = [
  { id: '1', kind: 'command', text: 'curl --silent --show-error --location https://example.com/releases/latest/download/checksums.txt' },
  { id: '2', kind: 'stdout', text: 'sha256 9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08 archive.tar.gz' },
  { id: '3', kind: 'stdout', text: '' },
  { id: '4', kind: 'stdout', text: 'name\tsize\tchanged' },
  { id: '5', kind: 'stdout', text: '  indented by two spaces' },
]

const examples: Examples = {
  kinds: () => <Terminal lines={kinds} aria-label="Output of a build" />,
  prompt: () => <Terminal lines={kinds.slice(0, 3)} promptSymbol="❯" aria-label="Output" />,
  scrolls: () => <Terminal lines={many} maxHeight="sm" aria-label="Output of a long build" />,
  long: () => <Terminal lines={long} aria-label="Output" />,
  empty: () => <Terminal lines={[]} aria-label="Output" />,
  large: () => <Terminal lines={many} maxHeight="lg" />,
  rtl: () => (
    <div dir="rtl">
      <Terminal lines={kinds.slice(0, 4)} aria-label="Output" />
    </div>
  ),
}
export default examples
