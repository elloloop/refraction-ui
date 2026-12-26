import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuCheckClass,
  menuCheckRowClass,
  menuIconClass,
  menuPaddingClass,
  menuPanelClass,
  menuRingClass,
  menuRowDisabledClass,
  menuRowFocusClass,
  menuRowHighlightedClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a select reads for itself. Its list and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const selectTokens: TokenContract = {
  name: 'select',
  tokens: {
    bg: { variable: '--rfr-select-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-select-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-select-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-select-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-select-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-select-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-select-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-select-ring', fallback: 'hsl(var(--ring))', description: 'Ring while focused or open' },
    radius: { variable: '--rfr-select-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-select-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-select-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-select-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'disabled-opacity': { variable: '--rfr-select-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-select-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-select-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-select-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-select-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-select-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-select-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
  },
}

// The ring lies over the outline, so nothing moves and no gap shows. It stays while the list is open.
export const selectTriggerVariants = cva({
  base: `flex w-full min-w-0 items-center justify-between gap-2 rounded-[var(--rfr-select-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-select-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-select-border,hsl(var(--input)))] bg-[var(--rfr-select-bg,hsl(var(--background)))] text-[color:var(--rfr-select-fg,hsl(var(--foreground)))] px-[var(--rfr-select-padding-x,0.75rem)] py-1 text-start [box-shadow:var(--rfr-select-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none hover:[&:enabled:not([aria-invalid=true])]:border-[color:var(--rfr-select-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-select-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] data-[state=open]:[outline:2px_solid_var(--rfr-select-ring,hsl(var(--ring)))] data-[state=open]:[outline-offset:-1px] aria-[invalid=true]:border-[color:var(--rfr-select-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-select-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:data-[state=open]:[outline:2px_solid_var(--rfr-select-border-invalid,hsl(var(--destructive-text,var(--destructive))))] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-select-disabled-opacity,var(--disabled-opacity,0.5))] ${touchTextClass}`,
  variants: {
    size: {
      sm: 'h-[var(--rfr-select-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] text-[length:var(--rfr-select-font-size-sm,var(--font-size-xs,0.75rem))] [--typed-text-size:var(--rfr-select-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: 'h-[var(--rfr-select-height,var(--input-height,2.5rem))] text-[length:var(--rfr-select-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-select-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'h-[var(--rfr-select-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] text-[length:var(--rfr-select-font-size-lg,var(--font-size-base,1rem))] [--typed-text-size:var(--rfr-select-font-size-lg,var(--font-size-base,1rem))]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/**
 * The list: the surface every menu has, under its trigger. `data-side=top`
 * puts it above and `data-align=end` lines it up with the trigger's other
 * edge; `--list-available-height` holds it inside the window.
 */
export const selectContentVariants = cva({
  base: `absolute start-0 top-full mt-1 w-full origin-top overflow-y-auto overflow-x-hidden overscroll-contain [:where(&)]:max-h-[min(var(--list-max-height,24rem),var(--list-available-height,100dvh))] data-[side=top]:bottom-full data-[side=top]:top-auto data-[side=top]:mb-1 data-[side=top]:mt-0 data-[side=top]:origin-bottom data-[align=end]:start-auto data-[align=end]:end-0 ${menuPanelClass} ${menuPaddingClass}`,
  variants: {
    position: {
      popper: '',
      'item-aligned': '',
    },
  },
  defaultVariants: {
    position: 'popper',
  },
})

/**
 * A row. The one with the focus, or `data-highlighted`, is filled. The chosen
 * one has a check and no fill of its own, which would look like a second
 * active row.
 */
export const selectItemVariants = cva({
  base: `relative cursor-default text-start outline-none ${menuCheckRowClass} ${menuRowFocusClass} ${menuRowHighlightedClass} ${menuRingClass} ${menuRowDisabledClass} ${menuIconClass} [:where(&:not(:focus,[data-highlighted])_svg)]:text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]`,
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

/** The check at the end of the chosen row. */
export const selectItemCheckClass = menuCheckClass

/** Positioning context: the listbox floats under the trigger. */
export const selectRootClass = 'relative'

/** The selected label inside the trigger; truncates, dims the placeholder. */
export const selectValueClass =
  'min-w-0 truncate data-[placeholder]:text-[color:var(--rfr-select-placeholder,hsl(var(--placeholder,var(--muted-foreground))))]'

/** The chevron at the end of the trigger. */
export const selectIconClass =
  'pointer-events-none size-4 shrink-0 text-[color:var(--rfr-select-icon-fg,hsl(var(--muted-foreground)))]'
