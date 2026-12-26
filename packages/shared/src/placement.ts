import type { Align, Side } from './variants.js'

/** The room a surface keeps from the window's edges, in px. */
const WINDOW_PADDING = 8

/** Which way text runs. */
export type Direction = 'ltr' | 'rtl'

/** The way the text around `element` runs, for a side called start or end. */
export function directionOf(element: Element): Direction {
  return getComputedStyle(element).direction === 'rtl' ? 'rtl' : 'ltr'
}

const OPPOSITE: Record<Side, Side> = { top: 'bottom', bottom: 'top', left: 'right', right: 'left' }

export interface PlacementInput {
  /** The trigger's box in the window. */
  trigger: { top: number; right: number; bottom: number; left: number }
  /** The size the surface has when nothing holds it back. */
  content: { width: number; height: number }
  viewport: { width: number; height: number }
  side: Side
  /** Which edges line up along that side. Defaults to `center`. */
  align?: Align
  /** Which way the text runs: `start` is the right edge in `rtl`. Defaults to `ltr`. */
  direction?: Direction
  /** Gap between trigger and surface in px. */
  offset: number
}

export interface Placement {
  /** Where it ended up; another side than asked for when only there is space. */
  side: Side
  /** Coordinates in the window, in px. */
  top: number
  left: number
  /** Set when no side has room for all of it: it scrolls. */
  maxHeight?: number
  /** The point nearest the trigger's middle, for the surface to grow from. */
  transformOrigin: string
}

/**
 * Places a floating surface beside its trigger and inside the window: a menu, a
 * popover, a tooltip. Pure, so it is unit-testable.
 */
export function placeBeside({ trigger, content, viewport, side, align = 'center', direction = 'ltr', offset }: PlacementInput): Placement {
  const room: Record<Side, number> = {
    top: trigger.top - offset - WINDOW_PADDING,
    bottom: viewport.height - trigger.bottom - offset - WINDOW_PADDING,
    left: trigger.left - offset - WINDOW_PADDING,
    right: viewport.width - trigger.right - offset - WINDOW_PADDING,
  }
  const isBeside = (s: Side) => s === 'left' || s === 'right'
  const fits = (s: Side) => room[s] >= (isBeside(s) ? content.width : content.height)

  // A narrow window has room on neither side of the trigger, only under or above it.
  const wanted = isBeside(side) && !fits(side) && !fits(OPPOSITE[side]) ? 'bottom' : side
  const placed = !fits(wanted) && room[OPPOSITE[wanted]] > room[wanted] ? OPPOSITE[wanted] : wanted

  const available = Math.max(0, isBeside(placed) ? viewport.height - 2 * WINDOW_PADDING : room[placed])
  const height = Math.min(content.height, available)

  const along = (from: number, to: number, size: number, whole: number, atFrom: Align = 'start') => {
    const start = align === 'center' ? (from + to - size) / 2 : align === atFrom ? from : to - size
    const kept = Math.max(WINDOW_PADDING, Math.min(start, whole - size - WINDOW_PADDING))
    // Pushed in from the window's edge, but never past the trigger when that scrolls away.
    const least = Math.min(from, to - size) - WINDOW_PADDING
    const most = Math.max(from, to - size) + WINDOW_PADDING
    return Math.max(least, Math.min(kept, most))
  }

  const left = placed === 'left' ? trigger.left - offset - content.width
    : placed === 'right' ? trigger.right + offset
    : along(trigger.left, trigger.right, content.width, viewport.width, direction === 'rtl' ? 'end' : 'start')
  const top = placed === 'top' ? trigger.top - offset - height
    : placed === 'bottom' ? trigger.bottom + offset
    : along(trigger.top, trigger.bottom, height, viewport.height)

  const x = (trigger.left + trigger.right) / 2 - left
  const y = (trigger.top + trigger.bottom) / 2 - top
  const origin: Record<Side, string> = {
    top: `${x}px 100%`,
    bottom: `${x}px 0`,
    left: `100% ${y}px`,
    right: `0 ${y}px`,
  }
  return {
    side: placed,
    top,
    left,
    transformOrigin: origin[placed],
    ...(content.height > available ? { maxHeight: available } : {}),
  }
}
