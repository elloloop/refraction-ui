import * as React from 'react'
import {
  summarizeTests,
  createTestResults,
  testResultsContainerVariants,
  testResultsSummaryVariants,
  testListClass,
  testRowVariants,
  testStatusBadgeVariants,
  testNameClass,
  testDurationClass,
  testDiffClass,
  testDiffBlockVariants,
  testDiffLabelClass,
  testDiffValueClass,
  testMessageClass,
  type TestResultData,
  type TestStatus,
} from '@refraction-ui/test-results'
import { cn } from '@refraction-ui/shared'

export type { TestResultData, TestStatus }

export interface TestResultsProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'results'> {
  /** Array of test case results to display. */
  results: TestResultData[]
  /** When true, renders a summary bar showing "{passed}/{total} passed". */
  showSummary?: boolean
}

/**
 * TestResults — displays a list of test case results with pass/fail/skip
 * status, optional expected/actual diff for failures, and an optional summary
 * bar.
 *
 * Renders `role="list"` on the container; each row has `role="listitem"`.
 * Logic and styles come from the headless `@refraction-ui/test-results` core.
 */
export const TestResults = React.forwardRef<HTMLDivElement, TestResultsProps>(
  function TestResults({ results, showSummary = true, className, ...props }, ref) {
    const summary = React.useMemo(() => summarizeTests(results), [results])
    const { ariaProps, dataAttributes } = createTestResults()

    const summaryOutcome = summary.failed > 0 ? 'fail' : summary.skipped > 0 ? 'skip' : 'pass'

    return (
      <div
        ref={ref}
        className={cn(testResultsContainerVariants(), className)}
        {...dataAttributes}
        {...props}
      >
        {showSummary && results.length > 0 && (
          <div
            className={testResultsSummaryVariants({ outcome: summaryOutcome })}
            aria-live="polite"
          >
            <span>{`${summary.passed}/${summary.total} passed`}</span>
            {summary.failed > 0 && <span>{` · ${summary.failed} failed`}</span>}
            {summary.skipped > 0 && <span>{` · ${summary.skipped} skipped`}</span>}
          </div>
        )}

        {results.length > 0 && (
          <ul {...ariaProps} className={testListClass}>
            {results.map((result) => (
              <li key={result.id} role="listitem" className={testRowVariants({ status: result.status })}>
                <span className={testStatusBadgeVariants({ status: result.status })}>{result.status}</span>
                <span className={testNameClass}>{result.name}</span>
                {result.durationMs !== undefined && (
                  <span className={testDurationClass}>{`${result.durationMs} ms`}</span>
                )}

                {result.status === 'fail' && (result.expected !== undefined || result.actual !== undefined) && (
                  <div className={testDiffClass}>
                    {result.expected !== undefined && (
                      <div className={testDiffBlockVariants({ side: 'expected' })}>
                        <span className={testDiffLabelClass}>expected</span>
                        <span className={testDiffValueClass}>{result.expected}</span>
                      </div>
                    )}
                    {result.actual !== undefined && (
                      <div className={testDiffBlockVariants({ side: 'actual' })}>
                        <span className={testDiffLabelClass}>actual</span>
                        <span className={testDiffValueClass}>{result.actual}</span>
                      </div>
                    )}
                  </div>
                )}

                {result.message && <p className={testMessageClass}>{result.message}</p>}
              </li>
            ))}
          </ul>
        )}
      </div>
    )
  },
)
