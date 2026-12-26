import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a marquee strip reads. */
export const marqueeStripTokens: TokenContract = {
  name: 'marquee-strip',
  tokens: {
    bg: { variable: '--rfr-marquee-strip-bg', fallback: 'hsl(var(--muted)/0.4)', description: 'Band' },
    border: { variable: '--rfr-marquee-strip-border', fallback: 'hsl(var(--border))', description: 'Lines above and below the band' },
    'border-width': { variable: '--rfr-marquee-strip-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Their width' },
    'padding-x': { variable: '--rfr-marquee-strip-padding-x', fallback: '1rem', description: 'Room at the two ends' },
    'padding-y': { variable: '--rfr-marquee-strip-padding-y', fallback: '0.75rem', description: 'Room above and below' },
    gap: { variable: '--rfr-marquee-strip-gap', fallback: '1.5rem', description: 'Room between two items' },
    fg: { variable: '--rfr-marquee-strip-fg', fallback: 'hsl(var(--foreground))', description: 'Item' },
    'font-size': { variable: '--rfr-marquee-strip-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of an item' },
    'font-weight': { variable: '--rfr-marquee-strip-font-weight', fallback: '500', description: 'Weight of an item' },
    'label-fg': { variable: '--rfr-marquee-strip-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Label' },
    'label-font-size': { variable: '--rfr-marquee-strip-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-marquee-strip-label-font-weight', fallback: '600', description: 'Weight of the label' },
    fade: { variable: '--rfr-marquee-strip-fade', fallback: '2rem', description: 'How far in from an end a moving item fades' },
    duration: { variable: '--rfr-marquee-strip-duration', fallback: '30s', description: 'Time the items take to come round once' },
  },
}

/** Container — a band as wide as the page, with a line above and one below. */
export const marqueeStripVariants = cva({
  base: 'w-full py-[var(--rfr-marquee-strip-padding-y,0.75rem)] bg-[var(--rfr-marquee-strip-bg,hsl(var(--muted)/0.4))] border-solid border-x-0 border-y-[length:var(--rfr-marquee-strip-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-marquee-strip-border,hsl(var(--border)))]',
  variants: {
    scroll: {
      true: '',
      false: '',
    },
  },
  defaultVariants: {
    scroll: 'false',
  },
})

/**
 * Inner wrapper for static (non-scroll) mode.
 *
 * Items wrap, so they never overflow a narrow screen.
 */
export const marqueeStripInnerClass =
  'flex flex-wrap items-baseline gap-x-[var(--rfr-marquee-strip-gap,1.5rem)] gap-y-2 px-[var(--rfr-marquee-strip-padding-x,1rem)]'

/**
 * Outer clip for scroll mode. Items fade in at one end and out at the other,
 * and stop while the pointer or the focus is on them.
 */
export const marqueeStripScrollOuterClass =
  'group/marquee motion-safe:overflow-hidden motion-safe:[mask-image:linear-gradient(to_right,transparent,black_var(--rfr-marquee-strip-fade,2rem),black_calc(100%-var(--rfr-marquee-strip-fade,2rem)),transparent)]'

/**
 * Moving track for scroll mode: two groups of the same items, one after the
 * other, each at least as wide as the strip. It moves by one of them, half its
 * width, so the end of a round looks like its start. The motion is in
 * {@link marqueeStripStyles}.
 */
export const marqueeStripScrollTrackClass =
  'motion-safe:flex motion-safe:w-max motion-safe:min-w-[200%] motion-safe:animate-[rfr-marquee_var(--rfr-marquee-strip-duration,30s)_linear_infinite] group-hover/marquee:[animation-play-state:paused] group-focus-within/marquee:[animation-play-state:paused] rtl:[--marquee-shift:50%]'

/**
 * One of the two groups. For someone who asked for less motion it is a strip
 * that stands still: its items wrap, and the copy is not there.
 */
export const marqueeStripScrollGroupVariants = cva({
  base: 'flex items-baseline gap-x-[var(--rfr-marquee-strip-gap,1.5rem)] gap-y-2 motion-safe:flex-1 motion-safe:shrink-0 motion-safe:justify-around motion-safe:whitespace-nowrap motion-safe:pe-[var(--rfr-marquee-strip-gap,1.5rem)] motion-reduce:flex-wrap motion-reduce:px-[var(--rfr-marquee-strip-padding-x,1rem)]',
  variants: {
    copy: {
      true: 'motion-reduce:hidden',
      false: '',
    },
  },
  defaultVariants: {
    copy: 'false',
  },
})

/** Strip label — shown before the items (uppercase eyebrow style). */
export const marqueeStripLabelClass =
  'max-w-full uppercase tracking-wider text-[length:var(--rfr-marquee-strip-label-font-size,var(--font-size-xs,0.75rem))] [font-weight:var(--rfr-marquee-strip-label-font-weight,600)] text-[color:var(--rfr-marquee-strip-label-fg,hsl(var(--muted-foreground)))]'

/** Individual item text. */
export const marqueeStripItemClass =
  'text-[length:var(--rfr-marquee-strip-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-marquee-strip-font-weight,500)] text-[color:var(--rfr-marquee-strip-fg,hsl(var(--foreground)))]'

/**
 * The motion, shipped with the library so that an app needs no global CSS for
 * it; the adapters render it with a strip that scrolls.
 */
export const marqueeStripStyles =
  '@keyframes rfr-marquee{to{transform:translateX(var(--marquee-shift,-50%))}}'
