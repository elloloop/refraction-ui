import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the stats, badges and bar read. A brand sets any of
 * them; each falls back to the theme's tokens.
 */
export const progressDisplayTokens: TokenContract = {
  name: 'progress-display',
  tokens: {
    gap: { variable: '--rfr-progress-display-gap', fallback: '1rem', description: 'Room between cards' },
    'stat-width': { variable: '--rfr-progress-display-stat-width', fallback: '7rem', description: 'Least width of a stat card, before fewer stand in a row' },
    'stat-bg': { variable: '--rfr-progress-display-stat-bg', fallback: 'hsl(var(--card))', description: 'Fill of a stat card' },
    'stat-fg': { variable: '--rfr-progress-display-stat-fg', fallback: 'hsl(var(--card-foreground))', description: 'Value in a stat card' },
    'stat-border': { variable: '--rfr-progress-display-stat-border', fallback: 'hsl(var(--border))', description: 'Outline of a stat card' },
    'stat-primary-bg': { variable: '--rfr-progress-display-stat-primary-bg', fallback: 'hsl(var(--primary)/0.06)', description: 'Fill of a primary stat card' },
    'stat-primary-fg': { variable: '--rfr-progress-display-stat-primary-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Value in a primary stat card' },
    'stat-primary-border': { variable: '--rfr-progress-display-stat-primary-border', fallback: 'hsl(var(--primary-text,var(--primary))/0.2)', description: 'Outline of a primary stat card' },
    'stat-success-bg': { variable: '--rfr-progress-display-stat-success-bg', fallback: 'hsl(var(--success)/0.06)', description: 'Fill of a success stat card' },
    'stat-success-fg': { variable: '--rfr-progress-display-stat-success-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Value in a success stat card' },
    'stat-success-border': { variable: '--rfr-progress-display-stat-success-border', fallback: 'hsl(var(--success-text,var(--success))/0.2)', description: 'Outline of a success stat card' },
    'stat-warning-bg': { variable: '--rfr-progress-display-stat-warning-bg', fallback: 'hsl(var(--warning)/0.06)', description: 'Fill of a warning stat card' },
    'stat-warning-fg': { variable: '--rfr-progress-display-stat-warning-fg', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'Value in a warning stat card' },
    'stat-warning-border': { variable: '--rfr-progress-display-stat-warning-border', fallback: 'hsl(var(--warning-text,var(--warning))/0.2)', description: 'Outline of a warning stat card' },
    'stat-destructive-bg': { variable: '--rfr-progress-display-stat-destructive-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.06)', description: 'Fill of a destructive stat card' },
    'stat-destructive-fg': { variable: '--rfr-progress-display-stat-destructive-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Value in a destructive stat card' },
    'stat-destructive-border': { variable: '--rfr-progress-display-stat-destructive-border', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.2)', description: 'Outline of a destructive stat card' },
    'stat-border-width': { variable: '--rfr-progress-display-stat-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a stat card' },
    'stat-radius': { variable: '--rfr-progress-display-stat-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a stat card' },
    'stat-shadow': { variable: '--rfr-progress-display-stat-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow of a stat card' },
    'stat-padding': { variable: '--rfr-progress-display-stat-padding', fallback: 'calc(var(--card-padding,1.5rem)/1.5) calc(var(--card-padding,1.5rem)/2)', description: 'Room inside a stat card' },
    'stat-icon-size': { variable: '--rfr-progress-display-stat-icon-size', fallback: '1.5rem', description: 'Size of the icon in a stat card' },
    'stat-font-size': { variable: '--rfr-progress-display-stat-font-size', fallback: '1.5rem', description: 'Text size of the value' },
    'stat-font-weight': { variable: '--rfr-progress-display-stat-font-weight', fallback: '600', description: 'Weight of the value' },
    'stat-label-fg': { variable: '--rfr-progress-display-stat-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label of a stat' },
    'stat-label-font-size': { variable: '--rfr-progress-display-stat-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label of a stat' },
    'badge-width': { variable: '--rfr-progress-display-badge-width', fallback: '6rem', description: 'Least width of a badge, before fewer stand in a row' },
    'badge-bg': { variable: '--rfr-progress-display-badge-bg', fallback: 'hsl(var(--card))', description: 'Fill of a badge' },
    'badge-fg': { variable: '--rfr-progress-display-badge-fg', fallback: 'hsl(var(--card-foreground))', description: 'Name of a badge' },
    'badge-border': { variable: '--rfr-progress-display-badge-border', fallback: 'hsl(var(--border))', description: 'Outline of a badge' },
    'badge-shadow': { variable: '--rfr-progress-display-badge-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow of a badge' },
    'badge-locked-bg': { variable: '--rfr-progress-display-badge-locked-bg', fallback: 'transparent', description: 'Fill of a locked badge' },
    'badge-locked-fg': { variable: '--rfr-progress-display-badge-locked-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Words of a locked badge' },
    'badge-locked-border': { variable: '--rfr-progress-display-badge-locked-border', fallback: 'hsl(var(--border))', description: 'Outline of a locked badge' },
    'badge-locked-shadow': { variable: '--rfr-progress-display-badge-locked-shadow', fallback: 'none', description: 'Shadow of a locked badge' },
    'badge-locked-icon-opacity': { variable: '--rfr-progress-display-badge-locked-icon-opacity', fallback: '0.5', description: 'Opacity of the icon of a locked badge' },
    'badge-border-width': { variable: '--rfr-progress-display-badge-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a badge' },
    'badge-radius': { variable: '--rfr-progress-display-badge-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a badge' },
    'badge-padding': { variable: '--rfr-progress-display-badge-padding', fallback: 'calc(var(--card-padding,1.5rem)/1.5) calc(var(--card-padding,1.5rem)/2)', description: 'Room inside a badge' },
    'badge-icon-size': { variable: '--rfr-progress-display-badge-icon-size', fallback: '1.875rem', description: 'Size of the icon of a badge' },
    'badge-font-size': { variable: '--rfr-progress-display-badge-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the name of a badge' },
    'badge-font-weight': { variable: '--rfr-progress-display-badge-font-weight', fallback: '500', description: 'Weight of the name of a badge' },
    'badge-status-font-size': { variable: '--rfr-progress-display-badge-status-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the word under a locked badge' },
    'bar-bg': { variable: '--rfr-progress-display-bar-bg', fallback: 'hsl(var(--primary))', description: 'Filled part of a bar or a circle' },
    'bar-track-bg': { variable: '--rfr-progress-display-bar-track-bg', fallback: 'hsl(var(--muted-foreground)/0.2)', description: 'Track of a bar or a circle' },
    'bar-radius': { variable: '--rfr-progress-display-bar-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a bar' },
    'bar-height': { variable: '--rfr-progress-display-bar-height', fallback: '0.5rem', description: 'Height of a bar' },
    'bar-height-sm': { variable: '--rfr-progress-display-bar-height-sm', fallback: '0.25rem', description: 'Height of a small bar' },
    'bar-height-lg': { variable: '--rfr-progress-display-bar-height-lg', fallback: '0.75rem', description: 'Height of a large bar' },
    'circle-size': { variable: '--rfr-progress-display-circle-size', fallback: '3rem', description: 'Width and height of a circle' },
    'circle-size-sm': { variable: '--rfr-progress-display-circle-size-sm', fallback: '2rem', description: 'Width and height of a small circle' },
    'circle-size-lg': { variable: '--rfr-progress-display-circle-size-lg', fallback: '4rem', description: 'Width and height of a large circle' },
    'circle-stroke-width': { variable: '--rfr-progress-display-circle-stroke-width', fallback: '4px', description: 'Width of the line of a circle' },
    duration: { variable: '--rfr-progress-display-duration', fallback: '300ms', description: 'Time a bar or a circle takes to its next value' },
    'label-gap': { variable: '--rfr-progress-display-label-gap', fallback: '0.5rem', description: 'Room between the label and its bar or circle' },
    'label-fg': { variable: '--rfr-progress-display-label-fg', fallback: 'hsl(var(--foreground))', description: 'Label of a bar or a circle' },
    'label-font-size': { variable: '--rfr-progress-display-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-progress-display-label-font-weight', fallback: '500', description: 'Weight of the label' },
  },
}

