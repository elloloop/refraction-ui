/** Gap between the trigger and its list, in px. */
const OFFSET = 4

/** Room the list keeps from the window's edges, in px. */
const WINDOW_PADDING = 8

const OPTION = '[role="option"]:not([aria-disabled="true"])'

export interface ListPlacement {
  side: 'top' | 'bottom'
  align: 'start' | 'end'
  /** Height the list can take on that side, in px. */
  room: number
}

/**
 * Where a list goes: under its trigger, or above it when it does not fit below
 * and there is more room above; from the edge where the trigger's text starts,
 * or from its other edge when it would leave the window. Text starts on the
 * right with `rtl`. Pure, so it is unit-testable.
 */
export function computeListPlacement(
  trigger: { top: number; bottom: number; left: number; right: number },
  list: { width: number; height: number },
  viewport: { width: number; height: number },
  rtl = false,
): ListPlacement {
  const below = Math.max(0, viewport.height - trigger.bottom - OFFSET - WINDOW_PADDING)
  const above = Math.max(0, trigger.top - OFFSET - WINDOW_PADDING)
  const side = list.height > below && above > below ? 'top' : 'bottom'
  const fitsFromLeft = trigger.left + list.width <= viewport.width - WINDOW_PADDING
  const fitsFromRight = trigger.right - list.width >= WINDOW_PADDING
  const [fits, fitsFromEnd] = rtl ? [fitsFromRight, fitsFromLeft] : [fitsFromLeft, fitsFromRight]
  return {
    side,
    align: !fits && fitsFromEnd ? 'end' : 'start',
    room: side === 'top' ? above : below,
  }
}

export interface OpenListOptions {
  /** Starts at the last option while none is chosen, as after the up arrow. */
  fromEnd?: boolean
}

/**
 * What a list of options does once it is on the page: it stays inside the
 * window, starts at the chosen option, and has one highlight, the focus, that
 * pointer and keyboard both move. Call it when the list has opened; the function
 * it returns undoes it. The list's styles read `data-side`, `data-align` and
 * `--list-available-height`.
 */
export function openList(
  list: HTMLElement,
  trigger: HTMLElement | null,
  close: () => void,
  { fromEnd = false }: OpenListOptions = {},
): () => void {
  const size = { width: list.offsetWidth, height: list.offsetHeight }
  const rtl = getComputedStyle(list).direction === 'rtl'

  const place = (event?: Event) => {
    // Scrolling the list itself moves nothing.
    if (!trigger || event?.target === list) return
    const viewport = { width: window.innerWidth, height: window.innerHeight }
    const { side, align, room } = computeListPlacement(trigger.getBoundingClientRect(), size, viewport, rtl)
    list.dataset.side = side
    list.dataset.align = align
    list.style.setProperty('--list-available-height', `${room}px`)
  }

  const options = () => Array.from(list.querySelectorAll<HTMLElement>(OPTION))

  const onKeyDown = (event: KeyboardEvent) => {
    if (event.key === 'Escape') {
      event.preventDefault()
      close()
      trigger?.focus()
      return
    }
    if (event.key === 'Tab') {
      // The browser goes on from the trigger, before the list is gone.
      trigger?.focus()
      close()
      return
    }
    if (!['ArrowDown', 'ArrowUp', 'Home', 'End'].includes(event.key)) return
    const all = options()
    if (all.length === 0) return
    event.preventDefault()
    const current = all.indexOf(document.activeElement as HTMLElement)
    const next = {
      Home: 0,
      End: all.length - 1,
      ArrowDown: (current + 1) % all.length,
      ArrowUp: (current <= 0 ? all.length : current) - 1,
    }[event.key as 'Home' | 'End' | 'ArrowDown' | 'ArrowUp']
    all[next].focus()
  }

  // Only a move counts, so a list that opens under a resting pointer keeps its highlight.
  const onPointerMove = (event: Event) => {
    const option = (event.target as Element).closest<HTMLElement>(OPTION)
    if (option && option !== document.activeElement) option.focus({ preventScroll: true })
  }

  place()
  const all = options()
  const start = all.find((option) => option.getAttribute('aria-selected') === 'true') ?? all[fromEnd ? all.length - 1 : 0]
  if (start) {
    // Only the list scrolls: the page stays where it is.
    list.scrollTop = start.offsetTop - (list.clientHeight - start.offsetHeight) / 2
    start.focus({ preventScroll: true })
  }

  list.addEventListener('keydown', onKeyDown)
  list.addEventListener('pointermove', onPointerMove)
  window.addEventListener('resize', place)
  window.addEventListener('scroll', place, true)
  return () => {
    list.removeEventListener('keydown', onKeyDown)
    list.removeEventListener('pointermove', onPointerMove)
    window.removeEventListener('resize', place)
    window.removeEventListener('scroll', place, true)
  }
}
