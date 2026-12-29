import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * What every menu reads: this one, the context menu, the command palette, and
 * the lists of select and combobox. A brand sets one of these once and all of
 * them change; set on one menu's own element it changes that menu alone.
 */
export const menuTokens: TokenContract = {
  name: 'menu',
  tokens: {
    bg: { variable: '--rfr-menu-bg', fallback: 'hsl(var(--popover))', description: 'Surface' },
    fg: { variable: '--rfr-menu-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text of the rows' },
    border: { variable: '--rfr-menu-border', fallback: 'hsl(var(--border))', description: 'Edge of the surface' },
    'border-width': { variable: '--rfr-menu-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge' },
    radius: { variable: '--rfr-menu-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the surface' },
    shadow: { variable: '--rfr-menu-shadow', fallback: 'var(--dropdown-shadow,var(--shadow-md))', description: 'Shadow of the surface' },
    width: { variable: '--rfr-menu-width', fallback: '10rem', description: 'Least width' },
    'padding-x': { variable: '--rfr-menu-padding-x', fallback: '0.25rem', description: 'Room between the edge and the rows, left and right' },
    'padding-y': { variable: '--rfr-menu-padding-y', fallback: '0.25rem', description: 'Room above the first row, below the last and around separators' },
    duration: { variable: '--rfr-menu-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time it takes to appear' },
    'item-height': { variable: '--rfr-menu-item-height', fallback: '2rem', description: 'Least height of a row' },
    'item-padding-x': { variable: '--rfr-menu-item-padding-x', fallback: '0.5rem', description: 'Room left and right in a row' },
    'item-padding-y': { variable: '--rfr-menu-item-padding-y', fallback: '0.25rem', description: 'Room above and below in a row' },
    'item-gap': { variable: '--rfr-menu-item-gap', fallback: '0.5rem', description: 'Room between icon, text and shortcut' },
    'item-radius': { variable: '--rfr-menu-item-radius', fallback: 'calc(var(--rfr-menu-radius,var(--card-radius,var(--radius))) - var(--rfr-menu-padding-x,0.25rem))', description: 'Corners of a row; follows the corners of the surface' },
    'item-font-size': { variable: '--rfr-menu-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a row' },
    'item-bg-active': { variable: '--rfr-menu-item-bg-active', fallback: 'hsl(var(--accent))', description: 'Fill of the row under the pointer or the keyboard' },
    'item-fg-active': { variable: '--rfr-menu-item-fg-active', fallback: 'hsl(var(--accent-foreground))', description: 'Text of the row under the pointer or the keyboard' },
    'item-opacity-disabled': { variable: '--rfr-menu-item-opacity-disabled', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled row' },
    'match-bg': { variable: '--rfr-menu-match-bg', fallback: 'transparent', description: 'Fill of the letters that match a search' },
    'match-fg': { variable: '--rfr-menu-match-fg', fallback: 'currentColor', description: 'The letters that match a search; the row\'s own colour' },
    'match-font-weight': { variable: '--rfr-menu-match-font-weight', fallback: '600', description: 'Weight of the letters that match a search' },
    'icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row' },
    'icon-size': { variable: '--rfr-menu-icon-size', fallback: '1rem', description: 'Size of an icon' },
    ring: { variable: '--rfr-menu-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a row reached with the keyboard' },
    'label-fg': { variable: '--rfr-menu-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Heading of a group' },
    'label-font-size': { variable: '--rfr-menu-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a heading' },
    'label-font-weight': { variable: '--rfr-menu-label-font-weight', fallback: '500', description: 'Weight of a heading' },
    'shortcut-fg': { variable: '--rfr-menu-shortcut-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Keys at the end of a row' },
    'shortcut-font-size': { variable: '--rfr-menu-shortcut-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the keys' },
    'separator-bg': { variable: '--rfr-menu-separator-bg', fallback: 'hsl(var(--border))', description: 'Line between groups' },
  },
}

