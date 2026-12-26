import { badgeVariants } from '@refraction-ui/badge'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the results read. A brand sets any of them; each falls
 * back to the theme's tokens. The badges are ours, so the `--rfr-badge-*`
 * properties reach them as well.
 */
export const testResultsTokens: TokenContract = {
  name: 'test-results',
  tokens: {
    gap: { variable: '--rfr-test-results-gap', fallback: '0.75rem', description: 'Room between the summary and the list' },
    bg: { variable: '--rfr-test-results-bg', fallback: 'hsl(var(--card))', description: 'Behind the list' },
    fg: { variable: '--rfr-test-results-fg', fallback: 'hsl(var(--foreground))', description: 'Name of a test' },
    border: { variable: '--rfr-test-results-border', fallback: 'hsl(var(--border))', description: 'Outline of the list and the lines between its rows' },
    'border-width': { variable: '--rfr-test-results-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outlines and the lines' },
    radius: { variable: '--rfr-test-results-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the summary and the list' },
    'padding-x': { variable: '--rfr-test-results-padding-x', fallback: '0.75rem', description: 'Room left and right in a row and in the summary' },
    'padding-y': { variable: '--rfr-test-results-padding-y', fallback: '0.625rem', description: 'Room above and below in a row' },
    'font-size': { variable: '--rfr-test-results-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Name of a test, and the summary' },
    'font-weight': { variable: '--rfr-test-results-font-weight', fallback: '500', description: 'Weight of the name and the summary' },
    'row-pass-bg': { variable: '--rfr-test-results-row-pass-bg', fallback: 'transparent', description: 'Behind a test that passed' },
    'row-fail-bg': { variable: '--rfr-test-results-row-fail-bg', fallback: 'transparent', description: 'Behind a test that failed' },
    'row-skip-bg': { variable: '--rfr-test-results-row-skip-bg', fallback: 'transparent', description: 'Behind a test that was skipped' },
    'badge-pass-bg': { variable: '--rfr-test-results-badge-pass-bg', fallback: 'hsl(var(--success)/0.08)', description: 'Fill of the pass badge. It is quieter than the others, since most tests pass' },
    'badge-pass-fg': { variable: '--rfr-test-results-badge-pass-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Text of the pass badge' },
    'summary-pass-bg': { variable: '--rfr-test-results-summary-pass-bg', fallback: 'hsl(var(--success)/0.08)', description: 'Fill of the summary when all tests passed' },
    'summary-pass-border': { variable: '--rfr-test-results-summary-pass-border', fallback: 'hsl(var(--success)/0.3)', description: 'Outline of the summary when all tests passed' },
    'summary-pass-fg': { variable: '--rfr-test-results-summary-pass-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Text of the summary when all tests passed' },
    'summary-fail-bg': { variable: '--rfr-test-results-summary-fail-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Fill of the summary when a test failed' },
    'summary-fail-border': { variable: '--rfr-test-results-summary-fail-border', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.3)', description: 'Outline of the summary when a test failed' },
    'summary-fail-fg': { variable: '--rfr-test-results-summary-fail-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Text of the summary when a test failed' },
    'summary-skip-bg': { variable: '--rfr-test-results-summary-skip-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the summary when tests were only skipped' },
    'summary-skip-border': { variable: '--rfr-test-results-summary-skip-border', fallback: 'hsl(var(--border))', description: 'Outline of the summary when tests were only skipped' },
    'summary-skip-fg': { variable: '--rfr-test-results-summary-skip-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the summary when tests were only skipped' },
    'detail-font-size': { variable: '--rfr-test-results-detail-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Durations, messages and the difference' },
    'detail-fg': { variable: '--rfr-test-results-detail-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Durations, messages and the words before a value' },
    'diff-radius': { variable: '--rfr-test-results-diff-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the difference' },
    'expected-bg': { variable: '--rfr-test-results-expected-bg', fallback: 'hsl(var(--success)/0.06)', description: 'Behind the expected value' },
    'expected-fg': { variable: '--rfr-test-results-expected-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Expected value' },
    'actual-bg': { variable: '--rfr-test-results-actual-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.06)', description: 'Behind the actual value' },
    'actual-fg': { variable: '--rfr-test-results-actual-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Actual value' },
  },
}

/** Outer container that wraps the summary bar and the test row list. */
export const testResultsContainerVariants = cva({
  base: 'flex w-full flex-col gap-[var(--rfr-test-results-gap,0.75rem)]',
  variants: {},
  defaultVariants: {},
})

/**
 * Summary bar ("2/3 passed"). Its colour tells the outcome: green when
 * everything passed, red when a test failed.
 */
