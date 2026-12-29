import { badgeVariants } from '@refraction-ui/badge'
import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a slide viewer reads. Its two buttons are buttons and
 * its type is a badge, so what a brand set for those holds here too.
 */
export const slideViewerTokens: TokenContract = {
  name: 'slide-viewer',
  tokens: {
    bg: { variable: '--rfr-slide-viewer-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-slide-viewer-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of a slide' },
    border: { variable: '--rfr-slide-viewer-border', fallback: 'hsl(var(--border))', description: 'Outline, and the lines under the header and over the buttons' },
    'border-width': { variable: '--rfr-slide-viewer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of those lines' },
    radius: { variable: '--rfr-slide-viewer-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-slide-viewer-shadow', fallback: 'none', description: 'Shadow' },
    ring: { variable: '--rfr-slide-viewer-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the viewer and of the bookmark' },
    'padding-x': { variable: '--rfr-slide-viewer-padding-x', fallback: '1.25rem', description: 'Room left and right, the same for header, slide and buttons' },
    'padding-y': { variable: '--rfr-slide-viewer-padding-y', fallback: '1.5rem', description: 'Room above and below a slide' },
    'bar-padding-y': { variable: '--rfr-slide-viewer-bar-padding-y', fallback: '0.75rem', description: 'Room above and below in the header and in the row of buttons' },
    'font-size': { variable: '--rfr-slide-viewer-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of a slide' },
    'progress-bg': { variable: '--rfr-slide-viewer-progress-bg', fallback: 'hsl(var(--primary))', description: 'Progress bar, the part done' },
    'progress-track': { variable: '--rfr-slide-viewer-progress-track', fallback: 'hsl(var(--muted))', description: 'Progress bar, the part to come' },
    'progress-height': { variable: '--rfr-slide-viewer-progress-height', fallback: '0.25rem', description: 'Height of the progress bar' },
    'progress-duration': { variable: '--rfr-slide-viewer-progress-duration', fallback: '0.3s', description: 'Time the progress bar takes to move' },
    'counter-fg': { variable: '--rfr-slide-viewer-counter-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Which slide of how many, and the words where there is none' },
    'counter-font-size': { variable: '--rfr-slide-viewer-counter-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Its size' },
    'badge-radius': { variable: '--rfr-slide-viewer-badge-radius', fallback: 'var(--rfr-badge-radius,var(--badge-radius,9999px))', description: 'Corners of the type' },
    'badge-font-size': { variable: '--rfr-slide-viewer-badge-font-size', fallback: 'var(--rfr-badge-font-size,var(--font-size-xs,0.75rem))', description: 'Text size of the type' },
    'badge-font-weight': { variable: '--rfr-slide-viewer-badge-font-weight', fallback: 'var(--rfr-badge-font-weight,500)', description: 'Weight of the type' },
    'badge-lesson-bg': { variable: '--rfr-slide-viewer-badge-lesson-bg', fallback: 'hsl(var(--category-5-wash,var(--muted)))', description: 'Fill of the type, lesson' },
    'badge-lesson-fg': { variable: '--rfr-slide-viewer-badge-lesson-fg', fallback: 'hsl(var(--category-5-foreground,var(--foreground)))', description: 'Text of the type, lesson' },
    'badge-quiz-bg': { variable: '--rfr-slide-viewer-badge-quiz-bg', fallback: 'hsl(var(--category-8-wash,var(--muted)))', description: 'Fill of the type, quiz' },
    'badge-quiz-fg': { variable: '--rfr-slide-viewer-badge-quiz-fg', fallback: 'hsl(var(--category-8-foreground,var(--foreground)))', description: 'Text of the type, quiz' },
    'badge-exercise-bg': { variable: '--rfr-slide-viewer-badge-exercise-bg', fallback: 'hsl(var(--category-6-wash,var(--muted)))', description: 'Fill of the type, exercise' },
    'badge-exercise-fg': { variable: '--rfr-slide-viewer-badge-exercise-fg', fallback: 'hsl(var(--category-6-foreground,var(--foreground)))', description: 'Text of the type, exercise' },
    'badge-intro-bg': { variable: '--rfr-slide-viewer-badge-intro-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the type, intro' },
    'badge-intro-fg': { variable: '--rfr-slide-viewer-badge-intro-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the type, intro' },
    'badge-summary-bg': { variable: '--rfr-slide-viewer-badge-summary-bg', fallback: 'hsl(var(--category-3-wash,var(--muted)))', description: 'Fill of the type, summary' },
    'badge-summary-fg': { variable: '--rfr-slide-viewer-badge-summary-fg', fallback: 'hsl(var(--category-3-foreground,var(--foreground)))', description: 'Text of the type, summary' },
    'bookmark-bg': { variable: '--rfr-slide-viewer-bookmark-bg', fallback: 'transparent', description: 'Fill of the bookmark button' },
    'bookmark-fg': { variable: '--rfr-slide-viewer-bookmark-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the bookmark button' },
    'bookmark-bg-hover': { variable: '--rfr-slide-viewer-bookmark-bg-hover', fallback: 'hsl(var(--accent))', description: 'Its fill under the pointer' },
    'bookmark-fg-hover': { variable: '--rfr-slide-viewer-bookmark-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Its text under the pointer' },
    'bookmark-bg-on': { variable: '--rfr-slide-viewer-bookmark-bg-on', fallback: 'hsl(var(--accent))', description: 'Its fill on a bookmarked slide' },
    'bookmark-fg-on': { variable: '--rfr-slide-viewer-bookmark-fg-on', fallback: 'hsl(var(--accent-foreground))', description: 'Its text on a bookmarked slide' },
  },
}

