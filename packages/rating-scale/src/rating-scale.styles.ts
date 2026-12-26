import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a rating scale reads. A brand sets any of them; each falls back to the theme's tokens. */
export const ratingScaleTokens: TokenContract = {
  name: 'rating-scale',
  tokens: {
    gap: { variable: '--rfr-rating-scale-gap', fallback: '0.75rem', description: 'Room between the scale and its end labels' },
    'item-gap': { variable: '--rfr-rating-scale-item-gap', fallback: '0.375rem', description: 'Room between points' },
    'item-bg': { variable: '--rfr-rating-scale-item-bg', fallback: 'hsl(var(--background))', description: 'Fill of a point' },
    'item-fg': { variable: '--rfr-rating-scale-item-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a point' },
    'item-border': { variable: '--rfr-rating-scale-item-border', fallback: 'hsl(var(--input))', description: 'Outline of a point' },
    'item-bg-hover': { variable: '--rfr-rating-scale-item-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a point under the pointer' },
    'item-fg-hover': { variable: '--rfr-rating-scale-item-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text of a point under the pointer' },
    'item-border-hover': { variable: '--rfr-rating-scale-item-border-hover', fallback: 'hsl(var(--primary)/0.4)', description: 'Outline of a point under the pointer' },
    'item-bg-checked': { variable: '--rfr-rating-scale-item-bg-checked', fallback: 'hsl(var(--primary))', description: 'Fill of the chosen point' },
    'item-bg-checked-hover': { variable: '--rfr-rating-scale-item-bg-checked-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of the chosen point under the pointer' },
    'item-fg-checked': { variable: '--rfr-rating-scale-item-fg-checked', fallback: 'hsl(var(--primary-foreground))', description: 'Text of the chosen point' },
    'item-border-width': { variable: '--rfr-rating-scale-item-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a point' },
    'item-radius': { variable: '--rfr-rating-scale-item-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of a point' },
    'item-font-weight': { variable: '--rfr-rating-scale-item-font-weight', fallback: '500', description: 'Weight of the text' },
    'item-size-sm': { variable: '--rfr-rating-scale-item-size-sm', fallback: '2rem', description: 'Height and least width of a point, sm' },
    'item-padding-x-sm': { variable: '--rfr-rating-scale-item-padding-x-sm', fallback: '0.375rem', description: 'Room left and right of a word, sm' },
    'item-font-size-sm': { variable: '--rfr-rating-scale-item-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    'item-size': { variable: '--rfr-rating-scale-item-size', fallback: '2.5rem', description: 'Height and least width of a point, md' },
    'item-padding-x': { variable: '--rfr-rating-scale-item-padding-x', fallback: '0.625rem', description: 'Room left and right of a word, md' },
    'item-font-size': { variable: '--rfr-rating-scale-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, md' },
    'label-fg': { variable: '--rfr-rating-scale-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'End labels' },
    'label-font-size': { variable: '--rfr-rating-scale-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the end labels' },
    ring: { variable: '--rfr-rating-scale-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-rating-scale-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-rating-scale-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

/** Container row that holds the points plus optional end labels. */
export const ratingScaleVariants = cva({
  base: 'inline-flex max-w-full flex-wrap items-center gap-x-[var(--rfr-rating-scale-gap,0.75rem)] gap-y-2',
  variants: {
    size: {
      sm: '',
      md: '',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Row of point buttons (the scale itself, between the end labels). */
export const ratingScaleTrackClass =
  'inline-flex max-w-full flex-wrap items-center gap-[var(--rfr-rating-scale-item-gap,0.375rem)]'

/**
 * A single point button. A number makes it square, a word as wide as it needs.
 * The `state` variant carries the selected vs unselected treatment so adapters
 * never inline these classes.
 */
export const ratingScaleItemVariants = cva({
  base: 'inline-flex max-w-full items-center justify-center rounded-[var(--rfr-rating-scale-item-radius,var(--button-radius,calc(var(--radius)-2px)))] border-[length:var(--rfr-rating-scale-item-border-width,max(1px,var(--border-width,1px)))] border-solid py-1 leading-tight [font-weight:var(--rfr-rating-scale-item-font-weight,500)] tabular-nums transition-colors duration-[var(--rfr-rating-scale-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-rating-scale-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-rating-scale-disabled-opacity,var(--disabled-opacity,0.5))]',
  variants: {
    size: {
      sm: 'min-h-[var(--rfr-rating-scale-item-size-sm,2rem)] min-w-[var(--rfr-rating-scale-item-size-sm,2rem)] px-[var(--rfr-rating-scale-item-padding-x-sm,0.375rem)] text-[length:var(--rfr-rating-scale-item-font-size-sm,var(--font-size-xs,0.75rem))]',
      md: 'min-h-[var(--rfr-rating-scale-item-size,2.5rem)] min-w-[var(--rfr-rating-scale-item-size,2.5rem)] px-[var(--rfr-rating-scale-item-padding-x,0.625rem)] text-[length:var(--rfr-rating-scale-item-font-size,var(--font-size-sm,0.875rem))]',
    },
    state: {
      checked: 'border-transparent bg-[var(--rfr-rating-scale-item-bg-checked,hsl(var(--primary)))] text-[color:var(--rfr-rating-scale-item-fg-checked,hsl(var(--primary-foreground)))] enabled:hover:bg-[var(--rfr-rating-scale-item-bg-checked-hover,hsl(var(--primary)/0.9))]',
      unchecked: 'border-[color:var(--rfr-rating-scale-item-border,hsl(var(--input)))] bg-[var(--rfr-rating-scale-item-bg,hsl(var(--background)))] text-[color:var(--rfr-rating-scale-item-fg,hsl(var(--foreground)))] enabled:hover:border-[color:var(--rfr-rating-scale-item-border-hover,hsl(var(--primary)/0.4))] enabled:hover:bg-[var(--rfr-rating-scale-item-bg-hover,hsl(var(--accent)))] enabled:hover:text-[color:var(--rfr-rating-scale-item-fg-hover,hsl(var(--accent-foreground)))]',
    },
  },
  defaultVariants: {
    size: 'md',
    state: 'unchecked',
  },
})

/** End-label text flanking the scale (e.g. "Never seen this" / "Could write it"). */
export const ratingScaleLabelClass =
  'text-[length:var(--rfr-rating-scale-label-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-rating-scale-label-fg,hsl(var(--muted-foreground)))] [[aria-disabled=true]>&]:opacity-[var(--rfr-rating-scale-disabled-opacity,var(--disabled-opacity,0.5))]'
