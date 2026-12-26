import { TestResults } from '@refraction-ui/react-test-results'

/** What the components page shows for TestResults. */
export default function Preview() {
  return (
    <TestResults
      className="w-64"
      results={[
        { id: '1', name: 'adds numbers', status: 'pass', durationMs: 3 },
        { id: '2', name: 'handles overflow', status: 'fail', durationMs: 12 },
        { id: '3', name: 'rounds halves', status: 'skip' },
      ]}
    />
  )
}
