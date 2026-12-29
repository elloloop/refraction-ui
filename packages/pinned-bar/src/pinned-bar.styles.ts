import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the strip reads. Its icon controls follow Button and
 * IconButton (`--rfr-button-*`, `--rfr-icon-button-*`).
 */
export const pinnedBarTokens: TokenContract = {
  name: 'pinned-bar',
  tokens: {
    bg: { variable: '--rfr-pinned-bar-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-pinned-bar-fg', fallback: 'hsl(var(--foreground))', description: 'Name of the author' },
    border: { variable: '--rfr-pinned-bar-border', fallback: 'hsl(var(--border))', description: 'Line under the strip' },
    'border-width': { variable: '--rfr-pinned-bar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    'accent-border': { variable: '--rfr-pinned-bar-accent-border', fallback: 'hsl(var(--primary))', description: 'Bar at the start edge' },
    'accent-border-width': { variable: '--rfr-pinned-bar-accent-border-width', fallback: '2px', description: 'Width of that bar' },
    'padding-start': { variable: '--rfr-pinned-bar-padding-start', fallback: '0.875rem', description: 'Room before the pin; with the bar, the pin lines up with 1rem of page margin' },
    'padding-end': { variable: '--rfr-pinned-bar-padding-end', fallback: '0.5rem', description: 'Room after the controls; the last icon lines up with 1rem of page margin' },
    'padding-y': { variable: '--rfr-pinned-bar-padding-y', fallback: '0.25rem', description: 'Room above and below' },
    'icon-fg': { variable: '--rfr-pinned-bar-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The pin' },
    'icon-size': { variable: '--rfr-pinned-bar-icon-size', fallback: '1rem', description: 'Size of the pin' },
    height: { variable: '--rfr-pinned-bar-height', fallback: '2.75rem', description: 'Least height of the message, which can be pressed; the pin and the toggle stand in the middle of it' },
    radius: { variable: '--rfr-pinned-bar-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of the message under the pointer' },
    'bg-hover': { variable: '--rfr-pinned-bar-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of the message under the pointer' },
    'fg-hover': { variable: '--rfr-pinned-bar-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'The author and the message under the pointer' },
    'bg-active': { variable: '--rfr-pinned-bar-bg-active', fallback: 'color-mix(in srgb,hsl(var(--accent)),hsl(var(--foreground)) 6%)', description: 'Fill of the message while pressed' },
    'author-font-size': { variable: '--rfr-pinned-bar-author-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the author' },
    'author-font-weight': { variable: '--rfr-pinned-bar-author-font-weight', fallback: '600', description: 'Weight of the author' },
    'text-fg': { variable: '--rfr-pinned-bar-text-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The message, the position and the summary' },
    'text-font-size': { variable: '--rfr-pinned-bar-text-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the message and the summary' },
    'position-font-size': { variable: '--rfr-pinned-bar-position-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of "2 of 5"' },
    ring: { variable: '--rfr-pinned-bar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the message' },
    duration: { variable: '--rfr-pinned-bar-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
  },
}

const textClass =
  'text-[length:var(--rfr-pinned-bar-text-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-pinned-bar-text-fg,hsl(var(--muted-foreground)))]'

/**
 * The strip itself. The accent bar is decoration only: the pin glyph and the
 * "Pinned messages" region name carry the meaning.
 */
export const pinnedBarRootClass = [
  'flex w-full min-w-0 items-center gap-0.5 border-solid border-[color:var(--rfr-pinned-bar-border,hsl(var(--border)))] border-b-[length:var(--rfr-pinned-bar-border-width,max(1px,var(--border-width,1px)))]',
  'border-s-[length:var(--rfr-pinned-bar-accent-border-width,2px)] border-s-[color:var(--rfr-pinned-bar-accent-border,hsl(var(--primary)))]',
  'bg-[var(--rfr-pinned-bar-bg,hsl(var(--background)))] ps-[var(--rfr-pinned-bar-padding-start,0.875rem)] pe-[var(--rfr-pinned-bar-padding-end,0.5rem)] py-[var(--rfr-pinned-bar-padding-y,0.25rem)]',
  'text-[color:var(--rfr-pinned-bar-fg,hsl(var(--foreground)))]',
].join(' ')

/**
 * Around the pin and around the toggle. Where the controls are on a line of
 * their own, the two stay beside the message.
 */
export const pinnedBarBesideVariants = cva({
  base: 'flex shrink-0 items-center',
  variants: {
    collapsed: {
      true: '',
      false: 'self-start h-[var(--rfr-pinned-bar-height,2.75rem)]',
    },
  },
  defaultVariants: {
    collapsed: 'false',
  },
})

/** Decorative pin glyph at the start of the strip. */
export const pinnedBarPinIconClass =
  'me-0.5 inline-flex size-[var(--rfr-pinned-bar-icon-size,1rem)] shrink-0 items-center justify-center text-[color:var(--rfr-pinned-bar-icon-fg,hsl(var(--muted-foreground)))] [&>svg]:h-full [&>svg]:w-full'

/**
 * Wrapper for everything hidden while collapsed. The display utility lives in
 * the variant (not the base) so collapsing does not depend on Tailwind
 * preflight's `[hidden]` rule: without it, a `flex` class beats the UA
 * `display: none` and the "hidden" content stays visible.
 *
 * Where a narrow bar has no room for the message and its controls, the
 * controls go to a line of their own.
 */
export const pinnedBarContentVariants = cva({
  base: 'min-w-0 flex-1 flex-wrap items-center gap-x-1',
  variants: {
    collapsed: {
      true: 'hidden',
      false: 'flex',
    },
  },
  defaultVariants: {
    collapsed: 'false',
  },
})

/**
 * The author + snippet block. As a button (when `onOpen` is set) it gets a
 * 44 px minimum height and the shared focus ring. It truncates, but keeps
 * enough width to say who and what.
 */
export const pinnedBarSnippetVariants = cva({
  base: 'flex min-h-[var(--rfr-pinned-bar-height,2.75rem)] min-w-[min(8rem,100%)] flex-1 flex-col items-start justify-center rounded-[var(--rfr-pinned-bar-radius,calc(var(--radius)_-_2px))] px-2 text-start',
  variants: {
    interactive: {
      true: [
        'group/pinned-message cursor-pointer hover:bg-[var(--rfr-pinned-bar-bg-hover,hsl(var(--accent)))] active:bg-[var(--rfr-pinned-bar-bg-active,color-mix(in_srgb,hsl(var(--accent)),hsl(var(--foreground))_6%))]',
        'focus-visible:[outline:2px_solid_var(--rfr-pinned-bar-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
        'transition-[background-color] duration-[var(--rfr-pinned-bar-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    interactive: 'false',
  },
})

const hoverTextClass =
  'group-hover/pinned-message:text-[color:var(--rfr-pinned-bar-fg-hover,hsl(var(--accent-foreground)))]'

/** Author line: bold weight, not colour, sets it apart from the snippet. */
export const pinnedBarAuthorClass =
  `${hoverTextClass} block w-full truncate text-[length:var(--rfr-pinned-bar-author-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-pinned-bar-author-font-weight,600)]`

/** Single-line snippet; the full text stays in the DOM for assistive tech. */
export const pinnedBarSnippetTextClass = `block w-full truncate ${textClass} ${hoverTextClass}`

/** "2 of 5". Tabular digits keep the controls from shifting as it changes. */
export const pinnedBarPositionClass =
  'shrink-0 px-1 text-[length:var(--rfr-pinned-bar-position-font-size,var(--font-size-xs,0.75rem))] leading-4 tabular-nums text-[color:var(--rfr-pinned-bar-text-fg,hsl(var(--muted-foreground)))]'

/** The position of the only pin says nothing to the eye; the button is still described by it. */
export const pinnedBarOnlyPositionClass = 'sr-only'

/** Collapsed replacement for the content ("5 pinned messages"). */
export const pinnedBarSummaryClass = `min-w-0 flex-1 truncate px-2 ${textClass}`

/** The position and the icon controls. */
export const pinnedBarControlsClass = 'ms-auto flex shrink-0 items-center gap-0.5'

/** Visually hidden polite live region. */
export const pinnedBarLiveRegionClass = 'sr-only'
