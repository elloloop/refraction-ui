import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property an image viewer reads. Its buttons are icon buttons,
 * so what a brand set for those (`--rfr-button-*`, `--rfr-icon-button-*`) holds
 * here too.
 */
export const imageViewerTokens: TokenContract = {
  name: 'image-viewer',
  tokens: {
    bg: { variable: '--rfr-image-viewer-bg', fallback: 'hsl(var(--muted))', description: 'Behind the image' },
    fg: { variable: '--rfr-image-viewer-fg', fallback: 'hsl(var(--foreground))', description: 'Icons of the bar, and the caption' },
    'bar-bg': { variable: '--rfr-image-viewer-bar-bg', fallback: 'hsl(var(--background))', description: 'Bar above the image, and the caption under it' },
    'bar-padding-x': { variable: '--rfr-image-viewer-bar-padding-x', fallback: '0.5rem', description: 'Room at the two ends of the bar' },
    'bar-padding-y': { variable: '--rfr-image-viewer-bar-padding-y', fallback: '0.375rem', description: 'Room above and below its buttons' },
    border: { variable: '--rfr-image-viewer-border', fallback: 'hsl(var(--border))', description: 'Lines under the bar and above the caption, and the edge of previous and next' },
    'border-width': { variable: '--rfr-image-viewer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Their width' },
    'meta-fg': { variable: '--rfr-image-viewer-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Which image of how many, the zoom, and what stands in for a broken image' },
    'meta-font-size': { variable: '--rfr-image-viewer-meta-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Their text size' },
    'caption-font-size': { variable: '--rfr-image-viewer-caption-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the caption' },
    'caption-padding-x': { variable: '--rfr-image-viewer-caption-padding-x', fallback: '1.5rem', description: 'Room at the two ends of the caption' },
    'caption-padding-y': { variable: '--rfr-image-viewer-caption-padding-y', fallback: '0.75rem', description: 'Room above and below the caption' },
    'nav-bg': { variable: '--rfr-image-viewer-nav-bg', fallback: 'hsl(var(--background)/0.9)', description: 'Behind previous and next, over the image' },
    'nav-radius': { variable: '--rfr-image-viewer-nav-radius', fallback: 'var(--rfr-icon-button-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))', description: 'Their corners' },
    'nav-shadow': { variable: '--rfr-image-viewer-nav-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow under both' },
    duration: { variable: '--rfr-image-viewer-duration', fallback: 'var(--transition-duration,150ms)', description: 'How long a zoom by button, key or double-click takes' },
  },
}

/**
 * Overrides for the Dialog panel so the viewer fills the viewport. `cn` does
 * not resolve Tailwind conflicts and Dialog's `dialogContentVariants` base sets
 * a centred, padded `max-w-lg` card, so the conflicting utilities carry
 * Tailwind's `!` important modifier (the documented escape hatch in
 * `@refraction-ui/shared`'s `cn`).
 */
export const imageViewerContentClass = [
  'inset-0! translate-x-0! translate-y-0! h-full w-full max-w-none!',
  'gap-0! p-0! border-0! rounded-none! [box-shadow:none]! bg-[var(--rfr-image-viewer-bar-bg,hsl(var(--background)))]!',
  'grid-rows-[minmax(0,1fr)] focus-visible:outline-none',
].join(' ')

/** The viewer layout: toolbar, image stage, caption. A phone's notch and home bar stay clear. */
export const imageViewerBodyClass =
  'grid h-full min-h-0 min-w-0 grid-rows-[auto_minmax(0,1fr)] pb-[env(safe-area-inset-bottom)] pl-[env(safe-area-inset-left)] pr-[env(safe-area-inset-right)] pt-[env(safe-area-inset-top)] text-[color:var(--rfr-image-viewer-fg,hsl(var(--foreground)))]'

/** `gap-2` keeps the 44 px hit areas apart. A bar without room for both groups puts one under the other. */
export const imageViewerToolbarClass =
  'flex flex-wrap items-center gap-x-2 gap-y-1 border-solid border-x-0 border-t-0 border-b-[length:var(--rfr-image-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-image-viewer-border,hsl(var(--border)))] bg-[var(--rfr-image-viewer-bar-bg,hsl(var(--background)))] px-[var(--rfr-image-viewer-bar-padding-x,0.5rem)] py-[var(--rfr-image-viewer-bar-padding-y,0.375rem)]'

/** "Image 2 of 5" in the toolbar. */
export const imageViewerPositionClass =
  'px-1 text-[length:var(--rfr-image-viewer-meta-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-image-viewer-meta-fg,hsl(var(--muted-foreground)))] tabular-nums'

/** Visible zoom percentage between the zoom buttons. It gives way on a narrow screen. */
export const imageViewerZoomLabelClass =
  'min-w-11 text-center text-[length:var(--rfr-image-viewer-meta-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-image-viewer-meta-fg,hsl(var(--muted-foreground)))] tabular-nums max-sm:hidden'

