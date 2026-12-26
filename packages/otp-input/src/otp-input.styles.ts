import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a one-time code reads. Each falls back to the theme's tokens. */
export const otpInputTokens: TokenContract = {
  name: 'otp-input',
  tokens: {
    bg: { variable: '--rfr-otp-input-bg', fallback: 'hsl(var(--background))', description: 'Fill of a box' },
    fg: { variable: '--rfr-otp-input-fg', fallback: 'hsl(var(--foreground))', description: 'The characters' },
    border: { variable: '--rfr-otp-input-border', fallback: 'hsl(var(--input))', description: 'Outline of an empty box' },
    'border-hover': { variable: '--rfr-otp-input-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline of an empty box under the pointer' },
    'border-filled': { variable: '--rfr-otp-input-border-filled', fallback: 'hsl(var(--foreground)/0.4)', description: 'Outline of a box that holds a character' },
    'border-invalid': { variable: '--rfr-otp-input-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring of the boxes when the code is not accepted' },
    'border-width': { variable: '--rfr-otp-input-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    ring: { variable: '--rfr-otp-input-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-otp-input-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corner radius of a box' },
    shadow: { variable: '--rfr-otp-input-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a box' },
    height: { variable: '--rfr-otp-input-height', fallback: 'var(--input-height,2.5rem)', description: 'Height of a box' },
    'height-sm': { variable: '--rfr-otp-input-height-sm', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height of a box in size sm' },
    'height-lg': { variable: '--rfr-otp-input-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height of a box in size lg' },
    width: { variable: '--rfr-otp-input-width', fallback: 'var(--rfr-otp-input-height,var(--input-height,2.5rem))', description: 'Width of a box' },
    'width-sm': { variable: '--rfr-otp-input-width-sm', fallback: 'var(--rfr-otp-input-height-sm,calc(var(--input-height,2.5rem)-0.5rem))', description: 'Width of a box in size sm' },
    'width-lg': { variable: '--rfr-otp-input-width-lg', fallback: 'var(--rfr-otp-input-height-lg,calc(var(--input-height,2.5rem)+0.25rem))', description: 'Width of a box in size lg' },
    gap: { variable: '--rfr-otp-input-gap', fallback: '0.5rem', description: 'Space between two boxes' },
    'gap-sm': { variable: '--rfr-otp-input-gap-sm', fallback: '0.375rem', description: 'Space between two boxes in size sm' },
    'gap-lg': { variable: '--rfr-otp-input-gap-lg', fallback: '0.75rem', description: 'Space between two boxes in size lg' },
    'font-family': { variable: '--rfr-otp-input-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of the characters' },
    'font-weight': { variable: '--rfr-otp-input-font-weight', fallback: '500', description: 'Weight of the characters' },
    'font-size': { variable: '--rfr-otp-input-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Size of the characters' },
    'font-size-sm': { variable: '--rfr-otp-input-font-size-sm', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the characters in size sm' },
    'font-size-lg': { variable: '--rfr-otp-input-font-size-lg', fallback: 'var(--font-size-lg,1.125rem)', description: 'Size of the characters in size lg' },
    'disabled-opacity': { variable: '--rfr-otp-input-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity when disabled' },
  },
}

/** The row of boxes. A code runs from left to right on every page, the arrow keys with it. */
export const otpInputContainerVariants = cva({
  base: 'flex max-w-full items-center [direction:ltr] rtl:justify-end',
  variants: {
    size: {
      sm: 'gap-[var(--rfr-otp-input-gap-sm,0.375rem)]',
      default: 'gap-[var(--rfr-otp-input-gap,0.5rem)]',
      lg: 'gap-[var(--rfr-otp-input-gap-lg,0.75rem)]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

/**
 * One box. They all shrink together where the row is short of room.
 * The focus ring lies over the outline, so nothing moves and no gap shows. The
 * character of a focused box is selected, to be typed over: the ring says so,
 * not a second colour behind it.
 */
export const otpInputSlotVariants = cva({
  base: [
    'block min-w-0 rounded-[var(--rfr-otp-input-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-otp-input-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-otp-input-bg,hsl(var(--background)))] p-0 text-center [font-family:var(--rfr-otp-input-font-family,var(--font-mono,ui-monospace,monospace))] [font-weight:var(--rfr-otp-input-font-weight,500)] text-[color:var(--rfr-otp-input-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-otp-input-shadow,var(--shadow-sm))]',
    'transition-[color,background-color,border-color] motion-reduce:transition-none selection:bg-transparent focus-visible:[outline-offset:-1px]',
    'autofill:[-webkit-text-fill-color:var(--rfr-otp-input-fg,hsl(var(--foreground)))] autofill:[box-shadow:inset_0_0_0_100vmax_var(--rfr-otp-input-bg,hsl(var(--background)))]',
    'disabled:cursor-not-allowed disabled:opacity-[var(--rfr-otp-input-disabled-opacity,var(--disabled-opacity,0.5))]',
    touchTextClass,
  ].join(' '),
  variants: {
    size: {
      sm: 'h-[var(--rfr-otp-input-height-sm,calc(var(--input-height,2.5rem)-0.5rem))] w-[var(--rfr-otp-input-width-sm,var(--rfr-otp-input-height-sm,calc(var(--input-height,2.5rem)-0.5rem)))] text-[length:var(--rfr-otp-input-font-size-sm,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-otp-input-font-size-sm,var(--font-size-sm,0.875rem))]',
      default: 'h-[var(--rfr-otp-input-height,var(--input-height,2.5rem))] w-[var(--rfr-otp-input-width,var(--rfr-otp-input-height,var(--input-height,2.5rem)))] text-[length:var(--rfr-otp-input-font-size,var(--font-size-base,1rem))] [--typed-text-size:var(--rfr-otp-input-font-size,var(--font-size-base,1rem))]',
      lg: 'h-[var(--rfr-otp-input-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] w-[var(--rfr-otp-input-width-lg,var(--rfr-otp-input-height-lg,calc(var(--input-height,2.5rem)+0.25rem)))] text-[length:var(--rfr-otp-input-font-size-lg,var(--font-size-lg,1.125rem))] [--typed-text-size:var(--rfr-otp-input-font-size-lg,var(--font-size-lg,1.125rem))]',
    },
    focused: {
      true: '[outline-offset:-1px]',
      false: '',
    },
    filled: {
      true: '',
      false: '',
    },
    invalid: {
      true: 'border-[color:var(--rfr-otp-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))] focus-visible:[outline:2px_solid_var(--rfr-otp-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
      false: 'focus-visible:[outline:2px_solid_var(--rfr-otp-input-ring,hsl(var(--ring)))]',
    },
  },
  compoundVariants: [
    { invalid: 'false', filled: 'false', class: 'border-[color:var(--rfr-otp-input-border,hsl(var(--input)))] enabled:hover:border-[color:var(--rfr-otp-input-border-hover,hsl(var(--foreground)/0.25))]' },
    { invalid: 'false', filled: 'true', class: 'border-[color:var(--rfr-otp-input-border-filled,hsl(var(--foreground)/0.4))]' },
    { invalid: 'false', focused: 'true', class: '[outline:2px_solid_var(--rfr-otp-input-ring,hsl(var(--ring)))]' },
    { invalid: 'true', focused: 'true', class: '[outline:2px_solid_var(--rfr-otp-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))]' },
  ],
  defaultVariants: {
    size: 'default',
    focused: 'false',
    filled: 'false',
    invalid: 'false',
  },
})
