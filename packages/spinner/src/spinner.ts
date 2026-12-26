export type SpinnerSize = 'sm' | 'md' | 'lg'

export interface SpinnerProps {
  /**
   * What a screen reader says while it turns. Default: "Loading". An empty one
   * hides the spinner from it, for a spinner beside words that say the same.
   */
  label?: string
}

export interface SpinnerAPI {
  /** The words for a screen reader. Empty when the spinner is decoration. */
  label: string
  /** ARIA attributes to spread on the root element */
  ariaProps: Record<string, string>
  /** Data attributes for CSS styling hooks */
  dataAttributes: Record<string, string>
}

/**
 * The part of the ring that turns, on a circle of 100 parts in a box of 24 by
 * 24: a third of it, which ends at the top.
 */
export const SPINNER_DASH = { pathLength: 100, dash: '36.5 63.5', rotate: 'rotate(138.6 12 12)' } as const

export function createSpinner({ label = 'Loading' }: SpinnerProps = {}): SpinnerAPI {
  return {
    label,
    ariaProps: label ? { role: 'status' } : { 'aria-hidden': 'true' },
    dataAttributes: { 'data-slot': 'spinner' },
  }
}
