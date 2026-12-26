import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the accordion reads. A brand sets any of them; each falls back to the theme's tokens. */
export const accordionTokens: TokenContract = {
  name: 'accordion',
  tokens: {
    gap: { variable: '--rfr-accordion-gap', fallback: '0px', description: 'Room between items' },
    border: { variable: '--rfr-accordion-border', fallback: 'hsl(var(--border))', description: 'Line between items' },
    'border-width': { variable: '--rfr-accordion-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    'item-bg': { variable: '--rfr-accordion-item-bg', fallback: 'transparent', description: 'Fill of an item' },
    'item-radius': { variable: '--rfr-accordion-item-radius', fallback: '0px', description: 'Corners of an item' },
    ring: { variable: '--rfr-accordion-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-accordion-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time an item takes to open or close' },
    'disabled-opacity': { variable: '--rfr-accordion-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled heading' },
    'trigger-bg-hover': { variable: '--rfr-accordion-trigger-bg-hover', fallback: 'transparent', description: 'Fill of a heading under the pointer' },
    'trigger-fg': { variable: '--rfr-accordion-trigger-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a heading' },
    'trigger-radius': { variable: '--rfr-accordion-trigger-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a heading, seen on its fill and its focus ring' },
    'trigger-padding-x': { variable: '--rfr-accordion-trigger-padding-x', fallback: '0px', description: 'Room left and right in a heading and its content' },
    'trigger-padding-y': { variable: '--rfr-accordion-trigger-padding-y', fallback: '1rem', description: 'Room above and below in a heading' },
    'trigger-gap': { variable: '--rfr-accordion-trigger-gap', fallback: '0.75rem', description: 'Room between the parts of a heading' },
    'trigger-font-size': { variable: '--rfr-accordion-trigger-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a heading' },
    'trigger-font-weight': { variable: '--rfr-accordion-trigger-font-weight', fallback: '500', description: 'Weight of a heading' },
    'chevron-fg': { variable: '--rfr-accordion-chevron-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'chevron-fg-hover': { variable: '--rfr-accordion-chevron-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Chevron of a heading under the pointer' },
    'chevron-size': { variable: '--rfr-accordion-chevron-size', fallback: '1rem', description: 'Size of the chevron' },
    'content-fg': { variable: '--rfr-accordion-content-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the content' },
    'content-font-size': { variable: '--rfr-accordion-content-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the content' },
    'content-padding-y': { variable: '--rfr-accordion-content-padding-y', fallback: '1rem', description: 'Room below the content' },
  },
}

/** The stack of items. */
export const accordionVariants = cva({
  base: 'flex w-full flex-col gap-[var(--rfr-accordion-gap,0px)]',
})

/** One item: a heading and its content. The last one needs no line below it. */
export const accordionItemVariants = cva({
  base: 'rounded-[var(--rfr-accordion-item-radius,0px)] border-b-[length:var(--rfr-accordion-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-accordion-border,hsl(var(--border)))] bg-[var(--rfr-accordion-item-bg,transparent)] last:border-b-0',
})

/** The button in the heading of an item. `data-state` is `open` or `closed`. */
export const accordionTriggerVariants = cva({
  base: 'group/trigger flex flex-1 cursor-pointer items-center gap-[var(--rfr-accordion-trigger-gap,0.75rem)] rounded-[var(--rfr-accordion-trigger-radius,calc(var(--radius)-2px))] px-[var(--rfr-accordion-trigger-padding-x,0px)] py-[var(--rfr-accordion-trigger-padding-y,1rem)] text-start text-[length:var(--rfr-accordion-trigger-font-size,var(--font-size-sm,0.875rem))] leading-snug text-[color:var(--rfr-accordion-trigger-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-accordion-trigger-font-weight,500)] transition-colors duration-[var(--rfr-accordion-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-accordion-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] enabled:hover:bg-[var(--rfr-accordion-trigger-bg-hover,transparent)] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-accordion-disabled-opacity,var(--disabled-opacity,0.5))]',
})

/** The chevron at the end of a heading. It turns over when the item opens. */
export const accordionChevronClass =
  'ms-auto size-[var(--rfr-accordion-chevron-size,1rem)] shrink-0 text-[color:var(--rfr-accordion-chevron-fg,hsl(var(--muted-foreground)))] transition-[color,rotate] duration-[var(--rfr-accordion-duration,var(--transition-duration,150ms))] motion-reduce:transition-none group-enabled/trigger:group-hover/trigger:text-[color:var(--rfr-accordion-chevron-fg-hover,hsl(var(--foreground)))] group-data-[state=open]/trigger:rotate-180'

/**
 * The content of an item. A closed one is `hidden`; the change of `display`
 * waits until the row has closed. Only an item opened or closed on the page
 * (`data-moved`) moves: one that is open from the start is just there.
 */
export const accordionContentVariants = cva({
  base: '[&:not([hidden])]:grid grid-rows-[1fr] text-[length:var(--rfr-accordion-content-font-size,var(--font-size-sm,0.875rem))] transition-[grid-template-rows,opacity,display] duration-[var(--rfr-accordion-duration,var(--transition-duration,150ms))] [transition-behavior:allow-discrete] motion-reduce:transition-none data-[state=closed]:grid-rows-[0fr] data-[state=closed]:opacity-0 data-[moved=true]:[@starting-style]:grid-rows-[0fr] data-[moved=true]:[@starting-style]:opacity-0',
})

/** Cuts the content while its row is closing. A little wider than the text, so that a focus ring in it fits. */
export const accordionContentClipClass = '-mx-1 min-h-0 overflow-hidden px-1'

/** The text of the content. */
export const accordionContentTextClass =
  'px-[var(--rfr-accordion-trigger-padding-x,0px)] pb-[var(--rfr-accordion-content-padding-y,1rem)] leading-relaxed text-[color:var(--rfr-accordion-content-fg,hsl(var(--muted-foreground)))]'
