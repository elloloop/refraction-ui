import { getFocusableElements, placeBeside } from '@refraction-ui/shared'

/** Between a field and its calendar, in px. */
const OFFSET = 4

/**
 * Holds an open calendar under its field, or above it where only there is room,
 * and follows scrolling, resizing and its own growth. Returns what ends it.
 *
 * It stays where it is in the page, in `root`, and takes the properties of a
 * brand from there. The browser draws it on top of everything, a modal dialog
 * and what would cut it off included; an older browser only over its place.
 */
export function holdBesideField(popover: HTMLElement, field: HTMLElement, root: HTMLElement): () => void {
  const isOnTop = typeof popover.showPopover === 'function'
  if (isOnTop) {
    popover.setAttribute('popover', 'manual')
    popover.showPopover()
  }
  const place = () => {
    popover.style.maxHeight = ''
    const { side, top, left, maxHeight, transformOrigin } = placeBeside({
      trigger: field.getBoundingClientRect(),
      content: { width: popover.offsetWidth, height: popover.offsetHeight },
      viewport: { width: window.innerWidth, height: window.innerHeight },
      side: 'bottom',
      align: getComputedStyle(field).direction === 'rtl' ? 'end' : 'start',
      offset: OFFSET,
    })
    const from = isOnTop ? { top: 0, left: 0 } : root.getBoundingClientRect()
    popover.dataset.side = side
    Object.assign(popover.style, {
      position: isOnTop ? 'fixed' : 'absolute',
      margin: '0',
      inset: `${top - from.top}px auto auto ${left - from.left}px`,
      transformOrigin,
      maxHeight: maxHeight === undefined ? '' : `${maxHeight}px`,
      overflow: maxHeight === undefined ? 'visible' : 'auto',
    })
  }
  place()
  window.addEventListener('resize', place)
  window.addEventListener('scroll', place, true)
  const growth = typeof ResizeObserver === 'undefined' ? undefined : new ResizeObserver(place)
  growth?.observe(popover)
  return () => {
    window.removeEventListener('resize', place)
    window.removeEventListener('scroll', place, true)
    growth?.disconnect()
    if (isOnTop && popover.isConnected) popover.hidePopover()
  }
}

/** Calls `onPress` for a press outside an element. A finger counts when it lifts: it may be starting to scroll. Returns what ends it. */
export function onPressOutside(element: Element | null, onPress: () => void): () => void {
  let isTouchOutside = false
  const handleDown = (event: PointerEvent) => {
    const isOutside = element !== null && !event.composedPath().includes(element)
    isTouchOutside = isOutside && event.pointerType === 'touch'
    if (isOutside && !isTouchOutside) onPress()
  }
  const handleUp = () => {
    if (isTouchOutside) onPress()
    isTouchOutside = false
  }
  document.addEventListener('pointerdown', handleDown)
  document.addEventListener('pointerup', handleUp)
  return () => {
    document.removeEventListener('pointerdown', handleDown)
    document.removeEventListener('pointerup', handleUp)
  }
}

/** Moves the focus to the one day of an open calendar that Tab stops at. */
export function focusDays(popover: HTMLElement): void {
  const day = popover.querySelector<HTMLElement>('[role="gridcell"][tabindex="0"]')
  const target = day ?? popover
  target.focus({ preventScroll: true })
}

/** Sends Tab round in an open calendar: it stands at the end of the page, not after its field. */
export function keepTabInside(event: Pick<KeyboardEvent, 'shiftKey' | 'preventDefault'>, popover: HTMLElement): void {
  const stops = getFocusableElements(popover) as HTMLElement[]
  if (event.shiftKey) stops.reverse()
  const { activeElement } = document
  if (activeElement !== stops[stops.length - 1] && activeElement !== popover) return
  event.preventDefault()
  stops[0]?.focus()
}
