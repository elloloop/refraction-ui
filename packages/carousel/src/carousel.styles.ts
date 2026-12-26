import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a carousel reads. */
export const carouselTokens: TokenContract = {
  name: 'carousel',
  tokens: {
    border: { variable: '--rfr-carousel-border', fallback: 'hsl(var(--border))', description: 'Line between two panels' },
    'border-width': { variable: '--rfr-carousel-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Its width' },
    'padding-y': { variable: '--rfr-carousel-padding-y', fallback: '1rem', description: 'Room above and below a title, and below an open panel' },
    gap: { variable: '--rfr-carousel-gap', fallback: '1rem', description: 'Room between a title and its arrow' },
    fg: { variable: '--rfr-carousel-fg', fallback: 'inherit', description: 'Title' },
    'fg-hover': { variable: '--rfr-carousel-fg-hover', fallback: 'inherit', description: 'Title under the pointer' },
    'font-size': { variable: '--rfr-carousel-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of titles and panels' },
    'font-weight': { variable: '--rfr-carousel-font-weight', fallback: '500', description: 'Weight of a title' },
    'content-fg': { variable: '--rfr-carousel-content-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of a panel' },
    'icon-fg': { variable: '--rfr-carousel-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Arrow' },
    'icon-size': { variable: '--rfr-carousel-icon-size', fallback: '1rem', description: 'Size of the arrow' },
    ring: { variable: '--rfr-carousel-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a title' },
    duration: { variable: '--rfr-carousel-duration', fallback: '200ms', description: 'Time the arrow takes to turn' },
  },
}

export const carouselClass = 'flex flex-col w-full'

/** One title with its panel. The last one needs no line: nothing follows it. */
export const carouselItemClass =
  'border-solid border-0 border-b-[length:var(--rfr-carousel-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-carousel-border,hsl(var(--border)))] last:border-b-0'

export const carouselHeadingClass = 'flex m-0 p-0'

/** The title, a button as wide as the panel. */
export const carouselTriggerClass = [
  'group flex flex-1 min-w-0 items-start justify-between gap-[var(--rfr-carousel-gap,1rem)] py-[var(--rfr-carousel-padding-y,1rem)] text-start text-[length:var(--rfr-carousel-font-size,var(--font-size-sm,0.875rem))] leading-normal [font-weight:var(--rfr-carousel-font-weight,500)]',
  // An open title moves closer to its text than to the title above it.
  'data-[state=open]:pb-[calc(var(--rfr-carousel-padding-y,1rem)/2)]',
  'rounded-sm text-[color:var(--rfr-carousel-fg,inherit)] underline-offset-4 hover:underline hover:text-[color:var(--rfr-carousel-fg-hover,inherit)]',
  // Inside the edge: a card around the panels would cut an outer ring off.
  'focus-visible:[outline:2px_solid_var(--rfr-carousel-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
  'disabled:pointer-events-none disabled:opacity-[var(--disabled-opacity,0.5)]',
].join(' ')

/** The arrow, as high as one line of the title so that both share a middle. */
export const carouselIconClass =
  'h-[1lh] w-[var(--rfr-carousel-icon-size,1rem)] shrink-0 text-[color:var(--rfr-carousel-icon-fg,hsl(var(--muted-foreground)))] transition-transform duration-[var(--rfr-carousel-duration,200ms)] motion-reduce:transition-none group-data-[state=open]:rotate-180'

export const carouselContentClass =
  'overflow-hidden text-[length:var(--rfr-carousel-font-size,var(--font-size-sm,0.875rem))]'

export const carouselContentInnerClass =
  'pb-[var(--rfr-carousel-padding-y,1rem)] leading-relaxed break-words text-[color:var(--rfr-carousel-content-fg,hsl(var(--muted-foreground)))]'
