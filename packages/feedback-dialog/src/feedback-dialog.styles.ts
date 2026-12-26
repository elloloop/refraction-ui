import { buttonVariants } from '@refraction-ui/button'
import {
  dialogContentVariants,
  dialogDescriptionStyles,
  dialogFooterStyles,
  dialogHeaderStyles,
  dialogTitleStyles,
  overlayStyles,
} from '@refraction-ui/dialog'
import { inputVariants } from '@refraction-ui/input'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { textareaVariants } from '@refraction-ui/textarea'

/**
 * What a feedback dialog reads on top of a dialog's own properties
 * (`--rfr-dialog-*`). Its fields and buttons follow `--rfr-textarea-*`,
 * `--rfr-input-*` and `--rfr-button-*`.
 */
export const feedbackDialogTokens: TokenContract = {
  name: 'feedback-dialog',
  tokens: {
    width: { variable: '--rfr-feedback-dialog-width', fallback: '28rem', description: 'Widest it gets' },
    'video-width': { variable: '--rfr-feedback-dialog-video-width', fallback: '32rem', description: 'Widest it gets, video' },
    'comment-height': { variable: '--rfr-feedback-dialog-comment-height', fallback: '7rem', description: 'Least height of the comment field' },
    'field-gap': { variable: '--rfr-feedback-dialog-field-gap', fallback: '0.75rem', description: 'Room between the fields' },
    'error-fg': { variable: '--rfr-feedback-dialog-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Words that say it could not be sent' },
    'success-icon-fg': { variable: '--rfr-feedback-dialog-success-icon-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Check mark once it is sent' },
    'success-font-size': { variable: '--rfr-feedback-dialog-success-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size once it is sent' },
    'success-font-weight': { variable: '--rfr-feedback-dialog-success-font-weight', fallback: '500', description: 'Weight of the text once it is sent' },
  },
}

/** A dialog's panel, as narrow as a short form needs. */
export const feedbackDialogVariants = cva({
  base: dialogContentVariants(),
  variants: {
    type: {
      text: '[--rfr-dialog-width:var(--rfr-feedback-dialog-width,28rem)]',
      video: '[--rfr-dialog-width:var(--rfr-feedback-dialog-video-width,32rem)]',
      general: '[--rfr-dialog-width:var(--rfr-feedback-dialog-width,28rem)]',
    },
  },
  defaultVariants: {
    type: 'general',
  },
})

export const feedbackDialogHeaderStyles = dialogHeaderStyles

export const feedbackDialogTitleStyles = dialogTitleStyles

export const feedbackDialogDescriptionStyles = dialogDescriptionStyles

export const feedbackDialogFooterStyles = dialogFooterStyles

/** The shade over the page behind the dialog. */
export const feedbackDialogOverlayStyles = overlayStyles

export const feedbackDialogFieldsStyles = 'grid min-w-0 gap-[var(--rfr-feedback-dialog-field-gap,0.75rem)]'

export const feedbackDialogCommentStyles = `${textareaVariants()} resize-y [--rfr-textarea-height:var(--rfr-feedback-dialog-comment-height,7rem)]`

export const feedbackDialogEmailStyles = inputVariants()

/** The line that says it could not be sent, over the buttons. */
export const feedbackDialogErrorStyles =
  'text-[length:var(--font-size-sm,0.875rem)] leading-normal break-words text-[color:var(--rfr-feedback-dialog-error-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** The two buttons of the dialog. */
export const feedbackDialogButtonVariants = cva({
  variants: {
    variant: {
      default: buttonVariants(),
      outline: buttonVariants({ variant: 'outline' }),
    },
  },
  defaultVariants: {
    variant: 'default',
  },
})

/**
 * The button that opens the dialog: the classes of Button's default, written
 * out because they carry no specificity here (`:where()`). Apps style this
 * button themselves, so every class passed to it has to win, also under the
 * pointer. A test compares them with Button's.
 */
export const feedbackButtonStyles =
  '[:where(&)]:inline-flex [:where(&)]:min-h-[var(--rfr-button-height,var(--input-height,2.5rem))] [:where(&)]:items-center [:where(&)]:justify-center [:where(&)]:gap-[var(--rfr-button-gap,0.5rem)] [:where(&)]:whitespace-nowrap [:where(&)]:rounded-[var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))] [:where(&)]:bg-[var(--rfr-button-bg,hsl(var(--primary)))] [:where(&:hover)]:bg-[var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))] [:where(&)]:px-[var(--rfr-button-padding-x,1rem)] [:where(&)]:text-[length:var(--rfr-button-font-size,var(--font-size-sm,0.875rem))] [:where(&)]:text-[color:var(--rfr-button-fg,hsl(var(--primary-foreground)))] [:where(&)]:[font-weight:var(--rfr-button-font-weight,500)] [:where(&)]:[box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] [:where(&)]:transition-colors motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-button-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:pointer-events-none disabled:opacity-[var(--rfr-button-disabled-opacity,var(--disabled-opacity,0.5))] [:where(&>svg:not([width]))]:size-[var(--rfr-button-icon-size,1rem)]'

/** What stands in the dialog once the feedback is sent. */
export const feedbackDialogSuccessStyles =
  'flex flex-col items-center gap-3 text-center [&>svg]:size-8 [&>svg]:shrink-0 [&>svg]:text-[color:var(--rfr-feedback-dialog-success-icon-fg,hsl(var(--success-text,var(--success))))]'

export const feedbackDialogSuccessMessageStyles =
  'text-[length:var(--rfr-feedback-dialog-success-font-size,var(--font-size-base,1rem))] leading-normal text-balance break-words [font-weight:var(--rfr-feedback-dialog-success-font-weight,500)]'
