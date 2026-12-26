import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a log viewer reads. A brand sets any of them; each
 * falls back to the theme's tokens.
 */
export const logViewerTokens: TokenContract = {
  name: 'log-viewer',
  tokens: {
    bg: { variable: '--rfr-log-viewer-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-log-viewer-fg', fallback: 'hsl(var(--foreground))', description: 'Messages' },
    border: { variable: '--rfr-log-viewer-border', fallback: 'hsl(var(--border))', description: 'Outline, and the line under the toolbar' },
    'border-width': { variable: '--rfr-log-viewer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of both, and of the outline of a filter' },
    radius: { variable: '--rfr-log-viewer-radius', fallback: 'var(--radius)', description: 'Corners' },
    shadow: { variable: '--rfr-log-viewer-shadow', fallback: 'none', description: 'Shadow' },
    ring: { variable: '--rfr-log-viewer-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the filters, the copy button and the entries, which the arrow keys scroll' },
    padding: { variable: '--rfr-log-viewer-padding', fallback: '0.75rem', description: 'Room around the entries' },
    'row-gap': { variable: '--rfr-log-viewer-row-gap', fallback: '0.25rem', description: 'Room between two entries' },
    'font-family': { variable: '--rfr-log-viewer-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of the entries' },
    'font-size': { variable: '--rfr-log-viewer-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the entries' },
    'line-height': { variable: '--rfr-log-viewer-line-height', fallback: '1.4', description: 'Height of a line' },
    'time-fg': { variable: '--rfr-log-viewer-time-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Time of an entry' },
    'data-fg': { variable: '--rfr-log-viewer-data-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Data of an entry' },
    'level-font-weight': { variable: '--rfr-log-viewer-level-font-weight', fallback: '600', description: 'Weight of the level of an entry' },
    debug: { variable: '--rfr-log-viewer-debug', fallback: 'hsl(var(--muted-foreground))', description: 'The level debug' },
    info: { variable: '--rfr-log-viewer-info', fallback: 'hsl(var(--info-text,var(--info)))', description: 'The level info' },
    warning: { variable: '--rfr-log-viewer-warning', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'The level warning' },
    error: { variable: '--rfr-log-viewer-error', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'The level error' },
    'empty-fg': { variable: '--rfr-log-viewer-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The words shown when there is nothing to list' },
    'empty-font-size': { variable: '--rfr-log-viewer-empty-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of these words' },
    'toolbar-padding-x': { variable: '--rfr-log-viewer-toolbar-padding-x', fallback: '0.75rem', description: 'Room left and right in the toolbar' },
    'toolbar-padding-y': { variable: '--rfr-log-viewer-toolbar-padding-y', fallback: '0.5rem', description: 'Room above and below in the toolbar' },
    'filter-bg': { variable: '--rfr-log-viewer-filter-bg', fallback: 'hsl(var(--accent))', description: 'Fill of a filter that is on. One that is off has half of it under the pointer' },
    'filter-fg': { variable: '--rfr-log-viewer-filter-fg', fallback: 'hsl(var(--accent-foreground))', description: 'Words of a filter that is on' },
    'filter-fg-off': { variable: '--rfr-log-viewer-filter-fg-off', fallback: 'hsl(var(--muted-foreground))', description: 'Words of a filter that is off' },
    'filter-border': { variable: '--rfr-log-viewer-filter-border', fallback: 'hsl(var(--border))', description: 'Outline of a filter' },
    'filter-radius': { variable: '--rfr-log-viewer-filter-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of a filter' },
    'filter-height': { variable: '--rfr-log-viewer-filter-height', fallback: 'max(1.5rem,calc(var(--input-height,2.5rem) - 0.5rem))', description: 'Least height of a filter' },
    'filter-font-size': { variable: '--rfr-log-viewer-filter-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a filter' },
    'filter-font-weight': { variable: '--rfr-log-viewer-filter-font-weight', fallback: '500', description: 'Weight of the words of a filter' },
    'copy-fg': { variable: '--rfr-log-viewer-copy-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Copy button' },
    'copied-fg': { variable: '--rfr-log-viewer-copied-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Copy button once the entries are copied' },
  },
}

/** The panel: a toolbar, and below it the entries, which scroll. */
export const logViewerVariants = cva({
  base: 'flex h-80 flex-col overflow-hidden rounded-[var(--rfr-log-viewer-radius,var(--radius))] border-solid border-[length:var(--rfr-log-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-log-viewer-border,hsl(var(--border)))] bg-[var(--rfr-log-viewer-bg,hsl(var(--card)))] text-[color:var(--rfr-log-viewer-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-log-viewer-shadow,none)]',
})

/** The filters, and the copy button at the end. */
export const logViewerToolbarClass =
  'flex shrink-0 items-start gap-2 border-0 border-solid border-b-[length:var(--rfr-log-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-log-viewer-border,hsl(var(--border)))] px-[var(--rfr-log-viewer-toolbar-padding-x,0.75rem)] py-[var(--rfr-log-viewer-toolbar-padding-y,0.5rem)]'

/** The filters. They wrap. */
export const logViewerFiltersClass = 'flex min-w-0 flex-1 flex-wrap gap-2'