/** Trailing toolbar group. */
export const imageViewerActionsClass = 'ms-auto flex flex-wrap items-center justify-end gap-2'

/** `<figure>` holding the stage and the caption. */
export const imageViewerFigureClass = 'm-0 grid min-h-0 min-w-0 grid-rows-[minmax(0,1fr)_auto]'

/** Positioning context for the stage and the previous / next buttons. */
export const imageViewerFrameClass =
  'relative min-h-0 overflow-hidden bg-[var(--rfr-image-viewer-bg,hsl(var(--muted)))]'

/**
 * The gesture surface. `touch-none` hands pinch and drag to the viewer
 * instead of the browser's own page zoom and scroll.
 */
export const imageViewerStageVariants = cva({
  base: 'absolute inset-0 flex items-center justify-center overflow-hidden touch-none select-none',
  variants: {
    zoomed: {
      true: 'cursor-grab',
      false: 'cursor-zoom-in',
    },
    dragging: {
      true: 'cursor-grabbing',
      false: '',
    },
  },
  defaultVariants: {
    zoomed: 'false',
    dragging: 'false',
  },
})

/**
 * The image. Animated only for discrete zooms (buttons, keys, double-click);
 * wheel, drag and pinch follow the pointer directly. `motion-reduce:` stops
 * the transition under `prefers-reduced-motion`.
 */
export const imageViewerImageVariants = cva({
  base: 'block max-h-full max-w-full origin-center select-none will-change-transform',
  variants: {
    animate: {
      true: 'transition-transform duration-[var(--rfr-image-viewer-duration,var(--transition-duration,150ms))] ease-out motion-reduce:transition-none',
      false: 'transition-none',
    },
  },
  defaultVariants: {
    animate: 'false',
  },
})

/** Over the stage while an image loads. An image that is there at once never shows it. */
export const imageViewerLoadingClass =
  'pointer-events-none absolute inset-0 flex items-center justify-center text-[color:var(--rfr-image-viewer-meta-fg,hsl(var(--muted-foreground)))] transition-opacity delay-300 duration-150 starting:opacity-0'

/** The ring that turns meanwhile. */
export const imageViewerSpinnerClass =
  'size-6 rounded-full border-2 border-solid border-current border-t-transparent animate-spin motion-reduce:animate-none'

/** An image that did not load: a sign, and in words what it would have shown. */
export const imageViewerBrokenClass =
  'flex max-w-sm cursor-default flex-col items-center gap-3 px-16 text-center text-[length:var(--rfr-image-viewer-meta-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-image-viewer-meta-fg,hsl(var(--muted-foreground)))] text-pretty'

/** The sign of a broken image. */
export const imageViewerBrokenIconClass = 'size-8'

/** Wrapper that places a previous / next button over the stage edge. It fades as a whole where there is nowhere to go. */
export const imageViewerNavVariants = cva({
  base: 'absolute top-1/2 z-10 -translate-y-1/2 rounded-[var(--rfr-image-viewer-nav-radius,var(--rfr-icon-button-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))))] border-solid border-[length:var(--rfr-image-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-image-viewer-border,hsl(var(--border)))] bg-[var(--rfr-image-viewer-nav-bg,hsl(var(--background)/0.9))] [box-shadow:var(--rfr-image-viewer-nav-shadow,var(--shadow-sm))] has-[[aria-disabled=true]]:opacity-[var(--disabled-opacity,0.5)]',
  variants: {
    side: {
      start: 'start-2 sm:start-4',
      end: 'end-2 sm:end-4',
    },
  },
  defaultVariants: {
    side: 'start',
  },
})

/** A long caption scrolls, so that the image keeps most of the screen. */
export const imageViewerCaptionClass =
  'max-h-[25dvh] overflow-y-auto overscroll-contain border-solid border-x-0 border-b-0 border-t-[length:var(--rfr-image-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-image-viewer-border,hsl(var(--border)))] bg-[var(--rfr-image-viewer-bar-bg,hsl(var(--background)))] px-[var(--rfr-image-viewer-caption-padding-x,1.5rem)] py-[var(--rfr-image-viewer-caption-padding-y,0.75rem)] text-center text-[length:var(--rfr-image-viewer-caption-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-image-viewer-fg,hsl(var(--foreground)))] text-pretty'

/** Visually hidden polite live region (zoom level, "Image 2 of 5"). */
export const imageViewerLiveRegionClass = 'sr-only'

/**
 * Controls at a limit (zoom 8×, first / last image) use `aria-disabled`
 * rather than `disabled`: a `disabled` button drops focus to `<body>` the
 * moment it disables, which would let focus escape the modal mid-zoom.
 */
export const imageViewerControlClass =
  'aria-disabled:cursor-not-allowed aria-disabled:opacity-[var(--disabled-opacity,0.5)] aria-disabled:hover:bg-transparent'

/** The same for previous and next, whose wrapper fades. */
export const imageViewerNavControlClass = 'aria-disabled:cursor-not-allowed aria-disabled:hover:bg-transparent'
