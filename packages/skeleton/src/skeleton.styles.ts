import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a brand can set on a Skeleton. */
export const skeletonTokens: TokenContract = {
  name: 'skeleton',
  tokens: {
    bg: { variable: '--rfr-skeleton-bg', fallback: 'hsl(var(--muted-foreground)/0.14)', description: 'Fill. See-through, so it shows on every surface' },
    radius: { variable: '--rfr-skeleton-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a block' },
    'text-radius': { variable: '--rfr-skeleton-text-radius', fallback: 'calc(var(--radius)/2)', description: 'Corners of a line of text' },
    'text-height': { variable: '--rfr-skeleton-text-height', fallback: '1rem', description: 'Height of a line of text' },
    'text-gap': { variable: '--rfr-skeleton-text-gap', fallback: '0.5rem', description: 'Room between lines of text' },
    duration: { variable: '--rfr-skeleton-duration', fallback: '2s', description: 'One breath of the pulse' },
  },
}

// `:where` lets a class from the caller (`h-3`, `rounded-lg`) win.
export const skeletonVariants = cva({
  base: '[:where(&)]:bg-[var(--rfr-skeleton-bg,hsl(var(--muted-foreground)/0.14))]',
  variants: {
    shape: {
      text: '[:where(&)]:h-[var(--rfr-skeleton-text-height,1rem)] [:where(&)]:w-full [:where(&)]:rounded-[var(--rfr-skeleton-text-radius,calc(var(--radius)/2))]',
      // One side is enough, as for a picture that is as high as it is wide.
      circular: 'rounded-full [:where(&)]:aspect-square',
      rectangular: 'rounded-none',
      rounded: '[:where(&)]:rounded-[var(--rfr-skeleton-radius,calc(var(--radius)-2px))]',
    },
    animate: {
      true: 'animate-[pulse_var(--rfr-skeleton-duration,2s)_cubic-bezier(0.4,0,0.6,1)_infinite] motion-reduce:animate-none',
      false: '',
    },
  },
  defaultVariants: {
    shape: 'text',
    animate: 'true',
  },
})

/** The stack of lines a SkeletonText draws. */
export const skeletonTextClass = 'space-y-[var(--rfr-skeleton-text-gap,0.5rem)]'