/** A button that shows or hides the entries of one level: `aria-pressed` while it shows them. */
export const logViewerFilterClass = [
  'inline-flex min-h-[var(--rfr-log-viewer-filter-height,max(1.5rem,calc(var(--input-height,2.5rem)_-_0.5rem)))] cursor-pointer items-center gap-1.5 px-2.5 py-1',
  'rounded-[var(--rfr-log-viewer-filter-radius,calc(var(--radius)_-_2px))] border-solid border-[length:var(--rfr-log-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-log-viewer-filter-border,hsl(var(--border)))]',
  'text-[length:var(--rfr-log-viewer-filter-font-size,var(--font-size-xs,0.75rem))] leading-normal [font-weight:var(--rfr-log-viewer-filter-font-weight,500)]',
  'bg-transparent text-[color:var(--rfr-log-viewer-filter-fg-off,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none hover:bg-[color-mix(in_srgb,var(--rfr-log-viewer-filter-bg,hsl(var(--accent)))_50%,transparent)]',
  'aria-pressed:bg-[var(--rfr-log-viewer-filter-bg,hsl(var(--accent)))] aria-pressed:text-[color:var(--rfr-log-viewer-filter-fg,hsl(var(--accent-foreground)))]',
  'focus-visible:[outline:2px_solid_var(--rfr-log-viewer-ring,hsl(var(--ring)))]',
].join(' ')

/** The colour of a level: the word of an entry, and the dot of a filter. */
export const logViewerLevelVariants = cva({
  variants: {
    level: {
      debug: 'text-[color:var(--rfr-log-viewer-debug,hsl(var(--muted-foreground)))]',
      info: 'text-[color:var(--rfr-log-viewer-info,hsl(var(--info-text,var(--info))))]',
      warning: 'text-[color:var(--rfr-log-viewer-warning,hsl(var(--warning-text,var(--warning))))]',
      error: 'text-[color:var(--rfr-log-viewer-error,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    level: 'info',
  },
})

/** The dot in a filter. Filled or hollow, it tells on from off without colour too. */
export const logViewerDotClass =
  'h-2 w-2 shrink-0 rounded-full border-[1.5px] border-solid border-current [[aria-pressed=true]>&]:bg-current'

/** The copy button, `data-copied` once it did its work. Its shape is Button's. */
export const logViewerCopyButtonClass = `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} shrink-0 cursor-pointer [--rfr-button-ghost-fg:var(--rfr-log-viewer-copy-fg,hsl(var(--muted-foreground)))] [--rfr-button-ring:var(--rfr-log-viewer-ring,hsl(var(--ring)))] data-[copied]:text-[color:var(--rfr-log-viewer-copied-fg,hsl(var(--success-text,var(--success))))] data-[copied]:bg-transparent`

/** The icon in the copy button. */
export const logViewerCopyIconClass = 'pointer-events-none h-4 w-4 shrink-0'

/** The entries. Like a terminal they run from left to right on every page. */
export const logViewerListClass = [
  'grid min-h-0 flex-1 grid-cols-[minmax(0,1fr)] content-start gap-y-[var(--rfr-log-viewer-row-gap,0.25rem)] overflow-auto overscroll-contain p-[var(--rfr-log-viewer-padding,0.75rem)] [container-type:inline-size] [scrollbar-width:thin]',
  '[font-family:var(--rfr-log-viewer-font-family,var(--font-mono,ui-monospace,monospace))] text-[length:var(--rfr-log-viewer-font-size,var(--font-size-xs,0.75rem))] leading-[var(--rfr-log-viewer-line-height,1.4)] text-left [direction:ltr]',
  // Inside, as the panel cuts off what reaches over its edge.
  'focus-visible:[outline:2px_solid_var(--rfr-log-viewer-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
].join(' ')

/**
 * One entry. Beside its time and level a message needs more room than they
 * take; on a phone, or with large text, it goes below them. What is out of
 * sight in a long log is not drawn.
 */
export const logViewerEntryClass =
  'flex items-start gap-x-2 [content-visibility:auto] [contain-intrinsic-block-size:auto_1lh] @max-[29em]:flex-wrap'

/** When it was written. */
export const logViewerTimeClass = 'shrink-0 whitespace-nowrap tabular-nums text-[color:var(--rfr-log-viewer-time-fg,hsl(var(--muted-foreground)))]'

/** Its level, as wide as the longest word so that the messages line up. */
export const logViewerLevelClass = 'min-w-[7ch] shrink-0 whitespace-nowrap [font-weight:var(--rfr-log-viewer-level-font-weight,600)]'

/** What it says. */
export const logViewerMessageClass = 'min-w-0 flex-1 whitespace-pre-wrap [overflow-wrap:anywhere] @max-[29em]:basis-full'

/** What else is known about it, below the message. */
export const logViewerDataClass = 'mt-0.5 block text-[color:var(--rfr-log-viewer-data-fg,hsl(var(--muted-foreground)))]'

/** Instead of the entries when there are none. */
export const logViewerEmptyClass =
  'flex min-h-0 flex-1 items-center justify-center p-4 text-center text-[length:var(--rfr-log-viewer-empty-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-log-viewer-empty-fg,hsl(var(--muted-foreground)))]'