/** The shared menu's properties, and the few that only a dropdown menu has. */
export const dropdownMenuTokens: TokenContract = {
  name: 'dropdown-menu',
  tokens: {
    ...menuTokens.tokens,
    'destructive-fg': { variable: '--rfr-dropdown-menu-destructive-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Text and icon of a destructive row' },
    'destructive-bg-active': { variable: '--rfr-dropdown-menu-destructive-bg-active', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Fill of a destructive row under the pointer or the keyboard' },
    'indicator-fg': { variable: '--rfr-dropdown-menu-indicator-fg', fallback: 'currentColor', description: 'Check and dot of a chosen row' },
  },
}

/*
 * The look of every list that opens over the page. A component with such a list
 * puts these together instead of writing them out, so all of them change as one.
 * They are written in full because Tailwind finds a class by its text.
 */

/** The surface: corners, edge, fill, text colour and shadow. */
export const menuSurfaceClass =
  'rounded-[var(--rfr-menu-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-menu-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-menu-border,hsl(var(--border)))] bg-[var(--rfr-menu-bg,hsl(var(--popover)))] text-[color:var(--rfr-menu-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-menu-shadow,var(--dropdown-shadow,var(--shadow-md)))]'

/** Room between the edge and the rows. */
export const menuPaddingClass = 'px-[var(--rfr-menu-padding-x,0.25rem)] py-[var(--rfr-menu-padding-y,0.25rem)]'

/** How it appears; at once for whoever asked for less motion. */
export const menuEnterClass =
  'motion-safe:animate-fade-in-scale motion-safe:[animation-duration:var(--rfr-menu-duration,var(--transition-duration,150ms))]! motion-reduce:animate-none'

/** The surface as a panel over the page: in front, no wider than the window. */
export const menuPanelClass = `z-50 min-w-[var(--rfr-menu-width,10rem)] max-w-[calc(100vw-1rem)] outline-none ${menuSurfaceClass} ${menuEnterClass}`

/** Corners of a row, or of anything else that is filled inside the surface. */
export const menuRowRadiusClass =
  'rounded-[var(--rfr-menu-item-radius,calc(var(--rfr-menu-radius,var(--card-radius,var(--radius)))_-_var(--rfr-menu-padding-x,0.25rem)))]'

/** Size, room and text of a row. */
export const menuRowClass = `flex min-h-[var(--rfr-menu-item-height,2rem)] w-full select-none items-center gap-[var(--rfr-menu-item-gap,0.5rem)] px-[var(--rfr-menu-item-padding-x,0.5rem)] py-[var(--rfr-menu-item-padding-y,0.25rem)] text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] leading-5 ${menuRowRadiusClass}`

/** A row that keeps room at its end for a check, and the check. Rows that always hold one show it by their `aria-selected`. */
export const menuCheckRowClass = `${menuRowClass} pe-[calc(var(--rfr-menu-item-padding-x,0.5rem)_+_var(--rfr-menu-icon-size,1rem)_+_var(--rfr-menu-item-gap,0.5rem))]`
export const menuCheckClass =
  'absolute end-[var(--rfr-menu-item-padding-x,0.5rem)] top-1/2 -translate-y-1/2 [[aria-selected=false]>&]:hidden'

/** Text that starts where it does in a row with an icon. */
export const menuInsetClass =
  'ps-[calc(var(--rfr-menu-item-padding-x,0.5rem)_+_var(--rfr-menu-icon-size,1rem)_+_var(--rfr-menu-item-gap,0.5rem))]'

/** The check or the dot of a chosen row, in the place of its icon. */
export const menuIndicatorClass =
  'pointer-events-none absolute start-[var(--rfr-menu-item-padding-x,0.5rem)] flex size-[var(--rfr-menu-icon-size,1rem)] items-center justify-center [&>svg]:text-current'

/** The filled row: always, under the pointer, with the focus, or with `data-highlighted`. */
export const menuRowActiveClass =
  'bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))]'
export const menuRowHoverClass =
  'hover:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] hover:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))]'
export const menuRowFocusClass =
  'focus:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] focus:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))]'
export const menuRowHighlightedClass =
  'data-[highlighted]:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] data-[highlighted]:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))]'

/** The ring of a row reached with the keyboard, inside the row so that the surface does not cut it off. */
export const menuRingClass =
  'focus-visible:[outline:2px_solid_var(--rfr-menu-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] data-[pointer]:[outline:none]'

/** A row with `data-disabled`. */
export const menuRowDisabledClass =
  'data-[disabled]:pointer-events-none data-[disabled]:opacity-[var(--rfr-menu-item-opacity-disabled,var(--disabled-opacity,0.5))]'

/** The icons of a row, sized by a selector without weight, so a size on the icon itself wins. */
export const menuIconClass =
  '[&_svg]:pointer-events-none [&_svg]:shrink-0 [:where(&_svg)]:size-[var(--rfr-menu-icon-size,1rem)]'

/** Letters that match a search, in the menu's own colours. */
export const menuMatchClass =
  '[--rfr-highlight-text-bg:var(--rfr-menu-match-bg,transparent)] [--rfr-highlight-text-fg:var(--rfr-menu-match-fg,currentColor)] [--rfr-highlight-text-font-weight:var(--rfr-menu-match-font-weight,600)]'

/** The surface of a menu. */
export const menuContentVariants = cva({
  base: `overflow-y-auto overflow-x-hidden ${menuPanelClass} ${menuPaddingClass}`,
})

/**
 * A row. The one that has the focus, or `data-highlighted`, is filled. Its icons
 * are muted by a selector without weight, so a colour on the icon itself wins.
 */
export const menuItemVariants = cva({
  base: `relative cursor-default text-start outline-none ${menuRowClass} ${menuRowFocusClass} ${menuRowHighlightedClass} ${menuRingClass} ${menuRowDisabledClass} ${menuIconClass} [:where(&:not(:focus,[data-highlighted],[data-state=open],[data-variant=destructive])_svg)]:text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] ${menuMatchClass}`,
})

/** Tone of an item. `destructive` is for an action that cannot be undone. */
export type DropdownMenuItemVariant = 'default' | 'destructive'

/**
 * An item of a DropdownMenu: the row above, with a tone. The colours of an
 * active destructive row are scoped to `data-[variant=destructive]`, so they
 * win over those of the base (`cn` does not merge conflicting utilities).
 */
export const dropdownMenuItemVariants = cva({
  base: menuItemVariants(),
  variants: {
    variant: {
      default: '',
      destructive:
        'text-[color:var(--rfr-dropdown-menu-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] data-[variant=destructive]:focus:bg-[var(--rfr-dropdown-menu-destructive-bg-active,hsl(var(--destructive-text,var(--destructive))/0.08))] data-[variant=destructive]:focus:text-[color:var(--rfr-dropdown-menu-destructive-fg,hsl(var(--destructive-text,var(--destructive))))] data-[variant=destructive]:data-[highlighted]:bg-[var(--rfr-dropdown-menu-destructive-bg-active,hsl(var(--destructive-text,var(--destructive))/0.08))] data-[variant=destructive]:data-[highlighted]:text-[color:var(--rfr-dropdown-menu-destructive-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
    /** Lines the text up with that of rows with an icon or a check. */
    inset: {
      true: menuInsetClass,
      false: '',
    },
  },
  defaultVariants: {
    variant: 'default',
    inset: 'false',
  },
})

/** The check or the dot of a chosen row of a DropdownMenu. */
export const dropdownMenuIndicatorClass = `${menuIndicatorClass} text-[color:var(--rfr-dropdown-menu-indicator-fg,currentColor)]`

/** The heading of a group of rows. */
export const menuLabelClass =
  'px-[var(--rfr-menu-item-padding-x,0.5rem)] py-1.5 text-[length:var(--rfr-menu-label-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-menu-label-font-weight,500)]'

/** The one line shown when there are no rows. Each list gives it its own colour. */
export const menuEmptyClass =
  'px-[calc(var(--rfr-menu-padding-x,0.25rem)_+_var(--rfr-menu-item-padding-x,0.5rem))] py-6 text-center text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] leading-5'

/** The line between groups; it runs from edge to edge. */
export const menuSeparatorClass =
  'mx-[calc(var(--rfr-menu-padding-x,0.25rem)*-1)] my-[var(--rfr-menu-padding-y,0.25rem)] h-px bg-[var(--rfr-menu-separator-bg,hsl(var(--border)))]'

/** The keys that do the same as a row, at its end; in the row's own colour while it is active. */
export const menuShortcutClass =
  '[:is(:focus,[data-highlighted],[data-selected],[data-state=open])>&]:text-current ms-auto whitespace-nowrap ps-4 text-[length:var(--rfr-menu-shortcut-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-menu-shortcut-fg,hsl(var(--muted-foreground)))]'
