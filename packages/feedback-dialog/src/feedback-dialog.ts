import type { AccessibilityProps } from '@refraction-ui/shared'
import { createDialog, type DialogAPI } from '@refraction-ui/dialog'
import { generateId } from '@refraction-ui/shared'

export type FeedbackType = 'text' | 'video' | 'general'

export interface FeedbackDialogProps {
  /** Whether the dialog is open (controlled) */
  open?: boolean
  /** Callback when open state changes */
  onOpenChange?: (open: boolean) => void
  /** Callback when feedback is submitted */
  onSubmit?: (data: FeedbackData) => void | Promise<void>
  /** Feedback type */
  type?: FeedbackType
  /** Prefix for generated ids; an adapter passes a stable one for hydration. */
  idPrefix?: string
}

export interface FeedbackData {
  comment: string
  email?: string
  type: FeedbackType
  selectedText?: string
}

/** The `submit` event of the Astro dialog. */
export interface FeedbackSubmitEvent extends CustomEvent<FeedbackData> {
  /**
   * Takes a promise the dialog waits for before it says thank you. When one is
   * rejected, the form says that it could not be sent.
   */
  waitUntil(sending: Promise<unknown>): void
}

/** The words of a feedback dialog. */
export interface FeedbackDialogLabels {
  /** Heading of the form, and the name of the dialog. */
  title: string
  /** A line under the heading that says more. Without one there is none. */
  description?: string
  /** Name of the comment field. */
  comment: string
  commentPlaceholder: string
  /** Name of the field for an address to answer to. */
  email: string
  emailPlaceholder: string
  cancel: string
  submit: string
  /** The submit button while the feedback is being sent. */
  submitting: string
  /** Said when it could not be sent. What was written stays in the form. */
  error: string
  /** The thanks, once it is sent. */
  success: string
  /** The button under the thanks. */
  close: string
}

export const FEEDBACK_DIALOG_DEFAULT_LABELS: Readonly<FeedbackDialogLabels> = {
  title: 'Send Feedback',
  comment: 'Feedback comment',
  commentPlaceholder: 'Your feedback...',
  email: 'Email',
  emailPlaceholder: 'Email (optional)',
  cancel: 'Cancel',
  submit: 'Submit',
  submitting: 'Submitting...',
  error: 'Your feedback could not be sent. Please try again.',
  success: 'Thank you for your feedback!',
  close: 'Close',
}

export interface FeedbackFormState {
  comment: string
  email: string
  honeypot: string
}

export interface FeedbackDialogState {
  open: boolean
  isSubmitting: boolean
  isSubmitted: boolean
  /** Whether the last try to send it failed. */
  isFailed: boolean
}

export interface FeedbackDialogAPI {
  /** Current state */
  state: FeedbackDialogState
  /** Dialog props from the underlying createDialog */
  dialogProps: DialogAPI
  /** Form field values */
  formState: FeedbackFormState
  /** Set a form field value */
  setField(field: keyof FeedbackFormState, value: string): void
  /** Submit the feedback form */
  submit(): Promise<void>
  /** Reset form to initial state */
  reset(): void
  /** ARIA props for the feedback dialog */
  ariaProps: Partial<AccessibilityProps> & Record<string, unknown>
}

export function createFeedbackDialog(props: FeedbackDialogProps = {}): FeedbackDialogAPI {
  const {
    open: controlledOpen,
    onOpenChange,
    onSubmit,
    type = 'general',
  } = props

  const dialog = createDialog({
    open: controlledOpen,
    onOpenChange,
    modal: true,
  })

  let isSubmitting = false
  let isSubmitted = false
  let isFailed = false

  const formState: FeedbackFormState = {
    comment: '',
    email: '',
    honeypot: '',
  }

  const feedbackId = props.idPrefix ? `${props.idPrefix}-feedback` : generateId('rfr-feedback')

  function setField(field: keyof FeedbackFormState, value: string): void {
    formState[field] = value
  }

  async function submit(): Promise<void> {
    // Honeypot check — bots fill this hidden field
    if (formState.honeypot) {
      return
    }

    if (!formState.comment.trim()) {
      return
    }

    isSubmitting = true
    isFailed = false

    const data: FeedbackData = {
      comment: formState.comment,
      type,
      ...(formState.email ? { email: formState.email } : {}),
    }

    try {
      await onSubmit?.(data)
      isSubmitting = false
      isSubmitted = true
    } catch {
      isSubmitting = false
      isFailed = true
    }
  }

  function reset(): void {
    formState.comment = ''
    formState.email = ''
    formState.honeypot = ''
    isSubmitting = false
    isSubmitted = false
    isFailed = false
  }

  const ariaProps: Partial<AccessibilityProps> & Record<string, unknown> = {
    role: 'dialog',
    'aria-modal': true,
    'aria-labelledby': `${feedbackId}-title`,
    'aria-describedby': `${feedbackId}-desc`,
    id: feedbackId,
  }

  return {
    get state() {
      return {
        get open() {
          return dialog.state.open
        },
        get isSubmitting() {
          return isSubmitting
        },
        get isSubmitted() {
          return isSubmitted
        },
        get isFailed() {
          return isFailed
        },
      }
    },
    dialogProps: dialog,
    formState,
    setField,
    submit,
    reset,
    ariaProps,
  }
}
