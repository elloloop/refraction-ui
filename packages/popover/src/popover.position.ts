import { placeBeside, type Placement, type PlacementInput } from '@refraction-ui/shared'

export interface PopoverPositionInput extends Omit<PlacementInput, 'offset'> {
  /** Gap between trigger and popover in px. Defaults to 8. */
  offset?: number
}

export type PopoverPosition = Placement

/**
 * Places a popover beside its trigger, centred on it by default, and inside the window.
 * Pure, so it is unit-testable.
 */
export function computePopoverPosition({ offset = 8, ...input }: PopoverPositionInput): PopoverPosition {
  return placeBeside({ ...input, offset })
}

/** Whether the window is as narrow as `max-sm`, where a popover with `sheetOnPhone` is a sheet. */
export function isPopoverSheet(): boolean {
  return typeof window !== 'undefined' && !!window.matchMedia?.('(width < 40rem)').matches
}
