import { placeBeside, type Placement, type PlacementInput } from '@refraction-ui/shared'

export interface TooltipPositionInput extends Omit<PlacementInput, 'align' | 'offset'> {
  /** Gap between trigger and tooltip in px. Defaults to 6. */
  offset?: number
}

export type TooltipPosition = Pick<Placement, 'side' | 'top' | 'left'>

/**
 * Places a tooltip beside its trigger, centred on it, and inside the window.
 * Pure, so it is unit-testable.
 */
export function computeTooltipPosition({ offset = 6, ...input }: TooltipPositionInput): TooltipPosition {
  const { side, top, left } = placeBeside({ ...input, offset })
  return { side, top, left }
}
