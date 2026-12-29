import * as React from 'react'
import {
  reorder,
  getNextOrderIndex,
  isSortableMoveKey,
  followSortableTouch,
  sortableMovedLabel,
  DEFAULT_SORTABLE_GRIP_LABEL,
  createSortableList,
  sortableListVariants,
  sortableListRowVariants,
  sortableListGripClass,
  sortableListContentClass,
} from '@refraction-ui/sortable-list'
import { cn, createLiveRegion, type LiveRegion } from '@refraction-ui/shared'

/** Props injected into each rendered row via renderItem. */
export interface DragHandleProps {
  /** Must be spread onto the grip element (button). */
  'aria-label': string
  /** Joins the label with the content of the row, so that each grip names its item. */
  'aria-labelledby': string
  /** Role is already set inside the component; exposed for convenience. */
  role: 'button'
  tabIndex: number
  onKeyDown: (event: React.KeyboardEvent<HTMLButtonElement>) => void
  onDragStart: (event: React.DragEvent<HTMLButtonElement>) => void
  /** A finger drags by it at once. Your own grip needs `touch-action: none`, or the finger scrolls the page. */
  onPointerDown: (event: React.PointerEvent<HTMLButtonElement>) => void
}

export interface SortableListProps<T>
  extends Omit<
    React.HTMLAttributes<HTMLDivElement>,
    'onSelect' | 'results' | 'color' | 'content' | 'children'
  > {
  /** The ordered list of items to render. */
  items: T[]
  /** Return a stable key for each item. */
  getKey: (item: T, index: number) => string | number
  /**
   * Render the content of a single row.
   * Spread `dragHandleProps` onto your grip button so keyboard + DnD work.
   */
  renderItem: (
    item: T,
    meta: { index: number; dragHandleProps: DragHandleProps },
  ) => React.ReactNode
  /** Called when a row has its new place: once a drag ends, or at each key. Receives the new items array. */
  onReorder?: (items: T[]) => void
  /** Disables all drag and keyboard reordering. */
  disabled?: boolean
  /** The name of each grip, before the content of its row. Defaults to "Reorder item". */
  gripLabel?: string
  /** What a screen reader says once a row stands in its new place. 1 is the top. */
  movedLabel?: (position: number, count: number) => string
}

/**
 * SortableList — a generic, accessible drag-to-reorder vertical list.
 *
 * Uses native HTML5 DnD for the mouse, pointer events for a finger, and the
 * keyboard (ArrowUp/Down, Home/End on the grip button).
 * All interaction state is managed internally; the caller receives the
 * new items array via `onReorder`.
 *
 * SSR-safe: no `window` access at render time; DnD event handlers are
 * attached only in the browser.
 */
