/** Gap between the field and its list, in px. */
const OFFSET = 4

/** Room the list keeps from the window's edges, in px. */
const WINDOW_PADDING = 8

export interface TimePickerListPlacement {
  side: 'top' | 'bottom'
  /** Height the list can take on that side, in px. */
  room: number
}

/**
 * Where the list goes: under the field, or above it when it does not fit below
 * and there is more room above. Everything is in viewport coordinates.
 */
export function computeTimePickerListPlacement(
  field: { top: number; bottom: number },
  listHeight: number,
  viewportHeight: number,
): TimePickerListPlacement {
  const below = Math.max(0, viewportHeight - field.bottom - OFFSET - WINDOW_PADDING)
  const above = Math.max(0, field.top - OFFSET - WINDOW_PADDING)
  const side = listHeight > below && above > below ? 'top' : 'bottom'
  return { side, room: side === 'top' ? above : below }
}
