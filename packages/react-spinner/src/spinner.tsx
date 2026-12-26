import * as React from 'react'
import {
  createSpinner,
  SPINNER_DASH,
  spinnerArcClass,
  spinnerDrawingClass,
  spinnerLabelClass,
  spinnerTrackClass,
  spinnerVariants,
  type SpinnerSize,
} from '@refraction-ui/spinner'
import { cn } from '@refraction-ui/shared'

export interface SpinnerProps extends Omit<React.HTMLAttributes<HTMLSpanElement>, 'children'> {
  size?: SpinnerSize
  /**
   * What a screen reader says while it turns. Default: "Loading". An empty one
   * hides the spinner from it, for a spinner beside words that say the same.
   * An `aria-label` is treated the same way.
   */
  label?: string
}

/** A ring that turns while something of unknown length goes on. */
export const Spinner = React.forwardRef<HTMLSpanElement, SpinnerProps>(
  function Spinner({ size, label, 'aria-label': ariaLabel, className, ...props }, ref) {
    const api = createSpinner({ label: (label || ariaLabel) ?? label })
    return (
      <span
        ref={ref}
        className={cn(spinnerVariants({ size }), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        <svg className={spinnerDrawingClass} viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <circle className={spinnerTrackClass} cx="12" cy="12" r="10" strokeWidth="4" />
          <circle
            className={spinnerArcClass}
            cx="12"
            cy="12"
            r="10"
            stroke="currentColor"
            strokeWidth="4"
            pathLength={SPINNER_DASH.pathLength}
            strokeDasharray={SPINNER_DASH.dash}
            transform={SPINNER_DASH.rotate}
          />
        </svg>
        {api.label && <span className={spinnerLabelClass}>{api.label}</span>}
      </span>
    )
  },
)
