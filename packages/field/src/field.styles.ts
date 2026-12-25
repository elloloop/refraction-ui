import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a field reads. A brand sets any of them; each falls back to the theme's tokens. */
export const fieldTokens: TokenContract = {
  name: 'field',
  tokens: {
    'label-fg': { variable: '--rfr-field-label-fg', fallback: 'hsl(var(--foreground))', description: 'Label' },
    'label-font-size': { variable: '--rfr-field-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-field-label-font-weight', fallback: '500', description: 'Text weight of a label above its control' },
    'label-font-weight-inline': { variable: '--rfr-field-label-font-weight-inline', fallback: '400', description: 'Text weight of a label beside its control' },
    'eyebrow-fg': { variable: '--rfr-field-eyebrow-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label, eyebrow' },
    'eyebrow-font-size': { variable: '--rfr-field-eyebrow-font-size', fallback: '0.6875rem', description: 'Text size of the label, eyebrow' },
    'eyebrow-font-weight': { variable: '--rfr-field-eyebrow-font-weight', fallback: '600', description: 'Text weight of the label, eyebrow' },
    'hint-fg': { variable: '--rfr-field-hint-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Hint' },
    'hint-font-size': { variable: '--rfr-field-hint-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the hint and of the error, which takes its place' },
    'error-fg': { variable: '--rfr-field-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Error' },
    'required-fg': { variable: '--rfr-field-required-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Asterisk of a required field' },
    'optional-fg': { variable: '--rfr-field-optional-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Words that mark an optional field' },
    gap: { variable: '--rfr-field-gap', fallback: '0.375rem', description: 'Room between label, control and hint, one above the other' },
    'gap-x': { variable: '--rfr-field-gap-x', fallback: '0.5rem', description: 'Room between a control and the label beside it' },
    'gap-y': { variable: '--rfr-field-gap-y', fallback: '0.125rem', description: 'Room between a label beside its control and the hint' },
    'gap-x-horizontal': { variable: '--rfr-field-gap-x-horizontal', fallback: '1rem', description: 'Room between the words and a control at the end of the row' },
    'words-width': { variable: '--rfr-field-words-width', fallback: '14rem', description: 'Least width of the words beside a control at the end of the row. With less room the control goes below them' },
  },
}

/**
 * Field root. `stacked` puts the label above the control; `inline` is a
 * two-column grid — control, then label — so a hint lines up under the label
 * of a checkbox or switch rather than trailing beside it; `horizontal` is a
 * row with the words at the start and the control at its end.
 */
export const fieldVariants = cva({
  base: 'min-w-0',
  variants: {
    layout: {
      // `:where`: any gap a caller gives wins.
      stacked: 'flex flex-col [:where(&)]:gap-[var(--rfr-field-gap,0.375rem)]',
      // A checkbox or switch of any height is in the middle of the label's first 20px line,
      // also when the label takes several.
      inline: 'inline-grid grid-cols-[auto_minmax(0,1fr)] items-center [:where(&)]:gap-x-[var(--rfr-field-gap-x,0.5rem)] [:where(&)]:gap-y-[var(--rfr-field-gap-y,0.125rem)] [&>:is([role=checkbox],[role=switch],[role=radio],[type=checkbox],[type=radio])]:self-start [&>:is([role=checkbox],[role=switch],[role=radio],[type=checkbox],[type=radio])]:translate-y-[calc(0.625rem-50%)]',
      // Wraps, so a control that finds no room beside the words goes below them.
      horizontal: 'flex flex-wrap items-center [:where(&)]:gap-x-[var(--rfr-field-gap-x-horizontal,1rem)] [:where(&)]:gap-y-[var(--rfr-field-gap,0.375rem)]',
    },
    grow: {
      true: 'flex-1 basis-56',
      false: '',
    },
  },
  defaultVariants: {
    layout: 'stacked',
    grow: 'false',
  },
})

/**
 * Field label. `default` matches the library's form labels; `eyebrow` is the
 * compact uppercase caption used in dense toolbars and filter rows.
 */
export const fieldLabelVariants = cva({
  base: 'break-words',
  variants: {
    layout: {
      stacked: '',
      inline: '',
      horizontal: '',
    },
    tone: {
      default: 'text-[length:var(--rfr-field-label-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-field-label-fg,hsl(var(--foreground)))]',
      eyebrow: 'text-[length:var(--rfr-field-eyebrow-font-size,0.6875rem)] [font-weight:var(--rfr-field-eyebrow-font-weight,600)] uppercase tracking-wider text-[color:var(--rfr-field-eyebrow-fg,hsl(var(--muted-foreground)))]',
    },
  },
  compoundVariants: [
    { layout: 'stacked', tone: 'default', class: '[font-weight:var(--rfr-field-label-font-weight,500)]' },
    { layout: 'inline', tone: 'default', class: '[font-weight:var(--rfr-field-label-font-weight-inline,400)]' },
    { layout: 'horizontal', tone: 'default', class: '[font-weight:var(--rfr-field-label-font-weight,500)]' },
    { layout: 'stacked', tone: 'eyebrow', class: 'leading-4' },
    { layout: 'horizontal', tone: 'eyebrow', class: 'leading-4' },
    // As high as a label's line, which the control is lined up with.
    { layout: 'inline', tone: 'eyebrow', class: 'leading-5' },
  ],
  defaultVariants: {
    layout: 'stacked',
    tone: 'default',
  },
})

/** Helper copy under the control (under the label, in the inline layout). */
export const fieldHintVariants = cva({
  base: 'break-words text-[length:var(--rfr-field-hint-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] text-[color:var(--rfr-field-hint-fg,hsl(var(--muted-foreground)))]',
  variants: {
    layout: {
      stacked: '',
      inline: 'col-start-2',
      horizontal: '',
    },
  },
  defaultVariants: {
    layout: 'stacked',
  },
})

/** What is wrong with the value. As large as the hint, whose place it takes, so nothing moves. */
export const fieldErrorVariants = cva({
  base: 'break-words text-[length:var(--rfr-field-hint-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] text-[color:var(--rfr-field-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
  variants: {
    layout: {
      stacked: '',
      inline: 'col-start-2',
      horizontal: '',
    },
  },
  defaultVariants: {
    layout: 'stacked',
  },
})

/**
 * The label and what is under it, in the horizontal layout. They take all the
 * room the control leaves: the control grows 100000 times less, and only
 * fills a line it has to itself.
 */
export const fieldWordsClass =
  'flex min-w-0 flex-col gap-[var(--rfr-field-gap-y,0.125rem)] [flex:99999_1_var(--rfr-field-words-width,14rem)]'

/** The control's place in the horizontal layout. */
export const fieldControlClass = 'min-w-0 [flex:1_1_auto]'

/** The asterisk after the label of a required field. */
export const fieldRequiredClass =
  'ms-0.5 text-[color:var(--rfr-field-required-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** The words after the label of an optional field. */
export const fieldOptionalClass = 'font-normal text-[color:var(--rfr-field-optional-fg,hsl(var(--muted-foreground)))]'
