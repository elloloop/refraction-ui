import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

export const popoverTokens: TokenContract = {
  name: 'popover',
  tokens: {
    bg: { variable: '--rfr-popover-bg', fallback: 'hsl(var(--popover))', description: 'Surface' },
    fg: { variable: '--rfr-popover-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    border: { variable: '--rfr-popover-border', fallback: 'hsl(var(--border))', description: 'Edge of the surface' },
    'border-width': { variable: '--rfr-popover-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge' },
    radius: { variable: '--rfr-popover-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'sheet-radius': { variable: '--rfr-popover-sheet-radius', fallback: 'var(--radius-sheet,1.5rem)', description: 'Upper corners of a sheet on a phone' },
    shadow: { variable: '--rfr-popover-shadow', fallback: 'var(--dropdown-shadow,var(--shadow-md))', description: 'Shadow' },
    width: { variable: '--rfr-popover-width', fallback: '18rem', description: 'Width' },
    'padding-x': { variable: '--rfr-popover-padding-x', fallback: '1rem', description: 'Room left and right of the content' },
    'padding-y': { variable: '--rfr-popover-padding-y', fallback: '1rem', description: 'Room above and below the content' },
    ring: { variable: '--rfr-popover-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the trigger and the close button' },
    duration: { variable: '--rfr-popover-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time it takes to appear' },
  },
}

/** The surface. Width and padding have no weight, so a class on the content wins. */
export const popoverContentVariants = cva({
  base: 'z-50 [:where(&)]:w-[var(--rfr-popover-width,18rem)] max-w-[calc(100vw-1rem)] rounded-[var(--rfr-popover-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-popover-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-popover-border,hsl(var(--border)))] bg-[var(--rfr-popover-bg,hsl(var(--popover)))] [:where(&)]:px-[var(--rfr-popover-padding-x,1rem)] [:where(&)]:py-[var(--rfr-popover-padding-y,1rem)] text-[color:var(--rfr-popover-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-popover-shadow,var(--dropdown-shadow,var(--shadow-md)))] outline-none motion-safe:animate-fade-in-scale motion-safe:[animation-duration:var(--rfr-popover-duration,var(--transition-duration,150ms))]! motion-reduce:animate-none',
  variants: {
    // The point it grows from, until it is measured against its trigger.
    side: {
      top: 'origin-bottom',
      right: 'origin-left',
      bottom: 'origin-top',
      left: 'origin-right',
    },
    /** Below Tailwind's `sm` it stands at the bottom of the screen, clear of the home bar, and slides in. */
    sheetOnPhone: {
      true: 'max-sm:fixed max-sm:inset-x-0 max-sm:top-auto max-sm:bottom-0 max-sm:max-h-[calc(100dvh-4rem)] max-sm:w-full max-sm:max-w-none max-sm:overflow-y-auto max-sm:overscroll-contain max-sm:rounded-b-none max-sm:rounded-t-[var(--rfr-popover-sheet-radius,var(--radius-sheet,1.5rem))] max-sm:border-x-0 max-sm:border-b-0 max-sm:[:where(&)]:pb-[max(var(--rfr-popover-padding-y,1rem),env(safe-area-inset-bottom,0px))] max-sm:motion-safe:animate-slide-up max-sm:motion-safe:[animation-duration:calc(var(--rfr-popover-duration,var(--transition-duration,150ms))*2)]!',
      false: '',
    },
  },
  defaultVariants: {
    side: 'bottom',
    sheetOnPhone: 'false',
  },
})

/** Focus ring of a trigger or close button that brings no style of its own. */
export const popoverButtonClass =
  '[:where(&:focus-visible)]:[outline:2px_solid_var(--rfr-popover-ring,hsl(var(--ring)))] [:where(&:focus-visible)]:[outline-offset:2px]'
