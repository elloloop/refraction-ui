import * as React from 'react'
import { computeMenuPosition, type DropdownMenuAlign } from '@refraction-ui/react-dropdown-menu'

/** Horizontal alignment of the list to its trigger or field. */
export type ComboboxAlign = DropdownMenuAlign

/** Gap between the trigger or field and its list, in px. */
export const DEFAULT_SIDE_OFFSET = 4

/** Gap kept between the list and the edges of the viewport, in px. */
const VIEWPORT_PADDING = 8

/** Layout can only be read in a browser; on the server the effect does nothing. */
export const useIsomorphicLayoutEffect =
  typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** `computeMenuPosition` counts from the left. */
const OTHER_EDGE = { start: 'end', center: 'center', end: 'start' } as const

interface Edges {
  top: number
  bottom: number
  left: number
  right: number
}

export interface ComboboxPlacementInput {
  /** The trigger or field the list belongs to. */
  anchor: Edges & { width: number }
  /** The size the list wants to be. */
  content: { width: number; height: number }
  /** The visible part of the page. */
  viewport: Edges
  /** The box `position: fixed` counts from: the viewport, or a transformed ancestor. */
  frame: Edges
  align: ComboboxAlign
  /** Whether the text runs from right to left: `start` is then the right edge. */
  rtl?: boolean
  sideOffset: number
}

export interface ComboboxPlacement {
  side: 'top' | 'bottom'
  /** Height the list can take on that side, in px. */
  room: number
  style: React.CSSProperties
}

/**
 * Place the list just under its anchor, or above it when it does not fit below
 * and there is more room above. Everything is in viewport coordinates. Pure, so
 * it is unit-testable.
 *
 * Above, the list hangs from its bottom edge, so it stays next to the anchor
 * while filtering makes it shorter. All four offsets and the margin are set, so
 * a class such as `top-full` or `mt-1` on the content cannot stretch or shift it.
 */
export function computeComboboxPlacement({
  anchor,
  content,
  viewport,
  frame,
  align,
  rtl = false,
  sideOffset,
}: ComboboxPlacementInput): ComboboxPlacement {
  const width = Math.max(content.width, anchor.width)
  const edge = rtl ? OTHER_EDGE[align] : align
  const below = computeMenuPosition(anchor, width, edge, sideOffset)
  const bottomEdge = anchor.top - sideOffset
  const roomBelow = viewport.bottom - VIEWPORT_PADDING - below.top
  const roomAbove = bottomEdge - VIEWPORT_PADDING - viewport.top
  const side = content.height <= roomBelow || roomBelow >= roomAbove ? 'bottom' : 'top'
  const room = Math.max(0, side === 'bottom' ? roomBelow : roomAbove)
  // The start edge wins where the list is wider than the room between the two.
  const left = Math.max(
    viewport.left + VIEWPORT_PADDING,
    Math.min(below.left, viewport.right - VIEWPORT_PADDING - width),
  )

  return {
    side,
    room,
    style: {
      ...below,
      top: side === 'bottom' ? below.top - frame.top : 'auto',
      bottom: side === 'bottom' ? 'auto' : frame.bottom - bottomEdge,
      left: left - frame.left,
      right: 'auto',
      margin: 0,
      '--combobox-available-height': `${room}px`,
    } as React.CSSProperties,
  }
}

/**
 * The pass that measures the list before it is placed. Fixed positioning lets
 * the list shrink to its content, as it will once placed, and keeps it out of
 * the page's layout. It is never painted: the list is placed before that.
 */
const MEASURING_STYLE: React.CSSProperties = { position: 'fixed', top: 0, left: 0 }

/** The part of the page a person can see. An on-screen keyboard covers the rest. */
function visibleViewport(): Edges {
  const { visualViewport: view, innerHeight, innerWidth } = window
  if (!view) return { top: 0, left: 0, bottom: innerHeight, right: innerWidth }
  return {
    top: view.offsetTop,
    left: view.offsetLeft,
    bottom: view.offsetTop + view.height,
    right: view.offsetLeft + view.width,
  }
}

