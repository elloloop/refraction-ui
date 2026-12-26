import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a switch reads. A brand sets any of them; each falls back to the theme's tokens. */
export const switchTokens: TokenContract = {
  name: 'switch',
  tokens: {
    bg: { variable: '--rfr-switch-bg', fallback: 'hsl(var(--muted-foreground)/0.8)', description: 'Track while off' },
    'bg-hover': { variable: '--rfr-switch-bg-hover', fallback: 'hsl(var(--muted-foreground)/0.9)', description: 'Track while off, under the pointer' },
    'bg-checked': { variable: '--rfr-switch-bg-checked', fallback: 'hsl(var(--primary))', description: 'Track while on' },
    'bg-checked-hover': { variable: '--rfr-switch-bg-checked-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Track while on, under the pointer' },
    radius: { variable: '--rfr-switch-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of track and thumb' },
    gap: { variable: '--rfr-switch-gap', fallback: '2px', description: 'Room around the thumb. The thumb fills the rest of the height' },
    'thumb-bg': { variable: '--rfr-switch-thumb-bg', fallback: 'hsl(var(--background))', description: 'Thumb' },
    'thumb-bg-checked': { variable: '--rfr-switch-thumb-bg-checked', fallback: 'var(--rfr-switch-thumb-bg,hsl(var(--primary-foreground)))', description: 'Thumb while on' },
    'thumb-shadow': { variable: '--rfr-switch-thumb-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the thumb' },
    ring: { variable: '--rfr-switch-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-switch-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the thumb takes to move' },
    'disabled-opacity': { variable: '--rfr-switch-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'height-sm': { variable: '--rfr-switch-height-sm', fallback: '1rem', description: 'Height, sm' },
    'width-sm': { variable: '--rfr-switch-width-sm', fallback: '1.75rem', description: 'Width, sm' },
    height: { variable: '--rfr-switch-height', fallback: '1.25rem', description: 'Height, default' },
    width: { variable: '--rfr-switch-width', fallback: '2.25rem', description: 'Width, default' },
    'height-lg': { variable: '--rfr-switch-height-lg', fallback: '1.5rem', description: 'Height, lg' },
    'width-lg': { variable: '--rfr-switch-width-lg', fallback: '2.75rem', description: 'Width, lg' },
  },
}

// To a finger the switch is at least 44px each way: a clear area around its
// middle takes the press, and neither the drawing nor the room it takes changes.
export const switchVariants = cva({
  base: "peer [:where(&)]:relative inline-flex shrink-0 cursor-pointer items-center rounded-[var(--rfr-switch-radius,var(--radius-pill,9999px))] p-[var(--rfr-switch-gap,2px)] transition-colors duration-[var(--rfr-switch-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-switch-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-switch-disabled-opacity,var(--disabled-opacity,0.5))] [@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:left-1/2 [@media(pointer:coarse)]:after:top-1/2 [@media(pointer:coarse)]:after:size-full [@media(pointer:coarse)]:after:min-h-[max(44px,2.75rem)] [@media(pointer:coarse)]:after:min-w-[max(44px,2.75rem)] [@media(pointer:coarse)]:after:-translate-x-1/2 [@media(pointer:coarse)]:after:-translate-y-1/2 [@media(pointer:coarse)]:after:content-['']",
  variants: {
    checked: {
      true: 'bg-[var(--rfr-switch-bg-checked,hsl(var(--primary)))] enabled:hover:bg-[var(--rfr-switch-bg-checked-hover,hsl(var(--primary)/0.9))]',
      false: 'bg-[var(--rfr-switch-bg,hsl(var(--muted-foreground)/0.8))] enabled:hover:bg-[var(--rfr-switch-bg-hover,hsl(var(--muted-foreground)/0.9))]',
    },
    size: {
      sm: 'h-[var(--rfr-switch-height-sm,1rem)] w-[var(--rfr-switch-width-sm,1.75rem)]',
      default: 'h-[var(--rfr-switch-height,1.25rem)] w-[var(--rfr-switch-width,2.25rem)]',
      lg: 'h-[var(--rfr-switch-height-lg,1.5rem)] w-[var(--rfr-switch-width-lg,2.75rem)]',
    },
  },
  defaultVariants: {
    checked: 'false',
    size: 'default',
  },
})

// The thumb goes as far as the track is wider than high: with the same room
// all around it, that is from one end to the other. `--switch-way` turns the
// way it goes round where text runs from right to left.
export const switchThumbVariants = cva({
  base: 'pointer-events-none block shrink-0 rounded-[var(--rfr-switch-radius,var(--radius-pill,9999px))] [box-shadow:var(--rfr-switch-thumb-shadow,var(--shadow-sm))] [--switch-way:1] rtl:[--switch-way:-1] transition duration-[var(--rfr-switch-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    checked: {
      true: 'bg-[var(--rfr-switch-thumb-bg-checked,var(--rfr-switch-thumb-bg,hsl(var(--primary-foreground))))]',
      false: 'translate-x-0 bg-[var(--rfr-switch-thumb-bg,hsl(var(--background)))]',
    },
    size: {
      sm: 'size-[calc(var(--rfr-switch-height-sm,1rem)_-_2_*_var(--rfr-switch-gap,2px))]',
      default: 'size-[calc(var(--rfr-switch-height,1.25rem)_-_2_*_var(--rfr-switch-gap,2px))]',
      lg: 'size-[calc(var(--rfr-switch-height-lg,1.5rem)_-_2_*_var(--rfr-switch-gap,2px))]',
    },
  },
  defaultVariants: {
    checked: 'false',
    size: 'default',
  },
  compoundVariants: [
    { checked: 'true', size: 'sm', class: 'translate-x-[calc((var(--rfr-switch-width-sm,1.75rem)_-_var(--rfr-switch-height-sm,1rem))_*_var(--switch-way))]' },
    { checked: 'true', size: 'default', class: 'translate-x-[calc((var(--rfr-switch-width,2.25rem)_-_var(--rfr-switch-height,1.25rem))_*_var(--switch-way))]' },
    { checked: 'true', size: 'lg', class: 'translate-x-[calc((var(--rfr-switch-width-lg,2.75rem)_-_var(--rfr-switch-height-lg,1.5rem))_*_var(--switch-way))]' },
  ],
})
