import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuPanelClass,
  menuPaddingClass,
  menuRowClass,
  menuRowActiveClass,
  menuIconClass,
  menuEmptyClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a multi-select combobox reads for itself. Its list and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const multiComboboxTokens: TokenContract = {
  name: 'multi-combobox',
  tokens: {
    bg: { variable: '--rfr-multi-combobox-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-multi-combobox-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-multi-combobox-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-multi-combobox-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-multi-combobox-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-multi-combobox-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-multi-combobox-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-multi-combobox-ring', fallback: 'hsl(var(--ring))', description: 'Ring while focused or open' },
    radius: { variable: '--rfr-multi-combobox-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-multi-combobox-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-multi-combobox-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-multi-combobox-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Remove button of a chip' },
    'disabled-opacity': { variable: '--rfr-multi-combobox-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    height: { variable: '--rfr-multi-combobox-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-multi-combobox-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'chip-bg': { variable: '--rfr-multi-combobox-chip-bg', fallback: 'hsl(var(--muted))', description: 'Chip fill' },
    'chip-fg': { variable: '--rfr-multi-combobox-chip-fg', fallback: 'hsl(var(--foreground))', description: 'Chip text' },
    'chip-radius': { variable: '--rfr-multi-combobox-chip-radius', fallback: 'calc(var(--radius)-4px)', description: 'Corners of a chip and its button' },
    'empty-fg': { variable: '--rfr-multi-combobox-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The loading, empty and maximum lines' },
    'menu-item-opacity-disabled': { variable: '--rfr-menu-item-opacity-disabled', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled row' },
    'menu-icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row' },
  },
}

/** Root: positions the popup under the field. */
export const multiComboboxVariants = cva({
  base: 'relative w-full',
})

/**
 * The bordered field holding chips and the text input: as high as an `Input`
 * with one line of chips, and higher with more. The input itself has no
 * outline, so the field draws the focus ring for it; a chip's button draws its
 * own. Chips stand 6px in from the edge, so that their text, and the input's,
 * starts where an `Input` starts its own.
 */
export const multiComboboxFieldVariants = cva({
  base: 'flex w-full flex-wrap items-center gap-1.5 min-h-[var(--rfr-multi-combobox-height,var(--input-height,2.5rem))] text-[length:var(--rfr-multi-combobox-font-size,var(--font-size-sm,0.875rem))] leading-5 rounded-[var(--rfr-multi-combobox-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-multi-combobox-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-multi-combobox-border,hsl(var(--input)))] bg-[var(--rfr-multi-combobox-bg,hsl(var(--background)))] text-[color:var(--rfr-multi-combobox-fg,hsl(var(--foreground)))] px-[calc(var(--rfr-multi-combobox-padding-x,0.75rem)-0.375rem)] py-1.5 [box-shadow:var(--rfr-multi-combobox-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none has-[>input:focus-visible]:[outline:2px_solid_var(--rfr-multi-combobox-ring,hsl(var(--ring)))] has-[>input:focus-visible]:[outline-offset:-1px] has-[>input[aria-invalid=true]]:border-[color:var(--rfr-multi-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))] has-[>input[aria-invalid=true]:focus-visible]:[outline:2px_solid_var(--rfr-multi-combobox-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
  variants: {
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--rfr-multi-combobox-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: 'cursor-text hover:[&:not(:has(>input[aria-invalid=true]))]:border-[color:var(--rfr-multi-combobox-border-hover,hsl(var(--foreground)/0.25))]',
    },
  },
  defaultVariants: {
    disabled: 'false',
  },
})

/**
 * The `<ul>` of chips. It has no box of its own, so that the input follows the
 * last chip instead of starting a line below them all.
 */
export const multiComboboxChipListClass = 'contents'

/** A selected-value chip. */
export const multiComboboxChipClass =
  'inline-flex min-w-0 max-w-full items-center gap-0.5 rounded-[var(--rfr-multi-combobox-chip-radius,calc(var(--radius)-4px))] bg-[var(--rfr-multi-combobox-chip-bg,hsl(var(--muted)))] py-0.5 ps-1.5 pe-0.5 text-[color:var(--rfr-multi-combobox-chip-fg,hsl(var(--foreground)))]'

/** Chip label; truncates long names. */
export const multiComboboxChipLabelClass = 'truncate'