/**
 * Stat cards. `columns` is the most that stand in a row: where a card would
 * get too narrow, fewer do.
 */
export const statsGridVariants = cva({
  base: 'grid gap-[var(--rfr-progress-display-gap,1rem)]',
  variants: {
    columns: {
      '2': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-progress-display-stat-width,7rem),calc((100%_-_1_*_var(--rfr-progress-display-gap,1rem))/2))),1fr))]',
      '3': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-progress-display-stat-width,7rem),calc((100%_-_2_*_var(--rfr-progress-display-gap,1rem))/3))),1fr))]',
      '4': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-progress-display-stat-width,7rem),calc((100%_-_3_*_var(--rfr-progress-display-gap,1rem))/4))),1fr))]',
    },
  },
  defaultVariants: {
    columns: '3',
  },
})

export const statCardVariants = cva({
  base: 'flex min-w-0 flex-col items-center gap-1 text-center [overflow-wrap:anywhere] rounded-[var(--rfr-progress-display-stat-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-progress-display-stat-border-width,max(1px,var(--border-width,1px)))] p-[var(--rfr-progress-display-stat-padding,calc(var(--card-padding,1.5rem)/1.5)_calc(var(--card-padding,1.5rem)/2))] [box-shadow:var(--rfr-progress-display-stat-shadow,var(--card-shadow,var(--shadow-sm)))]',
  variants: {
    color: {
      default: 'bg-[var(--rfr-progress-display-stat-bg,hsl(var(--card)))] text-[color:var(--rfr-progress-display-stat-fg,hsl(var(--card-foreground)))] border-[color:var(--rfr-progress-display-stat-border,hsl(var(--border)))]',
      primary: 'bg-[var(--rfr-progress-display-stat-primary-bg,hsl(var(--primary)/0.06))] text-[color:var(--rfr-progress-display-stat-primary-fg,hsl(var(--primary-text,var(--primary))))] border-[color:var(--rfr-progress-display-stat-primary-border,hsl(var(--primary-text,var(--primary))/0.2))]',
      success: 'bg-[var(--rfr-progress-display-stat-success-bg,hsl(var(--success)/0.06))] text-[color:var(--rfr-progress-display-stat-success-fg,hsl(var(--success-text,var(--success))))] border-[color:var(--rfr-progress-display-stat-success-border,hsl(var(--success-text,var(--success))/0.2))]',
      warning: 'bg-[var(--rfr-progress-display-stat-warning-bg,hsl(var(--warning)/0.06))] text-[color:var(--rfr-progress-display-stat-warning-fg,hsl(var(--warning-text,var(--warning))))] border-[color:var(--rfr-progress-display-stat-warning-border,hsl(var(--warning-text,var(--warning))/0.2))]',
      destructive: 'bg-[var(--rfr-progress-display-stat-destructive-bg,hsl(var(--destructive-text,var(--destructive))/0.06))] text-[color:var(--rfr-progress-display-stat-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] border-[color:var(--rfr-progress-display-stat-destructive-border,hsl(var(--destructive-text,var(--destructive))/0.2))]',
    },
  },
  defaultVariants: {
    color: 'default',
  },
})

