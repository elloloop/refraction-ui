/** A single step item in the numbered steps grid. */
export type NumberedStepItem = {
  /** Step title displayed prominently below the ordinal badge. */
  title: string
  /** Step body copy displayed below the title. */
  body: string
}

export type NumberedStepsTitleLevel = 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'

export interface NumberedStepsProps {
  /** The step items to display. */
  items: NumberedStepItem[]
  /**
   * Number of grid columns. When omitted, defaults to clamping the item count
   * to the 2–5 range via {@link stepColumns}.
   */
  columns?: number
}

export interface NumberedStepsAPI {
  /** ARIA attributes to spread on the container element (`role="list"`). */
  ariaProps: { role: 'list' }
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Zero-pad a 1-indexed ordinal to at least two digits.
 *
 * @example
 * padOrdinal(1)  // '01'
 * padOrdinal(10) // '10'
 */
export function padOrdinal(n: number): string {
  return String(n).padStart(2, '0')
}

/**
 * Derive the number of grid columns from the item count.
 * Clamps the count to the 2–5 range.
 *
 * @example
 * stepColumns(3) // 3
 * stepColumns(1) // 2
 * stepColumns(6) // 5
 */
export function stepColumns(count: number): number {
  return Math.min(5, Math.max(2, count))
}

/**
 * The number of columns to go down to where `columns` do not fit: the one that
 * fills its rows best, so that four steps become two and two and not three and
 * one. Of two that are as good it is the larger.
 *
 * @example
 * fewerStepColumns(4, 4) // 2
 * fewerStepColumns(5, 5) // 3
 * fewerStepColumns(6, 3) // 2
 */
export function fewerStepColumns(count: number, columns: number): number {
  const emptyPlaces = (cols: number) => (cols - (count % cols)) % cols
  let best = Math.max(1, columns - 1)
  for (let cols = best - 1; cols >= 2; cols--) {
    if (emptyPlaces(cols) < emptyPlaces(best)) best = cols
  }
  return best
}

/**
 * Build the framework-agnostic container props for a numbered-steps grid.
 *
 * Returns `role="list"` plus data attributes; adapters spread these onto their
 * container and render each step as a `role="listitem"`.
 */
export function createNumberedSteps(): NumberedStepsAPI {
  const ariaProps = { role: 'list' } as const

  const dataAttributes: Record<string, string> = {
    'data-component': 'numbered-steps',
  }

  return { ariaProps, dataAttributes }
}
