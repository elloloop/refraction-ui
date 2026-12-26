import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * What the dialog adds to the palette. The panel's fill, corners and shadow
 * are the dialog's (`--rfr-dialog-*`), the rows and the search field the
 * palette's (`--rfr-menu-*`, `--rfr-command-*`).
 */
export const commandDialogTokens: TokenContract = {
  name: 'command-dialog',
  tokens: {
    width: { variable: '--rfr-command-dialog-width', fallback: '36rem', description: 'Widest it gets' },
    top: { variable: '--rfr-command-dialog-top', fallback: 'max(1rem,14dvh)', description: 'Room above it; its top stays put while the results change' },
    'status-fg': { variable: '--rfr-command-dialog-status-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Status and spinner while searching' },
    'status-font-size': { variable: '--rfr-command-dialog-status-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the status' },
    'description-fg': { variable: '--rfr-command-dialog-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Second line of a row' },
    'description-font-size': { variable: '--rfr-command-dialog-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the second line' },
    'chip-gap': { variable: '--rfr-command-dialog-chip-gap', fallback: '0.375rem', description: 'Room between filters' },
    'chip-height': { variable: '--rfr-command-dialog-chip-height', fallback: '1.75rem', description: 'Height of a filter' },
    'chip-padding-x': { variable: '--rfr-command-dialog-chip-padding-x', fallback: '0.625rem', description: 'Room left and right in a filter' },
    'chip-radius': { variable: '--rfr-command-dialog-chip-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of a filter' },
    'chip-font-size': { variable: '--rfr-command-dialog-chip-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a filter' },
    'chip-border-width': { variable: '--rfr-command-dialog-chip-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a filter' },
    'chip-bg': { variable: '--rfr-command-dialog-chip-bg', fallback: 'transparent', description: 'Filter' },
    'chip-fg': { variable: '--rfr-command-dialog-chip-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Filter text' },
    'chip-border': { variable: '--rfr-command-dialog-chip-border', fallback: 'hsl(var(--border))', description: 'Filter outline' },
    'chip-bg-hover': { variable: '--rfr-command-dialog-chip-bg-hover', fallback: 'hsl(var(--accent))', description: 'Filter under the pointer' },
    'chip-fg-hover': { variable: '--rfr-command-dialog-chip-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Filter text under the pointer' },
    'chip-bg-selected': { variable: '--rfr-command-dialog-chip-bg-selected', fallback: 'hsl(var(--primary))', description: 'Chosen filter' },
    'chip-fg-selected': { variable: '--rfr-command-dialog-chip-fg-selected', fallback: 'hsl(var(--primary-foreground))', description: 'Text and check of the chosen filter' },
    'chip-border-selected': { variable: '--rfr-command-dialog-chip-border-selected', fallback: 'hsl(var(--primary))', description: 'Outline of the chosen filter' },
    'chip-ring': { variable: '--rfr-command-dialog-chip-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a filter' },
  },
}

/**
 * Added to the dialog's panel. Size and room go through the dialog's own
 * properties, so a class passed to the panel still wins. The top edge is fixed
 * instead of the middle: otherwise the field moves with every result that
 * comes or goes.
 */
export const commandDialogContentClass =
  '[--rfr-dialog-width:var(--rfr-command-dialog-width,36rem)] [--rfr-dialog-padding-x:0px] [--rfr-dialog-padding-y:0px] [--rfr-dialog-gap:0px] top-[var(--rfr-command-dialog-top,max(1rem,14dvh))]! translate-y-0! overflow-hidden motion-reduce:transition-none motion-reduce:duration-0'

/** Row that holds the palette's search field and, at its end, the status. The line is drawn once, by this row. */
export const commandDialogInputRowClass =
  'flex shrink-0 items-center border-b border-solid border-[color:var(--rfr-menu-separator-bg,hsl(var(--border)))] *:first:min-w-0 *:first:flex-1 *:first:border-b-0'

