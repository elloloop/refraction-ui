import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a resizable layout reads. A brand sets any of them; each falls back to the theme's tokens. */
export const resizableLayoutTokens: TokenContract = {
  name: 'resizable-layout',
  tokens: {
    dividerColor: { variable: '--rfr-resizable-divider-color', fallback: 'hsl(var(--border))', description: 'Line between two panes' },
    dividerHover: { variable: '--rfr-resizable-divider-hover', fallback: 'hsl(var(--primary))', description: 'Line under the pointer and while it is dragged' },
    dividerSize: { variable: '--rfr-resizable-divider-size', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the line; the part that can be grabbed is 8px wider' },
    dividerRing: { variable: '--rfr-resizable-divider-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the line' },
    dividerDuration: { variable: '--rfr-resizable-divider-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the line takes to change' },
  },
}

/** `[:where(&)]:` gives a class no specificity, so a consumer's `h-56` or `w-96` wins. */
export const resizableLayoutVariants = cva({
  base: 'flex [:where(&)]:h-full [:where(&)]:w-full',
  variants: {
    orientation: {
      horizontal: 'flex-row',
      vertical: 'flex-col',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})

/**
 * The line between two panes. It is as thin as any other line; `before` is the
 * wider part that can be grabbed, `after` the thicker line under the pointer.
 * Neither takes room, so nothing moves. `touch-none` lets a finger drag it
 * instead of scrolling the page.
 */
export const resizableDividerVariants = cva({
  base: [
    'relative z-10 flex shrink-0 touch-none select-none items-center justify-center [:where(&)]:bg-[var(--rfr-resizable-divider-color,hsl(var(--border)))]',
    "before:absolute before:-z-10 before:content-['']",
    "after:pointer-events-none after:absolute after:-z-10 after:bg-[var(--rfr-resizable-divider-hover,hsl(var(--primary)))] after:opacity-0 after:transition-opacity after:duration-[var(--rfr-resizable-divider-duration,var(--transition-duration,150ms))] after:content-[''] hover:after:opacity-100 active:after:opacity-100 motion-reduce:after:transition-none",
    'focus-visible:[outline:2px_solid_var(--rfr-resizable-divider-ring,hsl(var(--ring)))]',
  ].join(' '),
  variants: {
    orientation: {
      horizontal:
        '[:where(&)]:w-[var(--rfr-resizable-divider-size,max(1px,var(--border-width,1px)))] cursor-col-resize before:-inset-x-1 before:inset-y-0 after:-inset-x-px after:inset-y-0',
      vertical:
        '[:where(&)]:h-[var(--rfr-resizable-divider-size,max(1px,var(--border-width,1px)))] cursor-row-resize before:inset-x-0 before:-inset-y-1 after:inset-x-0 after:-inset-y-px',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})

export const resizablePaneVariants = cva({
  base: 'min-h-0 min-w-0 overflow-auto',
  variants: {
    orientation: {
      horizontal: 'h-full',
      vertical: 'w-full',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})
