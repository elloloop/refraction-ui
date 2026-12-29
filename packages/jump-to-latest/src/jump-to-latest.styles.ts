import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the pill reads. Its fill and text follow Button until a brand sets them here. */
export const jumpToLatestTokens: TokenContract = {
  name: 'jump-to-latest',
  tokens: {
    bg: { variable: '--rfr-jump-to-latest-bg', fallback: 'var(--rfr-button-bg,hsl(var(--primary)))', description: 'Fill' },
    fg: { variable: '--rfr-jump-to-latest-fg', fallback: 'var(--rfr-button-fg,hsl(var(--primary-foreground)))', description: 'Text and arrow' },
    'bg-hover': { variable: '--rfr-jump-to-latest-bg-hover', fallback: 'color-mix(in srgb,var(--rfr-jump-to-latest-bg,var(--rfr-button-bg,hsl(var(--primary)))) 90%,hsl(var(--background)))', description: 'Fill under the pointer; never see-through, messages run under it' },
    'bg-active': { variable: '--rfr-jump-to-latest-bg-active', fallback: 'color-mix(in srgb,var(--rfr-jump-to-latest-bg,var(--rfr-button-bg,hsl(var(--primary)))) 80%,hsl(var(--foreground)))', description: 'Fill while pressed' },
    border: { variable: '--rfr-jump-to-latest-border', fallback: 'transparent', description: 'Outline' },
    'border-width': { variable: '--rfr-jump-to-latest-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-jump-to-latest-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners' },
    shadow: { variable: '--rfr-jump-to-latest-shadow', fallback: 'var(--shadow-md)', description: 'Shadow' },
    height: { variable: '--rfr-jump-to-latest-height', fallback: '2.75rem', description: 'Least height' },
    'padding-start': { variable: '--rfr-jump-to-latest-padding-start', fallback: '0.875rem', description: 'Room before the arrow; a little less than after the text, so both look the same' },
    'padding-end': { variable: '--rfr-jump-to-latest-padding-end', fallback: '1rem', description: 'Room after the text' },
    gap: { variable: '--rfr-jump-to-latest-gap', fallback: '0.375rem', description: 'Room between the arrow and the text' },
    'icon-size': { variable: '--rfr-jump-to-latest-icon-size', fallback: '1rem', description: 'Size of the arrow' },
    'font-size': { variable: '--rfr-jump-to-latest-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-jump-to-latest-font-weight', fallback: 'var(--rfr-button-font-weight,500)', description: 'Text weight' },
    ring: { variable: '--rfr-jump-to-latest-ring', fallback: 'var(--rfr-button-ring,hsl(var(--ring)))', description: 'Focus ring' },
    duration: { variable: '--rfr-jump-to-latest-duration', fallback: '200ms', description: 'Time it takes to appear and to change colour' },
  },
}

/**
 * The pill. It stays mounted while hidden so it can fade and slide out;
 * `pointer-events-none` stops a hidden pill from catching clicks meant for
 * the list beneath it. The least height keeps the target 44 px tall.
 * Under reduced motion the pill appears and disappears without animating.
 */
export const jumpToLatestVariants = cva({
  base: [
    'inline-flex max-w-full min-h-[var(--rfr-jump-to-latest-height,2.75rem)] cursor-pointer select-none items-center justify-center gap-[var(--rfr-jump-to-latest-gap,0.375rem)] rounded-[var(--rfr-jump-to-latest-radius,var(--radius-pill,9999px))]',
    'ps-[var(--rfr-jump-to-latest-padding-start,0.875rem)] pe-[var(--rfr-jump-to-latest-padding-end,1rem)]',
    'text-[length:var(--rfr-jump-to-latest-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-jump-to-latest-font-weight,var(--rfr-button-font-weight,500))] tabular-nums whitespace-nowrap',
    'border-solid border-[length:var(--rfr-jump-to-latest-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-jump-to-latest-border,transparent)] [box-shadow:var(--rfr-jump-to-latest-shadow,var(--shadow-md))]',
    'bg-[var(--rfr-jump-to-latest-bg,var(--rfr-button-bg,hsl(var(--primary))))] text-[color:var(--rfr-jump-to-latest-fg,var(--rfr-button-fg,hsl(var(--primary-foreground))))]',
    'hover:bg-[var(--rfr-jump-to-latest-bg-hover,color-mix(in_srgb,var(--rfr-jump-to-latest-bg,var(--rfr-button-bg,hsl(var(--primary))))_90%,hsl(var(--background))))]',
    'active:bg-[var(--rfr-jump-to-latest-bg-active,color-mix(in_srgb,var(--rfr-jump-to-latest-bg,var(--rfr-button-bg,hsl(var(--primary))))_80%,hsl(var(--foreground))))]',
    'transition-[opacity,transform,background-color] duration-[var(--rfr-jump-to-latest-duration,200ms)] ease-out motion-reduce:transition-none',
    'focus-visible:[outline:2px_solid_var(--rfr-jump-to-latest-ring,var(--rfr-button-ring,hsl(var(--ring))))] focus-visible:[outline-offset:2px]',
  ].join(' '),
  variants: {
    visible: {
      true: 'translate-y-0 opacity-100',
      false: 'pointer-events-none translate-y-2 opacity-0 motion-reduce:translate-y-0',
    },
  },
  defaultVariants: {
    visible: 'false',
  },
})

/** The words in the pill: one line, cut where the room ends. */
export const jumpToLatestLabelClass = 'min-w-0 truncate'

/** The decorative down arrow inside the pill. */
export const jumpToLatestIconClass = 'size-[var(--rfr-jump-to-latest-icon-size,1rem)] shrink-0'

/** Visually hidden status region; it must stay rendered even while the pill is hidden. */
export const jumpToLatestLiveRegionClass = 'sr-only'
