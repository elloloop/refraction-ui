import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a resizable layout reads. A brand sets any of them; each falls back to the theme's tokens. */
export const resizableLayoutTokens: TokenContract = {
  name: 'resizable-layout',
  tokens: {
    dividerColor: { variable: '--rfr-resizable-divider-color', fallback: 'hsl(var(--border))', description: 'Line between two panes' },
    dividerHover: { variable: '--rfr-resizable-divider-hover', fallback: 'hsl(var(--primary))', description: 'Line under the pointer and while it is dragged' },
    dividerSize: { variable: '--rfr-resizable-divider-size', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the line' },
    dividerSizeHover: { variable: '--rfr-resizable-divider-size-hover', fallback: 'calc(100% + 2px)', description: 'Width of the line under the pointer and while it is dragged; it takes no room' },
    dividerExtent: { variable: '--rfr-resizable-divider-extent', fallback: '0px', description: 'Room between two panes, with the line in the middle; never less than the line' },
    dividerGrabSize: { variable: '--rfr-resizable-divider-grab-size', fallback: 'max(calc(100% + 8px),var(--rfr-resizable-divider-extent,0px))', description: 'Width of the part that can be grabbed, at least 24px under a finger; it lies over the panes and takes no room' },
    dividerRing: { variable: '--rfr-resizable-divider-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the line' },
    dividerRingWidth: { variable: '--rfr-resizable-divider-ring-width', fallback: '2px', description: 'Width of the focus ring' },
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
 * wider part that can be grabbed, wider still under a finger, and `after` the
 * thicker line under the pointer. Neither takes room, so nothing moves.
 * `touch-none` lets a finger drag it instead of scrolling the page.
 */
export const resizableDividerVariants = cva({
  base: [
    'relative z-10 flex shrink-0 touch-none select-none items-center justify-center [:where(&)]:bg-[var(--rfr-resizable-divider-color,hsl(var(--border)))]',
    "before:absolute before:-z-10 before:content-['']",
    "after:pointer-events-none after:absolute after:-z-10 after:bg-[var(--rfr-resizable-divider-hover,hsl(var(--primary)))] after:opacity-0 after:transition-opacity after:duration-[var(--rfr-resizable-divider-duration,var(--transition-duration,150ms))] after:content-[''] hover:after:opacity-100 active:after:opacity-100 motion-reduce:after:transition-none",
    'focus-visible:[outline:var(--rfr-resizable-divider-ring-width,2px)_solid_var(--rfr-resizable-divider-ring,hsl(var(--ring)))]',
  ].join(' '),
  variants: {
    orientation: {
      horizontal:
        '[:where(&)]:w-[var(--rfr-resizable-divider-size,max(1px,var(--border-width,1px)))] [:where(&)]:mx-[max(0px,calc((var(--rfr-resizable-divider-extent,0px)_-_var(--rfr-resizable-divider-size,max(1px,var(--border-width,1px))))/2))] cursor-col-resize before:inset-y-0 before:left-1/2 before:w-[var(--rfr-resizable-divider-grab-size,max(calc(100%_+_8px),var(--rfr-resizable-divider-extent,0px)))] before:-translate-x-1/2 [@media(pointer:coarse)]:before:w-[var(--rfr-resizable-divider-grab-size,max(24px,calc(100%_+_8px),var(--rfr-resizable-divider-extent,0px)))] after:inset-y-0 after:left-1/2 after:w-[var(--rfr-resizable-divider-size-hover,calc(100%_+_2px))] after:-translate-x-1/2',
      vertical:
        '[:where(&)]:h-[var(--rfr-resizable-divider-size,max(1px,var(--border-width,1px)))] [:where(&)]:my-[max(0px,calc((var(--rfr-resizable-divider-extent,0px)_-_var(--rfr-resizable-divider-size,max(1px,var(--border-width,1px))))/2))] cursor-row-resize before:inset-x-0 before:top-1/2 before:h-[var(--rfr-resizable-divider-grab-size,max(calc(100%_+_8px),var(--rfr-resizable-divider-extent,0px)))] before:-translate-y-1/2 [@media(pointer:coarse)]:before:h-[var(--rfr-resizable-divider-grab-size,max(24px,calc(100%_+_8px),var(--rfr-resizable-divider-extent,0px)))] after:inset-x-0 after:top-1/2 after:h-[var(--rfr-resizable-divider-size-hover,calc(100%_+_2px))] after:-translate-y-1/2',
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