interface UseComboboxPlacementOptions {
  /** False while hydrating, when the markup must match the server's. */
  enabled: boolean
  anchorRef: React.RefObject<HTMLElement | null>
  contentRef: React.RefObject<HTMLElement | null>
  /** An empty box next to the content, `position: fixed` with every offset 0. */
  frameRef: React.RefObject<HTMLElement | null>
  align: ComboboxAlign
  sideOffset: number
}

/** Keep an open list next to its anchor, following scroll, resize and layout changes. */
export function useComboboxPlacement({
  enabled,
  anchorRef,
  contentRef,
  frameRef,
  align,
  sideOffset,
}: UseComboboxPlacementOptions): Partial<ComboboxPlacement> {
  // `undefined` until measured; `null` with no trigger or field to hang from,
  // when the list stays where it is written.
  const [placement, setPlacement] = React.useState<ComboboxPlacement | null>()
  const wantedHeightRef = React.useRef(0)
  const roomRef = React.useRef(Infinity)

  const place = React.useCallback(() => {
    const content = contentRef.current
    const frame = frameRef.current
    if (!content || !frame) return
    if (!anchorRef.current) {
      setPlacement(null)
      return
    }
    // Keep the tallest the list has been: typing makes it shorter, and must not
    // make it jump to the other side. A list that fills its room wants more.
    const fillsRoom = content.offsetHeight >= Math.floor(roomRef.current)
    wantedHeightRef.current = Math.max(
      wantedHeightRef.current,
      fillsRoom ? roomRef.current + 1 : content.offsetHeight,
    )
    const next = computeComboboxPlacement({
      anchor: anchorRef.current.getBoundingClientRect(),
      content: { width: content.offsetWidth, height: wantedHeightRef.current },
      viewport: visibleViewport(),
      frame: frame.getBoundingClientRect(),
      align,
      rtl: getComputedStyle(anchorRef.current).direction === 'rtl',
      sideOffset,
    })
    roomRef.current = next.room
    setPlacement((current) => (JSON.stringify(current) === JSON.stringify(next) ? current : next))
  }, [anchorRef, contentRef, frameRef, align, sideOffset])

  // After every render: filtering and newly loaded options resize the list, which
  // must be placed again before the paint.
  useIsomorphicLayoutEffect(() => {
    if (enabled) place()
  })

  React.useEffect(() => {
    if (!enabled) return
    const placeOnScroll = (event: Event) => {
      // Scrolling the list itself moves nothing.
      if (!contentRef.current?.contains(event.target as Node)) place()
    }
    const { visualViewport: view } = window
    window.addEventListener('resize', place)
    window.addEventListener('scroll', placeOnScroll, true)
    view?.addEventListener('resize', place)
    view?.addEventListener('scroll', place)
    // Content that loads elsewhere on the page can push the anchor to a new place.
    const observer = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(place)
    for (const element of [anchorRef.current, contentRef.current, document.body]) {
      if (element) observer?.observe(element)
    }
    return () => {
      window.removeEventListener('resize', place)
      window.removeEventListener('scroll', placeOnScroll, true)
      view?.removeEventListener('resize', place)
      view?.removeEventListener('scroll', place)
      observer?.disconnect()
    }
  }, [enabled, place, anchorRef, contentRef])

  if (!enabled || placement === null) return {}
  return placement ?? { style: MEASURING_STYLE }
}

/** Scroll `list`, and nothing around it, until `option` is fully visible. */
export function scrollOptionIntoList(option: HTMLElement, list: HTMLElement): void {
  const listBox = list.getBoundingClientRect()
  const optionBox = option.getBoundingClientRect()
  // An opening animation can scale the list: its boxes are scaled, `scrollTop` is
  // not. `offsetHeight` is a whole number, so less than 1px apart is no scaling.
  const isScaled = Math.abs(listBox.height - list.offsetHeight) >= 1
  const scale = isScaled ? listBox.height / list.offsetHeight : 1
  const hiddenAbove = listBox.top - optionBox.top
  const hiddenBelow = optionBox.bottom - listBox.bottom
  // Whole pixels, because some browsers round `scrollTop` down.
  if (hiddenAbove > 0) list.scrollTop -= Math.ceil(hiddenAbove / scale)
  else if (hiddenBelow > 0) list.scrollTop += Math.ceil(hiddenBelow / scale)
}
