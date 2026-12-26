import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { menuSurfaceClass, menuPaddingClass, menuRowHoverClass, menuRingClass } from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a reaction tray reads for itself. Its surface and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const reactionTrayTokens: TokenContract = {
  name: 'reaction-tray',
  tokens: {
    radius: { variable: '--rfr-menu-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the surface' },
    'padding-x': { variable: '--rfr-menu-padding-x', fallback: '0.25rem', description: 'Room between the edge and the reactions, left and right' },
    duration: { variable: '--rfr-menu-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour, the pop and the turn of the arrow take' },
    'item-radius': { variable: '--rfr-menu-item-radius', fallback: 'calc(var(--rfr-menu-radius,var(--card-radius,var(--radius))) - var(--rfr-menu-padding-x,0.25rem))', description: 'Corners of a reaction; follows the corners of the surface' },
    'icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Arrow that shows the rest' },
    gap: { variable: '--rfr-reaction-tray-gap', fallback: '0.25rem', description: 'Room between the reactions' },
    'cell-size': { variable: '--rfr-reaction-tray-cell-size', fallback: '2.75rem', description: 'Width and height of what is pressed; a finger needs 2.75rem. The `cellSize` prop goes before it' },
    'glyph-size': { variable: '--rfr-reaction-tray-glyph-size', fallback: '1.5rem', description: 'Size of a reaction. The `glyphSize` prop goes before it' },
    'icon-size': { variable: '--rfr-reaction-tray-icon-size', fallback: '1.25rem', description: 'Size of the arrow' },
    'bg-selected': { variable: '--rfr-reaction-tray-bg-selected', fallback: 'hsl(var(--primary)/0.08)', description: 'Fill of a reaction that is yours' },
    'bg-selected-hover': { variable: '--rfr-reaction-tray-bg-selected-hover', fallback: 'hsl(var(--primary)/0.16)', description: 'Fill of a reaction that is yours, under the pointer' },
    'border-selected': { variable: '--rfr-reaction-tray-border-selected', fallback: 'hsl(var(--primary))', description: 'Outline of a reaction that is yours' },
    'border-width-selected': { variable: '--rfr-reaction-tray-border-width-selected', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that outline' },
  },
}

/**
 * Surface that holds the grid rows, the same one every menu has. An adapter puts
 * fewer reactions in a row where they do not fit; until it has measured, the row
 * scrolls.
 */
export const reactionTrayClass =
  `inline-flex max-w-full flex-col gap-[var(--rfr-reaction-tray-gap,0.25rem)] overflow-x-auto ${menuSurfaceClass} ${menuPaddingClass} [scrollbar-width:none]`

/** One grid row. */
export const reactionTrayRowClass = 'flex gap-[var(--rfr-reaction-tray-gap,0.25rem)]'

/** Grid cell wrapper (`role="gridcell"`); sizing lives on the button. */
export const reactionTrayGridCellClass = 'flex shrink-0'

const reactionTrayCellBase = [
  'inline-flex size-[var(--rfr-reaction-tray-cell-size,2.75rem)] shrink-0 cursor-pointer items-center justify-center',
  'rounded-[var(--rfr-menu-item-radius,calc(var(--rfr-menu-radius,var(--card-radius,var(--radius)))_-_var(--rfr-menu-padding-x,0.25rem)))]',
  'border-[length:var(--rfr-reaction-tray-border-width-selected,max(1px,var(--border-width,1px)))] border-solid',
  'transition-colors duration-[var(--rfr-menu-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  // Inside the edge: the reactions stand close, and a ring around one would touch the next.
  menuRingClass,
].join(' ')

/**
 * An option button. Active cells gain a visible border as well as a tint, so
 * the state never relies on colour alone (and `aria-pressed` carries it to AT).
 */
export const reactionTrayOptionVariants = cva({
  base: reactionTrayCellBase,
  variants: {
    active: {
      true: 'border-[color:var(--rfr-reaction-tray-border-selected,hsl(var(--primary)))] bg-[var(--rfr-reaction-tray-bg-selected,hsl(var(--primary)/0.08))] hover:bg-[var(--rfr-reaction-tray-bg-selected-hover,hsl(var(--primary)/0.16))]',
      false: `border-transparent ${menuRowHoverClass}`,
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** The More/Fewer toggle cell: quiet, so that the reactions come first. */
export const reactionTrayToggleClass = [
  reactionTrayCellBase,
  `border-transparent text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] ${menuRowHoverClass}`,
].join(' ')

/** Chevron inside the toggle; it flips when expanded (instantly under reduced motion). */
export const reactionTrayToggleIconVariants = cva({
  base: 'size-[var(--rfr-reaction-tray-icon-size,1.25rem)] transition-transform duration-[var(--rfr-menu-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    expanded: {
      true: 'rotate-180',
      false: 'rotate-0',
    },
  },
  defaultVariants: {
    expanded: 'false',
  },
})

/** Glyph wrapper; `popping` scales it up briefly on select, never under reduced motion. */
export const reactionTrayGlyphVariants = cva({
  base: 'inline-flex size-[var(--rfr-reaction-tray-glyph-size,1.5rem)] select-none items-center justify-center text-[length:var(--rfr-reaction-tray-glyph-size,1.5rem)] leading-none transition-transform duration-[var(--rfr-menu-duration,var(--transition-duration,150ms))] ease-out motion-reduce:transition-none',
  variants: {
    popping: {
      true: 'scale-125 motion-reduce:scale-100',
      false: 'scale-100',
    },
  },
  defaultVariants: {
    popping: 'false',
  },
})
