import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the numbered steps read. A brand sets any of them; each falls back to the theme's tokens. */
export const numberedStepsTokens: TokenContract = {
  name: 'numbered-steps',
  tokens: {
    gap: { variable: '--rfr-numbered-steps-gap', fallback: '1.25rem', description: 'Room between two cards' },
    'min-width': { variable: '--rfr-numbered-steps-min-width', fallback: '12rem', description: 'Narrowest a card gets before the grid drops a column' },
    padding: { variable: '--rfr-numbered-steps-padding', fallback: 'calc(var(--card-padding,1.5rem)/1.2)', description: 'Room inside a card' },
    radius: { variable: '--rfr-numbered-steps-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a card' },
    bg: { variable: '--rfr-numbered-steps-bg', fallback: 'hsl(var(--card))', description: 'Fill of a card' },
    border: { variable: '--rfr-numbered-steps-border', fallback: 'hsl(var(--border))', description: 'Outline of a card' },
    'border-width': { variable: '--rfr-numbered-steps-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width of a card' },
    shadow: { variable: '--rfr-numbered-steps-shadow', fallback: 'none', description: 'Shadow of a card' },
    'ordinal-fg': { variable: '--rfr-numbered-steps-ordinal-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text of the number' },
    'ordinal-font-size': { variable: '--rfr-numbered-steps-ordinal-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the number' },
    'ordinal-font-weight': { variable: '--rfr-numbered-steps-ordinal-font-weight', fallback: '500', description: 'Weight of the number' },
    'ordinal-font-family': { variable: '--rfr-numbered-steps-ordinal-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of the number' },
    'title-fg': { variable: '--rfr-numbered-steps-title-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of a title' },
    'title-font-size': { variable: '--rfr-numbered-steps-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a title' },
    'title-font-weight': { variable: '--rfr-numbered-steps-title-font-weight', fallback: '600', description: 'Weight of a title, as a number' },
    'body-fg': { variable: '--rfr-numbered-steps-body-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the body' },
    'body-font-size': { variable: '--rfr-numbered-steps-body-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the body' },
  },
}

/**
 * Container grid for the numbered steps. It has as many columns as
 * `--numbered-steps-columns` says. Where a card would get narrower than its
 * smallest width it has `--numbered-steps-fewer-columns`, which `fewerStepColumns`
 * works out, and from there on one less at a time, down to a single column. The
 * `columns` variant sets the first number; an adapter sets both inline.
 *
 * What the grid is too narrow by, times 9999, is wider than any column as soon
 * as it is more than nothing: that is how it changes from one number to the other.
 *
 * The 0.1px off each column keeps a rounded sum from exceeding the container,
 * which would drop a column too early.
 */
export const numberedStepsVariants = cva({
  base: 'grid gap-[var(--rfr-numbered-steps-gap,1.25rem)] [grid-template-columns:repeat(auto-fill,minmax(min(100%,max(var(--rfr-numbered-steps-min-width,12rem),calc((100%_-_(var(--numbered-steps-columns)_-_1)_*_var(--rfr-numbered-steps-gap,1.25rem))_/_var(--numbered-steps-columns)_-_0.1px),min(calc((100%_-_(var(--numbered-steps-fewer-columns,var(--numbered-steps-columns))_-_1)_*_var(--rfr-numbered-steps-gap,1.25rem))_/_var(--numbered-steps-fewer-columns,var(--numbered-steps-columns))_-_0.1px),calc((var(--numbered-steps-columns)_*_var(--rfr-numbered-steps-min-width,12rem)_+_(var(--numbered-steps-columns)_-_1)_*_var(--rfr-numbered-steps-gap,1.25rem)_-_100%)_*_9999)))),1fr))]',
  variants: {
    columns: {
      '2': '[--numbered-steps-columns:2]',
      '3': '[--numbered-steps-columns:3]',
      '4': '[--numbered-steps-columns:4]',
      '5': '[--numbered-steps-columns:5]',
    },
  },
  defaultVariants: {
    columns: '3',
  },
})

/** Individual step card. */
export const numberedStepsItemClass =
  'flex min-w-0 flex-col break-words rounded-[var(--rfr-numbered-steps-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-numbered-steps-border-width,var(--border-width,1px))] border-solid border-[color:var(--rfr-numbered-steps-border,hsl(var(--border)))] bg-[var(--rfr-numbered-steps-bg,hsl(var(--card)))] p-[var(--rfr-numbered-steps-padding,calc(var(--card-padding,1.5rem)/1.2))] [box-shadow:var(--rfr-numbered-steps-shadow,none)]'

/** Zero-padded ordinal badge above each step title. */
export const numberedStepsOrdinalClass =
  '[font-family:var(--rfr-numbered-steps-ordinal-font-family,var(--font-mono,ui-monospace,monospace))] text-[length:var(--rfr-numbered-steps-ordinal-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-numbered-steps-ordinal-font-weight,500)] tabular-nums text-[color:var(--rfr-numbered-steps-ordinal-fg,hsl(var(--primary-text,var(--primary))))]'

/** Step title. */
export const numberedStepsTitleClass =
  'mt-3 text-[length:var(--rfr-numbered-steps-title-font-size,var(--font-size-sm,0.875rem))] leading-snug [font-weight:var(--rfr-numbered-steps-title-font-weight,600)] text-[color:var(--rfr-numbered-steps-title-fg,hsl(var(--card-foreground)))]'

/** Step body copy. */
export const numberedStepsBodyClass =
  'mt-1 text-[length:var(--rfr-numbered-steps-body-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-numbered-steps-body-fg,hsl(var(--muted-foreground)))]'
