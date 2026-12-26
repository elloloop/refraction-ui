/**
 * Pure, JSX-free headless logic for a drag-to-reorder vertical list.
 *
 *   - `reorder`             — immutable array move, clamped
 *   - `getNextOrderIndex`   — keyboard navigation rule (clamped, no wrap)
 *   - `getSortableDropIndex` — where a row held at some height belongs
 *   - `followSortableTouch` — a finger that drags a row by its grip
 *   - `createSortableList`  — builds ARIA props for the list container
 */

export interface SortableListAPI {
  /** ARIA attributes to spread on the list element. */
  ariaProps: Record<string, string | number | boolean>
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Move an item from index `from` to index `to` in `items`, returning a new
 * array. Out-of-range indices return a shallow copy of the original array
 * (no mutation, no throw).
 */
export function reorder<T>(items: T[], from: number, to: number): T[] {
  const len = items.length
  if (
    len === 0 ||
    from < 0 ||
    from >= len ||
    to < 0 ||
    to >= len ||
    from === to
  ) {
    return [...items]
  }
  const result = [...items]
  const [moved] = result.splice(from, 1)
  result.splice(to, 0, moved)
  return result
}

/**
 * Keyboard reorder navigation — returns the next index for a given key.
 *
 * - ArrowUp / ArrowLeft   → max(0, current - 1)
 * - ArrowDown / ArrowRight → min(count - 1, current + 1)
 * - Home → 0
 * - End → count - 1
 * - All other keys / empty list → current (clamped to valid range)
 *
 * Never wraps.
 */
export function getNextOrderIndex(
  current: number,
  key: string,
  count: number,
): number {
  if (count <= 0) return current
  const clamped = Math.max(0, Math.min(current, count - 1))

  switch (key) {
    case 'ArrowUp':
    case 'ArrowLeft':
      return Math.max(0, clamped - 1)
    case 'ArrowDown':
    case 'ArrowRight':
      return Math.min(count - 1, clamped + 1)
    case 'Home':
      return 0
    case 'End':
      return count - 1
    default:
      return clamped
  }
}

const MOVE_KEYS = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Home', 'End']

/** Whether a key pressed on a grip moves its row. With Alt, Control or Command it is a shortcut of the browser. */
export function isSortableMoveKey(
  event: Pick<KeyboardEvent, 'key' | 'altKey' | 'ctrlKey' | 'metaKey'>,
): boolean {
  return MOVE_KEYS.includes(event.key) && !event.altKey && !event.ctrlKey && !event.metaKey
}

/** The name of a grip, before the content of its row. */
export const DEFAULT_SORTABLE_GRIP_LABEL = 'Reorder item'

/** What a screen reader says once a row stands in its new place. 1 is the top. */
export function sortableMovedLabel(position: number, count: number): string {
  return `Moved to ${position} of ${count}`
}

/** The place at a height among the rows of a list, given without the row that is dragged. */
export function getSortableDropIndex(y: number, others: readonly { top: number; bottom: number }[]): number {
  return others.filter(({ top, bottom }) => y > (top + bottom) / 2).length
}

export interface SortableTouchOptions {
  /** The rows as they stand now, from top to bottom. */
  rows: () => readonly Element[]
  /** The index of the row that is dragged, as it is now. */
  index: () => number
  /** The row belongs somewhere else now. */
  onMove: (to: number) => void
  /** The finger is gone. */
  onEnd: () => void
}

/**
 * Follows a finger from its press on a grip until it is lifted. The browser
 * drags for a mouse, but for a finger only after a long press, if at all.
 *
 * It listens on the page: the grip moves with its row, and an element that is
 * put elsewhere hears no more of the finger.
 */
export function followSortableTouch(
  press: Pick<PointerEvent, 'pointerId' | 'target'>,
  { rows, index, onMove, onEnd }: SortableTouchOptions,
): void {
  const page = (press.target as Element).ownerDocument
  const follow = (event: PointerEvent) => {
    if (event.pointerId !== press.pointerId) return
    const from = index()
    const others = rows().filter((_, place) => place !== from)
    const to = getSortableDropIndex(event.clientY, others.map((row) => row.getBoundingClientRect()))
    if (to !== from) onMove(to)
  }
  const end = (event: PointerEvent) => {
    if (event.pointerId !== press.pointerId) return
    page.removeEventListener('pointermove', follow)
    page.removeEventListener('pointerup', end)
    page.removeEventListener('pointercancel', end)
    onEnd()
  }
  page.addEventListener('pointermove', follow)
  page.addEventListener('pointerup', end)
  page.addEventListener('pointercancel', end)
}

/**
 * Build the framework-agnostic props for a sortable list container.
 *
 * Returns `role="list"` so screen readers announce the number of items
 * correctly, plus a `data-component` hook for styling.
 */
export function createSortableList(): SortableListAPI {
  return {
    ariaProps: {
      role: 'list',
    },
    dataAttributes: {
      'data-component': 'sortable-list',
    },
  }
}
