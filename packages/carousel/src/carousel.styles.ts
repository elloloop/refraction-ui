import type { TokenContract } from '@refraction-ui/shared'
import type { CarouselIndicatorAlignment } from './slides.js'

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
    ring: { variable: '--rfr-carousel-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a title, a button, a dot and the slides' },
    duration: { variable: '--rfr-carousel-duration', fallback: '200ms', description: 'Time the arrow of a panel takes to turn, and a dot to grow' },
    'arrow-bg': { variable: '--rfr-carousel-arrow-bg', fallback: 'hsl(var(--background))', description: 'Slides: fill of a button at the side' },
    'arrow-bg-hover': { variable: '--rfr-carousel-arrow-bg-hover', fallback: 'hsl(var(--accent))', description: 'Its fill under the pointer' },
    'arrow-fg': { variable: '--rfr-carousel-arrow-fg', fallback: 'hsl(var(--foreground))', description: 'Its arrow' },
    'arrow-fg-hover': { variable: '--rfr-carousel-arrow-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Its arrow under the pointer' },
    'arrow-border': { variable: '--rfr-carousel-arrow-border', fallback: 'hsl(var(--border))', description: 'Its outline' },
    'arrow-border-width': { variable: '--rfr-carousel-arrow-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that outline' },
    'arrow-radius': { variable: '--rfr-carousel-arrow-radius', fallback: '9999px', description: 'Its corners' },
    'arrow-shadow': { variable: '--rfr-carousel-arrow-shadow', fallback: 'var(--shadow-sm)', description: 'Its shadow, while there is a page to go to' },
    'arrow-size': { variable: '--rfr-carousel-arrow-size', fallback: '2.25rem', description: 'Its height and width' },
    'arrow-icon-size': { variable: '--rfr-carousel-arrow-icon-size', fallback: '1.25rem', description: 'Size of its arrow' },
    'arrow-inset': { variable: '--rfr-carousel-arrow-inset', fallback: '0.25rem', description: 'Room between it and the edge' },
    'indicators-bg': { variable: '--rfr-carousel-indicators-bg', fallback: 'hsl(var(--background)/0.8)', description: 'Slides: surface behind the dots' },
    'indicator-bg': { variable: '--rfr-carousel-indicator-bg', fallback: 'hsl(var(--muted-foreground)/0.6)', description: 'A dot' },
    'indicator-bg-hover': { variable: '--rfr-carousel-indicator-bg-hover', fallback: 'hsl(var(--muted-foreground))', description: 'A dot under the pointer' },
    'indicator-bg-active': { variable: '--rfr-carousel-indicator-bg-active', fallback: 'hsl(var(--primary))', description: 'The dot of the page that is shown' },
    'indicator-size': { variable: '--rfr-carousel-indicator-size', fallback: '0.5rem', description: 'Height and width of a dot' },
    'indicator-width-active': { variable: '--rfr-carousel-indicator-width-active', fallback: 'calc(var(--rfr-carousel-indicator-size,0.5rem)*3)', description: 'Width of the dot of the page that is shown' },
    'indicator-radius': { variable: '--rfr-carousel-indicator-radius', fallback: '9999px', description: 'Corners of a dot' },
    'indicator-inset': { variable: '--rfr-carousel-indicator-inset', fallback: '0.5rem', description: 'Room between the dots and the edge' },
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
  'pb-[var(--rfr-carousel-padding-y,1rem)] leading-normal break-words text-[color:var(--rfr-carousel-content-fg,hsl(var(--muted-foreground)))]'

/** The type `slides`: its pages, with the buttons and the dots over them. */
export const carouselSlidesClass = 'relative w-full'

/** The pages side by side. One always fills it, and a swipe goes on to the next one, never farther. */
export const carouselTrackClass = [
  'flex h-full overflow-x-auto overflow-y-hidden overscroll-x-contain snap-x snap-mandatory [scrollbar-width:none] [&::-webkit-scrollbar]:hidden',
  '[&>*]:min-w-0 [&>*]:shrink-0 [&>*]:basis-full [&>*]:snap-start [&>*]:[scroll-snap-stop:always]',
  // Inside the edge: a card around the pages would cut an outer ring off.
  'focus-visible:[outline:2px_solid_var(--rfr-carousel-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
].join(' ')