function SortableListInner<T>(
  {
    items,
    getKey,
    renderItem,
    onReorder,
    disabled = false,
    gripLabel = DEFAULT_SORTABLE_GRIP_LABEL,
    movedLabel = sortableMovedLabel,
    className,
    ...props
  }: SortableListProps<T>,
  ref: React.ForwardedRef<HTMLDivElement>,
) {
  const listId = React.useId()
  const dragFromRef = React.useRef<number | null>(null)
  /** Where the dragged row stood at first. */
  const dragStartRef = React.useRef(0)
  const [draggingIndex, setDraggingIndex] = React.useState<number | null>(null)

  const latest = React.useRef({ items, onReorder, movedLabel })
  React.useEffect(() => {
    latest.current = { items, onReorder, movedLabel }
  })

  const liveRegion = React.useRef<LiveRegion | null>(null)
  React.useEffect(
    () => () => {
      liveRegion.current?.destroy()
      liveRegion.current = null
    },
    [],
  )

  const { ariaProps, dataAttributes } = createSortableList()

  // While a row is dragged the list shows the order it would leave behind.
  const shown =
    draggingIndex === null ? items : reorder(items, dragStartRef.current, draggingIndex)

  const move = (from: number, to: number) => {
    latest.current.onReorder?.(reorder(latest.current.items, from, to))
  }

  const sayPlace = (index: number) => {
    if (!latest.current.onReorder) return
    liveRegion.current ??= createLiveRegion()
    liveRegion.current.announce(latest.current.movedLabel(index + 1, latest.current.items.length))
  }

  const moveDragged = (to: number) => {
    const from = dragFromRef.current
    if (from === null || from === to) return
    dragFromRef.current = to
    setDraggingIndex(to)
  }

  const endDrag = () => {
    const at = dragFromRef.current
    dragFromRef.current = null
    setDraggingIndex(null)
    if (at === null || at === dragStartRef.current) return
    move(dragStartRef.current, at)
    sayPlace(at)
  }

  const handlePointerDown = (index: number) => (event: React.PointerEvent<HTMLButtonElement>) => {
    const row = event.currentTarget.closest('[role="listitem"]')
    const list = row?.parentElement
    if (disabled || event.pointerType !== 'touch' || dragFromRef.current !== null || !list) return
    dragFromRef.current = dragStartRef.current = index
    setDraggingIndex(index)
    followSortableTouch(event.nativeEvent, {
      rows: () => Array.from(list.children),
      index: () => dragFromRef.current ?? index,
      onMove: moveDragged,
      onEnd: endDrag,
    })
  }

  const handleDragStart = (index: number) => (event: React.DragEvent<HTMLButtonElement>) => {
    // A finger that drags already may still make the browser start its own.
    if (disabled || dragFromRef.current !== null) { event.preventDefault(); return }
    dragFromRef.current = dragStartRef.current = index
    // The browser takes its picture of the row now. A frame later the row may
    // change into the place that is left behind.
    requestAnimationFrame(() => setDraggingIndex(dragFromRef.current))
    // Required by some browsers to initiate drag
    event.dataTransfer.effectAllowed = 'move'
    event.dataTransfer.setData('text/plain', String(index))
    // The whole row follows the pointer, not only its grip.
    const row = event.currentTarget.closest<HTMLElement>('[role="listitem"]')
    if (row) {
      const box = row.getBoundingClientRect()
      event.dataTransfer.setDragImage(row, event.clientX - box.left, event.clientY - box.top)
    }
  }

  const handleDragOver = (event: React.DragEvent<HTMLDivElement>) => {
    event.preventDefault()
    event.dataTransfer.dropEffect = 'move'
  }

  const handleDragEnter = (toIndex: number) => (event: React.DragEvent<HTMLDivElement>) => {
    event.preventDefault()
    if (!disabled) moveDragged(toIndex)
  }

  const handleDrop = (event: React.DragEvent<HTMLDivElement>) => {
    event.preventDefault()
  }

  const handleGripKeyDown =
    (index: number) => (event: React.KeyboardEvent<HTMLButtonElement>) => {
      if (disabled || !isSortableMoveKey(event)) return
      // At either end too: the page does not scroll from under the row.
      event.preventDefault()
      const next = getNextOrderIndex(index, event.key, items.length)
      if (next === index) return
      move(index, next)
      sayPlace(next)
    }

  return (
    <div
      ref={ref}
      className={cn(sortableListVariants({ disabled: disabled ? 'true' : 'false' }), className)}
      {...ariaProps}
      {...dataAttributes}
      data-disabled={disabled ? 'true' : undefined}
      {...props}
    >
      {shown.map((item, index) => {
        const key = getKey(item, index)
        const isDragging = draggingIndex === index
        const gripId = `${listId}-grip-${index}`
        const contentId = `${listId}-content-${index}`

        const dragHandleProps: DragHandleProps = {
          'aria-label': gripLabel,
          'aria-labelledby': `${gripId} ${contentId}`,
          role: 'button',
          tabIndex: 0,
          onKeyDown: handleGripKeyDown(index),
          onDragStart: handleDragStart(index),
          onPointerDown: handlePointerDown(index),
        }

        return (
          <div
            key={key}
            role="listitem"
            className={sortableListRowVariants({ dragging: isDragging ? 'true' : 'false' })}
            onDragOver={handleDragOver}
            onDragEnter={handleDragEnter(index)}
            onDrop={handleDrop}
            onDragEnd={endDrag}
          >
            <button
              type="button"
              id={gripId}
              aria-label={dragHandleProps['aria-label']}
              aria-labelledby={dragHandleProps['aria-labelledby']}
              role={dragHandleProps.role}
              tabIndex={dragHandleProps.tabIndex}
              onKeyDown={dragHandleProps.onKeyDown}
              onDragStart={dragHandleProps.onDragStart}
              onPointerDown={dragHandleProps.onPointerDown}
              className={sortableListGripClass}
              draggable={!disabled}
              disabled={disabled}
            >
              {/* Grip icon — three horizontal lines */}
              <svg
                width="16"
                height="16"
                viewBox="0 0 16 16"
                fill="none"
                aria-hidden="true"
              >
                <path
                  d={`M2 4h12M2 8h12M2 12h12`}
                  stroke="currentColor"
                  strokeWidth="1.5"
                  strokeLinecap="round"
                />
              </svg>
            </button>
            <div id={contentId} className={sortableListContentClass}>
              {renderItem(item, { index, dragHandleProps })}
            </div>
          </div>
        )
      })}
    </div>
  )
}

export const SortableList = React.forwardRef(SortableListInner) as <T>(
  props: SortableListProps<T> & { ref?: React.ForwardedRef<HTMLDivElement> },
) => React.ReactElement | null
