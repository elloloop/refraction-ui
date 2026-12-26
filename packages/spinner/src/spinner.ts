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

/** The part of the ring that turns, in a box of 24 by 24. The same as in a loading Button. */
export const SPINNER_ARC =
  'M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z'

export function createSpinner({ label = 'Loading' }: SpinnerProps = {}): SpinnerAPI {
  return {
    label,
    ariaProps: label ? { role: 'status' } : { 'aria-hidden': 'true' },
    dataAttributes: { 'data-slot': 'spinner' },
  }
}
