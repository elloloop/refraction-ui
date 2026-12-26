import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property live cursors read. A brand sets any of them; each falls
 * back to the theme's tokens. The colour of a cursor is the person's, given by
 * `color` or `assignCursorColors`, so it is not a token.
 */
export const liveCursorsTokens: TokenContract = {
  name: 'live-cursors',
  tokens: {
    fg: { variable: '--rfr-live-cursors-fg', fallback: 'black or white, whichever reads better on the colour of the cursor', description: 'Name' },
    'font-size': { variable: '--rfr-live-cursors-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the name' },
    'font-weight': { variable: '--rfr-live-cursors-font-weight', fallback: '500', description: 'Weight of the name' },
    radius: { variable: '--rfr-live-cursors-radius', fallback: 'var(--badge-radius,9999px)', description: 'Corners of the name label' },
    'padding-x': { variable: '--rfr-live-cursors-padding-x', fallback: '0.5rem', description: 'Room left and right of the name' },
    'padding-y': { variable: '--rfr-live-cursors-padding-y', fallback: '0.125rem', description: 'Room above and below the name' },
    'max-width': { variable: '--rfr-live-cursors-max-width', fallback: '12rem', description: 'Width at which a long name is cut short' },
    shadow: { variable: '--rfr-live-cursors-shadow', fallback: 'var(--shadow-md)', description: 'Shadow of the label' },
    size: { variable: '--rfr-live-cursors-size', fallback: '1.25rem', description: 'Width and height of the arrow' },
    'arrow-border': { variable: '--rfr-live-cursors-arrow-border', fallback: 'hsl(var(--background))', description: 'Line around the arrow, which keeps it clear of what it is over' },
    duration: { variable: '--rfr-live-cursors-duration', fallback: '100ms', description: 'How long a cursor takes to its next position' },
  },
}

/**
 * Full-bleed overlay that contains all cursor elements.
 * `pointer-events-none` and `overflow-hidden` ensure cursors are decorative
 * and don't interfere with the underlying canvas interactions.
 */
export const liveCursorsVariants = cva({
  base: 'absolute inset-0 overflow-hidden pointer-events-none',
  variants: {
    /** Future variant hook — reserved for theming overrides. */
    hidden: {
      true: 'invisible',
      false: '',
    },
  },
  defaultVariants: {
    hidden: 'false',
  },
})

/**
 * Wrapper for a single cursor (SVG + label). Absolutely positioned via inline
 * `left`/`top` style; the transition provides smooth movement when coordinates
 * update. Always left to right, like the position: the arrow points up and to the
 * left in every language, so the name belongs at its right.
 */
export const cursorWrapperClass =
  'absolute flex flex-col items-start [direction:ltr] transition-[left,top] duration-[var(--rfr-live-cursors-duration,100ms)] ease-linear motion-reduce:transition-none'

/**
 * The arrow. Its fill is applied via inline style (per collaborator color). The
 * tip is the corner of the box, so it points at exactly `x`, `y`; the line is
 * painted under the fill, so it does not eat into the arrow.
 */
export const cursorArrowClass =
  'size-[var(--rfr-live-cursors-size,1.25rem)] overflow-visible [paint-order:stroke] stroke-[var(--rfr-live-cursors-arrow-border,hsl(var(--background)))]'

/** Outline of the arrow in a 20 × 20 box, its tip at 0, 0. */
export const CURSOR_ARROW_PATH = 'M0 0 14 7.5 7.5 9.5 5 16Z'

/**
 * Name-label chip beside the foot of the arrow. Its background and text color
 * are applied via inline style (per collaborator color).
 */
export const cursorLabelClass = [
  '-mt-0.5 ml-[calc(var(--rfr-live-cursors-size,1.25rem)*0.6)] max-w-[var(--rfr-live-cursors-max-width,12rem)] truncate',
  'rounded-[var(--rfr-live-cursors-radius,var(--badge-radius,9999px))]',
  'px-[var(--rfr-live-cursors-padding-x,0.5rem)] py-[var(--rfr-live-cursors-padding-y,0.125rem)]',
  'text-[length:var(--rfr-live-cursors-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-live-cursors-font-weight,500)]',
  '[box-shadow:var(--rfr-live-cursors-shadow,var(--shadow-md))]',
].join(' ')
