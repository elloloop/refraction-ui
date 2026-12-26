import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import {
  createPagination,
  paginationVariants,
  paginationItemVariants,
  paginationArrowClass,
  paginationEllipsisClass,
} from '@refraction-ui/pagination'

export interface PaginationProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onChange'> {
  /** Current page, 1-based (controlled). Pair with `onPageChange`. */
  page?: number
  /** Initial page for uncontrolled usage (default 1). */
  defaultPage?: number
  /** Total number of pages (default 1). Nothing is drawn while there are none. */
  totalPages?: number
  /** Pages shown on each side of the current page (default 1). */
  siblingCount?: number
  /** Pages always shown at the start and at the end (default 1). */
  boundaryCount?: number
  /** Whether previous and next are shown (default true). */
  showControls?: boolean
  /** Text of the previous control (default 'Previous'), which also names it. `null` leaves the arrow alone. */
  previousLabel?: React.ReactNode
  /** Text of the next control (default 'Next'), which also names it. `null` leaves the arrow alone. */
  nextLabel?: React.ReactNode
  /** Your own arrow for the previous control. */
  previousIcon?: React.ReactNode
  /** Your own arrow for the next control. */
  nextIcon?: React.ReactNode
  /** What stands where pages are left out (default '…'). */
  ellipsisIcon?: React.ReactNode
  /** What a screen reader calls a page number (default 'Page 3'). */
  pageLabel?: (page: number) => string
  /** Called with the target page when a control is activated. */
  onPageChange?: (page: number) => void
  /** Disables every control. */
  disabled?: boolean
}

interface ControlProps {
  side: 'previous' | 'next'
  label: React.ReactNode
  icon: React.ReactNode
  aria: Record<string, string | number | boolean>
  disabled: boolean
  onClick: () => void
}

/** The previous or the next control: an arrow, and a text on the inner side of it. */
function Control({ side, label, icon, aria, disabled, onClick }: ControlProps) {
  const iconOnly = label === null || label === ''
  const arrow = icon ?? (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={paginationArrowClass}
    >
      <path d={side === 'previous' ? 'm15 18-6-6 6-6' : 'm9 18 6-6-6-6'} />
    </svg>
  )
  return (
    <button
      type="button"
      // A text of the app's own is the name: a screen reader says the words that are seen.
      {...(iconOnly || label === undefined ? aria : undefined)}
      disabled={disabled}
      className={paginationItemVariants({ part: iconOnly ? 'icon' : side })}
      onClick={onClick}
    >
      {side === 'previous' && arrow}
      {!iconOnly && (label ?? (side === 'previous' ? 'Previous' : 'Next'))}
      {side === 'next' && arrow}
    </button>
  )
}

/**
 * Pagination — page navigation with a windowed page range and ellipses.
 *
 * Renders `role="navigation"` with previous/next controls and numbered page
 * buttons (`aria-current="page"` on the current page). Range computation,
 * clamping, edge semantics, and ARIA come from the headless
 * `@refraction-ui/pagination` core. Pass `children` to render fully custom
 * controls instead of the generated ones.
 */
export const Pagination = React.forwardRef<HTMLDivElement, PaginationProps>(
  function Pagination(
    {
      className,
      page: controlledPage,
      defaultPage,
      totalPages = 1,
      siblingCount = 1,
      boundaryCount = 1,
      showControls = true,
      previousLabel,
      nextLabel,
      previousIcon,
      nextIcon,
      ellipsisIcon = '…',
      pageLabel,
      onPageChange,
      disabled = false,
      children,
      ...props
    },
    ref,
  ) {
    const isControlled = controlledPage !== undefined
    const [internalPage, setInternalPage] = React.useState(defaultPage ?? 1)

    const api = createPagination({
      page: isControlled ? controlledPage : internalPage,
      totalPages,
      siblingCount,
      boundaryCount,
      pageLabel,
    })

    const goTo = (target: number) => {
      if (disabled || target === api.page) return
      if (!isControlled) setInternalPage(target)
      onPageChange?.(target)
    }

    if (totalPages < 1 && !children) return null

    return (
      <div
        ref={ref}
        className={cn(paginationVariants(), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {children ?? (
          <>
            {showControls && (
              <Control
                side="previous"
                label={previousLabel}
                icon={previousIcon}
                aria={api.getPreviousAria()}
                disabled={disabled || !api.canGoPrevious}
                onClick={() => goTo(api.previousPage)}
              />
            )}
            {api.items.map((item) =>
              item.type === 'ellipsis' ? (
                <span
                  key={`ellipsis-${item.id}`}
                  aria-hidden="true"
                  className={paginationEllipsisClass}
                >
                  {ellipsisIcon}
                </span>
              ) : (
                <button
                  key={item.page}
                  type="button"
                  {...api.getPageAria(item.page)}
                  disabled={disabled}
                  data-state={item.page === api.page ? 'current' : 'default'}
                  className={paginationItemVariants({
                    part: 'page',
                    state: item.page === api.page ? 'current' : 'default',
                  })}
                  onClick={() => goTo(item.page)}
                >
                  {item.page}
                </button>
              ),
            )}
            {showControls && (
              <Control
                side="next"
                label={nextLabel}
                icon={nextIcon}
                aria={api.getNextAria()}
                disabled={disabled || !api.canGoNext}
                onClick={() => goTo(api.nextPage)}
              />
            )}
          </>
        )}
      </div>
    )
  },
)