/**
 * Chip remove button. The visible button is small (1.25rem) so chips stay
 * compact; the `before:` pseudo-element extends the hit area by 0.75rem on
 * every side, giving the 2.75rem (44px) minimum touch target.
 */
export const multiComboboxChipRemoveClass = [
  'relative inline-flex size-5 shrink-0 items-center justify-center rounded-[var(--rfr-multi-combobox-chip-radius,calc(var(--radius)-4px))] text-[color:var(--rfr-multi-combobox-icon-fg,hsl(var(--muted-foreground)))]',
  "before:absolute before:-inset-3 before:content-['']",
  'transition-colors motion-reduce:transition-none hover:bg-[hsl(var(--foreground)/0.1)] hover:text-[color:var(--rfr-multi-combobox-chip-fg,hsl(var(--foreground)))] disabled:pointer-events-none',
  'focus-visible:[outline:2px_solid_var(--rfr-multi-combobox-ring,hsl(var(--ring)))]',
].join(' ')

/**
 * The text input inside the field. It is as wide as its text, so that it stays
 * beside the chips while there is room; a browser that cannot do so gives it 6rem.
 */
export const multiComboboxInputClass =
  `min-w-[6rem] max-w-full flex-1 [field-sizing:content] supports-[field-sizing:content]:min-w-[2rem] supports-[field-sizing:content]:flex-auto text-ellipsis bg-transparent py-0.5 ps-1.5 text-inherit outline-none placeholder:text-[color:var(--rfr-multi-combobox-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] placeholder:opacity-100 disabled:cursor-not-allowed ${touchTextClass}`

/**
 * Popup panel under the field, or above it with `data-side=top`. The list inside
 * it scrolls; `--multi-combobox-available-height` holds it inside the window.
 */
export const multiComboboxPopoverClass =
  `absolute inset-x-0 top-full mt-1 max-h-[min(24rem,var(--multi-combobox-available-height,100dvh))] origin-top flex-col overflow-hidden data-[side=top]:bottom-full data-[side=top]:top-auto data-[side=top]:mb-1 data-[side=top]:mt-0 data-[side=top]:origin-bottom [&:not([hidden])]:flex ${menuPanelClass}`

/** The listbox (scrolls when long). */
export const multiComboboxListboxClass =
  `min-h-0 overflow-y-auto overscroll-contain ${menuPaddingClass} empty:hidden`

/** One option row. Active and selected states are also exposed via data-* and ARIA. */
export const multiComboboxOptionVariants = cva({
  base: `relative ${menuRowClass} cursor-default text-start outline-none ${menuIconClass} [:where(&:not([data-active])_svg)]:text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]`,
  variants: {
    active: {
      true: menuRowActiveClass,
      false: '',
    },
    disabled: {
      true: 'opacity-[var(--rfr-menu-item-opacity-disabled,var(--disabled-opacity,0.5))]',
      false: '',
    },
  },
  defaultVariants: {
    active: 'false',
    disabled: 'false',
  },
})

/** Leading slot (e.g. an avatar) at the start of an option. */
export const multiComboboxLeadingClass = 'flex shrink-0 items-center'

/** Option label. */
// Chrome knows only the prefixed value and others only the plain one; each
// drops the one it does not know.
export const multiComboboxOptionLabelClass =
  'min-w-0 flex-1 truncate [text-align:-webkit-match-parent] [text-align:match-parent]'

/** Checkmark marking a selected option (so selection isn't shown by colour alone). */
export const multiComboboxCheckClass = 'shrink-0'

/** Loading / empty / max-reached rows in the popup: alone they have room, next to options they are one line. */
export const multiComboboxStatusClass =
  `flex shrink-0 items-center justify-center gap-2 ${menuEmptyClass} text-[color:var(--rfr-multi-combobox-empty-fg,hsl(var(--muted-foreground)))] [&:has(+ul:not(:empty))]:pb-1 [&:has(+ul:not(:empty))]:pt-2.5 [ul:not(:empty)+&]:pb-2.5 [ul:not(:empty)+&]:pt-1`

/** Loading spinner; stops spinning under prefers-reduced-motion. */
export const multiComboboxSpinnerClass = 'size-4 animate-spin motion-reduce:animate-none'
