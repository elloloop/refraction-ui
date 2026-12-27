import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { tooltipSurfaceClass } from '@refraction-ui/tooltip'

/**
 * Every custom property a reaction bar reads for itself. Who reacted stands in
 * a tooltip, which reads what every tooltip reads (`tooltipTokens` of
 * `@refraction-ui/tooltip`). Each falls back to the theme's tokens.
 */
export const reactionBarTokens: TokenContract = {
  name: 'reaction-bar',
  tokens: {
    gap: { variable: '--rfr-reaction-bar-gap', fallback: '0.25rem', description: 'Room between the reactions' },
    height: { variable: '--rfr-reaction-bar-height', fallback: '1.75rem', description: 'Height of a reaction and of the buttons after them' },
    'padding-x': { variable: '--rfr-reaction-bar-padding-x', fallback: '0.5rem', description: 'Room left and right in a reaction' },
    radius: { variable: '--rfr-reaction-bar-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners' },
    bg: { variable: '--rfr-reaction-bar-bg', fallback: 'hsl(var(--background))', description: 'Fill of a reaction' },
    'bg-hover': { variable: '--rfr-reaction-bar-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill under the pointer' },
    'bg-active': { variable: '--rfr-reaction-bar-bg-active', fallback: 'linear-gradient(hsl(var(--primary)/0.08) 0 0) var(--rfr-reaction-bar-bg,hsl(var(--background)))', description: 'Fill of a reaction that is yours: a tint over the usual fill' },
    'bg-active-hover': { variable: '--rfr-reaction-bar-bg-active-hover', fallback: 'linear-gradient(hsl(var(--primary)/0.14) 0 0) var(--rfr-reaction-bar-bg,hsl(var(--background)))', description: 'Fill of a reaction that is yours, under the pointer' },
    fg: { variable: '--rfr-reaction-bar-fg', fallback: 'hsl(var(--foreground))', description: 'Count' },
    'fg-hover': { variable: '--rfr-reaction-bar-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Count and icon under the pointer' },
    'fg-active': { variable: '--rfr-reaction-bar-fg-active', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Count of a reaction that is yours' },
    'fg-muted': { variable: '--rfr-reaction-bar-fg-muted', fallback: 'hsl(var(--muted-foreground))', description: 'The buttons after the reactions' },
    border: { variable: '--rfr-reaction-bar-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-active': { variable: '--rfr-reaction-bar-border-active', fallback: 'hsl(var(--primary))', description: 'Outline of a reaction that is yours' },
    'border-add': { variable: '--rfr-reaction-bar-border-add', fallback: 'transparent', description: 'Outline of the button that adds a reaction' },
    'border-width': { variable: '--rfr-reaction-bar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    ring: { variable: '--rfr-reaction-bar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'emoji-size': { variable: '--rfr-reaction-bar-emoji-size', fallback: '1rem', description: 'Size of the emoji' },
    'font-size': { variable: '--rfr-reaction-bar-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of the count' },
    'font-weight': { variable: '--rfr-reaction-bar-font-weight', fallback: '500', description: 'Weight of the count' },
    'tooltip-width': { variable: '--rfr-tooltip-width', fallback: '20rem', description: 'Most the tooltip is wide before the names wrap' },
  },
}

export const reactionBarStyles =
  'flex flex-wrap items-center gap-[var(--rfr-reaction-bar-gap,0.25rem)] [@media(pointer:coarse)]:gap-[max(0.5rem,var(--rfr-reaction-bar-gap,0.25rem))]'

/** What every button in the bar shares: one height, one outline, one focus ring. */
const reactionButtonStyles =
  // A finger presses 44 by 44 px around a button, which is drawn as it is.
  'relative [@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:left-1/2 [@media(pointer:coarse)]:after:top-1/2 [@media(pointer:coarse)]:after:size-full [@media(pointer:coarse)]:after:min-h-[max(44px,2.75rem)] [@media(pointer:coarse)]:after:min-w-[max(44px,2.75rem)] [@media(pointer:coarse)]:after:-translate-x-1/2 [@media(pointer:coarse)]:after:-translate-y-1/2 inline-flex h-[var(--rfr-reaction-bar-height,1.75rem)] min-w-[var(--rfr-reaction-bar-height,1.75rem)] shrink-0 select-none items-center justify-center rounded-[var(--rfr-reaction-bar-radius,var(--radius-pill,9999px))] border-[length:var(--rfr-reaction-bar-border-width,max(1px,var(--border-width,1px)))] border-solid text-[length:var(--rfr-reaction-bar-font-size,var(--font-size-xs,0.75rem))] leading-none [font-weight:var(--rfr-reaction-bar-font-weight,500)] transition-colors motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-reaction-bar-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

export const reactionPillVariants = cva({
  base: `${reactionButtonStyles} gap-1 px-[var(--rfr-reaction-bar-padding-x,0.5rem)]`,
  variants: {
    state: {
      // The tint lies on the usual fill, not on the page: over a grey message
      // the count would be too faint to read.
      active:
        'border-[color:var(--rfr-reaction-bar-border-active,hsl(var(--primary)))] [background:var(--rfr-reaction-bar-bg-active,linear-gradient(hsl(var(--primary)/0.08)_0_0)_var(--rfr-reaction-bar-bg,hsl(var(--background))))] text-[color:var(--rfr-reaction-bar-fg-active,hsl(var(--primary-text,var(--primary))))]',
      inactive:
        'border-[color:var(--rfr-reaction-bar-border,hsl(var(--border)))] bg-[var(--rfr-reaction-bar-bg,hsl(var(--background)))] text-[color:var(--rfr-reaction-bar-fg,hsl(var(--foreground)))]',
    },
    /** `false` for a reaction that nobody can press here. */
    interactive: {
      true: 'cursor-pointer',
      false: 'cursor-default',
    },
  },
  compoundVariants: [
    {
      state: 'active',
      interactive: 'true',
      class: 'hover:[background:var(--rfr-reaction-bar-bg-active-hover,linear-gradient(hsl(var(--primary)/0.14)_0_0)_var(--rfr-reaction-bar-bg,hsl(var(--background))))]',
    },
    {
      state: 'inactive',
      interactive: 'true',
      class: 'hover:bg-[var(--rfr-reaction-bar-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-reaction-bar-fg-hover,hsl(var(--accent-foreground)))]',
    },
  ],
  defaultVariants: {
    state: 'inactive',
    interactive: 'true',
  },
})

/** The button that adds a reaction: quiet, so that the reactions come first. */
export const reactionAddButtonStyles = `${reactionButtonStyles} cursor-pointer border-[color:var(--rfr-reaction-bar-border-add,transparent)] text-[color:var(--rfr-reaction-bar-fg-muted,hsl(var(--muted-foreground)))] hover:bg-[var(--rfr-reaction-bar-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-reaction-bar-fg-hover,hsl(var(--accent-foreground)))]`

/** The icon of that button. */
export const reactionAddIconStyles = 'size-4'

/** The "+N" / "Show less" button of an overflowing bar. */
export const reactionOverflowButtonStyles = `${reactionButtonStyles} cursor-pointer border-[color:var(--rfr-reaction-bar-border,hsl(var(--border)))] bg-[var(--rfr-reaction-bar-bg,hsl(var(--background)))] px-[var(--rfr-reaction-bar-padding-x,0.5rem)] tabular-nums text-[color:var(--rfr-reaction-bar-fg-muted,hsl(var(--muted-foreground)))] hover:bg-[var(--rfr-reaction-bar-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-reaction-bar-fg-hover,hsl(var(--accent-foreground)))]`

/** Positions a reaction's who-reacted tooltip against its pill. */
export const reactionChipStyles = 'relative inline-flex'

/**
 * The who-reacted tooltip: sits above the pill, lined up with its start edge
 * or, with `data-align="end"` (see `getReactorsTooltipAlign`), its end edge.
 * Its bottom padding bridges the gap so the pointer can move onto it without
 * closing it.
 */
export const reactionTooltipStyles =
  'absolute bottom-full start-0 z-50 pb-1 w-max max-w-[min(var(--rfr-tooltip-width,20rem),calc(100vw_-_1rem))] data-[align=end]:start-auto data-[align=end]:end-0'

/** The look every tooltip has. */
export const reactionTooltipContentStyles = `block ${tooltipSurfaceClass}`

export const reactionEmojiStyles = 'text-[length:var(--rfr-reaction-bar-emoji-size,1rem)] leading-none'
export const reactionCountStyles = 'tabular-nums'
