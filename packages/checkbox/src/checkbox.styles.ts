import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a checkbox reads. A brand sets any of them; each falls back to the theme's tokens. */
export const checkboxTokens: TokenContract = {
  name: 'checkbox',
  tokens: {
    bg: { variable: '--rfr-checkbox-bg', fallback: 'hsl(var(--background))', description: 'Fill while empty' },
    'bg-active': { variable: '--rfr-checkbox-bg-active', fallback: 'hsl(var(--accent))', description: 'Fill while empty, pressed' },
    'bg-checked': { variable: '--rfr-checkbox-bg-checked', fallback: 'hsl(var(--primary))', description: 'Fill while ticked or mixed' },
    'bg-checked-hover': { variable: '--rfr-checkbox-bg-checked-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill while ticked or mixed, under the pointer' },
    fg: { variable: '--rfr-checkbox-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Tick and dash' },
    border: { variable: '--rfr-checkbox-border', fallback: 'hsl(var(--muted-foreground)/0.8)', description: 'Outline while empty' },
    'border-hover': { variable: '--rfr-checkbox-border-hover', fallback: 'hsl(var(--primary))', description: 'Outline while empty, under the pointer' },
    'border-width': { variable: '--rfr-checkbox-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-checkbox-radius', fallback: 'min(calc(var(--radius)-2px),0.25rem)', description: 'Corners. Kept small, so that a round theme does not turn the box into a radio' },
    shadow: { variable: '--rfr-checkbox-shadow', fallback: 'none', description: 'Shadow' },
    ring: { variable: '--rfr-checkbox-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-checkbox-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-checkbox-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'size-sm': { variable: '--rfr-checkbox-size-sm', fallback: '0.875rem', description: 'Width and height, sm' },
    size: { variable: '--rfr-checkbox-size', fallback: '1rem', description: 'Width and height, default' },
    'size-lg': { variable: '--rfr-checkbox-size-lg', fallback: '1.25rem', description: 'Width and height, lg' },
  },
}

// The outline of a ticked box is transparent, and its fill lies under it: a
// brand sets one colour, and the two can never differ.
const filled =
  'border-transparent bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))] text-[color:var(--rfr-checkbox-fg,hsl(var(--primary-foreground)))] enabled:hover:bg-[var(--rfr-checkbox-bg-checked-hover,hsl(var(--primary)/0.9))]'

export const checkboxVariants = cva({
  base: 'peer inline-flex shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-checkbox-radius,min(calc(var(--radius)-2px),0.25rem))] border-[length:var(--rfr-checkbox-border-width,max(1px,var(--border-width,1px)))] border-solid [box-shadow:var(--rfr-checkbox-shadow,none)] transition-colors duration-[var(--rfr-checkbox-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-checkbox-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-checkbox-disabled-opacity,var(--disabled-opacity,0.5))]',
  variants: {
    checked: {
      true: filled,
      false: 'border-[color:var(--rfr-checkbox-border,hsl(var(--muted-foreground)/0.8))] bg-[var(--rfr-checkbox-bg,hsl(var(--background)))] enabled:hover:border-[color:var(--rfr-checkbox-border-hover,hsl(var(--primary)))] enabled:active:bg-[var(--rfr-checkbox-bg-active,hsl(var(--accent)))]',
      indeterminate: filled,
    },
    size: {
      sm: 'size-[var(--rfr-checkbox-size-sm,0.875rem)]',
      default: 'size-[var(--rfr-checkbox-size,1rem)]',
      lg: 'size-[var(--rfr-checkbox-size-lg,1.25rem)]',
    },
  },
  defaultVariants: {
    checked: 'false',
    size: 'default',
  },
})