/** Row of filter chips under the input. */
export const commandDialogFiltersClass =
  'flex shrink-0 flex-wrap gap-[var(--rfr-command-dialog-chip-gap,0.375rem)] border-b border-solid border-[color:var(--rfr-menu-separator-bg,hsl(var(--border)))] px-[calc(var(--rfr-menu-padding-x,0.25rem)_+_var(--rfr-menu-item-padding-x,0.5rem))] py-2'

/**
 * One filter chip. Selection is shown by fill, weight, a check mark and
 * `aria-checked` — never by colour alone.
 */
export const commandDialogFilterChipVariants = cva({
  base: [
    'relative inline-flex min-h-[var(--rfr-command-dialog-chip-height,1.75rem)] cursor-default items-center gap-1 rounded-[var(--rfr-command-dialog-chip-radius,var(--radius-pill,9999px))] border-[length:var(--rfr-command-dialog-chip-border-width,max(1px,var(--border-width,1px)))] border-solid px-[var(--rfr-command-dialog-chip-padding-x,0.625rem)] text-[length:var(--rfr-command-dialog-chip-font-size,var(--font-size-xs,0.75rem))] leading-4',
    'transition-colors motion-reduce:transition-none',
    'focus-visible:[outline:2px_solid_var(--rfr-command-dialog-chip-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
    // The chip is small, the place to touch it is not.
    'after:absolute after:-inset-x-0.5 after:-inset-y-1.5',
  ].join(' '),
  variants: {
    selected: {
      true: 'border-[color:var(--rfr-command-dialog-chip-border-selected,hsl(var(--primary)))] bg-[var(--rfr-command-dialog-chip-bg-selected,hsl(var(--primary)))] font-semibold text-[color:var(--rfr-command-dialog-chip-fg-selected,hsl(var(--primary-foreground)))]',
      false:
        'border-[color:var(--rfr-command-dialog-chip-border,hsl(var(--border)))] bg-[var(--rfr-command-dialog-chip-bg,transparent)] font-medium text-[color:var(--rfr-command-dialog-chip-fg,hsl(var(--popover-foreground)))] hover:bg-[var(--rfr-command-dialog-chip-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-command-dialog-chip-fg-hover,hsl(var(--accent-foreground)))]',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

/** Text column inside a result row. */
export const commandDialogItemTextClass = 'flex min-w-0 flex-col'

/**
 * Secondary line of a result row, in the row's own colour while it is highlighted. The letters that
 * match the search are in the colour of the first line: in the muted one their weight alone is easy to miss.
 */
export const commandDialogItemDescriptionClass =
  '[--rfr-highlight-text-fg:var(--rfr-menu-match-fg,var(--rfr-menu-fg,hsl(var(--popover-foreground))))] [[data-selected]_&]:[--rfr-highlight-text-fg:var(--rfr-menu-match-fg,currentColor)] truncate text-[length:var(--rfr-command-dialog-description-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-command-dialog-description-fg,hsl(var(--muted-foreground)))] [[data-selected]_&]:text-current'

/** Leading icon slot of a result row. */
export const commandDialogItemIconClass =
  'flex shrink-0 items-center text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))] [[data-selected]_&]:text-current'

/**
 * "Searching…" at the end of the search field's row, so the results stay where
 * they are while the next ones load.
 */
export const commandDialogLoadingClass =
  'flex shrink-0 items-center gap-[var(--rfr-menu-item-gap,0.5rem)] pr-[calc(var(--rfr-menu-padding-x,0.25rem)_+_var(--rfr-menu-item-padding-x,0.5rem))] text-[length:var(--rfr-command-dialog-status-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-command-dialog-status-fg,hsl(var(--muted-foreground)))]'

/** Spinner beside the status; stops spinning under reduced motion. */
export const commandDialogSpinnerClass =
  'size-3.5 shrink-0 animate-spin rounded-full border-2 border-current border-t-transparent motion-reduce:animate-none'
