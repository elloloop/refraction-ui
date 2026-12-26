/**
 * @refraction-ui/pagination — headless pagination.
 *
 * Owns the *behavior* of page navigation: the windowed page range with
 * ellipses, current-page clamping, and prev/next edge semantics. It has NO UI
 * opinion — adapters render the controls and spread the ARIA objects.
 */

/** One entry of the computed page range: a page number or an ellipsis gap. */
export type PaginationItem =
  | { type: 'page'; page: number }
  | { type: 'ellipsis'; id: 'start' | 'end' }

/** Options for {@link createPagination}. */
export interface PaginationConfig {
  /** Current page (1-based). Clamped into `[1, totalPages]`. */
  page?: number
  /** Total number of pages. Values < 1 behave as 1. */
  totalPages?: number
  /** Pages shown on each side of the current page (default 1). */
  siblingCount?: number
  /** Pages always shown at the start and at the end (default 1). */
  boundaryCount?: number
  /** What a screen reader calls a numbered page button (default `'Page 3'`). */
  pageLabel?: (page: number) => string
  /** Accessible label for the nav landmark (default `'Pagination'`). */
  ariaLabel?: string
}

/** The computed view of a pagination control. */
export interface PaginationAPI {
  /** ARIA attributes for the root element (`role="navigation"`). */
  ariaProps: Record<string, string | number | boolean>
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
  /** Current page after clamping (1-based). */
  page: number
  /** Total number of pages (>= 1). */
  totalPages: number
  /** Windowed range of pages and ellipses to render. */
  items: PaginationItem[]
  /** Whether "previous" navigation is possible. */
  canGoPrevious: boolean
  /** Whether "next" navigation is possible. */
  canGoNext: boolean
  /** Target page for the previous control (clamped). */
  previousPage: number
  /** Target page for the next control (clamped). */
  nextPage: number
  /** ARIA attributes for a numbered page button: its name, and `aria-current` on the current page. */
  getPageAria(page: number): Record<string, string | number | boolean>
  /** ARIA attributes for the previous control. */
  getPreviousAria(): Record<string, string | number | boolean>
  /** ARIA attributes for the next control. */
  getNextAria(): Record<string, string | number | boolean>
}

/** Clamp a 1-based page number into `[1, max(totalPages, 1)]`. */
export function clampPage(page: number, totalPages: number): number {
  const total = Math.max(1, Math.floor(totalPages))
  if (Number.isNaN(page)) return 1
  return Math.min(Math.max(1, Math.floor(page)), total)
}

function pageRange(start: number, end: number): PaginationItem[] {
  const items: PaginationItem[] = []
  for (let page = start; page <= end; page++) items.push({ type: 'page', page })
  return items
}

/**
 * Compute the windowed page range with ellipses.
 *
 * Always shows `boundaryCount` pages at the start and at the end plus
 * `siblingCount` pages on each side of the current page. An ellipsis stands for
 * two pages or more: a single one is shown instead. The number of items stays
 * the same from page to page, so that the controls do not move.
 */
export function getPaginationItems(
  current: number,
  totalPages: number,
  siblingCount = 1,
  boundaryCount = 1,
): PaginationItem[] {
  const total = Math.max(0, Math.floor(totalPages))
  // Both ends, the current page with its siblings, and 2 ellipses.
  if (total <= boundaryCount * 2 + siblingCount * 2 + 3) return pageRange(1, total)

  const page = clampPage(current, total)
  const start = pageRange(1, boundaryCount)
  const end = pageRange(total - boundaryCount + 1, total)
  // The pages from an end to the current one and its siblings, with one in place of the ellipsis.
  const run = boundaryCount + siblingCount * 2 + 2

  if (page - siblingCount <= boundaryCount + 2) {
    return [...pageRange(1, run), { type: 'ellipsis', id: 'end' }, ...end]
  }
  if (page + siblingCount >= total - boundaryCount - 1) {
    return [...start, { type: 'ellipsis', id: 'start' }, ...pageRange(total - run + 1, total)]
  }
  return [
    ...start,
    { type: 'ellipsis', id: 'start' },
    ...pageRange(page - siblingCount, page + siblingCount),
    { type: 'ellipsis', id: 'end' },
    ...end,
  ]
}

/**
 * createPagination — the framework-agnostic view of a pagination control:
 * ARIA objects for the nav landmark and controls, plus the clamped
 * current/total and prev/next edge semantics. Adapters own the page state
 * (controlled/uncontrolled) and call this per render.
 */
export function createPagination(config: PaginationConfig = {}): PaginationAPI {
  const totalPages = Math.max(1, Math.floor(config.totalPages ?? 1))
  const page = clampPage(config.page ?? 1, totalPages)
  const siblingCount = Math.max(0, Math.floor(config.siblingCount ?? 1))
  const boundaryCount = Math.max(0, Math.floor(config.boundaryCount ?? 1))
  const pageLabel = config.pageLabel ?? ((p: number) => `Page ${p}`)

  const canGoPrevious = page > 1
  const canGoNext = page < totalPages

  return {
    ariaProps: {
      role: 'navigation',
      'aria-label': config.ariaLabel ?? 'Pagination',
    },
    dataAttributes: {
      'data-page': String(page),
      'data-total-pages': String(totalPages),
    },
    page,
    totalPages,
    items: getPaginationItems(page, totalPages, siblingCount, boundaryCount),
    canGoPrevious,
    canGoNext,
    previousPage: canGoPrevious ? page - 1 : page,
    nextPage: canGoNext ? page + 1 : page,
    getPageAria(p): Record<string, string | number | boolean> {
      return { 'aria-label': pageLabel(p), ...(p === page && { 'aria-current': 'page' }) }
    },
    getPreviousAria(): Record<string, string | number | boolean> {
      return { 'aria-label': 'Previous page' }
    },
    getNextAria(): Record<string, string | number | boolean> {
      return { 'aria-label': 'Next page' }
    },
  }
}
