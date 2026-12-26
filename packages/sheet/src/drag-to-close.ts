/** The edge of the window that a sheet slides in from. */
export type SheetSide = 'top' | 'right' | 'bottom' | 'left'

/** Let go farther from its place than this part of its size, a sheet closes. */
const FAR = 0.3
/** Let go faster than this towards its edge, in pixels a second, it closes too. */
const FAST = 500

/**
 * Lets a sheet be dragged back to the edge it came from, by its handle: with a
 * finger, a pen or a mouse. Let go early, it glides back. Only the handle
 * drags, so that a finger on the rest of the sheet still scrolls it and a mouse
 * still selects its text. What it returns takes the handle's job away.
 */
export function dragToClose(handle: HTMLElement, panel: HTMLElement, side: SheetSide, close: () => void): () => void {
  const beside = side === 'left' || side === 'right'
  const towardsEdge = side === 'left' || side === 'top' ? -1 : 1
  /** Where the pointer went down, and what is needed for its speed. */
  let drag: { id: number; start: number; moved: number; time: number; speed: number } | undefined

  const { translate, transition } = panel.style
  const place = (event: PointerEvent) => (beside ? event.clientX : event.clientY) * towardsEdge
  const letGo = () => {
    drag = undefined
    Object.assign(panel.style, { translate, transition })
  }

  const down = (event: PointerEvent) => {
    if (drag || event.button !== 0) return
    // Without this a mouse would select text on its way.
    event.preventDefault()
    handle.setPointerCapture?.(event.pointerId)
    drag = { id: event.pointerId, start: place(event), moved: 0, time: event.timeStamp, speed: 0 }
    panel.style.transition = 'none'
  }
  const move = (event: PointerEvent) => {
    if (event.pointerId !== drag?.id) return
    // It never leaves its edge.
    const moved = Math.max(0, place(event) - drag.start)
    const passed = event.timeStamp - drag.time
    if (passed > 0) drag.speed = ((moved - drag.moved) / passed) * 1000
    drag.moved = moved
    drag.time = event.timeStamp
    const px = `${moved * towardsEdge}px`
    panel.style.translate = beside ? px : `0 ${px}`
  }
  const up = (event: PointerEvent) => {
    if (event.pointerId !== drag?.id) return
    const { moved, time, speed } = drag
    const box = panel.getBoundingClientRect()
    // Held still at the end, it is no fling.
    const flung = speed > FAST && event.timeStamp - time < 100
    const closes = moved > (beside ? box.width : box.height) * FAR || flung
    letGo()
    if (closes) close()
  }
  const cancel = (event: PointerEvent) => {
    if (event.pointerId === drag?.id) letGo()
  }

  const listeners = { pointerdown: down, pointermove: move, pointerup: up, pointercancel: cancel }
  for (const [name, listener] of Object.entries(listeners)) handle.addEventListener(name, listener as EventListener)
  return () => {
    if (drag) letGo()
    for (const [name, listener] of Object.entries(listeners)) handle.removeEventListener(name, listener as EventListener)
  }
}
