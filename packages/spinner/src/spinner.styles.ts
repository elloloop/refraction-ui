import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a brand can set on a Spinner. */
export const spinnerTokens: TokenContract = {
  name: 'spinner',
  tokens: {
    fg: { variable: '--rfr-spinner-fg', fallback: 'currentColor', description: 'Colour. Left out, that of the text around it' },
    track: { variable: '--rfr-spinner-track', fallback: 'color-mix(in srgb,currentColor calc(var(--rfr-spinner-track-opacity,0.25)*100%),transparent)', description: 'Colour of the whole ring behind the part that turns' },
    'track-opacity': { variable: '--rfr-spinner-track-opacity', fallback: '0.25', description: 'How much of its own colour that ring shows. A colour of yours is drawn as it is' },
    'stroke-width': { variable: '--rfr-spinner-stroke-width', fallback: '4px', description: 'Thickness of the ring, in a drawing 24 wide' },
    duration: { variable: '--rfr-spinner-duration', fallback: '1s', description: 'One turn' },
    'size-sm': { variable: '--rfr-spinner-size-sm', fallback: '1rem', description: 'Width and height, sm. As large as in a Button' },
    'size-md': { variable: '--rfr-spinner-size-md', fallback: '1.5rem', description: 'Width and height, md' },
    'size-lg': { variable: '--rfr-spinner-size-lg', fallback: '2.5rem', description: 'Width and height, lg' },
  },
}

// `:where` lets a class from the caller (`h-5 w-5`, `text-primary`) win.
export const spinnerVariants = cva({
  base: '[:where(&)]:relative [:where(&)]:inline-block shrink-0 align-middle [:where(&)]:text-[color:var(--rfr-spinner-fg,currentColor)]',
  variants: {
    size: {
      sm: '[:where(&)]:h-[var(--rfr-spinner-size-sm,1rem)] [:where(&)]:w-[var(--rfr-spinner-size-sm,1rem)]',
      md: '[:where(&)]:h-[var(--rfr-spinner-size-md,1.5rem)] [:where(&)]:w-[var(--rfr-spinner-size-md,1.5rem)]',
      lg: '[:where(&)]:h-[var(--rfr-spinner-size-lg,2.5rem)] [:where(&)]:w-[var(--rfr-spinner-size-lg,2.5rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** The ring. It stands still for somebody who asked for less motion. */
export const spinnerDrawingClass =
  'block h-full w-full animate-[spin_var(--rfr-spinner-duration,1s)_linear_infinite] motion-reduce:animate-none'

// The radius follows the thickness, so that the ring always fills its box.
const ringClass =
  '[r:calc(12px-var(--rfr-spinner-stroke-width,4px)/2)] [stroke-width:var(--rfr-spinner-stroke-width,4px)]'

export const spinnerTrackClass = `${ringClass} [stroke:var(--rfr-spinner-track,color-mix(in_srgb,currentColor_calc(var(--rfr-spinner-track-opacity,0.25)*100%),transparent))]`

export const spinnerArcClass = `${ringClass} opacity-75`

/** The words for a screen reader. */
export const spinnerLabelClass = 'sr-only'
