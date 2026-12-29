import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuPaddingClass,
  menuRowClass,
  menuRowActiveClass,
  menuIconClass,
  menuMatchClass,
  menuEmptyClass,
  menuLabelClass,
  menuShortcutClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a command palette reads for itself. Its list and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const commandTokens: TokenContract = {
  name: 'command',
  tokens: {
    bg: { variable: '--rfr-menu-bg', fallback: 'hsl(var(--popover))', description: 'Surface' },
    fg: { variable: '--rfr-menu-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text of the rows and the search field' },
    border: { variable: '--rfr-menu-border', fallback: 'hsl(var(--border))', description: 'Edge of the surface, once it has a width' },
    'border-width': { variable: '--rfr-command-border-width', fallback: '0px', description: 'Width of the edge; none, as a palette mostly fills a surface that has one' },
    radius: { variable: '--rfr-menu-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the surface' },
    shadow: { variable: '--rfr-command-shadow', fallback: 'none', description: 'Shadow of the surface; none, for the same reason' },
    'padding-x': { variable: '--rfr-menu-padding-x', fallback: '0.25rem', description: 'Room between the edge and the rows, left and right' },
    'padding-y': { variable: '--rfr-menu-padding-y', fallback: '0.25rem', description: 'Room above the first row of a group and below the last' },
    'field-height': { variable: '--rfr-command-field-height', fallback: '2.75rem', description: 'Height of the search field' },
    'field-font-size': { variable: '--rfr-command-field-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the search field' },
    'field-placeholder': { variable: '--rfr-command-field-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder of the search field' },
    'list-height': { variable: '--rfr-command-list-height', fallback: '18.75rem', description: 'Most height of the list before it scrolls; never more than half the window' },
    'empty-fg': { variable: '--rfr-command-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Line shown when nothing matches' },
    'item-padding-x': { variable: '--rfr-menu-item-padding-x', fallback: '0.5rem', description: 'Room left and right in a row' },
    'item-gap': { variable: '--rfr-menu-item-gap', fallback: '0.5rem', description: 'Room between icon and text' },
    'item-bg-active': { variable: '--rfr-menu-item-bg-active', fallback: 'hsl(var(--accent))', description: 'Fill of the highlighted row' },
    'item-fg-active': { variable: '--rfr-menu-item-fg-active', fallback: 'hsl(var(--accent-foreground))', description: 'Text of the highlighted row' },
    'item-opacity-disabled': { variable: '--rfr-menu-item-opacity-disabled', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled row' },
    'icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row and of the search field' },
    'icon-size': { variable: '--rfr-menu-icon-size', fallback: '1rem', description: 'Size of an icon' },
    'separator-bg': { variable: '--rfr-menu-separator-bg', fallback: 'hsl(var(--border))', description: 'Line between groups and below the search field' },
  },
}

/**
 * The palette. It fills the place it is put in and has no edge or shadow of
 * its own, so it does not draw a second one inside a dialog. Corners, edge and
 * shadow carry no weight: a class passed to it wins.
 */
export const commandVariants = cva({
  base: 'flex flex-col overflow-hidden border-solid bg-[var(--rfr-menu-bg,hsl(var(--popover)))] text-[color:var(--rfr-menu-fg,hsl(var(--popover-foreground)))] [:where(&)]:h-full [:where(&)]:w-full [:where(&)]:rounded-[var(--rfr-menu-radius,var(--card-radius,var(--radius)))] [:where(&)]:border-[length:var(--rfr-command-border-width,0px)] [:where(&)]:border-[color:var(--rfr-menu-border,hsl(var(--border)))] [:where(&)]:[box-shadow:var(--rfr-command-shadow,none)]',
})

/** The search field's row: its icon stands above the icons of the rows, and a line closes it. */
export const commandInputRowClass =
  'flex shrink-0 items-center gap-[var(--rfr-menu-item-gap,0.5rem)] border-b border-solid border-[color:var(--rfr-menu-separator-bg,hsl(var(--border)))] px-[calc(var(--rfr-menu-padding-x,0.25rem)_+_var(--rfr-menu-item-padding-x,0.5rem))]'

/** The magnifier in front of the search field. */
export const commandInputIconClass =
  'pointer-events-none size-[var(--rfr-menu-icon-size,1rem)] shrink-0 text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]'

/**
 * The search field. It has no ring: it is the one place to type, the caret
 * shows it has the focus, and the highlighted row shows where the keys go.
 */
export const commandInputVariants = cva({
  base: `flex h-[var(--rfr-command-field-height,2.75rem)] w-full min-w-0 flex-1 border-0 bg-transparent p-0 text-ellipsis text-[length:var(--rfr-command-field-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-command-field-font-size,var(--font-size-sm,0.875rem))] text-inherit outline-none placeholder:text-[color:var(--rfr-command-field-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] placeholder:opacity-100 disabled:cursor-not-allowed disabled:opacity-[var(--rfr-menu-item-opacity-disabled,var(--disabled-opacity,0.5))] ${touchTextClass}`,
})

/** The scrolling list. Rows that stand in it without a group get the room a group would give them. */
export const commandListClass =
  'min-h-0 [:where(&)]:max-h-[min(var(--rfr-command-list-height,18.75rem),50dvh)] scroll-py-[var(--rfr-menu-padding-y,0.25rem)] overflow-y-auto overflow-x-hidden overscroll-contain [:where(&:has(>[role=option]))]:px-[var(--rfr-menu-padding-x,0.25rem)] [:where(&:has(>[role=option]))]:py-[var(--rfr-menu-padding-y,0.25rem)]'

/** The one line shown when nothing matches. */
export const commandEmptyClass =
  `${menuEmptyClass} text-[color:var(--rfr-command-empty-fg,hsl(var(--muted-foreground)))]`

/** A row, the same one every menu has. The highlighted one is filled: `state` or `data-selected`. */
export const commandItemVariants = cva({
  base: `relative min-w-0 [overflow-wrap:anywhere] ${menuRowClass} cursor-default text-start outline-none data-[selected]:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] data-[selected]:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))] ${menuIconClass} [:where(&:not([data-selected])_svg)]:text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] ${menuMatchClass}`,
  variants: {
    state: {
      default: '',
      selected:
        menuRowActiveClass,
      disabled: 'pointer-events-none opacity-[var(--rfr-menu-item-opacity-disabled,var(--disabled-opacity,0.5))]',
    },
  },
  defaultVariants: {
    state: 'default',
  },
})

/** A group of rows. While searching, one whose rows are all filtered out leaves with its heading. */
export const commandGroupVariants = cva({
  base: `overflow-hidden ${menuPaddingClass} [[data-searching]_&:not(:has(>:not([data-slot=command-heading])))]:hidden`,
})

/** The heading of a group, as written. */
export const commandHeadingClass =
  menuLabelClass

/** The keys that do the same as a row, at its end. */
export const commandShortcutClass =
  menuShortcutClass

/**
 * The line between groups, from edge to edge. It goes while searching, when
 * the groups around it may be gone.
 */
export const commandSeparatorClass =
  'mx-[calc(var(--rfr-menu-padding-x,0.25rem)*-1)] h-px shrink-0 bg-[var(--rfr-menu-separator-bg,hsl(var(--border)))] [[data-searching]_&]:hidden [:where([role=option]+&)]:mt-[var(--rfr-menu-padding-y,0.25rem)] [:where(&:has(+[role=option]))]:mb-[var(--rfr-menu-padding-y,0.25rem)]'
