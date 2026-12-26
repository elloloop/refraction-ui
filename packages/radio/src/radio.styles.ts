import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a radio group reads. A brand sets any of them; each falls back to the theme's tokens. */
export const radioTokens: TokenContract = {
  name: 'radio',
  tokens: {
    bg: { variable: '--rfr-radio-bg', fallback: 'hsl(var(--background))', description: 'Fill of a circle' },
    'bg-active': { variable: '--rfr-radio-bg-active', fallback: 'hsl(var(--accent))', description: 'Fill of a circle, pressed' },
    'bg-checked': { variable: '--rfr-radio-bg-checked', fallback: 'hsl(var(--primary))', description: 'Fill of the chosen circle' },
    'bg-checked-hover': { variable: '--rfr-radio-bg-checked-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of the chosen circle under the pointer' },
    border: { variable: '--rfr-radio-border', fallback: 'hsl(var(--muted-foreground)/0.8)', description: 'Outline of a circle' },
    'border-hover': { variable: '--rfr-radio-border-hover', fallback: 'hsl(var(--primary))', description: 'Outline of a circle under the pointer' },
    'border-invalid': { variable: '--rfr-radio-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline of the circles while the group is invalid' },
    'border-width': { variable: '--rfr-radio-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a circle' },
    size: { variable: '--rfr-radio-size', fallback: '1rem', description: 'Width and height of a circle' },
    'dot-bg': { variable: '--rfr-radio-dot-bg', fallback: 'hsl(var(--primary-foreground))', description: 'Dot in the chosen circle' },
    'dot-size': { variable: '--rfr-radio-dot-size', fallback: '0.375rem', description: 'Width and height of the dot' },
    ring: { variable: '--rfr-radio-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    fg: { variable: '--rfr-radio-fg', fallback: 'hsl(var(--foreground))', description: 'Text of an option' },
    'font-size': { variable: '--rfr-radio-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of an option' },
    'font-weight': { variable: '--rfr-radio-font-weight', fallback: '400', description: 'Weight of the text' },
    'description-fg': { variable: '--rfr-radio-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of a description' },
    'description-font-size': { variable: '--rfr-radio-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a description' },
    gap: { variable: '--rfr-radio-gap', fallback: '0.5rem', description: 'Room between circle and text' },
    'group-gap': { variable: '--rfr-radio-group-gap', fallback: '0.75rem', description: 'Room between options, one below the other' },
    'group-gap-horizontal': { variable: '--rfr-radio-group-gap-horizontal', fallback: '1.25rem', description: 'Room between options, side by side' },
    duration: { variable: '--rfr-radio-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-radio-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

// `:where()` keeps the room weaker than a `gap-*` class a consumer adds.
export const radioGroupVariants = cva({
  base: 'flex',
  variants: {
    orientation: {
      vertical: 'flex-col [:where(&)]:gap-[var(--rfr-radio-group-gap,0.75rem)]',
      horizontal: 'flex-row flex-wrap [:where(&)]:gap-x-[var(--rfr-radio-group-gap-horizontal,1.25rem)] [:where(&)]:gap-y-[var(--rfr-radio-group-gap,0.75rem)]',
    },
  },
  defaultVariants: { orientation: 'vertical' },
})

// A finger that comes down between two options takes the nearer one: each
// reaches over half the room to the next, and the first and the last reach to
// what makes one of them 44px high. The two areas lie above and below the row,
// so a link in the text is still pressed.
export const radioItemVariants = cva({
  base: '[:where(&)]:relative [@media(pointer:coarse)]:before:absolute [@media(pointer:coarse)]:before:inset-x-0 [@media(pointer:coarse)]:before:bottom-full [@media(pointer:coarse)]:before:h-[calc(var(--rfr-radio-group-gap,0.75rem)/2)] [@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:inset-x-0 [@media(pointer:coarse)]:after:top-full [@media(pointer:coarse)]:after:h-[calc(var(--rfr-radio-group-gap,0.75rem)/2)] [@media(pointer:coarse)]:first-of-type:before:h-[0.75rem] [@media(pointer:coarse)]:last-of-type:after:h-[0.75rem] flex items-start gap-[var(--rfr-radio-gap,0.5rem)] text-[length:var(--rfr-radio-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-radio-font-weight,400)] text-[color:var(--rfr-radio-fg,hsl(var(--foreground)))]',
  variants: {
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--rfr-radio-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: 'cursor-pointer',
    },
  },
  defaultVariants: { disabled: 'false' },
})

// The margin puts the circle in the middle of the first line of the text, so
// it stays there when the text runs over more lines. The group says that it is
// invalid, for all its circles, so this look comes from there.
export const radioCircleVariants = cva({
  base: 'mt-[calc((1lh_-_var(--rfr-radio-size,1rem))_/_2)] inline-flex size-[var(--rfr-radio-size,1rem)] shrink-0 cursor-[inherit] items-center justify-center rounded-full border-[length:var(--rfr-radio-border-width,max(1px,var(--border-width,1px)))] border-solid transition-colors duration-[var(--rfr-radio-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-radio-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] [[role=radiogroup][aria-invalid=true]_&]:border-[color:var(--rfr-radio-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
  variants: {
    checked: {
      true: 'border-transparent bg-[var(--rfr-radio-bg-checked,hsl(var(--primary)))] enabled:hover:bg-[var(--rfr-radio-bg-checked-hover,hsl(var(--primary)/0.9))]',
      false: 'border-[color:var(--rfr-radio-border,hsl(var(--muted-foreground)/0.8))] bg-[var(--rfr-radio-bg,hsl(var(--background)))] enabled:hover:border-[color:var(--rfr-radio-border-hover,hsl(var(--primary)))] enabled:active:bg-[var(--rfr-radio-bg-active,hsl(var(--accent)))]',
    },
  },
  defaultVariants: { checked: 'false' },
})

/**
 * A circle without text has no row to press. It is drawn as small as it is, but
 * a finger finds 44px.
 */
export const radioAloneClass =
  'relative [@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:left-1/2 [@media(pointer:coarse)]:after:top-1/2 [@media(pointer:coarse)]:after:size-full [@media(pointer:coarse)]:after:min-h-[max(44px,2.75rem)] [@media(pointer:coarse)]:after:min-w-[max(44px,2.75rem)] [@media(pointer:coarse)]:after:-translate-x-1/2 [@media(pointer:coarse)]:after:-translate-y-1/2'

/** The words under the text of an option. */
export const radioDescriptionClass =
  'block font-normal text-[length:var(--rfr-radio-description-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-radio-description-fg,hsl(var(--muted-foreground)))]'

/** The dot in the chosen circle. */
export const radioDotClass =
  'block size-[var(--rfr-radio-dot-size,0.375rem)] shrink-0 rounded-full bg-[var(--rfr-radio-dot-bg,hsl(var(--primary-foreground)))]'
