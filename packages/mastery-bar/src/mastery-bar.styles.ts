import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the bar reads. A brand sets any of them; each falls
 * back to the theme's tokens.
 */
export const masteryBarTokens: TokenContract = {
  name: 'mastery-bar',
  tokens: {
    bg: { variable: '--rfr-mastery-bar-bg', fallback: 'hsl(var(--primary))', description: 'Fill' },
    'muted-bg': { variable: '--rfr-mastery-bar-muted-bg', fallback: 'hsl(var(--primary)/0.5)', description: 'Fill of a muted bar' },
    'track-bg': { variable: '--rfr-mastery-bar-track-bg', fallback: 'hsl(var(--muted-foreground)/0.2)', description: 'Track behind the fill' },
    radius: { variable: '--rfr-mastery-bar-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the track and the fill' },
    height: { variable: '--rfr-mastery-bar-height', fallback: '0.5rem', description: 'Height of the track, medium' },
    'height-sm': { variable: '--rfr-mastery-bar-height-sm', fallback: '0.375rem', description: 'Height of the track, small' },
    'height-lg': { variable: '--rfr-mastery-bar-height-lg', fallback: '0.75rem', description: 'Height of the track, large' },
    duration: { variable: '--rfr-mastery-bar-duration', fallback: '300ms', description: 'How long the fill takes to its next value' },
    gap: { variable: '--rfr-mastery-bar-gap', fallback: '0.375rem', description: 'Room between the labels and the track' },
    'font-size': { variable: '--rfr-mastery-bar-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the labels' },
    'leading-label-fg': { variable: '--rfr-mastery-bar-leading-label-fg', fallback: 'hsl(var(--foreground))', description: 'Label at the start: what is mastered' },
    'leading-label-font-weight': { variable: '--rfr-mastery-bar-leading-label-font-weight', fallback: '500', description: 'Weight of the label at the start' },
    'label-fg': { variable: '--rfr-mastery-bar-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label at the end: how far' },
    'label-font-weight': { variable: '--rfr-mastery-bar-label-font-weight', fallback: '400', description: 'Weight of the label at the end' },
  },
}

/** Track (outer container). `size` controls its height. */
export const masteryBarVariants = cva({
  base: 'w-full overflow-hidden rounded-[var(--rfr-mastery-bar-radius,var(--radius-pill,9999px))] bg-[var(--rfr-mastery-bar-track-bg,hsl(var(--muted-foreground)/0.2))]',
  variants: {
    size: {
      sm: 'h-[var(--rfr-mastery-bar-height-sm,0.375rem)]',
      md: 'h-[var(--rfr-mastery-bar-height,0.5rem)]',
      lg: 'h-[var(--rfr-mastery-bar-height-lg,0.75rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Fill (inner bar). `muted` is for secondary or inactive skills. */
export const masteryBarFillVariants = cva({
  base: 'h-full rounded-[inherit] transition-[width] duration-[var(--rfr-mastery-bar-duration,300ms)] ease-out motion-reduce:transition-none',
  variants: {
    muted: {
      true: 'bg-[var(--rfr-mastery-bar-muted-bg,hsl(var(--primary)/0.5))]',
      false: 'bg-[var(--rfr-mastery-bar-bg,hsl(var(--primary)))]',
    },
  },
  defaultVariants: {
    muted: 'false',
  },
})

/** Class for the label at the end. It keeps its place when it is the only one. */
export const masteryBarLabelClass =
  'ms-auto max-w-[60%] shrink-0 text-end tabular-nums text-[color:var(--rfr-mastery-bar-label-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-mastery-bar-label-font-weight,400)]'

/** Class for the label at the start. */
export const masteryBarLeadingLabelClass =
  'min-w-0 [overflow-wrap:anywhere] text-[color:var(--rfr-mastery-bar-leading-label-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-mastery-bar-leading-label-font-weight,500)]'

/** Row of labels above the track. */
export const masteryBarHeaderClass =
  'mb-[var(--rfr-mastery-bar-gap,0.375rem)] flex items-baseline justify-between gap-3 text-[length:var(--rfr-mastery-bar-font-size,var(--font-size-xs,0.75rem))] leading-snug'
