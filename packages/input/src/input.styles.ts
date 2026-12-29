import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property an input reads. A brand sets any of them; each falls back to the theme's tokens. */
export const inputTokens: TokenContract = {
  name: 'input',
  tokens: {
    bg: { variable: '--rfr-input-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-input-bg-readonly', fallback: 'hsl(var(--muted))', description: 'Fill while read-only' },
    fg: { variable: '--rfr-input-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-input-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    'placeholder-readonly': { variable: '--rfr-input-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'Placeholder text while read-only' },
    border: { variable: '--rfr-input-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-input-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-valid': { variable: '--rfr-input-border-valid', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Outline, focus ring and check of a valid input' },
    'border-invalid': { variable: '--rfr-input-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring of an invalid input' },
    'border-width': { variable: '--rfr-input-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-input-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-input-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-input-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-input-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    icon: { variable: '--rfr-input-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Leading and trailing icon' },
    'disabled-opacity': { variable: '--rfr-input-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-input-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height, sm' },
    'font-size-sm': { variable: '--rfr-input-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-input-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-input-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-input-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'font-size-lg': { variable: '--rfr-input-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
  },
}

export const inputVariants = cva({
  // The focus ring lies over the outline, so nothing moves and no gap shows.
  // An autofilled input keeps its own colours: a browser paints its fill, which only an inset shadow covers.
  base: `flex w-full min-w-0 text-ellipsis rounded-[var(--rfr-input-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-input-border-width,max(1px,var(--border-width,1px)))] border-solid bg-[var(--rfr-input-bg,hsl(var(--background)))] px-[var(--rfr-input-padding-x,0.75rem)] py-1 text-[color:var(--rfr-input-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-input-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none file:me-3 file:h-full file:border-0 file:bg-transparent file:p-0 file:font-medium file:text-[color:var(--rfr-input-fg,hsl(var(--foreground)))] placeholder:text-[color:var(--rfr-input-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] autofill:[-webkit-text-fill-color:var(--rfr-input-fg,hsl(var(--foreground)))] autofill:[box-shadow:inset_0_0_0_100vmax_var(--rfr-input-bg,hsl(var(--background)))] focus-visible:[outline-offset:-1px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-input-disabled-opacity,var(--disabled-opacity,0.5))] data-[readonly]:bg-[var(--rfr-input-bg-readonly,hsl(var(--muted)))] data-[readonly]:[box-shadow:none] data-[readonly]:placeholder:text-[color:var(--rfr-input-placeholder-readonly,hsl(var(--muted-foreground)))] aria-[invalid=true]:border-[color:var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))] ${touchTextClass}`,
  variants: {
    size: {
      sm: 'h-[var(--rfr-input-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] text-[length:var(--rfr-input-font-size-sm,var(--font-size-xs,0.75rem))] [--typed-text-size:var(--rfr-input-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: 'h-[var(--rfr-input-height,var(--input-height,2.5rem))] text-[length:var(--rfr-input-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-input-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'h-[var(--rfr-input-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] text-[length:var(--rfr-input-font-size-lg,var(--font-size-base,1rem))] [--typed-text-size:var(--rfr-input-font-size-lg,var(--font-size-base,1rem))]',
    },
    validationState: {
      none: 'border-[color:var(--rfr-input-border,hsl(var(--input)))] hover:[&:enabled:not([data-readonly])]:border-[color:var(--rfr-input-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-input-ring,hsl(var(--ring)))]',
      valid: 'border-[color:var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))] focus-visible:[outline:2px_solid_var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))]',
      invalid: 'border-[color:var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))] focus-visible:[outline:2px_solid_var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    size: 'default',
    validationState: 'none',
  },
})

/** Room for a 16px icon and its gap on either side of the text. */
export const inputLeadingIconPadding = 'ps-[calc(var(--rfr-input-padding-x,0.75rem)+1.5rem)]'
export const inputTrailingIconPadding = 'pe-[calc(var(--rfr-input-padding-x,0.75rem)+1.5rem)]'
/** Room for two icons after the text: the check of a valid input, and one of its own. */
export const inputTrailingIconsPadding = 'pe-[calc(var(--rfr-input-padding-x,0.75rem)+3rem)]'

/**
 * An icon laid over the room an input keeps for it. `trailing` is the check of a valid input, which
 * goes `beforeTrailingIcon` when the input has a `trailingIcon` too.
 */
export const inputIconVariants = cva({
  base: 'pointer-events-none absolute top-1/2 flex size-4 -translate-y-1/2 items-center justify-center [&_svg]:max-h-full [&_svg]:max-w-full',
  variants: {
    // In from the edge by the padding and the outline, as the text is.
    side: {
      leading: 'start-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px))))] text-[color:var(--rfr-input-icon-fg,hsl(var(--muted-foreground)))]',
      trailing: 'end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px))))] text-[color:var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))]',
      beforeTrailingIcon: 'end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px)))+1.5rem)] text-[color:var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))]',
      trailingIcon: 'end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px))))] text-[color:var(--rfr-input-icon-fg,hsl(var(--muted-foreground)))]',
    },
    disabled: {
      true: 'opacity-[var(--rfr-input-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: '',
    },
  },
  defaultVariants: {
    side: 'leading',
    disabled: 'false',
  },
})