/** The icon above a value. */
export const statCardIconClass = 'mb-1 leading-none text-[length:var(--rfr-progress-display-stat-icon-size,1.5rem)]'

/** The value. Its color is the card's. */
export const statCardValueClass =
  'leading-tight tracking-tight tabular-nums text-[length:var(--rfr-progress-display-stat-font-size,1.5rem)] [font-weight:var(--rfr-progress-display-stat-font-weight,600)]'

/** The label under a value. */
export const statCardLabelClass =
  'leading-snug text-[length:var(--rfr-progress-display-stat-label-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-progress-display-stat-label-fg,hsl(var(--muted-foreground)))]'

/** Badges. `columns` is the most that stand in a row, as with the stats. */
export const badgeGridVariants = cva({
  base: 'grid gap-[var(--rfr-progress-display-gap,1rem)]',
  variants: {
    columns: {
      '3': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-progress-display-badge-width,6rem),calc((100%_-_2_*_var(--rfr-progress-display-gap,1rem))/3))),1fr))]',
      '4': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-progress-display-badge-width,6rem),calc((100%_-_3_*_var(--rfr-progress-display-gap,1rem))/4))),1fr))]',
      '5': 'grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-progress-display-badge-width,6rem),calc((100%_-_4_*_var(--rfr-progress-display-gap,1rem))/5))),1fr))]',
    },
  },
  defaultVariants: {
    columns: '4',
  },
})

