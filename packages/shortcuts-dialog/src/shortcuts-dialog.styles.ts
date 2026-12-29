import { inputVariants } from '@refraction-ui/input'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * What the list of shortcuts adds to the dialog. The panel is the dialog's
 * (`--rfr-dialog-*`), the search field follows Input (`--rfr-input-*`) and the
 * keys are Keycaps.
 */
export const shortcutsDialogTokens: TokenContract = {
  name: 'shortcuts-dialog',
  tokens: {
    width: { variable: '--rfr-shortcuts-dialog-width', fallback: '42rem', description: 'Widest it gets' },
    top: { variable: '--rfr-shortcuts-dialog-top', fallback: 'max(1rem,7.5dvh)', description: 'Room above it, and the least below it; its top stays put while the search changes the list' },
    'search-height': { variable: '--rfr-shortcuts-dialog-search-height', fallback: '2.75rem', description: 'Height of the search field' },
    'section-gap': { variable: '--rfr-shortcuts-dialog-section-gap', fallback: '1.5rem', description: 'Room between groups' },
    'heading-fg': { variable: '--rfr-shortcuts-dialog-heading-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Heading of a group' },
    'heading-font-size': { variable: '--rfr-shortcuts-dialog-heading-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a heading' },
    'heading-font-weight': { variable: '--rfr-shortcuts-dialog-heading-font-weight', fallback: '600', description: 'Weight of a heading' },
    'row-fg': { variable: '--rfr-shortcuts-dialog-row-fg', fallback: 'inherit', description: 'What a shortcut does' },
    'row-font-size': { variable: '--rfr-shortcuts-dialog-row-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a row' },
    'row-padding-y': { variable: '--rfr-shortcuts-dialog-row-padding-y', fallback: '0.5rem', description: 'Room above and below in a row' },
    'row-border': { variable: '--rfr-shortcuts-dialog-row-border', fallback: 'hsl(var(--border))', description: 'Line between rows' },
    'alternative-fg': { variable: '--rfr-shortcuts-dialog-alternative-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The word between two ways to press it' },
    'empty-fg': { variable: '--rfr-shortcuts-dialog-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Line shown when nothing matches' },
    'close-fg': { variable: '--rfr-shortcuts-dialog-close-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Close button' },
    'close-fg-hover': { variable: '--rfr-shortcuts-dialog-close-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Close button under the pointer' },
    'close-bg-hover': { variable: '--rfr-shortcuts-dialog-close-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of the close button under the pointer' },
    'close-radius': { variable: '--rfr-shortcuts-dialog-close-radius', fallback: 'var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))', description: 'Corners of the close button' },
    ring: { variable: '--rfr-shortcuts-dialog-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the close button and of the list' },
  },
}

/**
 * Added to the dialog's panel: wider, and only the list scrolls. The top edge
 * is fixed instead of the middle: otherwise the search field moves with every
 * row that comes or goes.
 */
export const shortcutsDialogContentClass =
  '[--rfr-dialog-width:var(--rfr-shortcuts-dialog-width,42rem)] top-[var(--rfr-shortcuts-dialog-top,max(1rem,7.5dvh))]! translate-y-0! max-h-[calc(100dvh-2*var(--rfr-shortcuts-dialog-top,max(1rem,7.5dvh)))] grid-rows-[auto_auto_minmax(0,1fr)] overflow-hidden motion-reduce:transition-none'

/** Heading block, at the start on every width; leaves room for the close button at its end. */
export const shortcutsDialogHeaderClass = 'pe-10 text-start!'

/** Holds the search field and, at its end, the button that empties it. */
export const shortcutsDialogSearchFieldClass = 'relative'

/**
 * The search field: an Input, tall enough (44 px) to be an easy touch target.
 * The browser's own clear cross differs from one browser to the next and some
 * have none, so it is hidden and the dialog draws its own.
 */
export const shortcutsDialogSearchClass = `${inputVariants()} [--rfr-input-height:var(--rfr-shortcuts-dialog-search-height,2.75rem)] [&:not(:placeholder-shown)]:pe-10 [&::-webkit-search-cancel-button]:appearance-none`

/** Empties the search: drawn 24 px, pressed within 44. */
export const shortcutsDialogClearClass =
  'absolute end-3 top-1/2 inline-flex h-6 w-6 -translate-y-1/2 items-center justify-center rounded-[var(--rfr-shortcuts-dialog-close-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))] text-[color:var(--rfr-shortcuts-dialog-close-fg,hsl(var(--muted-foreground)))] outline-none before:absolute before:-inset-2.5 hover:bg-[var(--rfr-shortcuts-dialog-close-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-shortcuts-dialog-close-fg-hover,hsl(var(--accent-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-shortcuts-dialog-ring,hsl(var(--ring)))]'

