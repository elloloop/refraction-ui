import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

export const tooltipTokens: TokenContract = {
  name: 'tooltip',
  tokens: {
    bg: { variable: '--rfr-tooltip-bg', fallback: 'hsl(var(--primary))', description: 'Fill' },
    fg: { variable: '--rfr-tooltip-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Text' },
    border: { variable: '--rfr-tooltip-border', fallback: 'transparent', description: 'Edge' },
    'border-width': { variable: '--rfr-tooltip-border-width', fallback: '0px', description: 'Width of the edge' },
    radius: { variable: '--rfr-tooltip-radius', fallback: 'min(0.5rem,calc(var(--radius) - 2px))', description: 'Corners; small, as the tooltip is' },
    shadow: { variable: '--rfr-tooltip-shadow', fallback: 'var(--shadow-md)', description: 'Shadow' },
    width: { variable: '--rfr-tooltip-width', fallback: '20rem', description: 'Most it is wide before the text wraps' },
    'padding-x': { variable: '--rfr-tooltip-padding-x', fallback: '0.625rem', description: 'Room left and right of the text' },
    'padding-y': { variable: '--rfr-tooltip-padding-y', fallback: '0.375rem', description: 'Room above and below the text' },
    'font-size': { variable: '--rfr-tooltip-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-tooltip-font-weight', fallback: '500', description: 'Weight of the text' },
    duration: { variable: '--rfr-tooltip-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time it takes to appear' },
  },
}

/**
 * The look of a tooltip, for a component that places one itself. Padding has no
 * weight, so a class on the content wins.
 */
export const tooltipSurfaceClass =
  'break-words rounded-[var(--rfr-tooltip-radius,min(0.5rem,calc(var(--radius)_-_2px)))] border-[length:var(--rfr-tooltip-border-width,0px)] border-solid border-[color:var(--rfr-tooltip-border,transparent)] bg-[var(--rfr-tooltip-bg,hsl(var(--primary)))] [:where(&)]:px-[var(--rfr-tooltip-padding-x,0.625rem)] [:where(&)]:py-[var(--rfr-tooltip-padding-y,0.375rem)] text-[length:var(--rfr-tooltip-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-tooltip-font-weight,500)] text-[color:var(--rfr-tooltip-fg,hsl(var(--primary-foreground)))] [box-shadow:var(--rfr-tooltip-shadow,var(--shadow-md))]'

export const tooltipContentVariants = cva({
  base: `z-50 w-max max-w-[min(var(--rfr-tooltip-width,20rem),calc(100vw_-_1rem))] overflow-hidden ${tooltipSurfaceClass} motion-safe:animate-fade-in-scale motion-safe:[animation-duration:var(--rfr-tooltip-duration,var(--transition-duration,150ms))]! motion-reduce:animate-none`,
  variants: {
    // The edge it grows from: the one at its trigger.
    side: {
      top: 'origin-bottom',
      right: 'origin-left',
      bottom: 'origin-top',
      left: 'origin-right',
    },
  },
  defaultVariants: {
    side: 'top',
  },
})
