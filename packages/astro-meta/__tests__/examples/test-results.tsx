import { TestResults } from '@refraction-ui/react-test-results'

const results = [
  { id: 'adds', name: 'adds two numbers', status: 'pass' as const, durationMs: 4 },
  { id: 'divides', name: 'divides by zero', status: 'fail' as const, expected: 'Infinity', actual: '0', message: 'Not the same' },
  { id: 'rounds', name: 'rounds down', status: 'skip' as const },
]

export const some = <TestResults results={results} />

export const passed = <TestResults results={results.slice(0, 1)} showSummary={false} />
