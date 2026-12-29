import { nextChoice } from '@refraction-ui/shared'
import type { AccessibilityProps } from '@refraction-ui/shared'

export type SegmentedControlSize = 'sm' | 'md'

/** Value identifying a single segment. */
export type SegmentedControlValue = string

export interface SegmentedControlProps {
  /** Currently selected segment value (controlled). */
  value?: SegmentedControlValue
  /** Visual size of the control. */
  size?: SegmentedControlSize
  /**
   * Whether the segments are the tabs of a panel: a screen reader then hears a
   * tab list with one tab selected, and not a choice of radios. The panel is
   * the caller's to draw and to name.
   */
  tabs?: boolean
}

export interface SegmentedControlAPI {
  /** ARIA attributes to spread on the group element. */
  ariaProps: Partial<AccessibilityProps>
  /** Data attributes for CSS styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Build the framework-agnostic group props for a segmented control.
 *
 * Returns `role="radiogroup"` (`tablist` with `tabs`) plus data attributes; adapters spread these
 * onto their group element and handle their own rendering/state.
 */
export function createSegmentedControl(
  props: SegmentedControlProps = {},
): SegmentedControlAPI {
  const { value, size = 'md', tabs = false } = props

  const ariaProps: Partial<AccessibilityProps> = {
    role: tabs ? 'tablist' : 'radiogroup',
  }

  const dataAttributes: Record<string, string> = {
    'data-size': size,
  }
  if (value !== undefined) {
    dataAttributes['data-value'] = value
  }

  return { ariaProps, dataAttributes }
}

/**
 * Pure keyboard-navigation rule shared by every adapter.
 *
 * Given the current index, the pressed key, and the item count, returns the
 * index that focus/selection should move to. Arrow keys wrap; Home/End jump
 * to the ends. Unhandled keys (or an empty group) return `current` unchanged.
 *
 * - ArrowRight / ArrowDown → next (wraps to 0 past the end)
 * - ArrowLeft  / ArrowUp   → previous (wraps to last before 0)
 * - Home                   → first
 * - End                    → last
 *
 * With `rtl` the segments run from right to left: ArrowLeft goes to the next
 * one there and ArrowRight to the one before.
 */
export function getNextSegmentIndex(
  current: number,
  key: string,
  count: number,
  { rtl }: { rtl?: boolean } = {},
): number {
  return nextChoice(key, current, count, { rtl }) ?? current
}
