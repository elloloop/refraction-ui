import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the grid reads. A brand sets any of them; each falls
 * back to the theme's tokens.
 */
export const statGridTokens: TokenContract = {
  name: 'stat-grid',
  tokens: {
    gap: { variable: '--rfr-stat-grid-gap', fallback: '2rem', description: 'Room between plain stats' },
    'card-gap': { variable: '--rfr-stat-grid-card-gap', fallback: '0.75rem', description: 'Room between cards' },
    'item-gap': { variable: '--rfr-stat-grid-item-gap', fallback: '0.25rem', description: 'Room between a value, its label and its description' },
    'item-width': { variable: '--rfr-stat-grid-item-width', fallback: '12rem', description: 'Least width of a stat: a grid too narrow for its columns has fewer' },
    'card-bg': { variable: '--rfr-stat-grid-card-bg', fallback: 'hsl(var(--card))', description: 'Fill of a card' },
    'card-border': { variable: '--rfr-stat-grid-card-border', fallback: 'hsl(var(--border))', description: 'Outline of a card' },
    'card-border-width': { variable: '--rfr-stat-grid-card-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a card' },
    'card-radius': { variable: '--rfr-stat-grid-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a card' },
    'card-shadow': { variable: '--rfr-stat-grid-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow of a card' },
    'card-padding': { variable: '--rfr-stat-grid-card-padding', fallback: 'calc(var(--card-padding,1.5rem)/1.5)', description: 'Room inside a card' },
    'value-fg': { variable: '--rfr-stat-grid-value-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Value of a plain stat' },
    'value-font-size': { variable: '--rfr-stat-grid-value-font-size', fallback: '1.875rem', description: 'Text size of the value of a plain stat' },
    'card-value-fg': { variable: '--rfr-stat-grid-card-value-fg', fallback: 'hsl(var(--card-foreground))', description: 'Value in a card' },
    'card-value-font-size': { variable: '--rfr-stat-grid-card-value-font-size', fallback: '1.5rem', description: 'Text size of the value in a card' },
    'value-font-weight': { variable: '--rfr-stat-grid-value-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the value' },
    'value-positive-fg': { variable: '--rfr-stat-grid-value-positive-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Value with the positive tone' },
    'value-negative-fg': { variable: '--rfr-stat-grid-value-negative-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Value with the negative tone' },
    'value-caution-fg': { variable: '--rfr-stat-grid-value-caution-fg', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'Value with the caution tone' },
    'label-fg': { variable: '--rfr-stat-grid-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label' },
    'label-font-size': { variable: '--rfr-stat-grid-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-stat-grid-label-font-weight', fallback: '400', description: 'Weight of the label' },
    'description-fg': { variable: '--rfr-stat-grid-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Line that explains the figure' },
    'description-font-size': { variable: '--rfr-stat-grid-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the line that explains the figure' },
  },
}

/**
 * A column is as wide as its share of the grid with `count` columns, and never
 * narrower than the least width of a stat: where the grid is too narrow for
 * that there are fewer columns. It follows the grid's own width, not the
 * window's.
 */
export const statGridVariants = cva({
  base: 'grid',
  variants: {
    columns: {
      '1': 'grid-cols-1',
      '2': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-stat-grid-item-width,12rem),calc((100%_-_var(--stat-grid-gap))/2))),1fr))]',
      '3': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-stat-grid-item-width,12rem),calc((100%_-_2*var(--stat-grid-gap))/3))),1fr))]',
      '4': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-stat-grid-item-width,12rem),calc((100%_-_3*var(--stat-grid-gap))/4))),1fr))]',
      auto: 'grid-cols-[repeat(auto-fill,minmax(min(var(--rfr-stat-grid-item-width,12rem),100%),1fr))]',
    },
    variant: {
      plain: '[--stat-grid-gap:var(--rfr-stat-grid-gap,2rem)] gap-[var(--stat-grid-gap)]',
      card: '[--stat-grid-gap:var(--rfr-stat-grid-card-gap,0.75rem)] gap-[var(--stat-grid-gap)]',
    },
  },
  defaultVariants: {
    columns: '3',
    variant: 'plain',
  },
})

/** Individual stat item container (role="listitem"). */
export const statItemVariants = cva({
  base: 'flex min-w-0 flex-col gap-[var(--rfr-stat-grid-item-gap,0.25rem)] [overflow-wrap:anywhere]',
  variants: {
    variant: {
      plain: '',
      card: 'rounded-[var(--rfr-stat-grid-card-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-stat-grid-card-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-stat-grid-card-border,hsl(var(--border)))] bg-[var(--rfr-stat-grid-card-bg,hsl(var(--card)))] p-[var(--rfr-stat-grid-card-padding,calc(var(--card-padding,1.5rem)/1.5))] [box-shadow:var(--rfr-stat-grid-card-shadow,var(--card-shadow,var(--shadow-sm)))]',
    },
  },
  defaultVariants: {
    variant: 'plain',
  },
})

/** The value of a stat, by variant and tone. */
export const statValueVariants = cva({
  base: 'leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)] tabular-nums [font-weight:var(--rfr-stat-grid-value-font-weight,var(--heading-weight,600))]',
  variants: {
    variant: {
      plain: 'text-[length:var(--rfr-stat-grid-value-font-size,1.875rem)]',
      card: 'text-[length:var(--rfr-stat-grid-card-value-font-size,1.5rem)]',
    },
    tone: {
      default: '',
      positive: 'text-[color:var(--rfr-stat-grid-value-positive-fg,hsl(var(--success-text,var(--success))))]',
      negative: 'text-[color:var(--rfr-stat-grid-value-negative-fg,hsl(var(--destructive-text,var(--destructive))))]',
      caution: 'text-[color:var(--rfr-stat-grid-value-caution-fg,hsl(var(--warning-text,var(--warning))))]',
    },
  },
  compoundVariants: [
    { variant: 'plain', tone: 'default', class: 'text-[color:var(--rfr-stat-grid-value-fg,hsl(var(--primary-text,var(--primary))))]' },
    { variant: 'card', tone: 'default', class: 'text-[color:var(--rfr-stat-grid-card-value-fg,hsl(var(--card-foreground)))]' },
  ],
  defaultVariants: {
    variant: 'plain',
    tone: 'default',
  },
})

/** The descriptive label, under the value or above it. */
export const statLabelVariants = cva({
  base: 'leading-snug text-[length:var(--rfr-stat-grid-label-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-stat-grid-label-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-stat-grid-label-font-weight,400)]',
  variants: {
    layout: {
      'value-first': '',
      'label-first': '',
    },
  },
  defaultVariants: {
    layout: 'value-first',
  },
})

/** Optional line under a stat explaining how it was computed. */
export const statDescriptionClass =
  'leading-snug text-[length:var(--rfr-stat-grid-description-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-stat-grid-description-fg,hsl(var(--muted-foreground)))]'

/** @deprecated Use `statItemVariants()`; kept for existing imports. */
export const statItemClass = statItemVariants()

/** @deprecated Use `statValueVariants()`; kept for existing imports. */
export const statValueClass = statValueVariants()

/** @deprecated Use `statLabelVariants()`; kept for existing imports. */
export const statLabelClass = statLabelVariants()
