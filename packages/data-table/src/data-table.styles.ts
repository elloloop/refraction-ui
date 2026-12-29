import { inputVariants } from '@refraction-ui/input'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a data table reads. A brand sets any of them; each
 * falls back to the theme's tokens.
 */
export const dataTableTokens: TokenContract = {
  name: 'data-table',
  tokens: {
    fg: { variable: '--rfr-data-table-fg', fallback: 'inherit', description: 'Text of the cells' },
    'font-size-sm': { variable: '--rfr-data-table-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the cells, sm' },
    'font-size': { variable: '--rfr-data-table-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the cells, default' },
    'font-size-lg': { variable: '--rfr-data-table-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the cells, lg' },
    border: { variable: '--rfr-data-table-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Lines between the rows' },
    'border-width': { variable: '--rfr-data-table-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the lines' },
    ring: { variable: '--rfr-data-table-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a row, a sort button and a table that scrolls' },
    'padding-x-sm': { variable: '--rfr-data-table-padding-x-sm', fallback: '0.5rem', description: 'Room left and right in a cell, sm' },
    'padding-y-sm': { variable: '--rfr-data-table-padding-y-sm', fallback: '0.25rem', description: 'Room above and below in a cell, sm' },
    'padding-x': { variable: '--rfr-data-table-padding-x', fallback: '0.75rem', description: 'Room left and right in a cell, default' },
    'padding-y': { variable: '--rfr-data-table-padding-y', fallback: '0.5rem', description: 'Room above and below in a cell, default' },
    'padding-x-lg': { variable: '--rfr-data-table-padding-x-lg', fallback: '1rem', description: 'Room left and right in a cell, lg' },
    'padding-y-lg': { variable: '--rfr-data-table-padding-y-lg', fallback: '0.75rem', description: 'Room above and below in a cell, lg' },
    'row-bg-hover': { variable: '--rfr-data-table-row-bg-hover', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill of the row under the pointer' },
    'row-bg-active': { variable: '--rfr-data-table-row-bg-active', fallback: 'hsl(var(--muted))', description: 'Fill of a row while it is pressed' },
    'row-bg-selected': { variable: '--rfr-data-table-row-bg-selected', fallback: 'hsl(var(--muted))', description: 'Fill of a selected row' },
    'head-bg': { variable: '--rfr-data-table-head-bg', fallback: 'transparent', description: 'Fill of the header' },
    'head-fg': { variable: '--rfr-data-table-head-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the header' },
    'head-fg-hover': { variable: '--rfr-data-table-head-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Text of a header that sorts, under the pointer and while it does' },
    'head-border': { variable: '--rfr-data-table-head-border', fallback: 'hsl(var(--border))', description: 'Line under the header' },
    'head-height': { variable: '--rfr-data-table-head-height', fallback: '2.5rem', description: 'Least height of the header' },
    'head-height-sm': { variable: '--rfr-data-table-head-height-sm', fallback: '2rem', description: 'Least height of the header, sm' },
    'head-font-size': { variable: '--rfr-data-table-head-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the header' },
    'head-font-weight': { variable: '--rfr-data-table-head-font-weight', fallback: '500', description: 'Text weight of the header' },
    'filter-bg': { variable: '--rfr-data-table-filter-bg', fallback: 'hsl(var(--background))', description: 'Fill of a filter' },
    'filter-fg': { variable: '--rfr-data-table-filter-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a filter' },
    'filter-placeholder': { variable: '--rfr-data-table-filter-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder of a filter' },
    'filter-border': { variable: '--rfr-data-table-filter-border', fallback: 'hsl(var(--input))', description: 'Outline of a filter' },
    'filter-border-hover': { variable: '--rfr-data-table-filter-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline of a filter under the pointer' },
    'filter-border-width': { variable: '--rfr-data-table-filter-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of a filter' },
    'filter-shadow': { variable: '--rfr-data-table-filter-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a filter' },
    'filter-ring': { variable: '--rfr-data-table-filter-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a filter' },
    'filter-radius': { variable: '--rfr-data-table-filter-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a filter' },
    'filter-height': { variable: '--rfr-data-table-filter-height', fallback: 'calc(var(--input-height,2.5rem)-0.5rem)', description: 'Height of a filter' },
    'filter-font-size': { variable: '--rfr-data-table-filter-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of a filter' },
    'empty-fg': { variable: '--rfr-data-table-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text shown when there are no rows' },
    'empty-padding-y': { variable: '--rfr-data-table-empty-padding-y', fallback: '2.5rem', description: 'Room above and below the text shown when there are no rows' },
    'busy-opacity': { variable: '--rfr-data-table-busy-opacity', fallback: '0.7', description: 'How much is seen of rows that are about to be replaced' },
    'skeleton-bg': { variable: '--rfr-skeleton-bg', fallback: 'hsl(var(--muted-foreground)/0.14)', description: 'Bars that stand for the cells while the first rows load; the same for every skeleton' },
    'skeleton-radius': { variable: '--rfr-skeleton-text-radius', fallback: 'calc(var(--radius)/2)', description: 'Corners of those bars; the same for every skeleton' },
    'caption-fg': { variable: '--rfr-data-table-caption-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the caption' },
    'caption-font-size': { variable: '--rfr-data-table-caption-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the caption' },
    'caption-gap': { variable: '--rfr-data-table-caption-gap', fallback: '0.75rem', description: 'Room between the last row and the caption' },
    'caption-align': { variable: '--rfr-data-table-caption-align', fallback: 'center', description: 'Where the caption stands: `start`, `center` or `end`' },
  },
}

/** Scroll container. A browser gives it the focus while it can scroll. */
export const dataTableContainerClass =
  'relative w-full overflow-auto focus-visible:[outline:2px_solid_var(--rfr-data-table-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

/**
 * Gives the header, the filters, the caption and the pagination the room left
 * and right that the cells of this size have, so that all of them line up. The
 * header of a small table is lower too.
 */
export const dataTableSizeClass = {
  sm: '[--rfr-data-table-padding-x:var(--rfr-data-table-padding-x-sm,0.5rem)] [--rfr-data-table-head-height:var(--rfr-data-table-head-height-sm,2rem)]',
  md: '',
  lg: '[--rfr-data-table-padding-x:var(--rfr-data-table-padding-x-lg,1rem)]',
} as const

export type DataTableSize = keyof typeof dataTableSizeClass

export const tableVariants = cva({
  base: 'w-full caption-bottom border-collapse text-[color:var(--rfr-data-table-fg,inherit)]',
  variants: {
    size: {
      sm: `${dataTableSizeClass.sm} text-[length:var(--rfr-data-table-font-size-sm,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)]`,
      md: 'text-[length:var(--rfr-data-table-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)]',
      lg: `${dataTableSizeClass.lg} text-[length:var(--rfr-data-table-font-size-lg,var(--font-size-base,1rem))] leading-normal`,
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

const headBorder =
  'border-b-[length:var(--rfr-data-table-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-data-table-head-border,hsl(var(--border)))]'

/** Header cell. `filtered` says that the row of filters follows: the line is then under that. */
export const headerVariants = cva({
  base: 'h-[var(--rfr-data-table-head-height,2.5rem)] bg-[var(--rfr-data-table-head-bg,transparent)] px-[var(--rfr-data-table-padding-x,0.75rem)] align-middle text-[length:var(--rfr-data-table-head-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] [font-weight:var(--rfr-data-table-head-font-weight,500)] text-[color:var(--rfr-data-table-head-fg,hsl(var(--muted-foreground)))]',
  variants: {
    sortable: {
      true: '[:where(&)]:relative cursor-pointer select-none transition-colors motion-reduce:transition-none hover:text-[color:var(--rfr-data-table-head-fg-hover,hsl(var(--foreground)))] aria-[sort=ascending]:text-[color:var(--rfr-data-table-head-fg-hover,hsl(var(--foreground)))] aria-[sort=descending]:text-[color:var(--rfr-data-table-head-fg-hover,hsl(var(--foreground)))]',
      false: '',
    },
    filtered: {
      true: '',
      false: headBorder,
    },
  },
  defaultVariants: {
    sortable: 'false',
    filtered: 'false',
  },
})

export const cellVariants = cva({
  base: 'align-middle',
  variants: {
    size: {
      sm: 'px-[var(--rfr-data-table-padding-x-sm,0.5rem)] py-[var(--rfr-data-table-padding-y-sm,0.25rem)]',
      md: 'px-[var(--rfr-data-table-padding-x,0.75rem)] py-[var(--rfr-data-table-padding-y,0.5rem)]',
      lg: 'px-[var(--rfr-data-table-padding-x-lg,1rem)] py-[var(--rfr-data-table-padding-y-lg,0.75rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Body rows: a hairline between rows, none after the last. */
export const rowVariants = cva({
  base: 'border-b-[length:var(--rfr-data-table-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-data-table-border,hsl(var(--border-subtle,var(--border))))] last:border-b-0 transition-colors motion-reduce:transition-none',
  variants: {
    selected: {
      true: 'bg-[var(--rfr-data-table-row-bg-selected,hsl(var(--muted)))]',
      false: 'hover:bg-[var(--rfr-data-table-row-bg-hover,hsl(var(--muted)/0.5))]',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

/** Logical text alignment per column alignment. */
export const dataTableAlignClass = {
  start: 'text-start',
  center: 'text-center',
  end: 'text-end',
} as const

/** Numeric cells: tabular figures, no wrapping. */
export const dataTableNumericClass = 'tabular-nums whitespace-nowrap'

/**
 * Button inside a sortable header: the keyboard-reachable sort control. The
 * whole header cell presses it.
 */
export const dataTableSortButtonClass =
  "group/sort inline-flex cursor-pointer items-center align-top gap-1 rounded-sm text-inherit after:absolute after:inset-0 after:content-[''] focus-visible:[outline:2px_solid_var(--rfr-data-table-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]"

/** In a column aligned to the end the arrow goes before the label, which stays over the values. */
export const dataTableSortButtonEndClass = 'flex-row-reverse'

/**
 * The arrow of a sortable header. It always keeps its room, so that sorting
 * does not move the header, and follows the header's own `aria-sort`. Where
 * nothing can hover it is always there, faint, to say that the header sorts.
 */
export const dataTableSortIconClass =
  'size-3.5 shrink-0 opacity-0 transition-[opacity,transform] motion-reduce:transition-none [th:hover_&]:opacity-60 [@media(hover:none)]:opacity-60 group-focus-visible/sort:opacity-60 [[aria-sort=ascending]_&]:!opacity-100 [[aria-sort=descending]_&]:!opacity-100 [[aria-sort=descending]_&]:rotate-180'

/** The arrow's drawing, for a 24 by 24 view box; it points up. */
export const dataTableSortIconPath = 'M12 19V5m-6 6 6-6 6 6'

/** Cell of the filter row. */
export const dataTableFilterCellClass = `bg-[var(--rfr-data-table-head-bg,transparent)] px-[var(--rfr-data-table-padding-x,0.75rem)] pb-2 align-middle ${headBorder}`

/** Filter field over a column: Input in its small size. */
export const dataTableFilterClass = [
  inputVariants({ size: 'sm' }),
  'min-w-24 font-normal [--rfr-input-padding-x:0.5rem]',
  '[--rfr-input-height-sm:var(--rfr-data-table-filter-height,calc(var(--input-height,2.5rem)-0.5rem))] [--rfr-input-radius:var(--rfr-data-table-filter-radius,calc(var(--radius)-2px))] [--rfr-input-border-width:var(--rfr-data-table-filter-border-width,max(1px,var(--border-width,1px)))] [--rfr-input-font-size-sm:var(--rfr-data-table-filter-font-size,var(--font-size-xs,0.75rem))] [--rfr-input-shadow:var(--rfr-data-table-filter-shadow,var(--shadow-sm))]',
  '[--rfr-input-bg:var(--rfr-data-table-filter-bg,hsl(var(--background)))] [--rfr-input-fg:var(--rfr-data-table-filter-fg,hsl(var(--foreground)))] [--rfr-input-placeholder:var(--rfr-data-table-filter-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [--rfr-input-border:var(--rfr-data-table-filter-border,hsl(var(--input)))] [--rfr-input-border-hover:var(--rfr-data-table-filter-border-hover,hsl(var(--foreground)/0.25))] [--rfr-input-ring:var(--rfr-data-table-filter-ring,hsl(var(--ring)))]',
].join(' ')

/** The one cell shown when there are no rows. */
export const dataTableEmptyClass =
  'px-[var(--rfr-data-table-padding-x,0.75rem)] py-[var(--rfr-data-table-empty-padding-y,2.5rem)] text-center text-[color:var(--rfr-data-table-empty-fg,hsl(var(--muted-foreground)))]'

/** Caption under the table. */
export const dataTableCaptionClass =
  '[text-align:var(--rfr-data-table-caption-align,center)] px-[var(--rfr-data-table-padding-x,0.75rem)] pt-[var(--rfr-data-table-caption-gap,0.75rem)] text-[length:var(--rfr-data-table-caption-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] text-[color:var(--rfr-data-table-caption-fg,hsl(var(--muted-foreground)))]'

/** Rows with a row action: pointer, pressed fill and a focus ring inside the row. */
export const dataTableActionRowClass =
  'cursor-pointer active:bg-[var(--rfr-data-table-row-bg-active,hsl(var(--muted)))] focus-visible:[outline:2px_solid_var(--rfr-data-table-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

/** A row that stands for one that is still loading. */
export const dataTableSkeletonRowClass = 'pointer-events-none'

/** The bar in a cell of such a row. It sits on a line of text, so that the row is as high as one with text. */
export const dataTableSkeletonClass =
  'inline-block h-[0.75em] w-2/3 min-w-6 max-w-40 rounded-[var(--rfr-skeleton-text-radius,calc(var(--radius)/2))] bg-[var(--rfr-skeleton-bg,hsl(var(--muted-foreground)/0.14))] my-[calc((1lh-0.75em)/2)] align-top motion-safe:animate-pulse'

/** Body with rows that are about to be replaced. */
export const dataTableBusyBodyClass =
  'opacity-[var(--rfr-data-table-busy-opacity,0.7)] transition-opacity motion-reduce:transition-none'

/** What a screen reader is told while rows load. */
export const dataTableStatusClass = 'sr-only'

const selectCell = 'relative w-px text-center [@media(pointer:coarse)]:min-w-11'

/** Header cell with the box that selects all rows. It is as wide as the box, and more under a finger. */
export const dataTableSelectHeadClass = `${selectCell} [@media(pointer:coarse)]:h-[max(2.75rem,var(--rfr-data-table-head-height,2.5rem))]`

/** Cell with the box that selects its row. */
export const dataTableSelectCellClass = `${selectCell} [@media(pointer:coarse)]:h-11`

/** On either box: a press anywhere in its cell ticks it. */
export const dataTableSelectBoxClass = "mx-auto [display:flex] after:absolute after:inset-0 after:content-['']"

/** Holds the pagination under the rows, and does not scroll with them. */
export const dataTablePagerClass =
  'border-t-[length:var(--rfr-data-table-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-data-table-border,hsl(var(--border-subtle,var(--border))))] px-[var(--rfr-data-table-padding-x,0.75rem)] py-3'
