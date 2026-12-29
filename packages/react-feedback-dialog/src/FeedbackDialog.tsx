import * as React from 'react'
import {
  createFeedbackDialog,
  FEEDBACK_DIALOG_DEFAULT_LABELS,
  feedbackButtonStyles,
  feedbackDialogButtonVariants,
  feedbackDialogCommentStyles,
  feedbackDialogDescriptionStyles,
  feedbackDialogEmailStyles,
  feedbackDialogErrorStyles,
  feedbackDialogFieldsStyles,
  feedbackDialogFooterStyles,
  feedbackDialogHeaderStyles,
  feedbackDialogOverlayStyles,
  feedbackDialogSuccessMessageStyles,
  feedbackDialogSuccessStyles,
  feedbackDialogTitleStyles,
  feedbackDialogVariants,
  type FeedbackDialogProps as CoreProps,
  type FeedbackData,
  type FeedbackDialogLabels,
  type FeedbackType,
} from '@refraction-ui/feedback-dialog'
import { cn, createFocusTrap, keepInVisibleArea, lockScroll } from '@refraction-ui/shared'

/** Escape leaves the dialog, unless it only ends the composition of a character. */
const onEscape = (leave: () => void) => (e: React.KeyboardEvent) => {
  if (e.key !== 'Escape' || e.nativeEvent.isComposing || e.defaultPrevented) return
  // Only the dialog closes, not what it stands in.
  e.preventDefault()
  leave()
}

// ---------------------------------------------------------------------------
// FeedbackDialog
// ---------------------------------------------------------------------------

export interface FeedbackDialogProps {
  open?: boolean
  /** Initial open state for uncontrolled usage (like Radix `defaultOpen`). */
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  /** Sends what was written. When it throws or its promise is rejected, the form says so and keeps the text. */
  onSubmit?: (data: FeedbackData) => void | Promise<void>
  type?: FeedbackType
  /** The words of the dialog, each one left out in English. */
  labels?: Partial<FeedbackDialogLabels>
  /** Whether it shades the page and holds it still (default: true). `false` suits a form that stands in the page. */
  withOverlay?: boolean
  className?: string
  children?: React.ReactNode
}

