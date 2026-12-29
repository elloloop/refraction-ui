import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the reveal/hide toggle reads. The field around it is an input and reads
 * `--rfr-input-*`; the eye keeps the same room to the edge as the input's icons, outline included.
 */
export const passwordInputTokens: TokenContract = {
  name: 'password-input',
  tokens: {
    'toggle-fg': { variable: '--rfr-password-input-toggle-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Eye' },
    'toggle-fg-hover': { variable: '--rfr-password-input-toggle-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Eye under the pointer' },
    'toggle-ring': { variable: '--rfr-password-input-toggle-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the toggle' },
    'toggle-radius': { variable: '--rfr-password-input-toggle-radius', fallback: 'max(0px,calc(var(--radius)-4px))', description: 'Corners of the toggle' },
  },
}

/** On the input: room for the toggle. Edge's own eye would be a second one beside ours. */
export const passwordInputVariants = cva({
  base: 'pe-[calc(var(--rfr-input-padding-x,0.75rem)+1.5rem)] [&::-ms-reveal]:hidden',
})

/** Around the input and the toggle. A valid input's check moves over to make room for the eye. */
export const passwordWrapperVariants = cva({
  base: 'relative',
  variants: {
    checked: {
      true: '[&_input]:pe-[calc(var(--rfr-input-padding-x,0.75rem)+3rem)] [&_[data-slot=input-valid-icon]]:end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px)))+1.5rem)]',
      false: '',
    },
  },
  defaultVariants: {
    checked: 'false',
  },
})

/**
 * The reveal/hide toggle inside the input's trailing padding. The wrapper must be `relative`. Its
 * press area is larger than the eye, but never higher than the input. It is off, and dimmed, with a
 * disabled input.
 */
export const passwordToggleVariants = cva({
  base: "[@media(pointer:coarse)]:before:absolute [@media(pointer:coarse)]:before:-inset-2 [@media(pointer:coarse)]:before:content-[''] absolute bottom-0.5 end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px)))-0.375rem)] top-0.5 my-auto flex max-h-7 w-7 items-center justify-center rounded-[var(--rfr-password-input-toggle-radius,max(0px,calc(var(--radius)-4px)))] text-[color:var(--rfr-password-input-toggle-fg,hsl(var(--muted-foreground)))] transition-colors enabled:hover:text-[color:var(--rfr-password-input-toggle-fg-hover,hsl(var(--foreground)))] focus-visible:[outline:2px_solid_var(--rfr-password-input-toggle-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] motion-reduce:transition-none disabled:cursor-not-allowed disabled:opacity-[var(--rfr-input-disabled-opacity,var(--disabled-opacity,0.5))]",
})