/** One page. What is in it is as high as the highest one. */
export const carouselSlideClass = 'grid [&>*]:min-w-0'

/** The button to the page before or after. At the first and the last page it stays, faint, so that the focus does too. */
export const carouselArrowClass = [
  'absolute top-1/2 flex size-[var(--rfr-carousel-arrow-size,2.25rem)] -translate-y-1/2 items-center justify-center rounded-[var(--rfr-carousel-arrow-radius,9999px)] [&[hidden]]:hidden',
  'border-solid border-[length:var(--rfr-carousel-arrow-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-carousel-arrow-border,hsl(var(--border)))] bg-[var(--rfr-carousel-arrow-bg,hsl(var(--background)))] text-[color:var(--rfr-carousel-arrow-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-carousel-arrow-shadow,var(--shadow-sm))] transition-colors motion-reduce:transition-none',
  '[&:not([aria-disabled=true]):hover]:bg-[var(--rfr-carousel-arrow-bg-hover,hsl(var(--accent)))] [&:not([aria-disabled=true]):hover]:text-[color:var(--rfr-carousel-arrow-fg-hover,hsl(var(--accent-foreground)))]',
  'aria-disabled:cursor-default aria-disabled:opacity-[var(--disabled-opacity,0.5)] aria-disabled:[box-shadow:none]',
  'focus-visible:[outline:2px_solid_var(--rfr-carousel-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  '[&>svg]:size-[var(--rfr-carousel-arrow-icon-size,1.25rem)] rtl:[&>svg]:rotate-180',
].join(' ')

export const carouselArrowSideClass = {
  previous: 'start-[var(--rfr-carousel-arrow-inset,0.25rem)]',
  next: 'end-[var(--rfr-carousel-arrow-inset,0.25rem)]',
}

/** The arrow of each button, as the path of an outline in a box of 24 by 24. */
export const carouselArrowIconPaths = {
  previous: 'm15 18-6-6 6-6',
  next: 'm9 18 6-6-6-6',
}

/** A layer over the whole carousel, which lets go of every press that is not for a dot. */
export const carouselIndicatorsClass =
  'pointer-events-none absolute inset-0 flex p-[var(--rfr-carousel-indicator-inset,0.5rem)] [&[hidden]]:hidden [&>*]:pointer-events-auto [&>*]:flex [&>*]:flex-wrap [&>*]:justify-center [&>*]:rounded-full [&>*]:bg-[var(--rfr-carousel-indicators-bg,hsl(var(--background)/0.8))]'

export const carouselIndicatorsAlignmentClass: Record<CarouselIndicatorAlignment, string> = {
  'top-start': 'items-start justify-start',
  'top-center': 'items-start justify-center',
  'top-end': 'items-start justify-end',
  'bottom-start': 'items-end justify-start',
  'bottom-center': 'items-end justify-center',
  'bottom-end': 'items-end justify-end',
}

/** The button of one dot, with room for a finger around it. */
export const carouselIndicatorClass = 'group p-2 [outline:none]'

export const carouselDotClass = [
  'block h-[var(--rfr-carousel-indicator-size,0.5rem)] w-[var(--rfr-carousel-indicator-size,0.5rem)] rounded-[var(--rfr-carousel-indicator-radius,9999px)] transition-[width,background-color] duration-[var(--rfr-carousel-duration,200ms)] motion-reduce:transition-none',
  'bg-[var(--rfr-carousel-indicator-bg,hsl(var(--muted-foreground)/0.6))] [:not([aria-current=true]):hover>&]:bg-[var(--rfr-carousel-indicator-bg-hover,hsl(var(--muted-foreground)))]',
  'group-aria-[current=true]:w-[var(--rfr-carousel-indicator-width-active,calc(var(--rfr-carousel-indicator-size,0.5rem)*3))] group-aria-[current=true]:bg-[var(--rfr-carousel-indicator-bg-active,hsl(var(--primary)))]',
  'group-focus-visible:[outline:2px_solid_var(--rfr-carousel-ring,hsl(var(--ring)))] group-focus-visible:[outline-offset:2px]',
].join(' ')