export function FeedbackDialog({
  open: controlledOpen,
  defaultOpen = false,
  onOpenChange,
  onSubmit,
  type = 'general',
  labels,
  withOverlay = true,
  className,
  children,
}: FeedbackDialogProps) {
  const words = { ...FEEDBACK_DIALOG_DEFAULT_LABELS, ...labels }
  const [open, setOpen] = React.useState(controlledOpen ?? defaultOpen)
  const [comment, setComment] = React.useState('')
  const [email, setEmail] = React.useState('')
  const [honeypot, setHoneypot] = React.useState('')
  const [isSubmitting, setIsSubmitting] = React.useState(false)
  const [isSubmitted, setIsSubmitted] = React.useState(false)
  const [isFailed, setIsFailed] = React.useState(false)
  const triggerRef = React.useRef<HTMLButtonElement | null>(null)
  const panelRef = React.useRef<HTMLDivElement>(null)
  const commentRef = React.useRef<HTMLTextAreaElement>(null)
  const submitRef = React.useRef<HTMLButtonElement>(null)
  const closeRef = React.useRef<HTMLButtonElement>(null)

  const isControlled = controlledOpen !== undefined
  const isOpen = isControlled ? controlledOpen : open

  const handleOpenChange = React.useCallback(
    (next: boolean) => {
      if (!isControlled) {
        setOpen(next)
      }
      onOpenChange?.(next)
    },
    [isControlled, onOpenChange],
  )

  const idPrefix = `rfr-feedback-${React.useId()}`
  const apiRef = React.useRef<ReturnType<typeof createFeedbackDialog> | null>(null)
  if (apiRef.current === null) {
    apiRef.current = createFeedbackDialog({ open: isOpen, onOpenChange: handleOpenChange, onSubmit, type, idPrefix })
  }

  const handleSubmit = React.useCallback(async () => {
    if (honeypot) return
    if (!comment.trim()) return

    setIsSubmitting(true)
    setIsFailed(false)
    const address = email.trim()
    const data: FeedbackData = {
      comment: comment.trim(),
      type,
      ...(address ? { email: address } : {}),
    }

    try {
      await onSubmit?.(data)
      setIsSubmitting(false)
      setIsSubmitted(true)
    } catch {
      setIsSubmitting(false)
      setIsFailed(true)
    }
  }, [comment, email, honeypot, type, onSubmit])

  const handleReset = React.useCallback(() => {
    setComment('')
    setEmail('')
    setHoneypot('')
    setIsSubmitting(false)
    setIsSubmitted(false)
    setIsFailed(false)
  }, [])

  const api = apiRef.current

  // The form and the thanks are two views of one panel, which holds the focus
  // for as long as either shows.
  const isShown = isOpen || isSubmitted
  React.useEffect(() => {
    if (!isShown) return
    const trap = createFocusTrap({
      container: panelRef.current!,
      initialFocus: () => closeRef.current ?? commentRef.current,
    })
    trap.activate()
    const unlock = withOverlay ? lockScroll() : undefined
    const release = keepInVisibleArea(panelRef.current!)
    return () => {
      release()
      unlock?.()
      trap.deactivate()
      // A dialog that was open from the start took the focus from nothing.
      if (document.activeElement === document.body) triggerRef.current?.focus()
    }
  }, [isShown, withOverlay])

  // The pressed button is disabled while the feedback is sent, and gone afterwards.
  React.useEffect(() => {
    if (isSubmitting) panelRef.current?.focus()
    else if (isSubmitted) closeRef.current?.focus()
    else if (panelRef.current && document.activeElement === panelRef.current) submitRef.current?.focus()
  }, [isSubmitting, isSubmitted])

  // The trigger child stays mounted in every state and opens the dialog on
  // click (composed with the child's own onClick).
  const trigger = React.isValidElement(children)
    ? (() => {
        const child = children as React.ReactElement<Record<string, unknown>> & {
          ref?: React.Ref<HTMLButtonElement>
        }
        const childOnClick = child.props.onClick as
          | ((e: React.MouseEvent<HTMLButtonElement>) => void)
          | undefined
        const childRef = child.ref
        // eslint-disable-next-line @typescript-eslint/no-explicit-any
        return React.cloneElement(child, {
          onClick: (e: React.MouseEvent<HTMLButtonElement>) => {
            childOnClick?.(e)
            if (e.defaultPrevented) return
            // The focus comes back to here, and Safari gives a clicked button none.
            triggerRef.current?.focus()
            handleOpenChange(true)
          },
          ref: (node: HTMLButtonElement | null) => {
            triggerRef.current = node
            if (typeof childRef === 'function') childRef(node)
            else if (childRef) childRef.current = node
          },
        } as any)
      })()
    : children

  const { 'aria-describedby': describedBy, ...ariaProps } = api.ariaProps
  const titleId = String(ariaProps['aria-labelledby'])
  const descriptionId = String(describedBy)

  const close = () => {
    handleReset()
    handleOpenChange(false)
  }

  /** Leaves the form with what was written in it. */
  const leave = () => {
    setIsFailed(false)
    handleOpenChange(false)
  }

  if (isSubmitted) {
    return (
      <>
        {trigger}
        {withOverlay ? <div aria-hidden="true" className={feedbackDialogOverlayStyles} onClick={close} /> : null}
        <div
          ref={panelRef}
          tabIndex={-1}
          className={cn(feedbackDialogVariants({ type }), className)}
          {...ariaProps}
          data-state="submitted"
          onKeyDown={onEscape(close)}
        >
          <div role="status" className={feedbackDialogSuccessStyles}>
            <svg
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth={1.75}
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <circle cx="12" cy="12" r="9" />
              <path d="m8.5 12.25 2.5 2.5 4.5-5" />
            </svg>
            <p id={titleId} data-testid="success-message" className={feedbackDialogSuccessMessageStyles}>
              {words.success}
            </p>
          </div>
          <button
            ref={closeRef}
            type="button"
            className={cn(feedbackDialogButtonVariants({ variant: 'outline' }), 'justify-self-center')}
            onClick={close}
          >
            {words.close}
          </button>
        </div>
      </>
    )
  }

  return (
    <>
      {trigger}
      {/* As in the thanks: the shade, then the panel, which is one element in both and keeps the focus. */}
      {isOpen && withOverlay ? <div aria-hidden="true" className={feedbackDialogOverlayStyles} onClick={leave} /> : null}
      {isOpen ? (
        <div
          ref={panelRef}
          tabIndex={-1}
          className={cn(feedbackDialogVariants({ type }), className)}
          {...ariaProps}
          aria-describedby={words.description ? descriptionId : undefined}
          data-state="open"
          onKeyDown={onEscape(leave)}
        >
          <div className={feedbackDialogHeaderStyles}>
            <h2 id={titleId} className={feedbackDialogTitleStyles}>
              {words.title}
            </h2>
            {words.description && (
              <p id={descriptionId} className={feedbackDialogDescriptionStyles}>
                {words.description}
              </p>
            )}
          </div>
          <div className={feedbackDialogFieldsStyles}>
            <textarea
              ref={commentRef}
              aria-label={words.comment}
              className={feedbackDialogCommentStyles}
              value={comment}
              onChange={(e) => setComment(e.target.value)}
              placeholder={words.commentPlaceholder}
              disabled={isSubmitting}
            />
            <input
              type="email"
              aria-label={words.email}
              className={feedbackDialogEmailStyles}
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder={words.emailPlaceholder}
              disabled={isSubmitting}
            />
            {/* Honeypot field — hidden from real users */}
            <input
              type="text"
              aria-hidden
              tabIndex={-1}
              style={{ position: 'absolute', left: '-9999px' }}
              value={honeypot}
              onChange={(e) => setHoneypot(e.target.value)}
              autoComplete="off"
              name="website"
            />
          </div>
          {isFailed && (
            <p role="alert" className={feedbackDialogErrorStyles}>
              {words.error}
            </p>
          )}
          <div className={feedbackDialogFooterStyles}>
            {/* The only way out for who has no Escape key. What was written stays, as with Escape. */}
            <button
              type="button"
              className={feedbackDialogButtonVariants({ variant: 'outline' })}
              onClick={leave}
            >
              {words.cancel}
            </button>
            <button
              ref={submitRef}
              type="button"
              className={feedbackDialogButtonVariants()}
              onClick={handleSubmit}
              disabled={isSubmitting || !comment.trim()}
            >
              {isSubmitting ? words.submitting : words.submit}
            </button>
          </div>
        </div>
      ) : null}
    </>
  )
}

// ---------------------------------------------------------------------------
// FeedbackButton
// ---------------------------------------------------------------------------

export interface FeedbackButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  children?: React.ReactNode
}

export const FeedbackButton = React.forwardRef<HTMLButtonElement, FeedbackButtonProps>(
  function FeedbackButton({ children, className, ...props }, ref) {
    return React.createElement(
      'button',
      {
        ref,
        type: 'button',
        // Text of the caller is the name; a second one would hide it from who asks for it by voice.
        'aria-label': children == null ? 'Send feedback' : undefined,
        className: cn(feedbackButtonStyles, className),
        ...props,
      },
      children ?? 'Feedback',
    )
  },
)
