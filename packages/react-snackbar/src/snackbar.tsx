import * as React from 'react'
import { createPortal } from 'react-dom'
import {
  SNACKBAR_DEFAULT_DURATION,
  createSnackbarTimer,
  snackbarActionVariants,
  snackbarDismissVariants,
  snackbarMessageVariants,
  snackbarVariants,
  type SnackbarCloseReason,
  type SnackbarTimer,
} from '@refraction-ui/snackbar'
import { cn } from '@refraction-ui/shared'

export interface SnackbarProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'children'> {
  /** Whether it shows. Opening it again, or giving it a new `message`, restarts its time. */
  open: boolean
  /** What happened, in a few words. */
  message: React.ReactNode
  /** The one action it offers, such as "Undo". None when left out. */
  actionLabel?: string
  /** Takes the action. The snackbar then closes with the reason `action`. */
  onAction?: () => void
  /** Called once when it closes, with why. */
  onClose: (reason: SnackbarCloseReason) => void
  /** Milliseconds it stays while not pointed at or focused. 0 keeps it until it is acted on. */
  duration?: number
  /** The accessible name of the dismiss button. */
  dismissLabel?: string
  /** Where it renders: `document.body` by default, so that no scrolling parent holds it. */
  container?: Element | null
}

/**
 * Snackbar — a short message about something that just happened, with at most one action.
 *
 * It sits at the bottom-start corner, announces itself politely, waits while a
 * person points at it or has focus inside it, where Escape dismisses it, and
 * closes by itself when its time runs out.
 */
export const Snackbar = React.forwardRef<HTMLDivElement, SnackbarProps>(function Snackbar(
  { open, message, actionLabel, onAction, onClose, duration = SNACKBAR_DEFAULT_DURATION, dismissLabel = 'Dismiss', container, className, onMouseEnter, onMouseLeave, onFocus, onBlur, onKeyDown, ...props },
  ref,
) {
  const close = React.useRef(onClose)
  close.current = onClose
  // A new message, or opening again, is a new snackbar: its time starts again.
  const timer = React.useRef<SnackbarTimer | null>(null)
  React.useEffect(() => {
    if (!open) return undefined
    const countdown = createSnackbarTimer(duration, () => close.current('timeout'))
    timer.current = countdown
    countdown.start()
    return () => {
      countdown.cancel()
      timer.current = null
    }
  }, [open, message, duration])

  if (!open) return null
  const target = container ?? (typeof document === 'undefined' ? null : document.body)
  if (!target) return null

  const dismiss = () => {
    timer.current?.cancel()
    onClose('dismiss')
  }

  const bar = (
    <div
      ref={ref}
      role="status"
      aria-live="polite"
      className={cn(snackbarVariants(), className)}
      onMouseEnter={(event) => {
        timer.current?.pause()
        onMouseEnter?.(event)
      }}
      onMouseLeave={(event) => {
        timer.current?.resume()
        onMouseLeave?.(event)
      }}
      onFocus={(event) => {
        timer.current?.pause()
        onFocus?.(event)
      }}
      onBlur={(event) => {
        if (!event.currentTarget.contains(event.relatedTarget as Node | null)) timer.current?.resume()
        onBlur?.(event)
      }}
      onKeyDown={(event) => {
        onKeyDown?.(event)
        if (event.key !== 'Escape' || event.defaultPrevented) return
        // Nothing behind the bar closes with it.
        event.stopPropagation()
        event.preventDefault()
        dismiss()
      }}
      {...props}
    >
      <span className={snackbarMessageVariants()}>{message}</span>
      {actionLabel && onAction && (
        <button
          type="button"
          className={snackbarActionVariants()}
          onClick={() => {
            timer.current?.cancel()
            onAction()
            onClose('action')
          }}
        >
          {actionLabel}
        </button>
      )}
      <button
        type="button"
        className={snackbarDismissVariants()}
        aria-label={dismissLabel}
        onClick={dismiss}
      >
        <svg width="14" height="14" viewBox="0 0 14 14" fill="none" aria-hidden="true" focusable="false">
          <path d="M3 3l8 8M11 3l-8 8" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
        </svg>
      </button>
    </div>
  )
  return createPortal(bar, target)
})
