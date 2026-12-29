import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a floating panel reads. A brand sets any of them; each falls back to the theme's tokens. */
export const floatingPanelTokens: TokenContract = {
  name: 'floating-panel',
  tokens: {
    bg: { variable: '--rfr-floating-panel-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-floating-panel-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text' },
    border: { variable: '--rfr-floating-panel-border', fallback: 'hsl(var(--border))', description: 'Outline, and the line under the header' },
    'border-width': { variable: '--rfr-floating-panel-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    radius: { variable: '--rfr-floating-panel-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-floating-panel-shadow', fallback: 'var(--dialog-shadow,var(--shadow-lg))', description: 'Shadow' },
    duration: { variable: '--rfr-floating-panel-duration', fallback: '200ms', description: 'How long it glides into its corner' },
    'header-bg': { variable: '--rfr-floating-panel-header-bg', fallback: 'transparent', description: 'Fill of the header' },
    'header-fg': { variable: '--rfr-floating-panel-header-fg', fallback: 'inherit', description: 'Text of the header' },
    'header-font-size': { variable: '--rfr-floating-panel-header-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the header' },
    'header-font-weight': { variable: '--rfr-floating-panel-header-font-weight', fallback: '500', description: 'Weight of the header' },
    'handle-fg': { variable: '--rfr-floating-panel-handle-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Dots of the drag handle' },
    'handle-fg-hover': { variable: '--rfr-floating-panel-handle-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Dots under the pointer and while dragging' },
    'handle-bg-hover': { variable: '--rfr-floating-panel-handle-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of the handle under the pointer and while dragging' },
    'handle-radius': { variable: '--rfr-floating-panel-handle-radius', fallback: 'var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))', description: 'Corners of that fill' },
    ring: { variable: '--rfr-floating-panel-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the handle' },
  },
}

/**
 * The fixed-position panel. `motion` switches the snap animation off while
 * dragging and under reduced motion (the `motion-reduce:` class is the CSS
 * backstop for the JS check). `dragging` stops text selection mid-drag.
 * Position is a `transform` from `left: 0; top: 0`, so the panel's
 * width never depends on where it sits. It is 18rem wide unless the consumer's
 * `className` says otherwise, and keeps the margin from every edge of the
 * screen; a class that sets the largest size wins over that.
 */
export const floatingPanelVariants = cva({
  base: 'fixed z-50 flex flex-col overflow-hidden rounded-[var(--rfr-floating-panel-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-floating-panel-border-width,var(--border-width,1px))] border-solid border-[color:var(--rfr-floating-panel-border,hsl(var(--border)))] bg-[var(--rfr-floating-panel-bg,hsl(var(--card)))] text-[color:var(--rfr-floating-panel-fg,hsl(var(--card-foreground)))] [box-shadow:var(--rfr-floating-panel-shadow,var(--dialog-shadow,var(--shadow-lg)))] [:where(&)]:w-72 [:where(&)]:max-h-[calc(100%-2*var(--floating-panel-margin,1rem))] [:where(&)]:max-w-[calc(100%-2*var(--floating-panel-margin,1rem))]',
  variants: {
    motion: {
      animated:
        'transition-transform duration-[var(--rfr-floating-panel-duration,200ms)] ease-out motion-reduce:transition-none',
      instant: 'transition-none',
    },
    dragging: {
      true: 'select-none',
      false: '',
    },
  },
  defaultVariants: {
    motion: 'animated',
    dragging: 'false',
  },
})

/** Header bar holding the drag handle, the header content and the collapse control. */
export const floatingPanelHeaderClass =
  'flex shrink-0 items-center bg-[var(--rfr-floating-panel-header-bg,transparent)] pe-1.5'

/**
 * The drag handle: a 44 px square (`size-11`) so it meets the touch-target
 * minimum, `touch-none` so a touch drag moves the panel instead of scrolling.
 * Its fill and ring are smaller, as the panel cuts off what reaches over its
 * edge.
 */
export const floatingPanelHandleVariants = cva({
  base: 'relative isolate inline-flex size-11 shrink-0 touch-none select-none items-center justify-center outline-none rounded-[var(--rfr-floating-panel-handle-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))] text-[color:var(--rfr-floating-panel-handle-fg,hsl(var(--muted-foreground)))] transition-colors before:absolute before:inset-1.5 before:-z-10 before:rounded-[inherit] before:transition-colors hover:text-[color:var(--rfr-floating-panel-handle-fg-hover,hsl(var(--accent-foreground)))] hover:before:bg-[var(--rfr-floating-panel-handle-bg-hover,hsl(var(--accent)))] focus-visible:before:[outline:2px_solid_var(--rfr-floating-panel-ring,hsl(var(--ring)))] motion-reduce:transition-none motion-reduce:before:transition-none',
  variants: {
    dragging: {
      true: 'cursor-grabbing text-[color:var(--rfr-floating-panel-handle-fg-hover,hsl(var(--accent-foreground)))] before:bg-[var(--rfr-floating-panel-handle-bg-hover,hsl(var(--accent)))]',
      false: 'cursor-grab',
    },
  },
  defaultVariants: {
    dragging: 'false',
  },
})

/** Header content (e.g. the caller's name); truncates rather than widening the panel. */
export const floatingPanelHeaderContentClass =
  'min-w-0 flex-1 truncate text-[length:var(--rfr-floating-panel-header-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-floating-panel-header-font-weight,500)] text-[color:var(--rfr-floating-panel-header-fg,inherit)]'

/** The collapsible body. It scrolls when it is taller than the screen. */
export const floatingPanelBodyClass =
  'min-h-0 overflow-y-auto overscroll-contain text-[length:var(--font-size-sm,0.875rem)] leading-normal border-t border-solid border-[color:var(--rfr-floating-panel-border,hsl(var(--border)))]'

/** Visually hidden text (handle hint, live announcements). */
export const floatingPanelSrOnlyClass = 'sr-only'
