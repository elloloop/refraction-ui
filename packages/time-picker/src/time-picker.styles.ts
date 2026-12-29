import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuEnterClass,
  menuPaddingClass,
  menuRowClass,
  menuRowHighlightedClass,
  menuSurfaceClass,
} from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a time picker reads for itself. Its list and rows also
 * read what every menu reads (`menuTokens` of `@refraction-ui/dropdown-menu`), so
 * a brand sets those once. Each falls back to the theme's tokens.
 */
export const timePickerTokens: TokenContract = {
  name: 'time-picker',
  tokens: {
    bg: { variable: '--rfr-time-picker-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-time-picker-bg-readonly', fallback: 'hsl(var(--muted))', description: 'Fill while read-only' },
    fg: { variable: '--rfr-time-picker-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-time-picker-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    'placeholder-readonly': { variable: '--rfr-time-picker-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'Placeholder text while read-only' },
    border: { variable: '--rfr-time-picker-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-time-picker-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-time-picker-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring of an invalid input' },
    'border-width': { variable: '--rfr-time-picker-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-time-picker-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-time-picker-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-time-picker-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-time-picker-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-time-picker-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Clock' },
    height: { variable: '--rfr-time-picker-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-time-picker-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'disabled-opacity': { variable: '--rfr-time-picker-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'list-height': { variable: '--rfr-time-picker-list-height', fallback: '15rem', description: 'Height at which the list starts to scroll' },
    'duration-fg': { variable: '--rfr-time-picker-duration-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The length of time beside a suggestion' },
    'message-fg': { variable: '--rfr-time-picker-message-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Words under a time that is not accepted' },
    'menu-width': { variable: '--rfr-menu-width', fallback: '10rem', description: 'Least width' },
    'menu-item-fg-active': { variable: '--rfr-menu-item-fg-active', fallback: 'hsl(var(--accent-foreground))', description: 'Text of the row under the pointer or the keyboard' },
    'menu-icon-size': { variable: '--rfr-menu-icon-size', fallback: '1rem', description: 'Size of an icon' },
    'menu-icon-fg': { variable: '--rfr-menu-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of a row' },
  },
}

/** Root wrapper: positions the suggestion list under the input. */
export const timePickerRootClass = 'relative w-full'

/**
 * The text field (`role="combobox"`). Its ring lies over the outline, so
 * nothing moves and no gap shows. `invalid` colours both.
 */
export const timePickerInputVariants = cva({
  base: [
    'peer flex h-[var(--rfr-time-picker-height,var(--input-height,2.5rem))] w-full min-w-0 text-ellipsis rounded-[var(--rfr-time-picker-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-time-picker-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-time-picker-bg,hsl(var(--background)))]',
    'ps-[var(--rfr-time-picker-padding-x,0.75rem)] pe-[calc(var(--rfr-time-picker-padding-x,0.75rem)+1.5rem)] py-1 text-[length:var(--rfr-time-picker-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-time-picker-font-size,var(--font-size-sm,0.875rem))] tabular-nums text-[color:var(--rfr-time-picker-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-time-picker-shadow,var(--shadow-sm))]',
    'transition-[color,background-color,border-color] motion-reduce:transition-none selection:bg-[hsl(var(--primary)/0.2)] placeholder:text-[color:var(--rfr-time-picker-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] focus-visible:[outline-offset:-1px]',
    'disabled:cursor-not-allowed disabled:opacity-[var(--rfr-time-picker-disabled-opacity,var(--disabled-opacity,0.5))]',
    'read-only:enabled:bg-[var(--rfr-time-picker-bg-readonly,hsl(var(--muted)))] read-only:enabled:[box-shadow:none] read-only:enabled:placeholder:text-[color:var(--rfr-time-picker-placeholder-readonly,hsl(var(--muted-foreground)))]',
    touchTextClass,
  ].join(' '),
  variants: {
    invalid: {
      true: 'border-[color:var(--rfr-time-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))] focus-visible:[outline:2px_solid_var(--rfr-time-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
      false: 'border-[color:var(--rfr-time-picker-border,hsl(var(--input)))] hover:[&:enabled:not(:read-only,[aria-invalid=true])]:border-[color:var(--rfr-time-picker-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-time-picker-ring,hsl(var(--ring)))] aria-[invalid=true]:border-[color:var(--rfr-time-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-time-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    invalid: 'false',
  },
})

/** The clock at the end of the field. A press on it reaches the field. */
export const timePickerIconClass =
  'pointer-events-none absolute end-[var(--rfr-time-picker-padding-x,0.75rem)] top-0 flex h-[var(--rfr-time-picker-height,var(--input-height,2.5rem))] items-center text-[color:var(--rfr-time-picker-icon-fg,hsl(var(--muted-foreground)))] peer-disabled:opacity-[var(--rfr-time-picker-disabled-opacity,var(--disabled-opacity,0.5))] [&>svg]:size-4'

/**
 * Suggestion popup (`role="listbox"`): the surface every menu has, under the
 * field. `data-side=top` puts it above, and `--time-picker-available-height`
 * holds it inside the window.
 */
export const timePickerListboxClass = [
  'absolute left-0 right-0 top-[var(--rfr-time-picker-height,var(--input-height,2.5rem))] z-50 mt-1 origin-top min-w-[var(--rfr-menu-width,10rem)] max-w-[calc(100vw-1rem)] overflow-y-auto overflow-x-hidden overscroll-contain',
  'max-h-[min(var(--rfr-time-picker-list-height,15rem),var(--time-picker-available-height,100dvh))]',
  'data-[side=top]:bottom-[calc(100%+0.25rem)] data-[side=top]:top-auto data-[side=top]:mt-0 data-[side=top]:origin-bottom',
  menuSurfaceClass,
  menuPaddingClass,
  menuEnterClass,
].join(' ')

/**
 * One suggestion (`role="option"`). `data-highlighted` marks the active one,
 * which is filled. The chosen one has a check and more weight, and no fill of
 * its own, which would look like a second active row.
 */
export const timePickerOptionVariants = cva({
  base: `group/time cursor-default tabular-nums [--rfr-menu-item-gap:0.25rem] ${menuRowClass} ${menuRowHighlightedClass}`,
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
export const timePickerOptionCheckClass =
  'ms-auto inline-flex size-[var(--rfr-menu-icon-size,1rem)] shrink-0 items-center justify-center text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] group-data-[highlighted]/time:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))] [&>svg]:size-full'

/** The "(30 min)" part of an end-time suggestion. */
export const timePickerOptionDurationClass =
  'font-normal text-[color:var(--rfr-time-picker-duration-fg,hsl(var(--muted-foreground)))] group-data-[highlighted]/time:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))]'

/** Validation message under the input. */
export const timePickerMessageClass = 'mt-1.5 text-[length:var(--font-size-xs,0.75rem)] text-[color:var(--rfr-time-picker-message-fg,hsl(var(--destructive-text,var(--destructive))))]'
