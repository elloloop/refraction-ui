import { TestResults } from '@refraction-ui/react-test-results'
import type { Examples } from '../main'

const mixed = [
  { id: '1', name: 'adds two numbers', status: 'pass' as const, durationMs: 3 },
  { id: '2', name: 'rounds half up', status: 'fail' as const, durationMs: 12, expected: '3', actual: '2', message: 'Expected 3 but got 2' },
  { id: '3', name: 'handles an empty list', status: 'skip' as const },
  { id: '4', name: 'sorts by name', status: 'pass' as const, durationMs: 1520 },
]

const examples: Examples = {
  mixed: () => <TestResults results={mixed} />,
  passed: () => <TestResults results={[mixed[0], mixed[3]]} />,
  'no-summary': () => <TestResults results={mixed.slice(0, 2)} showSummary={false} />,
  long: () => (
    <TestResults
      results={[
        {
          id: 'a',
          name: 'keeps the order of the people it was given when two of them have the same name and the same day of joining',
          status: 'fail',
          durationMs: 0,
          expected: '["Ada Lovelace", "Grace Hopper", "Alan Turing", "Katherine Johnson", "Barbara Liskov"]',
          actual: '["Grace Hopper", "Ada Lovelace"]\n["Alan Turing"]',
          message: 'The two lists differ from their first place on, and the second one is three people short of the first.',
        },
        { id: 'b', name: 'aVeryLongNameWithoutAnyBreakAtAllThatCannotBeWrappedAnywhereInTheRow', status: 'pass', durationMs: 90000 },
      ]}
    />
  ),
  empty: () => <TestResults results={[]} />,
  rtl: () => (
    <div dir="rtl">
      <TestResults results={mixed} />
    </div>
  ),
}
export default examples
