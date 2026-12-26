import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a form reads. A brand sets any of them; each falls back to the theme's tokens. */
export const formTokens: TokenContract = {
  name: 'form',
  tokens: {
    gap: { variable: '--rfr-form-gap', fallback: '0.375rem', description: 'Room between label, control and the words under it' },
    'label-fg': { variable: '--rfr-form-label-fg', fallback: 'hsl(var(--foreground))', description: 'Label' },
    'label-fg-invalid': { variable: '--rfr-form-label-fg-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Label of an invalid field' },
    'label-font-size': { variable: '--rfr-form-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-form-label-font-weight', fallback: '500', description: 'Text weight of the label' },
    'label-disabled-opacity': { variable: '--rfr-form-label-disabled-opacity', fallback: '0.7', description: 'Opacity of the label after a disabled control' },
    'description-fg': { variable: '--rfr-form-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Helper text' },
    'description-font-size': { variable: '--rfr-form-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the helper text' },
    'message-fg': { variable: '--rfr-form-message-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Error message' },
    'message-font-size': { variable: '--rfr-form-message-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the error message' },
    'message-font-weight': { variable: '--rfr-form-message-font-weight', fallback: '500', description: 'Text weight of the error message' },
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
      true: 'text-[color:var(--rfr-form-label-fg-invalid,hsl(var(--destructive-text,var(--destructive))))]',
      false: 'text-[color:var(--rfr-form-label-fg,hsl(var(--foreground)))]',
    },
  },
  defaultVariants: {
    invalid: 'false',
  },
})

/** Helper text under the control. */
export const formDescriptionVariants = cva({
  base: 'break-words text-[length:var(--rfr-form-description-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] text-[color:var(--rfr-form-description-fg,hsl(var(--muted-foreground)))]',
})

/** What is wrong with the value. */
export const formMessageVariants = cva({
  base: 'break-words text-[length:var(--rfr-form-message-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] [font-weight:var(--rfr-form-message-font-weight,500)] text-[color:var(--rfr-form-message-fg,hsl(var(--destructive-text,var(--destructive))))]',
})
