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
  const hovered = React.useRef(false)
  const focused = React.useRef(false)
  const node = React.useRef<HTMLDivElement | null>(null)
  const setNode = React.useCallback(
    (element: HTMLDivElement | null) => {
      node.current = element
      if (typeof ref === 'function') ref(element)
      else if (ref) ref.current = element
    },
    [ref],
  )
  React.useEffect(() => {
    if (!open) return undefined
    const countdown = createSnackbarTimer(duration, () => close.current('timeout'))
    timer.current = countdown
    countdown.start()
    // A button that the new message has not takes the focus with it, unsaid.
    if (focused.current) focused.current = !!node.current?.contains(node.current.ownerDocument.activeElement)
    // One that a person holds already, as a new message can find it.
    if (hovered.current || focused.current) countdown.pause()
    return () => {
      countdown.cancel()
      timer.current = null
    }
  }, [open, message, duration])

  // Its time runs while nobody holds it, by the pointer or by the focus.
  const hold = () => {
    if (hovered.current || focused.current) timer.current?.pause()
    else timer.current?.resume()
  }

  if (!open) {
    // A bar that is gone is held by nobody.
    hovered.current = false
    focused.current = false
    return null
  }
  const target = container ?? (typeof document === 'undefined' ? null : document.body)
  if (!target) return null

  const dismiss = () => {
    timer.current?.cancel()
    onClose('dismiss')
  }

  const bar = (
    <div
      ref={setNode}
      role="status"
      aria-live="polite"
      className={cn(snackbarVariants(), className)}
      onMouseEnter={(event) => {
        hovered.current = true
        hold()
        onMouseEnter?.(event)
      }}
      onMouseLeave={(event) => {
        hovered.current = false
        hold()
        onMouseLeave?.(event)
      }}
      onFocus={(event) => {
        focused.current = true
        hold()
        onFocus?.(event)
      }}
      onBlur={(event) => {
        if (!event.currentTarget.contains(event.relatedTarget as Node | null)) {
          focused.current = false
          hold()
        }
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
