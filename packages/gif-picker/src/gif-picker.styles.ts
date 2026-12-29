import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { menuSurfaceClass } from '@refraction-ui/dropdown-menu'

/**
 * Every custom property a GIF picker reads for itself; `--rfr-skeleton-bg` is
 * that of every skeleton. Its surface also reads what every menu reads
 * (`menuTokens` of `@refraction-ui/dropdown-menu`), so a brand sets those once.
 * Each falls back to the theme's tokens. The search field, the tabs and the
 * buttons are the library's own and have theirs.
 */
export const gifPickerTokens: TokenContract = {
  name: 'gif-picker',
  tokens: {
    fg: { variable: '--rfr-menu-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    ring: { variable: '--rfr-menu-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a GIF, a tab and the results' },
    'item-font-size': { variable: '--rfr-menu-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the line shown when there are no GIFs' },
    'label-fg': { variable: '--rfr-menu-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Quiet text: no results, loading more, where the GIFs come from' },
    'label-font-size': { variable: '--rfr-menu-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of the quiet text around the GIFs' },
    'skeleton-bg': { variable: '--rfr-skeleton-bg', fallback: 'hsl(var(--muted-foreground)/0.14)', description: 'A GIF that is still loading' },
    padding: { variable: '--rfr-gif-picker-padding', fallback: '0.5rem', description: 'Room between the edge and the content, and between the parts' },
    'max-height': { variable: '--rfr-gif-picker-max-height', fallback: '20rem', description: 'Most height the results take before they scroll' },
    'min-height': { variable: '--rfr-gif-picker-min-height', fallback: '10rem', description: 'Least height of the results, so that little moves when there are none' },
    'item-gap': { variable: '--rfr-gif-picker-item-gap', fallback: '0.25rem', description: 'Room between two GIFs' },
    'item-radius': { variable: '--rfr-gif-picker-item-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a GIF' },
    'item-bg-hover': { variable: '--rfr-gif-picker-item-bg-hover', fallback: 'hsl(var(--foreground)/0.09)', description: 'Veil over the GIF under the pointer' },
    'badge-bg': { variable: '--rfr-gif-picker-badge-bg', fallback: 'hsl(var(--background))', description: 'Fill of the note on a GIF' },
    'badge-fg': { variable: '--rfr-gif-picker-badge-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the note on a GIF' },
    'badge-radius': { variable: '--rfr-gif-picker-badge-radius', fallback: 'var(--badge-radius,9999px)', description: 'Corners of the note on a GIF' },
    'badge-shadow': { variable: '--rfr-gif-picker-badge-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow that lifts the note off a GIF' },
  },
}

/** The picker panel, on the surface every menu has. */
export const gifPickerVariants = cva({
  base: `flex w-full flex-col gap-[var(--rfr-gif-picker-padding,0.5rem)] ${menuSurfaceClass} p-[var(--rfr-gif-picker-padding,0.5rem)]`,
  variants: {
    size: {
      sm: 'max-w-xs',
      md: 'max-w-sm',
      lg: 'max-w-md',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Holds the search box and the magnifier laid over it. */
export const gifPickerSearchRowClass = 'relative'

/** Extra classes layered on the shared input styles for the search box. */
export const gifPickerSearchClass = '[&::-webkit-search-cancel-button]:hidden'

/** Added to the field while it has a clear button, which the text stops short of. */
export const gifPickerSearchClearRoomClass = 'pe-10'

/** The button that empties the search field: a 24px area around a 16px cross. */
export const gifPickerSearchClearClass =
  'absolute end-2 top-1/2 flex size-6 -translate-y-1/2 cursor-pointer items-center justify-center rounded-sm text-[color:var(--rfr-input-icon-fg,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none hover:text-[color:var(--rfr-menu-fg,hsl(var(--popover-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-menu-ring,hsl(var(--ring)))] [&_svg]:size-4'

/** Tab list stretched across the panel. */
export const gifPickerTabListClass = 'flex w-full'

/** Each tab trigger: equal widths. */
export const gifPickerTabClass = 'flex-1'

/** The room between the tabs and the results. */
export const gifPickerTabsClass = 'flex flex-col gap-[var(--rfr-gif-picker-padding,0.5rem)]'

/** The scrollable panel holding the grid and its states. */
export const gifPickerPanelClass =
  '-mx-0.5 mt-0 max-h-[var(--rfr-gif-picker-max-height,20rem)] min-h-[var(--rfr-gif-picker-min-height,10rem)] overflow-y-auto overscroll-contain [container-type:inline-size]'

/**
 * The results grid; its padding keeps the focus ring of a GIF from being cut
 * off. The columns and the unit its rows are counted in are
 * runtime values that adapters apply inline: see `getGifGridStyle`. A cell
 * brings its own room below, so that it can be as high as its GIF.
 */
export const gifPickerGridClass = 'grid grid-flow-dense list-none gap-x-[var(--rfr-gif-picker-item-gap,0.25rem)] p-0.5'

/** The cell that a GIF sits in. */
export const gifPickerCellClass = 'min-w-0 pb-[var(--rfr-gif-picker-item-gap,0.25rem)]'

/** A GIF button. `min-h-11` keeps very wide GIFs at a 44 px target. */
export const gifPickerItemClass = [
  'relative block h-full w-full min-h-11 cursor-pointer overflow-hidden rounded-[var(--rfr-gif-picker-item-radius,calc(var(--radius)-2px))] bg-[var(--rfr-skeleton-bg,hsl(var(--muted-foreground)/0.14))]',
  "after:pointer-events-none after:absolute after:inset-0 after:content-[''] after:transition-colors motion-reduce:after:transition-none hover:after:bg-[var(--rfr-gif-picker-item-bg-hover,hsl(var(--foreground)/0.09))]",
  'focus-visible:[outline:2px_solid_var(--rfr-menu-ring,hsl(var(--ring)))] focus-visible:[outline-offset:0px]',
].join(' ')

/** The image fills its aspect-ratio cell. */
export const gifPickerImageClass = 'block h-full w-full object-cover'

/** Stands in the cell of a picture that could not be loaded. */
export const gifPickerBrokenClass =
  'flex h-full w-full items-center justify-center text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))] [&_svg]:size-5'

/** Per-item status pill, e.g. "In review" — text, never colour alone. */
export const gifPickerBadgeClass =
  'pointer-events-none absolute bottom-1 start-1 max-w-[calc(100%-0.5rem)] truncate rounded-[var(--rfr-gif-picker-badge-radius,var(--badge-radius,9999px))] bg-[var(--rfr-gif-picker-badge-bg,hsl(var(--background)))] px-2 py-0.5 text-[length:var(--rfr-menu-label-font-size,var(--font-size-xs,0.75rem))] font-medium leading-4 text-[color:var(--rfr-gif-picker-badge-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-gif-picker-badge-shadow,var(--shadow-sm))]'

/** The grid of placeholders while the first page loads. */
export const gifPickerSkeletonGridClass = 'grid gap-[var(--rfr-gif-picker-item-gap,0.25rem)] p-0.5'

/** Placeholder cell while the first page loads. */
export const gifPickerSkeletonClass =
  'aspect-square w-full rounded-[var(--rfr-gif-picker-item-radius,calc(var(--radius)-2px))] bg-[var(--rfr-skeleton-bg,hsl(var(--muted-foreground)/0.14))] motion-safe:animate-pulse'

/** Centered message for the empty, loading and error states. */
export const gifPickerMessageVariants = cva({
  base: 'flex min-h-[var(--rfr-gif-picker-min-height,10rem)] flex-col items-center justify-center gap-3 text-balance px-4 py-6 text-center text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] leading-5',
  variants: {
    tone: {
      neutral: 'text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))]',
      error: 'text-[color:var(--rfr-menu-fg,hsl(var(--popover-foreground)))]',
    },
  },
  defaultVariants: {
    tone: 'neutral',
  },
})

/** Inline status under the grid (loading more / load-more failed). */
export const gifPickerInlineStatusClass =
  'flex flex-wrap items-center justify-center gap-x-3 gap-y-2 py-2 text-[length:var(--rfr-menu-label-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))]'

/** Footer row: the attribution slot. */
export const gifPickerFooterClass =
  'flex items-center justify-between gap-2 px-1 text-[length:var(--rfr-menu-label-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))]'

/** Wrapper for the provider attribution (e.g. "Powered by …"). */
export const gifPickerAttributionClass = 'ms-auto flex items-center gap-1'

/** Visually hidden but announced (live region). */
export const gifPickerSrOnlyClass = 'sr-only'
