import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a swatch picker reads. A brand sets any of them; each falls back to the theme's tokens. */
export const swatchPickerTokens: TokenContract = {
  name: 'swatch-picker',
  tokens: {
    size: { variable: '--rfr-swatch-picker-size', fallback: '1.75rem', description: 'Width and height of a swatch' },
    radius: { variable: '--rfr-swatch-picker-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a swatch' },
    gap: { variable: '--rfr-swatch-picker-gap', fallback: '0.75rem', description: 'Room between swatches' },
    border: { variable: '--rfr-swatch-picker-border', fallback: 'hsl(var(--foreground)/0.12)', description: 'Line inside the edge of a swatch, which shows one in the colour of the page' },
    'border-hover': { variable: '--rfr-swatch-picker-border-hover', fallback: 'hsl(var(--muted-foreground)/0.6)', description: 'Ring around a swatch under the pointer' },
    'border-checked': { variable: '--rfr-swatch-picker-border-checked', fallback: 'hsl(var(--foreground))', description: 'Ring around the chosen swatch' },
    fg: { variable: '--rfr-swatch-picker-fg', fallback: 'hsl(var(--background))', description: 'Tick' },
    'fg-edge': { variable: '--rfr-swatch-picker-fg-edge', fallback: 'hsl(var(--foreground)/0.7)', description: 'Edge of the tick, which shows it on a swatch of its own colour' },
    'ring-width': { variable: '--rfr-swatch-picker-ring-width', fallback: '2px', description: 'Width of the ring around the chosen swatch' },
    'ring-gap': { variable: '--rfr-swatch-picker-ring-gap', fallback: '2px', description: 'Room between a swatch and its ring' },
    ring: { variable: '--rfr-swatch-picker-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-swatch-picker-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a ring takes to appear' },
    'disabled-opacity': { variable: '--rfr-swatch-picker-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

/** The row of swatches. */
export const swatchPickerVariants = cva({
  base: 'flex flex-wrap [:where(&)]:gap-[var(--rfr-swatch-picker-gap,0.75rem)]',
})

/**
 * A swatch with its radio. On a touch screen it takes the finger half way to the
 * next swatch, so that no press between two is lost.
 */
export const swatchOptionClass =
  'relative cursor-pointer has-disabled:cursor-not-allowed [@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:-inset-[calc(var(--rfr-swatch-picker-gap,0.75rem)/2)]'

/**
 * One round swatch. The radio before it is hidden, so the swatch shows its
 * choice, as a ring, and its focus, as a second ring around that one.
 */
export const swatchVariants = cva({
  base: 'relative flex size-[var(--rfr-swatch-picker-size,1.75rem)] items-center justify-center rounded-[var(--rfr-swatch-picker-radius,var(--radius-pill,9999px))] [box-shadow:inset_0_0_0_1px_var(--rfr-swatch-picker-border,hsl(var(--foreground)/0.12))] [outline-offset:var(--rfr-swatch-picker-ring-gap,2px)] transition-[outline-color,box-shadow] duration-[var(--rfr-swatch-picker-duration,var(--transition-duration,150ms))] motion-reduce:transition-none peer-focus-visible:after:pointer-events-none peer-focus-visible:after:absolute peer-focus-visible:after:-inset-[calc(var(--rfr-swatch-picker-ring-gap,2px)_+_var(--rfr-swatch-picker-ring-width,2px)_+_2px)] peer-focus-visible:after:rounded-[calc(var(--rfr-swatch-picker-radius,var(--radius-pill,9999px))_+_0.375rem)] peer-focus-visible:after:content-[\'\'] peer-focus-visible:after:[outline:2px_solid_var(--rfr-swatch-picker-ring,hsl(var(--ring)))] peer-disabled:opacity-[var(--rfr-swatch-picker-disabled-opacity,var(--disabled-opacity,0.5))]',
  variants: {
    chosen: {
      true: '[outline:var(--rfr-swatch-picker-ring-width,2px)_solid_var(--rfr-swatch-picker-border-checked,hsl(var(--foreground)))]',
      false: '[outline:var(--rfr-swatch-picker-ring-width,2px)_solid_transparent] peer-enabled:hover:[outline-color:var(--rfr-swatch-picker-border-hover,hsl(var(--muted-foreground)/0.6))]',
    },
  },
  defaultVariants: {
    chosen: 'false',
  },
})

/** The tick on the chosen swatch, half as wide as the swatch. */
export const swatchTickClass = 'size-1/2'

/** The edge around the tick, drawn under it: a swatch can have any colour, the tick's too. */
export const swatchTickEdgeClass = '[stroke:var(--rfr-swatch-picker-fg-edge,hsl(var(--foreground)/0.7))]'

/** The tick itself. */
export const swatchTickMarkClass = '[stroke:var(--rfr-swatch-picker-fg,hsl(var(--background)))]'

/** How long the pointer rests on a swatch before its name shows, in milliseconds. */
export const swatchNameDelayMs = 500

/** The room a name keeps to the edge of the window, in pixels. */
export const swatchNameMargin = 8

/** Where the name of a swatch stands: above its middle, clear of it, or below where there is no room. */
export const swatchNameClass = 'pointer-events-none absolute left-1/2 z-50 flex w-0 justify-center'
export const swatchNameSideClass = { above: 'bottom-full pb-1.5', below: 'top-full pt-1.5' } as const

/** The name itself, with the look of the library's tooltip, which a brand sets once for both. */
export const swatchNameBubbleClass =
  'w-max max-w-[min(var(--rfr-tooltip-width,20rem),calc(100vw_-_1rem))] shrink-0 break-words rounded-[var(--rfr-tooltip-radius,min(0.5rem,calc(var(--radius)_-_2px)))] border-[length:var(--rfr-tooltip-border-width,0px)] border-solid border-[color:var(--rfr-tooltip-border,transparent)] bg-[var(--rfr-tooltip-bg,hsl(var(--primary)))] px-[var(--rfr-tooltip-padding-x,0.625rem)] py-[var(--rfr-tooltip-padding-y,0.375rem)] text-[length:var(--rfr-tooltip-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-tooltip-font-weight,500)] text-[color:var(--rfr-tooltip-fg,hsl(var(--primary-foreground)))] [box-shadow:var(--rfr-tooltip-shadow,var(--shadow-md))] motion-safe:animate-fade-in-scale motion-safe:[animation-duration:var(--rfr-tooltip-duration,var(--transition-duration,150ms))]!'
