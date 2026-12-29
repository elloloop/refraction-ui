import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuPanelClass,
  menuCheckRowClass,
  menuCheckClass,
  menuRowHighlightedClass,
  menuRowDisabledClass,
  menuIconClass,
  menuMatchClass,
  menuEmptyClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a combobox reads for itself. Its list and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const comboboxTokens: TokenContract = {
  name: 'combobox',
  tokens: {
    bg: { variable: '--rfr-combobox-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-combobox-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-combobox-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-combobox-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-combobox-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-combobox-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-combobox-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-combobox-ring', fallback: 'hsl(var(--ring))', description: 'Ring while focused or open' },
    radius: { variable: '--rfr-combobox-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-combobox-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-combobox-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-combobox-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'disabled-opacity': { variable: '--rfr-combobox-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-combobox-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-combobox-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-combobox-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-combobox-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-combobox-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-combobox-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
    'empty-fg': { variable: '--rfr-combobox-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The line shown when nothing matches' },
    'menu-padding-x': { variable: '--rfr-menu-padding-x', fallback: '0.25rem', description: 'Room between the edge and the rows, left and right' },
    'menu-padding-y': { variable: '--rfr-menu-padding-y', fallback: '0.25rem', description: 'Room above the first row, below the last and around separators' },
    'menu-item-padding-x': { variable: '--rfr-menu-item-padding-x', fallback: '0.5rem', description: 'Room left and right in a row' },
    'menu-item-font-size': { variable: '--rfr-menu-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a row' },
    'menu-icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row' },
    'menu-separator-bg': { variable: '--rfr-menu-separator-bg', fallback: 'hsl(var(--border))', description: 'Line between groups' },
  },
}

const fieldSizes = {
  sm: 'h-[var(--rfr-combobox-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] text-[length:var(--rfr-combobox-font-size-sm,var(--font-size-xs,0.75rem))] [--typed-text-size:var(--rfr-combobox-font-size-sm,var(--font-size-xs,0.75rem))]',
  default: 'h-[var(--rfr-combobox-height,var(--input-height,2.5rem))] text-[length:var(--rfr-combobox-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-combobox-font-size,var(--font-size-sm,0.875rem))]',
  lg: 'h-[var(--rfr-combobox-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] text-[length:var(--rfr-combobox-font-size-lg,var(--font-size-base,1rem))] [--typed-text-size:var(--rfr-combobox-font-size-lg,var(--font-size-base,1rem))]',
}

// The ring lies over the outline, so nothing moves and no gap shows. It stays while the list is open.
export const comboboxTriggerVariants = cva({
  base: `flex w-full min-w-0 items-center justify-between gap-2 rounded-[var(--rfr-combobox-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-combobox-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-combobox-border,hsl(var(--input)))] bg-[var(--rfr-combobox-bg,hsl(var(--background)))] text-[color:var(--rfr-combobox-fg,hsl(var(--foreground)))] px-[var(--rfr-combobox-padding-x,0.75rem)] py-1 text-start [box-shadow:var(--rfr-combobox-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none hover:[&:enabled:not([aria-invalid=true])]:border-[color:var(--rfr-combobox-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-combobox-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] data-[state=open]:[outline:2px_solid_var(--rfr-combobox-ring,hsl(var(--ring)))] data-[state=open]:[outline-offset:-1px] aria-[invalid=true]:border-[color:var(--rfr-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:data-[state=open]:[outline:2px_solid_var(--rfr-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-combobox-disabled-opacity,var(--disabled-opacity,0.5))] ${touchTextClass}`,
  variants: {
    size: fieldSizes,
  },
  defaultVariants: {
    size: 'default',
  },
})

/** What the trigger shows; ends in an ellipsis, and is dimmed while nothing is picked. */
export const comboboxValueClass =
  'min-w-0 truncate data-[placeholder]:text-[color:var(--rfr-combobox-placeholder,hsl(var(--placeholder,var(--muted-foreground))))]'

/** The chevron at the end of the trigger and the field. */
export const comboboxIconClass =
  'pointer-events-none size-4 shrink-0 text-[color:var(--rfr-combobox-icon-fg,hsl(var(--muted-foreground)))]'

