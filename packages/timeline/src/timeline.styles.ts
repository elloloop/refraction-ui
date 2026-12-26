import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a timeline reads. A brand sets any of them; each falls back to the theme's tokens. */
export const timelineTokens: TokenContract = {
  name: 'timeline',
  tokens: {
    gap: { variable: '--rfr-timeline-gap', fallback: '1.5rem', description: 'Room between two events, vertical' },
    'item-width': { variable: '--rfr-timeline-item-width', fallback: '7.5rem', description: 'Narrowest an event gets before the timeline scrolls, horizontal' },
    'marker-gap': { variable: '--rfr-timeline-marker-gap', fallback: '0.875rem', description: 'Room between marker and text; 0.625rem, horizontal' },
    'marker-size': { variable: '--rfr-timeline-marker-size', fallback: '0.75rem', description: 'Width and height of a marker' },
    'marker-radius': { variable: '--rfr-timeline-marker-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a marker' },
    'marker-border-width': { variable: '--rfr-timeline-marker-border-width', fallback: 'max(2px,var(--border-width,1px))', description: 'Outline width of a marker' },
    'marker-bg': { variable: '--rfr-timeline-marker-bg', fallback: 'transparent', description: 'Fill of a marker without a status' },
    'marker-border': { variable: '--rfr-timeline-marker-border', fallback: 'hsl(var(--muted-foreground)/0.6)', description: 'Outline of a marker without a status' },
    'marker-bg-done': { variable: '--rfr-timeline-marker-bg-done', fallback: 'hsl(var(--primary))', description: 'Fill of a marker, done' },
    'marker-border-done': { variable: '--rfr-timeline-marker-border-done', fallback: 'hsl(var(--primary))', description: 'Outline of a marker, done' },
    'marker-bg-current': { variable: '--rfr-timeline-marker-bg-current', fallback: 'transparent', description: 'Fill of a marker, current' },
    'marker-border-current': { variable: '--rfr-timeline-marker-border-current', fallback: 'hsl(var(--primary))', description: 'Outline of a marker, current' },
    'marker-shadow-current': { variable: '--rfr-timeline-marker-shadow-current', fallback: '0 0 0 3px hsl(var(--primary)/0.2)', description: 'Halo around the marker, current' },
    'marker-bg-upcoming': { variable: '--rfr-timeline-marker-bg-upcoming', fallback: 'hsl(var(--muted))', description: 'Fill of a marker, upcoming' },
    'marker-border-upcoming': { variable: '--rfr-timeline-marker-border-upcoming', fallback: 'hsl(var(--muted-foreground)/0.35)', description: 'Outline of a marker, upcoming' },
    'connector-width': { variable: '--rfr-timeline-connector-width', fallback: '2px', description: 'Thickness of the line between two markers' },
    'connector-gap': { variable: '--rfr-timeline-connector-gap', fallback: '0.375rem', description: 'Room between the line and a marker' },
    'connector-bg': { variable: '--rfr-timeline-connector-bg', fallback: 'hsl(var(--border))', description: 'Line to the next event' },
    'connector-bg-done': { variable: '--rfr-timeline-connector-bg-done', fallback: 'hsl(var(--primary))', description: 'Line from an event that is done to the next' },
    'time-fg': { variable: '--rfr-timeline-time-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the time' },
    'time-font-size': { variable: '--rfr-timeline-time-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time' },
    'title-fg': { variable: '--rfr-timeline-title-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a title' },
    'title-font-size': { variable: '--rfr-timeline-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a title' },
    'title-font-weight': { variable: '--rfr-timeline-title-font-weight', fallback: '500', description: 'Weight of a title, as a number' },
    'description-fg': { variable: '--rfr-timeline-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of a description' },
    'description-font-size': { variable: '--rfr-timeline-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a description' },
  },
}

/**
 * Outer rail / list container.
 *
 * Vertical: a single column; horizontal: a row so items sit side-by-side.
 */
