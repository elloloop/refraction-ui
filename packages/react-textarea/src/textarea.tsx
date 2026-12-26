import * as React from 'react'
import {
  createTextarea,
  textareaVariants,
} from '@refraction-ui/textarea'
import { cn } from '@refraction-ui/shared'

export interface TextareaProps extends Omit<React.TextareaHTMLAttributes<HTMLTextAreaElement>, 'size'> {
  size?: 'sm' | 'default' | 'lg'
  /** Grow with the text up to this many rows, then scroll. */
  maxRows?: number
}

/**
 * Textarea component — renders a styled textarea with size support.
 *
 * Uses the headless @refraction-ui/textarea core for state, ARIA, and data attributes.
 * Styling via Tailwind utility classes (no external CSS-in-JS).
 */
export const Textarea = React.forwardRef<HTMLTextAreaElement, TextareaProps>(
  function Textarea({ size, className, disabled, readOnly, required, rows, maxRows, 'aria-invalid': ariaInvalid, style, ...props }, ref) {
    const api = createTextarea({
      disabled,
      readOnly,
      required,
      rows,
      maxRows,
      'aria-invalid': ariaInvalid === true || ariaInvalid === 'true' ? true : undefined,
    })

    const classes = cn(textareaVariants({ size }), className)

    return (
      <textarea
        ref={ref}
        className={classes}
        disabled={disabled}
        readOnly={readOnly}
        required={required}
        rows={rows}
        style={{ ...api.style, ...style }}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)
