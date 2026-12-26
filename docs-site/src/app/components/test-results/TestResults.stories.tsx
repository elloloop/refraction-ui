import * as React from 'react'
import { TestResults, type TestResultData } from '@refraction-ui/react-test-results'
import { TestResultsExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Editors & IDE/TestResults' }
export default meta

export const AllPassing = {
  render: () => <TestResultsExamples section="all-passing" />,
}
export const WithFailures = {
  render: () => <TestResultsExamples section="with-failures" />,
}
export const WithSkipped = {
  render: () => <TestResultsExamples section="with-skipped" />,
}

const everyKind: TestResultData[] = [
  { id: '1', name: 'adds two positive numbers', status: 'pass', durationMs: 3 },
  {
    id: '2',
    name: 'handles overflow correctly',
    status: 'fail',
    expected: '0',
    actual: 'Infinity',
    message: 'Expected 0 but received Infinity',
    durationMs: 1204,
  },
  { id: '3', name: 'handles floating point precision', status: 'skip', message: 'Skipped until the rounding is decided' },
  {
    id: '4',
    name: 'keeps the order of the keys when an object with nested lists is written and read again',
    status: 'fail',
    expected: '{\n  "id": 1,\n  "tags": ["a", "b"]\n}',
    actual: '{\n  "tags": ["a", "b"],\n  "id": 1\n}',
    durationMs: 18,
  },
  { id: '5', name: 'parses an empty document', status: 'fail', message: 'TypeError: cannot read properties of null', durationMs: 7 },
  { id: '6', name: 'src/very/long/path/without/any/space/in/it/that/still/has/to/fit/parser.test.ts', status: 'pass', durationMs: 0 },
]

function Case({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <figure className="min-w-0">
      <figcaption className="mb-3 text-sm text-muted-foreground">{title}</figcaption>
      {children}
    </figure>
  )
}

export const Everything = {
  render: () => (
    <div className="grid max-w-5xl items-start gap-x-10 gap-y-8 lg:grid-cols-2">
      <Case title="Passed, failed and skipped">
        <TestResults results={everyKind} />
      </Case>
      <Case title="In little room">
        <div className="w-72">
          <TestResults results={everyKind.slice(0, 4)} />
        </div>
      </Case>
      <Case title="Only passed">
        <TestResults results={everyKind.filter((result) => result.status === 'pass')} />
      </Case>
      <Case title="Skipped, and without a summary">
        <div className="grid gap-4">
          <TestResults results={[everyKind[0], everyKind[2]]} />
          <TestResults results={[everyKind[0], everyKind[2]]} showSummary={false} />
        </div>
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="max-w-xl"
      style={
        {
          '--rfr-test-results-radius': '0px',
          '--rfr-test-results-diff-radius': '0px',
          '--rfr-test-results-bg': 'transparent',
          '--rfr-test-results-border': 'hsl(var(--foreground))',
          '--rfr-test-results-row-fail-bg': 'hsl(var(--destructive) / 0.05)',
          '--rfr-test-results-actual-bg': 'transparent',
          '--rfr-test-results-expected-bg': 'transparent',
          '--rfr-test-results-summary-fail-bg': 'hsl(var(--foreground))',
          '--rfr-test-results-summary-fail-fg': 'hsl(var(--background))',
          '--rfr-test-results-summary-fail-border': 'hsl(var(--foreground))',
          '--rfr-test-results-badge-pass-bg': 'transparent',
          '--rfr-test-results-badge-pass-fg': 'hsl(var(--foreground))',
          '--rfr-test-results-padding-y': '0.875rem',
          '--rfr-badge-radius': '2px',
        } as React.CSSProperties
      }
    >
      <TestResults results={everyKind.slice(0, 3)} />
    </div>
  ),
}
