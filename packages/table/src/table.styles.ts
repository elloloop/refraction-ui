import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a table reads. A brand sets any of them; each falls back to the theme's tokens. */
export const tableTokens: TokenContract = {
  name: 'table',
  tokens: {
    fg: { variable: '--rfr-table-fg', fallback: 'inherit', description: 'Text of the cells' },
    'font-size': { variable: '--rfr-table-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the cells' },
    border: { variable: '--rfr-table-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Lines between the rows and under the header' },
    'border-width': { variable: '--rfr-table-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the lines' },
    'row-bg-selected': { variable: '--rfr-table-row-bg-selected', fallback: 'hsl(var(--muted))', description: 'Fill of a selected row' },
    ring: { variable: '--rfr-table-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a table that scrolls sideways' },
    'padding-x': { variable: '--rfr-table-padding-x', fallback: '0.75rem', description: 'Room left and right in a cell' },
    'padding-y': { variable: '--rfr-table-padding-y', fallback: '0.625rem', description: 'Room above and below in a cell' },
    'padding-x-compact': { variable: '--rfr-table-padding-x-compact', fallback: '0.5rem', description: 'Room left and right in a cell, compact' },
    'padding-y-compact': { variable: '--rfr-table-padding-y-compact', fallback: '0.375rem', description: 'Room above and below in a cell, compact' },
    'head-bg': { variable: '--rfr-table-head-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill of the header' },
    'head-fg': { variable: '--rfr-table-head-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the header' },
    'head-font-size': { variable: '--rfr-table-head-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the header' },
    'head-font-weight': { variable: '--rfr-table-head-font-weight', fallback: '500', description: 'Text weight of the header' },
    'head-eyebrow-font-size': { variable: '--rfr-table-head-eyebrow-font-size', fallback: '0.6875rem', description: 'Text size of the header, eyebrow' },
    'head-eyebrow-font-weight': { variable: '--rfr-table-head-eyebrow-font-weight', fallback: '600', description: 'Text weight of the header, eyebrow' },
    'head-height': { variable: '--rfr-table-head-height', fallback: '2.25rem', description: 'Least height of the header' },
    'head-height-compact': { variable: '--rfr-table-head-height-compact', fallback: '2rem', description: 'Least height of the header, compact' },
    'caption-fg': { variable: '--rfr-table-caption-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the caption' },
    'caption-font-size': { variable: '--rfr-table-caption-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the caption' },
    'caption-gap': { variable: '--rfr-table-caption-gap', fallback: '0.75rem', description: 'Room between the last row and the caption' },
    'caption-align': { variable: '--rfr-table-caption-align', fallback: 'center', description: 'Where the caption stands: `start`, `center` or `end`' },
  },
}

/**
 * Scroll container: a wide table scrolls inside it instead of the page. A
 * browser gives it the focus while it can scroll; the ring stays inside, where
 * a rounded parent does not cut it. With a caption it is also what the caption
 * measures itself by.
 */
export const tableContainerClass =
  'relative w-full overflow-x-auto focus-visible:[outline:2px_solid_var(--rfr-table-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] [&:has(caption)]:[container-type:inline-size]'

/** The `<table>`. `fixed` pins column widths to the header row. */
export const tableRootVariants = cva({
  base: 'w-full caption-bottom border-collapse text-[color:var(--rfr-table-fg,inherit)] text-[length:var(--rfr-table-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)]',
  variants: {
    fixed: {
      true: 'table-fixed',
      false: '',
    },
  },
  defaultVariants: {
    fixed: 'false',
  },
})

/** Caption under the table. */
export const tableCaptionClass =
  '[text-align:var(--rfr-table-caption-align,center)] pt-[var(--rfr-table-caption-gap,0.75rem)] text-[color:var(--rfr-table-caption-fg,hsl(var(--muted-foreground)))] text-[length:var(--rfr-table-caption-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)]'

/**
 * The words of the caption. As wide as what is in view and held there, so a
 * caption under a wide table does not scroll away with it.
 */
export const tableCaptionTextClass = 'sticky start-0 block w-[100cqw] px-[var(--rfr-table-padding-x,0.75rem)]'

/** Body rows: a hairline between rows, none after the last. */
export const tableRowClass =
  'border-b-[length:var(--rfr-table-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-table-border,hsl(var(--border-subtle,var(--border))))] last:border-b-0'

/** A body row. `selected` fills it. */
export const tableRowVariants = cva({
  base: tableRowClass,
  variants: {
    selected: {
      true: 'bg-[var(--rfr-table-row-bg-selected,hsl(var(--muted)))]',
      false: '',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

const align = {
  start: 'text-start',
  center: 'text-center',
  end: 'text-end',
}

/** Header cell: subtle surface, rule under it. */
export const tableHeadVariants = cva({
  base: 'border-b-[length:var(--rfr-table-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-table-border,hsl(var(--border-subtle,var(--border))))] bg-[var(--rfr-table-head-bg,hsl(var(--surface-subtle,var(--muted))))] align-middle text-[color:var(--rfr-table-head-fg,hsl(var(--muted-foreground)))] leading-[calc(1/0.75)]',
  variants: {
    align,
    tone: {
      default: 'text-[length:var(--rfr-table-head-font-size,var(--font-size-xs,0.75rem))] [font-weight:var(--rfr-table-head-font-weight,500)]',
      eyebrow: 'text-[length:var(--rfr-table-head-eyebrow-font-size,0.6875rem)] [font-weight:var(--rfr-table-head-eyebrow-font-weight,600)] uppercase tracking-wider',
    },
    density: {
      compact: 'h-[var(--rfr-table-head-height-compact,2rem)] px-[var(--rfr-table-padding-x-compact,0.5rem)]',
      default: 'h-[var(--rfr-table-head-height,2.25rem)] px-[var(--rfr-table-padding-x,0.75rem)]',
    },
  },
  defaultVariants: {
    align: 'start',
    tone: 'default',
    density: 'default',
  },
})

/** Data cell. */
export const tableCellVariants = cva({
  base: 'align-middle',
  variants: {
    align,
    density: {
      compact: 'px-[var(--rfr-table-padding-x-compact,0.5rem)] py-[var(--rfr-table-padding-y-compact,0.375rem)]',
      default: 'px-[var(--rfr-table-padding-x,0.75rem)] py-[var(--rfr-table-padding-y,0.625rem)]',
    },
    numeric: {
      true: 'tabular-nums whitespace-nowrap',
      false: '',
    },
  },
  defaultVariants: {
    align: 'start',
    density: 'default',
    numeric: 'false',
  },
})
