import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a text area reads. A brand sets any of them; each falls back to the theme's tokens. */
export const textareaTokens: TokenContract = {
  name: 'textarea',
  tokens: {
    bg: { variable: '--rfr-textarea-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-textarea-bg-readonly', fallback: 'hsl(var(--muted))', description: 'Fill while read-only' },
    fg: { variable: '--rfr-textarea-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-textarea-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    'placeholder-readonly': { variable: '--rfr-textarea-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'Placeholder text while read-only' },
    border: { variable: '--rfr-textarea-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-textarea-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-textarea-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring of an invalid text area' },
    'border-width': { variable: '--rfr-textarea-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-textarea-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-textarea-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-textarea-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-textarea-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-textarea-padding-y', fallback: '0.5rem', description: 'Room above and below' },
    'disabled-opacity': { variable: '--rfr-textarea-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-textarea-height-sm', fallback: 'var(--input-height,2.5rem)', description: 'Least height, sm' },
    'font-size-sm': { variable: '--rfr-textarea-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-textarea-height', fallback: 'calc(var(--input-height,2.5rem)*1.5)', description: 'Least height, default' },
    'font-size': { variable: '--rfr-textarea-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-textarea-height-lg', fallback: 'calc(var(--input-height,2.5rem)*2)', description: 'Least height, lg' },
    'font-size-lg': { variable: '--rfr-textarea-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
  },
}

export const textareaVariants = cva({
  // The focus ring lies over the outline, so nothing moves and no gap shows.
  base: `flex w-full min-w-0 rounded-[var(--rfr-textarea-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-textarea-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-textarea-border,hsl(var(--input)))] bg-[var(--rfr-textarea-bg,hsl(var(--background)))] px-[var(--rfr-textarea-padding-x,0.75rem)] py-[var(--rfr-textarea-padding-y,0.5rem)] leading-normal text-[color:var(--rfr-textarea-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-textarea-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none placeholder:text-[color:var(--rfr-textarea-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] hover:[&:enabled:not([data-readonly],[aria-invalid=true])]:border-[color:var(--rfr-textarea-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-textarea-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-textarea-disabled-opacity,var(--disabled-opacity,0.5))] data-[readonly]:bg-[var(--rfr-textarea-bg-readonly,hsl(var(--muted)))] data-[readonly]:[box-shadow:none] data-[readonly]:placeholder:text-[color:var(--rfr-textarea-placeholder-readonly,hsl(var(--muted-foreground)))] aria-[invalid=true]:border-[color:var(--rfr-textarea-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-textarea-border-invalid,hsl(var(--destructive-text,var(--destructive))))] ${touchTextClass}`,
  variants: {
    size: {
      sm: 'min-h-[var(--rfr-textarea-height-sm,var(--input-height,2.5rem))] text-[length:var(--rfr-textarea-font-size-sm,var(--font-size-xs,0.75rem))] [--typed-text-size:var(--rfr-textarea-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: 'min-h-[var(--rfr-textarea-height,calc(var(--input-height,2.5rem)*1.5))] text-[length:var(--rfr-textarea-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-textarea-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'min-h-[var(--rfr-textarea-height-lg,calc(var(--input-height,2.5rem)*2))] text-[length:var(--rfr-textarea-font-size-lg,var(--font-size-base,1rem))] [--typed-text-size:var(--rfr-textarea-font-size-lg,var(--font-size-base,1rem))]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})