export const timelineVariants = cva({
  base: 'relative',
  variants: {
    orientation: {
      vertical: 'flex flex-col',
      horizontal: 'flex flex-row items-start overflow-x-auto',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
  },
})

/**
 * A single event row / column.
 *
 * In vertical mode items stack with a left gutter for the marker + connector.
 * In horizontal mode each item takes equal width and the connector runs above.
 */
export const timelineItemVariants = cva({
  base: 'relative flex',
  variants: {
    orientation: {
      vertical: 'flex-row gap-[var(--rfr-timeline-marker-gap,0.875rem)] pb-[var(--rfr-timeline-gap,1.5rem)] last:pb-0',
      horizontal: 'min-w-[var(--rfr-timeline-item-width,7.5rem)] flex-1 flex-col items-center gap-[var(--rfr-timeline-marker-gap,0.625rem)] px-2 text-center',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
  },
})

/**
 * The marker / dot that represents the event on the rail.
 *
 * Status variants map directly to semantic token colours so theming is
 * handled at the design-token level, not inline.
 */
export const timelineMarkerVariants = cva({
  base: 'size-[var(--rfr-timeline-marker-size,0.75rem)] shrink-0 rounded-[var(--rfr-timeline-marker-radius,var(--radius-pill,9999px))] border-[length:var(--rfr-timeline-marker-border-width,max(2px,var(--border-width,1px)))] border-solid transition-colors motion-reduce:transition-none',
  variants: {
    status: {
      done: 'border-[color:var(--rfr-timeline-marker-border-done,hsl(var(--primary)))] bg-[var(--rfr-timeline-marker-bg-done,hsl(var(--primary)))]',
      current: 'border-[color:var(--rfr-timeline-marker-border-current,hsl(var(--primary)))] bg-[var(--rfr-timeline-marker-bg-current,transparent)] [box-shadow:var(--rfr-timeline-marker-shadow-current,0_0_0_3px_hsl(var(--primary)/0.2))]',
      upcoming: 'border-[color:var(--rfr-timeline-marker-border-upcoming,hsl(var(--muted-foreground)/0.35))] bg-[var(--rfr-timeline-marker-bg-upcoming,hsl(var(--muted)))]',
      default: 'border-[color:var(--rfr-timeline-marker-border,hsl(var(--muted-foreground)/0.6))] bg-[var(--rfr-timeline-marker-bg,transparent)]',
    },
  },
  defaultVariants: {
    status: 'default',
  },
})

/**
 * The connector line drawn between adjacent markers, from just after this one
 * to just before the next. It is placed in the item, not in the gutter, so that
 * it also runs through the room between two events.
 *
 * The last item hides its connector so the rail terminates cleanly.
 */
export const timelineConnectorVariants = cva({
  base: 'absolute rounded-full',
  variants: {
    orientation: {
      vertical: 'bottom-[calc(var(--rfr-timeline-connector-gap,0.375rem)_-_max(0px,(1.25rem_-_var(--rfr-timeline-marker-size,0.75rem))/2))] start-[calc((var(--rfr-timeline-marker-size,0.75rem)_-_var(--rfr-timeline-connector-width,2px))/2)] top-[calc(max(0px,(1.25rem_-_var(--rfr-timeline-marker-size,0.75rem))/2)_+_var(--rfr-timeline-marker-size,0.75rem)_+_var(--rfr-timeline-connector-gap,0.375rem))] w-[var(--rfr-timeline-connector-width,2px)]',
      horizontal: 'start-[calc(50%_+_var(--rfr-timeline-marker-size,0.75rem)/2_+_var(--rfr-timeline-connector-gap,0.375rem))] top-[calc(max(0px,(1.25rem_-_var(--rfr-timeline-marker-size,0.75rem))/2)_+_(var(--rfr-timeline-marker-size,0.75rem)_-_var(--rfr-timeline-connector-width,2px))/2)] h-[var(--rfr-timeline-connector-width,2px)] w-[calc(100%_-_var(--rfr-timeline-marker-size,0.75rem)_-_2*var(--rfr-timeline-connector-gap,0.375rem))]',
    },
    status: {
      done: 'bg-[var(--rfr-timeline-connector-bg-done,hsl(var(--primary)))]',
      current: 'bg-[var(--rfr-timeline-connector-bg,hsl(var(--border)))]',
      upcoming: 'bg-[var(--rfr-timeline-connector-bg,hsl(var(--border)))]',
      default: 'bg-[var(--rfr-timeline-connector-bg,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    orientation: 'vertical',
    status: 'default',
  },
})

/**
 * Wrapper that holds the marker. A marker sits level with the middle of the
 * first line of text beside it, which is 1.25rem high; a larger marker starts at
 * the top.
 */
export const timelineGutterClass =
  'flex shrink-0 flex-col items-center pt-[max(0px,calc((1.25rem_-_var(--rfr-timeline-marker-size,0.75rem))/2))]'

/** Time / date label rendered near the marker. */
export const timelineTimeClass =
  'text-[length:var(--rfr-timeline-time-font-size,var(--font-size-xs,0.75rem))] leading-5 tabular-nums text-[color:var(--rfr-timeline-time-fg,hsl(var(--muted-foreground)))]'

/** Primary event title. */
export const timelineTitleClass =
  'text-[length:var(--rfr-timeline-title-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-timeline-title-font-weight,500)] text-[color:var(--rfr-timeline-title-fg,hsl(var(--foreground)))]'

/** Secondary description text. */
export const timelineDescriptionClass =
  'mt-0.5 text-[length:var(--rfr-timeline-description-font-size,var(--font-size-xs,0.75rem))] leading-normal text-[color:var(--rfr-timeline-description-fg,hsl(var(--muted-foreground)))]'

/** Content block (title + description) next to or below the marker. */
export const timelineContentClass = 'flex min-w-0 max-w-full flex-col break-words'
