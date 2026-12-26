import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a pagination reads on top of Button's own. Its controls
 * are outline buttons: corners, outline, fill, weight and focus ring follow
 * `--rfr-button-*`, which a brand can also set on the pagination alone.
 */
export const paginationTokens: TokenContract = {
  name: 'pagination',
  tokens: {
    justify: { variable: '--rfr-pagination-justify', fallback: 'flex-start', description: 'Where the row of controls stands, such as `center` or `flex-end`' },
    gap: { variable: '--rfr-pagination-gap', fallback: '0.25rem', description: 'Room between the controls' },
    height: { variable: '--rfr-pagination-height', fallback: 'max(1.5rem,calc(var(--input-height,2.5rem)-0.25rem))', description: 'Height of a control, and the least width of a page number' },
    'padding-x': { variable: '--rfr-pagination-padding-x', fallback: '0.75rem', description: 'Room left and right in a control; less by 0.25rem on the side of its arrow' },
    'page-padding-x': { variable: '--rfr-pagination-page-padding-x', fallback: 'var(--rfr-pagination-padding-x,0.5rem)', description: 'Room left and right of a page number' },
    'font-size': { variable: '--rfr-pagination-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'current-bg': { variable: '--rfr-pagination-current-bg', fallback: 'var(--rfr-button-bg,hsl(var(--primary)))', description: 'Fill of the current page' },
    'current-fg': { variable: '--rfr-pagination-current-fg', fallback: 'var(--rfr-button-fg,hsl(var(--primary-foreground)))', description: 'Number of the current page' },
    'current-border': { variable: '--rfr-pagination-current-border', fallback: 'transparent', description: 'Outline of the current page' },
    'ellipsis-fg': { variable: '--rfr-pagination-ellipsis-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The dots where pages are left out' },
  },
}

/** Row of pagination controls. It goes on in the next line where it does not fit. */
export const paginationVariants = cva({
  base: 'flex flex-wrap items-center [:where(&)]:[justify-content:var(--rfr-pagination-justify,flex-start)] gap-[var(--rfr-pagination-gap,0.25rem)]',
})

/**
 * A pagination button. `part` says which: previous or next, with its arrow
 * nearer to the edge than its text, one of them as an arrow alone (`icon`), or a
 * page number. The `state` variant carries the current-page treatment so
 * adapters never inline these classes.
 */
export const paginationItemVariants = cva({
  base: [
    buttonVariants({ variant: 'outline' }),
    'h-[var(--rfr-pagination-height,max(1.5rem,calc(var(--input-height,2.5rem)-0.25rem)))] min-w-[var(--rfr-pagination-height,max(1.5rem,calc(var(--input-height,2.5rem)-0.25rem)))]',
    // Digits of one width: a number that changes does not move its neighbours.
    'text-[length:var(--rfr-pagination-font-size,var(--font-size-sm,0.875rem))] tabular-nums',
  ].join(' '),
  variants: {
    part: {
      control: 'px-[var(--rfr-pagination-padding-x,0.75rem)]',
      previous: 'gap-1 pe-[var(--rfr-pagination-padding-x,0.75rem)] ps-[max(0px,calc(var(--rfr-pagination-padding-x,0.75rem)-0.25rem))]',
      next: 'gap-1 pe-[max(0px,calc(var(--rfr-pagination-padding-x,0.75rem)-0.25rem))] ps-[var(--rfr-pagination-padding-x,0.75rem)]',
      icon: 'px-0',
      page: 'px-[var(--rfr-pagination-page-padding-x,var(--rfr-pagination-padding-x,0.5rem))]',
    },
    state: {
      // The page a person is on: filled, in the same box, and it does not answer the pointer.
      current: [
        'cursor-default [--rfr-button-border:var(--rfr-pagination-current-border,transparent)]',
        '[--rfr-button-outline-bg:var(--rfr-pagination-current-bg,var(--rfr-button-bg,hsl(var(--primary))))] [--rfr-button-outline-bg-hover:var(--rfr-pagination-current-bg,var(--rfr-button-bg,hsl(var(--primary))))]',
        '[--rfr-button-outline-fg:var(--rfr-pagination-current-fg,var(--rfr-button-fg,hsl(var(--primary-foreground))))] [--rfr-button-outline-fg-hover:var(--rfr-pagination-current-fg,var(--rfr-button-fg,hsl(var(--primary-foreground))))]',
      ].join(' '),
      default: '',
    },
  },
  defaultVariants: {
    part: 'control',
    state: 'default',
  },
})

/** The arrow of previous and next, which points the other way in a right-to-left page. */
export const paginationArrowClass = 'size-4 rtl:rotate-180'

/** Ellipsis gap between page numbers (not interactive). */
export const paginationEllipsisClass =
  'inline-flex h-[var(--rfr-pagination-height,max(1.5rem,calc(var(--input-height,2.5rem)-0.25rem)))] min-w-[var(--rfr-pagination-height,max(1.5rem,calc(var(--input-height,2.5rem)-0.25rem)))] select-none items-center justify-center text-[length:var(--rfr-pagination-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-pagination-ellipsis-fg,hsl(var(--muted-foreground)))]'