export const testResultsSummaryVariants = cva({
  base: 'rounded-[var(--rfr-test-results-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-test-results-border-width,max(1px,var(--border-width,1px)))] px-[var(--rfr-test-results-padding-x,0.75rem)] py-2 text-[length:var(--rfr-test-results-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-test-results-font-weight,500)] tabular-nums',
  variants: {
    outcome: {
      pass: 'border-[color:var(--rfr-test-results-summary-pass-border,hsl(var(--success)/0.3))] bg-[var(--rfr-test-results-summary-pass-bg,hsl(var(--success)/0.08))] text-[color:var(--rfr-test-results-summary-pass-fg,hsl(var(--success-text,var(--success))))]',
      fail: 'border-[color:var(--rfr-test-results-summary-fail-border,hsl(var(--destructive-text,var(--destructive))/0.3))] bg-[var(--rfr-test-results-summary-fail-bg,hsl(var(--destructive-text,var(--destructive))/0.08))] text-[color:var(--rfr-test-results-summary-fail-fg,hsl(var(--destructive-text,var(--destructive))))]',
      skip: 'border-[color:var(--rfr-test-results-summary-skip-border,hsl(var(--border)))] bg-[var(--rfr-test-results-summary-skip-bg,hsl(var(--muted)))] text-[color:var(--rfr-test-results-summary-skip-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    outcome: 'pass',
  },
})

/** The list: one surface with a line between its rows. */
export const testListClass =
  'm-0 list-none overflow-hidden rounded-[var(--rfr-test-results-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-test-results-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-test-results-border,hsl(var(--border)))] bg-[var(--rfr-test-results-bg,hsl(var(--card)))] p-0'

/** A single test row: the badge, the name and the duration, with details below the name. */
export const testRowVariants = cva({
  base: 'grid grid-cols-[auto_minmax(0,1fr)_auto] items-baseline gap-x-2.5 border-0 border-solid border-[color:var(--rfr-test-results-border,hsl(var(--border)))] px-[var(--rfr-test-results-padding-x,0.75rem)] py-[var(--rfr-test-results-padding-y,0.625rem)] [&:not(:first-child)]:border-t-[length:var(--rfr-test-results-border-width,max(1px,var(--border-width,1px)))]',
  variants: {
    status: {
      pass: 'bg-[var(--rfr-test-results-row-pass-bg,transparent)]',
      fail: 'bg-[var(--rfr-test-results-row-fail-bg,transparent)]',
      skip: 'bg-[var(--rfr-test-results-row-skip-bg,transparent)]',
    },
  },
  defaultVariants: {
    status: 'pass',
  },
})

/** The PASS / FAIL / SKIP badge. All are as wide, so that the names line up. */
export const testStatusBadgeVariants = cva({
  base: 'min-w-12 justify-center uppercase tracking-wide',
  variants: {
    status: {
      pass: `${badgeVariants({ variant: 'success', size: 'sm' })} [--rfr-badge-success-bg:var(--rfr-test-results-badge-pass-bg,hsl(var(--success)/0.08))] [--rfr-badge-success-fg:var(--rfr-test-results-badge-pass-fg,hsl(var(--success-text,var(--success))))]`,
      fail: badgeVariants({ variant: 'destructive', size: 'sm' }),
      skip: badgeVariants({ variant: 'secondary', size: 'sm' }),
    },
  },
  defaultVariants: {
    status: 'pass',
  },
})

/** Test name text inside a row. */
export const testNameClass =
  'min-w-0 [overflow-wrap:anywhere] text-[length:var(--rfr-test-results-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-test-results-font-weight,500)] text-[color:var(--rfr-test-results-fg,hsl(var(--foreground)))]'

/** Duration text ("12 ms") inside a row. */
export const testDurationClass =
  'whitespace-nowrap tabular-nums text-[length:var(--rfr-test-results-detail-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-test-results-detail-fg,hsl(var(--muted-foreground)))]'

/** Box around the expected and the actual value. */
export const testDiffClass =
  'col-start-2 col-end-4 mt-2 overflow-hidden rounded-[var(--rfr-test-results-diff-radius,calc(var(--radius)-2px))] font-mono text-[length:var(--rfr-test-results-detail-font-size,var(--font-size-xs,0.75rem))] leading-relaxed'

/** Expected or actual value beneath a failing test row. */
export const testDiffBlockVariants = cva({
  base: 'flex gap-3 px-2.5 py-1',
  variants: {
    side: {
      expected: 'bg-[var(--rfr-test-results-expected-bg,hsl(var(--success)/0.06))] text-[color:var(--rfr-test-results-expected-fg,hsl(var(--success-text,var(--success))))]',
      actual: 'bg-[var(--rfr-test-results-actual-bg,hsl(var(--destructive-text,var(--destructive))/0.06))] text-[color:var(--rfr-test-results-actual-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    side: 'actual',
  },
})

/** The word before a value. Both are as wide, so that the values line up. */
export const testDiffLabelClass = 'w-[8ch] shrink-0 select-none text-[color:var(--rfr-test-results-detail-fg,hsl(var(--muted-foreground)))]'

/** The value. It keeps its own line breaks and spaces. */
export const testDiffValueClass = 'min-w-0 whitespace-pre-wrap [overflow-wrap:anywhere]'

/** Error / skip message text beneath a test row. */
export const testMessageClass =
  'col-start-2 col-end-4 mb-0 mt-1.5 whitespace-pre-wrap [overflow-wrap:anywhere] text-[length:var(--rfr-test-results-detail-font-size,var(--font-size-xs,0.75rem))] leading-relaxed text-[color:var(--rfr-test-results-detail-fg,hsl(var(--muted-foreground)))]'
