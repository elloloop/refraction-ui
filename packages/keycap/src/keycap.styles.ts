import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a keycap reads. A brand sets any of them; each falls back to the theme's tokens. */
export const keycapTokens: TokenContract = {
  name: 'keycap',
  tokens: {
    bg: { variable: '--rfr-keycap-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-keycap-fg', fallback: 'hsl(var(--foreground))', description: 'Legend' },
    border: { variable: '--rfr-keycap-border', fallback: 'hsl(var(--foreground)/0.16)', description: 'Outline and lip' },
    'border-width': { variable: '--rfr-keycap-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    'lip-width': { variable: '--rfr-keycap-lip-width', fallback: 'calc(max(1px,var(--border-width,1px))+1px)', description: 'Height of the lip, the lower edge of a key at rest: thicker than the outline' },
    radius: { variable: '--rfr-keycap-radius', fallback: 'min(var(--radius),0.375rem)', description: 'Corners' },
    shadow: { variable: '--rfr-keycap-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a key at rest' },
    'bg-pressed': { variable: '--rfr-keycap-bg-pressed', fallback: 'hsl(var(--muted))', description: 'Fill, pressed' },
    'bg-highlighted': { variable: '--rfr-keycap-bg-highlighted', fallback: 'hsl(var(--accent))', description: 'Fill, highlighted' },
    'fg-highlighted': { variable: '--rfr-keycap-fg-highlighted', fallback: 'hsl(var(--accent-foreground))', description: 'Legend, highlighted' },
    'border-highlighted': { variable: '--rfr-keycap-border-highlighted', fallback: 'hsl(var(--primary))', description: 'Outline, highlighted' },
    'ring-highlighted': { variable: '--rfr-keycap-ring-highlighted', fallback: '0 0 0 1px hsl(var(--primary)),0 0 0 4px hsl(var(--primary)/0.2)', description: 'Ring around a highlighted key, as box-shadow layers' },
    'side-fg': { variable: '--rfr-keycap-side-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The side word, as in "Right"' },
    'side-font-weight': { variable: '--rfr-keycap-side-font-weight', fallback: '400', description: 'Weight of the side word, as a number' },
    'legend-gap': { variable: '--rfr-keycap-legend-gap', fallback: '0.25em', description: 'Room between the side word, the glyph and the name' },
    'font-family': { variable: '--rfr-keycap-font-family', fallback: 'inherit', description: 'Typeface' },
    'font-weight': { variable: '--rfr-keycap-font-weight', fallback: '500', description: 'Weight of the legend, as a number' },
    'height-sm': { variable: '--rfr-keycap-height-sm', fallback: '1.25rem', description: 'Height and least width, sm' },
    'padding-x-sm': { variable: '--rfr-keycap-padding-x-sm', fallback: '0.25rem', description: 'Room left and right, sm' },
    'font-size-sm': { variable: '--rfr-keycap-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-keycap-height', fallback: '1.5rem', description: 'Height and least width, md' },
    'padding-x': { variable: '--rfr-keycap-padding-x', fallback: '0.375rem', description: 'Room left and right, md' },
    'font-size': { variable: '--rfr-keycap-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, md' },
    'height-lg': { variable: '--rfr-keycap-height-lg', fallback: '2rem', description: 'Height and least width, lg' },
    'padding-x-lg': { variable: '--rfr-keycap-padding-x-lg', fallback: '0.5rem', description: 'Room left and right, lg' },
    'font-size-lg': { variable: '--rfr-keycap-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size, lg' },
    duration: { variable: '--rfr-keycap-duration', fallback: '100ms', description: 'How long a press takes to show' },
  },
}

/**
 * A key as it is printed. The thick bottom border is the key's "lip": pressing
 * flattens it and nudges the cap down, so the held state reads by shape, not
 * only by colour. Highlighting adds a ring (a shape cue) as well as a tint.
 * `align-baseline` keeps the legend on the text baseline inside a sentence.
 */
export const keycapVariants = cva({
  base: [
    'inline-flex items-center justify-center align-baseline whitespace-nowrap select-none',
    'rounded-[var(--rfr-keycap-radius,min(var(--radius),0.375rem))] border-x-[length:var(--rfr-keycap-border-width,max(1px,var(--border-width,1px)))] border-t-[length:var(--rfr-keycap-border-width,max(1px,var(--border-width,1px)))] border-solid',
    '[font-family:var(--rfr-keycap-font-family,inherit)] [font-weight:var(--rfr-keycap-font-weight,500)] leading-none',
    'transition-[transform,background-color,border-color,box-shadow] duration-[var(--rfr-keycap-duration,100ms)] motion-reduce:transition-none',
  ].join(' '),
  variants: {
    size: {
      sm: 'h-[var(--rfr-keycap-height-sm,1.25rem)] min-w-[var(--rfr-keycap-height-sm,1.25rem)] [padding-inline:var(--rfr-keycap-padding-x-sm,0.25rem)] text-[length:var(--rfr-keycap-font-size-sm,var(--font-size-xs,0.75rem))]',
      md: 'h-[var(--rfr-keycap-height,1.5rem)] min-w-[var(--rfr-keycap-height,1.5rem)] [padding-inline:var(--rfr-keycap-padding-x,0.375rem)] text-[length:var(--rfr-keycap-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'h-[var(--rfr-keycap-height-lg,2rem)] min-w-[var(--rfr-keycap-height-lg,2rem)] [padding-inline:var(--rfr-keycap-padding-x-lg,0.5rem)] text-[length:var(--rfr-keycap-font-size-lg,var(--font-size-base,1rem))]',
    },
    pressed: {
      true: 'translate-y-px border-b-[length:var(--rfr-keycap-border-width,max(1px,var(--border-width,1px)))]',
      false: 'border-b-[length:var(--rfr-keycap-lip-width,calc(max(1px,var(--border-width,1px))+1px))]',
    },
    highlighted: {
      true: 'border-[color:var(--rfr-keycap-border-highlighted,hsl(var(--primary)))] [box-shadow:var(--rfr-keycap-ring-highlighted,0_0_0_1px_hsl(var(--primary)),0_0_0_4px_hsl(var(--primary)/0.2))]',
      false: 'border-[color:var(--rfr-keycap-border,hsl(var(--foreground)/0.16))] text-[color:var(--rfr-keycap-fg,hsl(var(--foreground)))]',
    },
  },
  // What both states set is written once for each pair of them: of two classes
  // for the same thing, the later in the style sheet would win, not the later here.
  compoundVariants: [
    { pressed: 'false', highlighted: 'false', class: 'bg-[var(--rfr-keycap-bg,hsl(var(--card)))] [box-shadow:var(--rfr-keycap-shadow,var(--shadow-sm))]' },
    { pressed: 'true', highlighted: 'false', class: 'bg-[var(--rfr-keycap-bg-pressed,hsl(var(--muted)))]' },
    { pressed: 'false', highlighted: 'true', class: 'bg-[var(--rfr-keycap-bg-highlighted,hsl(var(--accent)))] text-[color:var(--rfr-keycap-fg-highlighted,hsl(var(--accent-foreground)))]' },
    { pressed: 'true', highlighted: 'true', class: 'bg-[var(--rfr-keycap-bg-pressed,hsl(var(--muted)))] text-[color:var(--rfr-keycap-fg,hsl(var(--foreground)))]' },
  ],
  defaultVariants: {
    size: 'md',
    pressed: 'false',
    highlighted: 'false',
  },
})

/** Legend row: optional side word, then the glyph / word / icon. */
export const keyLegendClass = 'inline-flex items-center gap-[var(--rfr-keycap-legend-gap,0.25em)]'

/** The side word ("Right") — lighter than the legend, so it reads as a word, not a key. */
export const keyLegendSideClass =
  '[font-weight:var(--rfr-keycap-side-font-weight,400)] text-[color:var(--rfr-keycap-side-fg,hsl(var(--muted-foreground)))]'

/** Wrapper for a custom `icon`, sized to the surrounding text. */
export const keyLegendIconClass = 'inline-flex items-center [&>svg]:size-[1em]'
