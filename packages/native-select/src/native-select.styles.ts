import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a native select reads.
 * Each falls back to the theme's tokens.
 */
export const nativeSelectTokens: TokenContract = {
  name: 'native-select',
  tokens: {
    bg: { variable: '--rfr-native-select-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-native-select-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-native-select-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-native-select-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-native-select-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-native-select-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-native-select-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-native-select-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-native-select-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-native-select-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-native-select-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-native-select-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'disabled-opacity': { variable: '--rfr-native-select-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-native-select-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-native-select-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-native-select-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-native-select-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-native-select-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-native-select-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
  },
}

/** Wrapper that positions the chevron over the select. */
export const nativeSelectWrapperClass = 'relative inline-flex min-w-0 items-center'

/**
 * The `<select>`: the platform's own listbox (mobile pickers, type-to-select,
 * form submission, `change` events) with the look of an `Input` of the same
 * size. An empty, disabled option is a placeholder and reads as one. Size-owned
 * utilities live only in the size variants so `size` always wins.
 */
export const nativeSelectVariants = cva({
  // The ring lies over the outline, so nothing moves and no gap shows.
  base: `peer w-full min-w-0 appearance-none text-ellipsis rounded-[var(--rfr-native-select-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-native-select-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-native-select-border,hsl(var(--input)))] bg-[var(--rfr-native-select-bg,hsl(var(--background)))] text-[color:var(--rfr-native-select-fg,hsl(var(--foreground)))] ps-[var(--rfr-native-select-padding-x,0.75rem)] pe-[calc(var(--rfr-native-select-padding-x,0.75rem)+1.5rem)] py-1 [box-shadow:var(--rfr-native-select-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none hover:[&:enabled:not([aria-invalid=true])]:border-[color:var(--rfr-native-select-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-native-select-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] aria-[invalid=true]:border-[color:var(--rfr-native-select-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-native-select-border-invalid,hsl(var(--destructive-text,var(--destructive))))] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-native-select-disabled-opacity,var(--disabled-opacity,0.5))] [&:has(option[value='']:disabled:checked)]:text-[color:var(--rfr-native-select-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [&_option]:text-[color:var(--rfr-native-select-fg,hsl(var(--foreground)))] ${touchTextClass}`,
  variants: {
    size: {
      sm: 'h-[var(--rfr-native-select-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] text-[length:var(--rfr-native-select-font-size-sm,var(--font-size-xs,0.75rem))] [--typed-text-size:var(--rfr-native-select-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: 'h-[var(--rfr-native-select-height,var(--input-height,2.5rem))] text-[length:var(--rfr-native-select-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-native-select-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'h-[var(--rfr-native-select-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] text-[length:var(--rfr-native-select-font-size-lg,var(--font-size-base,1rem))] [--typed-text-size:var(--rfr-native-select-font-size-lg,var(--font-size-base,1rem))]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/**
 * The chevron: decorative, dims with the select, and never eats the click meant for it.
 * It keeps the text's room from inside the outline, as in the other fields.
 */
export const nativeSelectIconClass =
  'pointer-events-none absolute end-[calc(var(--rfr-native-select-padding-x,0.75rem)+var(--rfr-native-select-border-width,max(1px,var(--border-width,1px))))] top-1/2 size-4 -translate-y-1/2 text-[color:var(--rfr-native-select-icon-fg,hsl(var(--muted-foreground)))] peer-disabled:opacity-[var(--rfr-native-select-disabled-opacity,var(--disabled-opacity,0.5))]'