export const slideViewerVariants = cva({
  base: [
    'flex flex-col h-full w-full relative overflow-hidden',
    'rounded-[var(--rfr-slide-viewer-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-slide-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-slide-viewer-border,hsl(var(--border)))] [box-shadow:var(--rfr-slide-viewer-shadow,none)]',
    'bg-[var(--rfr-slide-viewer-bg,hsl(var(--card)))] text-[color:var(--rfr-slide-viewer-fg,hsl(var(--card-foreground)))]',
    'focus-visible:[outline:2px_solid_var(--rfr-slide-viewer-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  ].join(' '),
  variants: {
    size: {
      compact: 'max-w-2xl',
      default: 'max-w-4xl',
      full: 'max-w-none',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

const slideViewerProgressBarVariants = cva({
  base: 'h-[var(--rfr-slide-viewer-progress-height,0.25rem)] w-full shrink-0 overflow-hidden bg-[var(--rfr-slide-viewer-progress-track,hsl(var(--muted)))]',
  variants: {
    position: {
      top: 'rounded-none',
      bottom: 'rounded-none',
      inline: 'rounded-full',
    },
  },
  defaultVariants: {
    position: 'top',
  },
})

export { slideViewerProgressBarVariants as progressBarVariants }

/** The part of the progress bar that is done. Its width is set by the adapter. */
export const slideViewerProgressFillClass =
  'h-full bg-[var(--rfr-slide-viewer-progress-bg,hsl(var(--primary)))] transition-[width] duration-[var(--rfr-slide-viewer-progress-duration,0.3s)] ease-out motion-reduce:transition-none'

/** Type and counter on one side, the bookmark on the other, or below where both do not fit. */
export const slideViewerHeaderClass =
  'flex shrink-0 flex-wrap items-center gap-x-3 gap-y-1 px-[var(--rfr-slide-viewer-padding-x,1.25rem)] py-[var(--rfr-slide-viewer-bar-padding-y,0.75rem)] border-solid border-0 border-b-[length:var(--rfr-slide-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-slide-viewer-border,hsl(var(--border)))]'

/** Which slide of how many. Digits of one width, so nothing moves from slide to slide. */
export const slideViewerCounterClass =
  'whitespace-nowrap text-[length:var(--rfr-slide-viewer-counter-font-size,var(--font-size-sm,0.875rem))] tabular-nums text-[color:var(--rfr-slide-viewer-counter-fg,hsl(var(--muted-foreground)))]'

/** The slide itself: what is longer than the viewer scrolls here. */
export const slideViewerContentClass =
  'min-h-0 flex-1 touch-pan-y overflow-auto px-[var(--rfr-slide-viewer-padding-x,1.25rem)] py-[var(--rfr-slide-viewer-padding-y,1.5rem)] text-[length:var(--rfr-slide-viewer-font-size,var(--font-size-base,1rem))] leading-relaxed break-words'

/**
 * A slide given as HTML. A CSS reset takes the look of headings and lists away,
 * so this gives them one back. `:where` has no weight: any class in the slide wins.
 */
export const slideViewerProseClass = [
  '[:where(&>*+*)]:mt-3',
  '[:where(&_h1)]:text-2xl [:where(&_h2)]:text-xl [:where(&_h3)]:text-lg',
  '[:where(&_h1,&_h2,&_h3)]:font-semibold [:where(&_h1,&_h2,&_h3)]:leading-snug [:where(&_h1,&_h2,&_h3)]:text-balance',
  '[:where(&_ul)]:list-disc [:where(&_ol)]:list-decimal [:where(&_ul,&_ol)]:ps-5 [:where(&_li+li)]:mt-1',
].join(' ')

/** Stands in for a slide where the deck has none. */
export const slideViewerEmptyClass =
  'flex min-h-12 h-full items-center justify-center text-center text-[length:var(--rfr-slide-viewer-counter-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-slide-viewer-counter-fg,hsl(var(--muted-foreground)))]'

/** Row that holds the previous and the next button. */
export const slideViewerFooterClass =
  'flex shrink-0 flex-wrap items-center justify-between gap-3 px-[var(--rfr-slide-viewer-padding-x,1.25rem)] py-[var(--rfr-slide-viewer-bar-padding-y,0.75rem)] border-solid border-0 border-t-[length:var(--rfr-slide-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-slide-viewer-border,hsl(var(--border)))]'

/** Bookmark toggle: Button's quiet variant. It is filled in while the slide is bookmarked. */
export const slideViewerBookmarkVariants = cva({
  base: [
    buttonVariants({ variant: 'ghost', size: 'sm' }),
    // Pulled out by its own padding, so its text ends where the buttons below end.
    '-me-2 ms-auto shrink-0 gap-1.5 px-2 [&_svg]:size-4',
    '[--rfr-button-font-size-sm:var(--rfr-slide-viewer-counter-font-size,var(--font-size-sm,0.875rem))] [--rfr-button-ring:var(--rfr-slide-viewer-ring,hsl(var(--ring)))]',
  ].join(' '),
  variants: {
    bookmarked: {
      true: '[--rfr-button-ghost-bg:var(--rfr-slide-viewer-bookmark-bg-on,hsl(var(--accent)))] [--rfr-button-ghost-fg:var(--rfr-slide-viewer-bookmark-fg-on,hsl(var(--accent-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-slide-viewer-bookmark-bg-on,hsl(var(--accent)))] [--rfr-button-ghost-fg-hover:var(--rfr-slide-viewer-bookmark-fg-on,hsl(var(--accent-foreground)))] [&_svg]:fill-current',
      false: '[--rfr-button-ghost-bg:var(--rfr-slide-viewer-bookmark-bg,transparent)] [--rfr-button-ghost-fg:var(--rfr-slide-viewer-bookmark-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-slide-viewer-bookmark-bg-hover,hsl(var(--accent)))] [--rfr-button-ghost-fg-hover:var(--rfr-slide-viewer-bookmark-fg-hover,hsl(var(--accent-foreground)))] [&_svg]:fill-none',
    },
  },
  defaultVariants: {
    bookmarked: 'false',
  },
})

/** The previous (`outline`) and the next (`primary`) button. */
export const slideViewerNavButtonVariants = cva({
  base: '',
  variants: {
    variant: {
      primary: buttonVariants(),
      outline: buttonVariants({ variant: 'outline' }),
    },
  },
  defaultVariants: {
    variant: 'primary',
  },
})

/**
 * The type of a slide, as a badge. Its corners and its letters fall back to
 * what a brand set for every badge, so they are laid over Badge's.
 */
export const slideTypeBadgeVariants = cva({
  base: `${badgeVariants({ variant: 'secondary' })} whitespace-nowrap capitalize [&]:rounded-[var(--rfr-slide-viewer-badge-radius,var(--rfr-badge-radius,var(--badge-radius,9999px)))] [&]:text-[length:var(--rfr-slide-viewer-badge-font-size,var(--rfr-badge-font-size,var(--font-size-xs,0.75rem)))] [&]:[font-weight:var(--rfr-slide-viewer-badge-font-weight,var(--rfr-badge-font-weight,500))]`,
  variants: {
    // A type is a category, not a status: its colours are the theme's category colours.
    type: {
      lesson: '[--rfr-badge-secondary-bg:var(--rfr-slide-viewer-badge-lesson-bg,hsl(var(--category-5-wash,var(--muted))))] [--rfr-badge-secondary-fg:var(--rfr-slide-viewer-badge-lesson-fg,hsl(var(--category-5-foreground,var(--foreground))))]',
      quiz: '[--rfr-badge-secondary-bg:var(--rfr-slide-viewer-badge-quiz-bg,hsl(var(--category-8-wash,var(--muted))))] [--rfr-badge-secondary-fg:var(--rfr-slide-viewer-badge-quiz-fg,hsl(var(--category-8-foreground,var(--foreground))))]',
      exercise: '[--rfr-badge-secondary-bg:var(--rfr-slide-viewer-badge-exercise-bg,hsl(var(--category-6-wash,var(--muted))))] [--rfr-badge-secondary-fg:var(--rfr-slide-viewer-badge-exercise-fg,hsl(var(--category-6-foreground,var(--foreground))))]',
      intro: '[--rfr-badge-secondary-bg:var(--rfr-slide-viewer-badge-intro-bg,hsl(var(--muted)))] [--rfr-badge-secondary-fg:var(--rfr-slide-viewer-badge-intro-fg,hsl(var(--foreground)))]',
      summary: '[--rfr-badge-secondary-bg:var(--rfr-slide-viewer-badge-summary-bg,hsl(var(--category-3-wash,var(--muted))))] [--rfr-badge-secondary-fg:var(--rfr-slide-viewer-badge-summary-fg,hsl(var(--category-3-foreground,var(--foreground))))]',
    },
  },
  defaultVariants: {
    type: 'lesson',
  },
})