/** Scrolling list of sections. It reaches the panel's edges, so its scrollbar does too and no row is cut off short of them. */
export const shortcutsDialogListClass =
  'mx-[calc(var(--rfr-dialog-padding-x,var(--card-padding,1.5rem))*-1)] mb-[calc(var(--rfr-dialog-padding-y,var(--card-padding,1.5rem))*-1)] min-h-0 space-y-[var(--rfr-shortcuts-dialog-section-gap,1.5rem)] overflow-y-auto overscroll-contain px-[var(--rfr-dialog-padding-x,var(--card-padding,1.5rem))] pb-[var(--rfr-dialog-padding-y,var(--card-padding,1.5rem))] focus-visible:[outline:2px_solid_var(--rfr-shortcuts-dialog-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

/** A group section. */
export const shortcutsDialogSectionClass = 'space-y-1'

/** A group heading, as written. Its size and weight mark it as a heading, not colour alone. */
export const shortcutsDialogGroupHeadingClass =
  'break-words text-[length:var(--rfr-shortcuts-dialog-heading-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-shortcuts-dialog-heading-font-weight,600)] text-[color:var(--rfr-shortcuts-dialog-heading-fg,hsl(var(--muted-foreground)))]'

/** Rows of a section: a line between them, none around them, so they stand under their heading. */
export const shortcutsDialogRowsClass =
  'divide-y divide-solid divide-[color:var(--rfr-shortcuts-dialog-row-border,hsl(var(--border)))]'

/** One row: what the shortcut does, then its keys, which go below it where there is no room. */
export const shortcutsDialogRowClass =
  'flex flex-wrap items-center justify-between gap-x-6 gap-y-1.5 py-[var(--rfr-shortcuts-dialog-row-padding-y,0.5rem)]'

/** A row's description. */
export const shortcutsDialogDescriptionClass =
  'min-w-0 break-words text-[length:var(--rfr-shortcuts-dialog-row-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-shortcuts-dialog-row-fg,inherit)]'

/** Every combo of a row, separated by the `alternative` word. */
export const shortcutsDialogCombosClass = 'inline-flex flex-wrap items-center gap-2'

/** The keys of one combo. */
export const shortcutsDialogComboClass = 'inline-flex items-center gap-1'

/** The word between alternative combos ("or"). */
export const shortcutsDialogAlternativeClass =
  'text-[length:var(--font-size-xs,0.75rem)] leading-4 text-[color:var(--rfr-shortcuts-dialog-alternative-fg,hsl(var(--muted-foreground)))]'

/** Shown when nothing matches the search. */
export const shortcutsDialogEmptyClass =
  'py-8 text-center text-[length:var(--rfr-shortcuts-dialog-row-font-size,var(--font-size-sm,0.875rem))] leading-5 text-balance text-[color:var(--rfr-shortcuts-dialog-empty-fg,hsl(var(--muted-foreground)))]'

/**
 * Close button: an icon-only control with a 44 px hit area. Its fill and ring
 * are smaller than that, so they do not crowd the corner, and the cross ends
 * where the rows end, on the line of the title.
 */
export const shortcutsDialogCloseVariants = cva({
  base: 'absolute end-[calc(var(--rfr-dialog-padding-x,var(--card-padding,1.5rem))-1.0625rem)] top-[calc(var(--rfr-dialog-padding-y,var(--card-padding,1.5rem))-0.6875rem)] isolate inline-flex h-11 w-11 items-center justify-center outline-none rounded-[var(--rfr-shortcuts-dialog-close-radius,var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px))))] text-[color:var(--rfr-shortcuts-dialog-close-fg,hsl(var(--muted-foreground)))] transition-colors before:absolute before:inset-1 before:-z-10 before:rounded-[inherit] before:transition-colors hover:text-[color:var(--rfr-shortcuts-dialog-close-fg-hover,hsl(var(--accent-foreground)))] hover:before:bg-[var(--rfr-shortcuts-dialog-close-bg-hover,hsl(var(--accent)))] focus-visible:before:[outline:2px_solid_var(--rfr-shortcuts-dialog-ring,hsl(var(--ring)))] motion-reduce:transition-none motion-reduce:before:transition-none',
})