/** The trigger's look around an input. It is marked invalid by its input. */
export const comboboxFieldVariants = cva({
  base: 'flex w-full min-w-0 items-center gap-2 rounded-[var(--rfr-combobox-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-combobox-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-combobox-border,hsl(var(--input)))] bg-[var(--rfr-combobox-bg,hsl(var(--background)))] text-[color:var(--rfr-combobox-fg,hsl(var(--foreground)))] px-[var(--rfr-combobox-padding-x,0.75rem)] [box-shadow:var(--rfr-combobox-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none focus-within:[outline:2px_solid_var(--rfr-combobox-ring,hsl(var(--ring)))] data-[state=open]:[outline:2px_solid_var(--rfr-combobox-ring,hsl(var(--ring)))] focus-within:[outline-offset:-1px] data-[state=open]:[outline-offset:-1px] has-[[aria-invalid=true]]:border-[color:var(--rfr-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))] has-[[aria-invalid=true]]:focus-within:[outline:2px_solid_var(--rfr-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
  variants: {
    size: fieldSizes,
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--rfr-combobox-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: 'cursor-text hover:[&:not(:has([aria-invalid=true]))]:border-[color:var(--rfr-combobox-border-hover,hsl(var(--foreground)/0.25))]',
    },
  },
  defaultVariants: {
    size: 'default',
    disabled: 'false',
  },
})

/** The field draws the focus ring, so its input draws none. */
export const comboboxFieldInputClass =
  `min-w-0 flex-1 text-ellipsis bg-transparent outline-none placeholder:text-[color:var(--rfr-combobox-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] placeholder:opacity-100 focus-visible:ring-0 focus-visible:ring-offset-0 disabled:cursor-not-allowed ${touchTextClass}`

/**
 * The panel: the surface every menu has. The list inside it scrolls, so the
 * search box stays in view; `--combobox-available-height` holds both inside the
 * window.
 */
export const comboboxContentVariants = cva({
  base: `relative flex [:where(&)]:max-h-[min(24rem,var(--combobox-available-height,24rem))] flex-col overflow-hidden ${menuPanelClass} data-[side=top]:origin-bottom`,
})

/** The search box at the top of the panel; its text starts where the rows' text does. */
export const comboboxInputVariants = cva({
  base: `flex h-10 w-full shrink-0 border-0 border-b border-solid border-[color:var(--rfr-menu-separator-bg,hsl(var(--border)))] bg-transparent px-[calc(var(--rfr-menu-padding-x,0.25rem)_+_var(--rfr-menu-item-padding-x,0.5rem))] text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] text-ellipsis outline-none placeholder:text-[color:var(--rfr-combobox-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] placeholder:opacity-100 disabled:cursor-not-allowed disabled:opacity-[var(--rfr-combobox-disabled-opacity,var(--disabled-opacity,0.5))] ${touchTextClass}`,
})

/** The rows. With none to show it takes no room, so the empty line stands alone. */
export const comboboxListVariants = cva({
  base: 'min-h-0 [:where(&)]:max-h-[18.75rem] overflow-y-auto overflow-x-hidden overscroll-contain [:where(&:has([role=option]))]:px-[var(--rfr-menu-padding-x,0.25rem)] [:where(&:has([role=option]))]:py-[var(--rfr-menu-padding-y,0.25rem)]',
})

/**
 * A row. The highlighted one is filled. The chosen one has a check and no fill
 * of its own, which would look like a second highlight.
 */
export const comboboxItemVariants = cva({
  base: `relative ${menuCheckRowClass} cursor-default text-start outline-none ${menuIconClass} [:where(&:not([data-highlighted])_svg)]:text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] ${menuRowHighlightedClass} ${menuRowDisabledClass} ${menuMatchClass}`,
  variants: {
    selected: {
      true: 'font-medium',
      false: '',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

/** The words of a row: one line, ending in "…" where the window has no room. */
export const comboboxItemTextClass = 'min-w-0 flex-1 truncate'

/** The check at the end of the chosen row. */
export const comboboxCheckClass =
  menuCheckClass

/** The one line shown when nothing matches. */
export const comboboxEmptyVariants = cva({
  base: `${menuEmptyClass} text-[color:var(--rfr-combobox-empty-fg,hsl(var(--muted-foreground)))]`,
})