export const badgeItemVariants = cva({
  base: 'flex min-w-0 flex-col items-center gap-1 text-center [overflow-wrap:anywhere] rounded-[var(--rfr-progress-display-badge-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-progress-display-badge-border-width,max(1px,var(--border-width,1px)))] p-[var(--rfr-progress-display-badge-padding,calc(var(--card-padding,1.5rem)/1.5)_calc(var(--card-padding,1.5rem)/2))]',
  variants: {
    state: {
      unlocked:
        'bg-[var(--rfr-progress-display-badge-bg,hsl(var(--card)))] text-[color:var(--rfr-progress-display-badge-fg,hsl(var(--card-foreground)))] border-[color:var(--rfr-progress-display-badge-border,hsl(var(--border)))] [box-shadow:var(--rfr-progress-display-badge-shadow,var(--card-shadow,var(--shadow-sm)))]',
      locked:
        'bg-[var(--rfr-progress-display-badge-locked-bg,transparent)] text-[color:var(--rfr-progress-display-badge-locked-fg,hsl(var(--muted-foreground)))] border-[color:var(--rfr-progress-display-badge-locked-border,hsl(var(--border)))] [box-shadow:var(--rfr-progress-display-badge-locked-shadow,none)]',
    },
  },
  defaultVariants: {
    state: 'locked',
  },
})

/** The icon of a badge. Only the icon fades when locked: the words stay readable. */
export const badgeIconVariants = cva({
  base: 'mb-1 leading-none text-[length:var(--rfr-progress-display-badge-icon-size,1.875rem)]',
  variants: {
    state: {
      unlocked: '',
      locked: 'grayscale opacity-[var(--rfr-progress-display-badge-locked-icon-opacity,0.5)]',
    },
  },
  defaultVariants: {
    state: 'locked',
  },
})

/** The name of a badge. */
export const badgeNameClass =
  'leading-snug text-[length:var(--rfr-progress-display-badge-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-progress-display-badge-font-weight,500)]'

/** The word under the name of a locked badge. */
export const badgeStatusClass = 'leading-snug text-[length:var(--rfr-progress-display-badge-status-font-size,var(--font-size-xs,0.75rem))]'

export const progressBarVariants = cva({
  base: 'w-full overflow-hidden rounded-[var(--rfr-progress-display-bar-radius,var(--radius-pill,9999px))] bg-[var(--rfr-progress-display-bar-track-bg,hsl(var(--muted-foreground)/0.2))]',
  variants: {
    size: {
      sm: 'h-[var(--rfr-progress-display-bar-height-sm,0.25rem)]',
      md: 'h-[var(--rfr-progress-display-bar-height,0.5rem)]',
      lg: 'h-[var(--rfr-progress-display-bar-height-lg,0.75rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** The filled part of a bar. */
export const progressBarFillClass =
  'h-full rounded-[var(--rfr-progress-display-bar-radius,var(--radius-pill,9999px))] bg-[var(--rfr-progress-display-bar-bg,hsl(var(--primary)))] transition-[width] duration-[var(--rfr-progress-display-duration,300ms)] ease-out motion-reduce:transition-none'

/** A label with its bar under it, or a circle with its label under it. */
export const progressRootVariants = cva({
  base: 'flex-col gap-[var(--rfr-progress-display-label-gap,0.5rem)]',
  variants: {
    type: {
      linear: 'flex w-full',
      circular: 'inline-flex items-center text-center',
    },
  },
  defaultVariants: {
    type: 'linear',
  },
})

/** The label of a bar or a circle. */
export const progressLabelClass =
  'min-w-0 leading-snug [overflow-wrap:anywhere] text-[length:var(--rfr-progress-display-label-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-progress-display-label-font-weight,500)] text-[color:var(--rfr-progress-display-label-fg,hsl(var(--foreground)))]'

/** The drawing of a circle. It begins at the top. */
export const progressCircleVariants = cva({
  base: 'shrink-0 -rotate-90',
  variants: {
    size: {
      sm: 'size-[var(--rfr-progress-display-circle-size-sm,2rem)]',
      md: 'size-[var(--rfr-progress-display-circle-size,3rem)]',
      lg: 'size-[var(--rfr-progress-display-circle-size-lg,4rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

const circleLineClass =
  'fill-none [r:calc(50%_-_var(--rfr-progress-display-circle-stroke-width,4px)/2)] [stroke-width:var(--rfr-progress-display-circle-stroke-width,4px)]'

/** The part of a circle that is left. */
export const progressCircleTrackClass = `${circleLineClass} [stroke:var(--rfr-progress-display-bar-track-bg,hsl(var(--muted-foreground)/0.2))]`

/** The part of a circle that is done. */
export const progressCircleFillClass = `${circleLineClass} [stroke:var(--rfr-progress-display-bar-bg,hsl(var(--primary)))] transition-[stroke-dasharray] duration-[var(--rfr-progress-display-duration,300ms)] ease-out motion-reduce:transition-none`
