import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a segmented control reads. A brand sets any of them; each falls back to the theme's tokens. */
export const segmentedControlTokens: TokenContract = {
  name: 'segmented-control',
  tokens: {
    bg: { variable: '--rfr-segmented-control-bg', fallback: 'hsl(var(--muted))', description: 'Track' },
    radius: { variable: '--rfr-segmented-control-radius', fallback: 'var(--radius)', description: 'Corners of the track' },
    'padding-x': { variable: '--rfr-segmented-control-padding-x', fallback: '0.25rem', description: 'Room left and right inside the track' },
    'padding-y': { variable: '--rfr-segmented-control-padding-y', fallback: '0.25rem', description: 'Room above and below inside the track' },
    gap: { variable: '--rfr-segmented-control-gap', fallback: '0.25rem', description: 'Room between segments' },
    'item-radius': { variable: '--rfr-segmented-control-item-radius', fallback: 'max(calc(var(--rfr-segmented-control-radius,var(--radius)) - 0.25rem),calc(var(--rfr-segmented-control-radius,var(--radius)) / 2))', description: "Corners of a segment. They share a centre with the track's, and stay at least half as round" },
    'item-gap': { variable: '--rfr-segmented-control-item-gap', fallback: '0.375rem', description: 'Room between icon and text' },
    'item-fg': { variable: '--rfr-segmented-control-item-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text and icon of a segment' },
    'item-fg-hover': { variable: '--rfr-segmented-control-item-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Text and icon of a segment under the pointer' },
    'item-bg-hover': { variable: '--rfr-segmented-control-item-bg-hover', fallback: 'var(--segmented-control-hovered,hsl(var(--background)/0.5))', description: 'Fill of a segment under the pointer. Left out, half as light as the chosen one' },
    'item-bg-checked': { variable: '--rfr-segmented-control-item-bg-checked', fallback: 'var(--segmented-control-raised,hsl(var(--background)))', description: 'Fill of the chosen segment. Left out, the page in light mode and a lighter track in dark mode, so that it stands out in both' },
    'item-fg-checked': { variable: '--rfr-segmented-control-item-fg-checked', fallback: 'hsl(var(--foreground))', description: 'Text and icon of the chosen segment' },
    'item-border-checked': { variable: '--rfr-segmented-control-item-border-checked', fallback: 'hsl(var(--border))', description: 'Outline of the chosen segment' },
    'item-border-width': { variable: '--rfr-segmented-control-item-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width of a segment' },
    'item-shadow-checked': { variable: '--rfr-segmented-control-item-shadow-checked', fallback: 'var(--shadow-sm)', description: 'Shadow of the chosen segment' },
    'item-font-weight': { variable: '--rfr-segmented-control-item-font-weight', fallback: '500', description: 'Weight of the text' },
    'item-height-sm': { variable: '--rfr-segmented-control-item-height-sm', fallback: '1.5rem', description: 'Height of a segment, sm' },
    'item-padding-x-sm': { variable: '--rfr-segmented-control-item-padding-x-sm', fallback: '0.625rem', description: 'Room left and right in a segment, sm' },
    'item-font-size-sm': { variable: '--rfr-segmented-control-item-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    'item-icon-size-sm': { variable: '--rfr-segmented-control-item-icon-size-sm', fallback: '0.875rem', description: 'Size of an icon that has none of its own, sm' },
    'item-height': { variable: '--rfr-segmented-control-item-height', fallback: '2rem', description: 'Height of a segment, md' },
    'item-padding-x': { variable: '--rfr-segmented-control-item-padding-x', fallback: '0.75rem', description: 'Room left and right in a segment, md' },
    'item-font-size': { variable: '--rfr-segmented-control-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, md' },
    'item-icon-size': { variable: '--rfr-segmented-control-item-icon-size', fallback: '1rem', description: 'Size of an icon that has none of its own, md' },
    ring: { variable: '--rfr-segmented-control-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-segmented-control-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'disabled-opacity': { variable: '--rfr-segmented-control-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled segment' },
  },
}

/** The track that holds the segments (`role="radiogroup"`). It scrolls where they do not fit. */
export const segmentedControlVariants = cva({
  base: 'inline-flex max-w-full items-center gap-[var(--rfr-segmented-control-gap,0.25rem)] overflow-x-auto rounded-[var(--rfr-segmented-control-radius,var(--radius))] bg-[var(--rfr-segmented-control-bg,hsl(var(--muted)))] px-[var(--rfr-segmented-control-padding-x,0.25rem)] py-[var(--rfr-segmented-control-padding-y,0.25rem)] [scrollbar-width:none]',
  variants: {
    size: {
      sm: '',
      md: '',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/**
 * What a segment is filled with in dark mode, chosen and under the pointer. The
 * page is darker than the track there, and a segment in its colour looks pressed
 * in, so it is the track with some white in it.
 */
const raisedInDark =
  '[:is(.dark,[data-theme=dark])_&]:[--segmented-control-raised:color-mix(in_srgb,var(--rfr-segmented-control-bg,hsl(var(--muted))),white_14%)] [:is(.dark,[data-theme=dark])_&]:[--segmented-control-hovered:color-mix(in_srgb,white_7%,transparent)]'
/**
 * A single segment (`role="radio"`). The `state` variant carries the
 * active vs inactive visual treatment so adapters never inline these classes.
 */
export const segmentedControlItemVariants = cva({
  base: `${raisedInDark} inline-flex shrink-0 grow items-center justify-center gap-[var(--rfr-segmented-control-item-gap,0.375rem)] whitespace-nowrap rounded-[var(--rfr-segmented-control-item-radius,max(calc(var(--rfr-segmented-control-radius,var(--radius))_-_0.25rem),calc(var(--rfr-segmented-control-radius,var(--radius))_/_2)))] border-[length:var(--rfr-segmented-control-item-border-width,var(--border-width,1px))] border-solid [font-weight:var(--rfr-segmented-control-item-font-weight,500)] transition-colors duration-[var(--rfr-segmented-control-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-segmented-control-ring,hsl(var(--ring)))] focus-visible:[outline-offset:0px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-segmented-control-disabled-opacity,var(--disabled-opacity,0.5))] [&_svg]:pointer-events-none [&_svg]:shrink-0`,
  variants: {
    size: {
      sm: 'h-[var(--rfr-segmented-control-item-height-sm,1.5rem)] px-[var(--rfr-segmented-control-item-padding-x-sm,0.625rem)] text-[length:var(--rfr-segmented-control-item-font-size-sm,var(--font-size-xs,0.75rem))] [:where(&_svg:not([width]))]:size-[var(--rfr-segmented-control-item-icon-size-sm,0.875rem)]',
      md: 'h-[var(--rfr-segmented-control-item-height,2rem)] px-[var(--rfr-segmented-control-item-padding-x,0.75rem)] text-[length:var(--rfr-segmented-control-item-font-size,var(--font-size-sm,0.875rem))] [:where(&_svg:not([width]))]:size-[var(--rfr-segmented-control-item-icon-size,1rem)]',
    },
    state: {
      checked: 'border-[color:var(--rfr-segmented-control-item-border-checked,hsl(var(--border)))] bg-[var(--rfr-segmented-control-item-bg-checked,var(--segmented-control-raised,hsl(var(--background))))] text-[color:var(--rfr-segmented-control-item-fg-checked,hsl(var(--foreground)))] [box-shadow:var(--rfr-segmented-control-item-shadow-checked,var(--shadow-sm))]',
      unchecked: 'border-transparent text-[color:var(--rfr-segmented-control-item-fg,hsl(var(--muted-foreground)))] enabled:hover:bg-[var(--rfr-segmented-control-item-bg-hover,var(--segmented-control-hovered,hsl(var(--background)/0.5)))] enabled:hover:text-[color:var(--rfr-segmented-control-item-fg-hover,hsl(var(--foreground)))]',
    },
  },
  defaultVariants: {
    size: 'md',
    state: 'unchecked',
  },
})
