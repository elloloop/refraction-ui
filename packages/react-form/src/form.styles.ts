import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a form reads. A brand sets any of them; each falls back to the theme's tokens. */
export const formTokens: TokenContract = {
  name: 'form',
  tokens: {
    gap: { variable: '--rfr-form-gap', fallback: '0.375rem', description: 'Room between label, control and the words under it' },
    'label-fg': { variable: '--rfr-form-label-fg', fallback: 'hsl(var(--foreground))', description: 'Label' },
    'label-fg-invalid': { variable: '--rfr-form-label-fg-invalid', fallback: 'var(--rfr-form-label-fg,hsl(var(--foreground)))', description: 'Label of an invalid field' },
    'label-font-size': { variable: '--rfr-form-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-form-label-font-weight', fallback: '500', description: 'Text weight of the label' },
    'label-disabled-opacity': { variable: '--rfr-form-label-disabled-opacity', fallback: '0.7', description: 'Opacity of the label after a disabled control' },
    'required-fg': { variable: '--rfr-form-required-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Asterisk of a required field' },
    'optional-fg': { variable: '--rfr-form-optional-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Words that mark an optional field' },
    'description-fg': { variable: '--rfr-form-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Helper text' },
    'description-font-size': { variable: '--rfr-form-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the helper text' },
    'message-fg': { variable: '--rfr-form-message-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Error message' },
    'message-font-size': { variable: '--rfr-form-message-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the error message' },
    'message-font-weight': { variable: '--rfr-form-message-font-weight', fallback: '400', description: 'Text weight of the error message' },
    'error-fg': { variable: '--rfr-form-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Text and icon of the error of the whole form' },
    'error-bg': { variable: '--rfr-form-error-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.1)', description: 'Fill behind the error of the whole form' },
    'error-border': { variable: '--rfr-form-error-border', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.2)', description: 'Outline of the error of the whole form' },
    'error-border-width': { variable: '--rfr-form-error-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width of the error of the whole form' },
    'error-radius': { variable: '--rfr-form-error-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the error of the whole form' },
    'error-padding': { variable: '--rfr-form-error-padding', fallback: '0.75rem', description: 'Room around the error of the whole form' },
    'error-font-size': { variable: '--rfr-form-error-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the error of the whole form' },
    'error-font-weight': { variable: '--rfr-form-error-font-weight', fallback: '500', description: 'Text weight of the error of the whole form' },
  },
}

/** One field: label, control, description and message, one above the other. */
export const formItemVariants = cva({
  // `:where`: any gap a caller gives wins.
  base: 'flex min-w-0 flex-col [:where(&)]:gap-[var(--rfr-form-gap,0.375rem)]',
})

export const formLabelVariants = cva({
  base: 'break-words text-[length:var(--rfr-form-label-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-form-label-font-weight,500)] peer-disabled:cursor-not-allowed peer-disabled:opacity-[var(--rfr-form-label-disabled-opacity,0.7)]',
  variants: {
    invalid: {
      true: 'text-[color:var(--rfr-form-label-fg-invalid,var(--rfr-form-label-fg,hsl(var(--foreground))))]',
      false: 'text-[color:var(--rfr-form-label-fg,hsl(var(--foreground)))]',
    },
  },
  defaultVariants: {
    invalid: 'false',
  },
})

/** The asterisk after the label of a required field. */
export const formRequiredClass =
  'ms-0.5 text-[color:var(--rfr-form-required-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** The words after the label of an optional field. */
export const formOptionalClass = 'font-normal text-[color:var(--rfr-form-optional-fg,hsl(var(--muted-foreground)))]'

/** Helper text under the control. */
export const formDescriptionVariants = cva({
  base: 'break-words text-[length:var(--rfr-form-description-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] text-[color:var(--rfr-form-description-fg,hsl(var(--muted-foreground)))]',
})

/** What is wrong with the value. */
export const formMessageVariants = cva({
  base: 'break-words text-[length:var(--rfr-form-message-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] [font-weight:var(--rfr-form-message-font-weight,400)] text-[color:var(--rfr-form-message-fg,hsl(var(--destructive-text,var(--destructive))))]',
})

/** What went wrong with the whole form, with an icon in the middle of its first line. */
export const formErrorVariants = cva({
  base: 'flex min-w-0 items-start gap-2 break-words rounded-[var(--rfr-form-error-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-form-error-border-width,var(--border-width,1px))] border-solid border-[color:var(--rfr-form-error-border,hsl(var(--destructive-text,var(--destructive))/0.2))] bg-[var(--rfr-form-error-bg,hsl(var(--destructive-text,var(--destructive))/0.1))] p-[var(--rfr-form-error-padding,0.75rem)] text-[length:var(--rfr-form-error-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-form-error-font-weight,500)] text-[color:var(--rfr-form-error-fg,hsl(var(--destructive-text,var(--destructive))))] [&>svg]:mt-0.5 [&>svg]:size-4 [&>svg]:shrink-0',
})
