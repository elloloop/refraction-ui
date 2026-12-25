import { TestResultsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const testResultsProps = [
  {
    name: 'results',
    type: 'TestResultData[]',
    description: 'The tests, in the order they are shown.',
    required: true,
  },
  {
    name: 'showSummary',
    type: 'boolean',
    default: 'true',
    description: 'Shows the bar above the list with how many tests passed, failed and were skipped.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the container.',
  },
]

const testResultDataProps = [
  {
    name: 'id',
    type: 'string',
    description: 'Tells the tests apart. No two have the same.',
    required: true,
  },
  {
    name: 'name',
    type: 'string',
    description: 'What the test is called.',
    required: true,
  },
  {
    name: 'status',
    type: "'pass' | 'fail' | 'skip'",
    description: 'How it ended.',
    required: true,
  },
  {
    name: 'durationMs',
    type: 'number',
    description: 'How long the test took to run, in milliseconds.',
  },
  {
    name: 'expected',
    type: 'string',
    description: 'The value that was right. Shown when the test failed.',
  },
  {
    name: 'actual',
    type: 'string',
    description: 'The value that came instead. Shown when the test failed.',
  },
  {
    name: 'message',
    type: 'string',
    description: 'A line below the name: where it failed, or why it was skipped.',
  },
]

const usageCode = `import { TestResults, type TestResultData } from '@refraction-ui/react'

const results: TestResultData[] = [
  { id: '1', name: 'adds two numbers', status: 'pass', durationMs: 3 },
  {
    id: '2',
    name: 'handles overflow',
    status: 'fail',
    expected: '0',
    actual: 'Infinity',
    message: 'sum.test.ts, line 14',
    durationMs: 2,
  },
  { id: '3', name: 'handles negative numbers', status: 'pass', durationMs: 4 },
]

export function Results() {
  return <TestResults results={results} />
}`

const astroCode = `---
import { TestResults } from '@refraction-ui/astro'
---

<TestResults
  results={[
    { id: '1', name: 'adds two numbers', status: 'pass', durationMs: 3 },
    {
      id: '2',
      name: 'handles overflow',
      status: 'fail',
      expected: '0',
      actual: 'Infinity',
      message: 'sum.test.ts, line 14',
      durationMs: 2,
    },
    { id: '3', name: 'handles negative numbers', status: 'pass', durationMs: 4 },
  ]}
/>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-test-results-radius: 0px;
  --rfr-test-results-row-fail-bg: hsl(var(--destructive) / 0.05);
  --rfr-test-results-padding-y: 0.375rem;
  --rfr-test-results-badge-pass-bg: transparent;

  /* PASS, FAIL and SKIP are badges, and take their properties too. */
  --rfr-badge-radius: 3px;
}`

export default function TestResultsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Test Results</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Lists tests with how each of them ended. A summary stands above them, and a failed one shows
          what was expected and what came instead.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a failure</h2>
        <p className="text-sm text-muted-foreground">
          The failed test stands out. Give it an{' '}
          <code className="text-xs bg-muted px-1 rounded">expected</code> and an{' '}
          <code className="text-xs bg-muted px-1 rounded">actual</code> value, and they stand one above
          the other below its name.
        </p>
        <TestResultsExamples section="with-failures" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">All passed</h2>
        <p className="text-sm text-muted-foreground">
          The summary turns green, and the badges stay quiet.
        </p>
        <TestResultsExamples section="all-passing" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a skipped one</h2>
        <p className="text-sm text-muted-foreground">
          A skipped test has a grey badge. Its{' '}
          <code className="text-xs bg-muted px-1 rounded">message</code> can say why.
        </p>
        <TestResultsExamples section="with-skipped" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colours, corners and sizes of the summary, the rows and the badges are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">testResultsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">TestResults props</h2>
        <PropsTable props={testResultsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Each result</h2>
        <PropsTable props={testResultDataProps} />
      </section>
    </div>
  )
}
