import {
  canvasGridStyle,
  clampZoom,
  createInfiniteCanvas,
  fitTransform,
  measureCanvasContent,
  pinchTransform,
  transformToCss,
  zoomAt,
  type Bounds,
  type CanvasPinch,
  type CanvasTransform,
} from '@refraction-ui/infinite-canvas'

/** Pixels an arrow key moves the canvas. */
const KEY_STEP = 40
/** Pixels a press may wander before it is a drag and no longer a click. */
const DRAG_SLOP = 4

const ARROWS: Record<string, readonly [number, number]> = {
  ArrowLeft: [1, 0],
  ArrowRight: [-1, 0],
  ArrowUp: [0, 1],
  ArrowDown: [0, -1],
}

interface Settings {
  minZoom: number
  maxZoom: number
  contentBounds?: Bounds
  showGrid: boolean
  canPan: boolean
}

interface Press {
  /** The pointers on the canvas: one drags it, a second finger pinches. */
  points: Map<number, { x: number; y: number }>
  touch: boolean
  /** Where they were, and the canvas with them, when the last of them came or went. */
  start: { x: number; y: number }[]
  from: CanvasTransform
}

/** Lets the wheel, a drag, two fingers, the arrow keys and the zoom buttons move every canvas on the page. */
export function initInfiniteCanvases(): void {
  document.querySelectorAll<HTMLElement>('[data-rfr-canvas]').forEach((canvas) => {
    if (canvas.hasAttribute('data-rfr-canvas-init')) return
    canvas.setAttribute('data-rfr-canvas-init', '')

    const { minZoom, maxZoom, contentBounds, showGrid, canPan }: Settings = JSON.parse(canvas.dataset.rfrCanvas ?? '{}')
    // Not those of another canvas on this one.
    const content = canvas.querySelector<HTMLElement>(':scope > [data-rfr-canvas-content]')
    const controls = canvas.querySelector<HTMLElement>(':scope > [data-rfr-canvas-controls]')
    if (!content) return
    let transform: CanvasTransform = { zoom: 1, x: 0, y: 0 }
    let press: Press | undefined

    function apply(next: CanvasTransform) {
      transform = next
      content!.style.transform = transformToCss(next)
      if (showGrid) Object.assign(canvas.style, canvasGridStyle(next))
      for (const [name, value] of Object.entries(createInfiniteCanvas({ zoom: next.zoom }).dataAttributes)) canvas.setAttribute(name, value)
      const ends = { out: next.zoom <= minZoom, in: next.zoom >= maxZoom }
      for (const [name, end] of Object.entries(ends)) {
        const button = controls?.querySelector(`[data-rfr-canvas-zoom=${name}]`)
        if (end) button?.setAttribute('aria-disabled', 'true')
        else button?.removeAttribute('aria-disabled')
      }
      canvas.dispatchEvent(new CustomEvent('rfr-canvas-change', { detail: next, bubbles: true }))
    }

    function zoomTo(zoom: number, point = { x: canvas.clientWidth / 2, y: canvas.clientHeight / 2 }) {
      const next = clampZoom(zoom, minZoom, maxZoom)
      if (next !== transform.zoom) apply(zoomAt(transform, next, point))
    }

    canvas.addEventListener(
      'wheel',
      (event) => {
        event.preventDefault()
        const box = canvas.getBoundingClientRect()
        // A wheel that counts lines, and a pinch, report far smaller numbers.
        const delta = event.deltaY * (event.deltaMode === 1 ? 16 : 1) * (event.ctrlKey ? 5 : 1)
        zoomTo(transform.zoom * Math.exp(-delta * 0.001), { x: event.clientX - box.left, y: event.clientY - box.top })
      },
      { passive: false },
    )

    controls?.addEventListener('click', (event) => {
      const name = (event.target as Element).closest<HTMLElement>('[data-rfr-canvas-zoom]')?.dataset.rfrCanvasZoom
      if (name === 'out') zoomTo(transform.zoom / 1.25)
      if (name === 'in') zoomTo(transform.zoom * 1.25)
      if (name !== 'fit') return
      const bounds = contentBounds ?? measureCanvasContent(content, transform.zoom)
      apply(
        bounds
          ? fitTransform(bounds, canvas.clientWidth, canvas.clientHeight, 32, minZoom, maxZoom)
          : { zoom: 1, x: 0, y: 0 },
      )
    })

    if (!canPan) return

    function pointOf(event: PointerEvent) {
      const box = canvas.getBoundingClientRect()
      return { x: event.clientX - box.left, y: event.clientY - box.top }
    }

    /** The pointers that are left go on from where the canvas is now. */
    function restart(held: Press) {
      held.start = [...held.points.values()]
      held.from = transform
    }

    canvas.addEventListener('pointerdown', (event) => {
      if (event.defaultPrevented || event.button > 1) return
      const target = event.target as Element
      if (controls?.contains(target) || target.closest('input,select,textarea,[contenteditable]')) return
      const touch = event.pointerType === 'touch'
      if (!press) {
        const point = pointOf(event)
        press = { points: new Map([[event.pointerId, point]]), touch, start: [point], from: transform }
      } else if (touch && press.touch && press.points.size === 1) {
        press.points.set(event.pointerId, pointOf(event))
        restart(press)
        for (const id of press.points.keys()) canvas.setPointerCapture(id)
        canvas.setAttribute('data-panning', '')
      }
    })
    canvas.addEventListener('pointermove', (event) => {
      if (!press?.points.has(event.pointerId)) return
      const point = pointOf(event)
      press.points.set(event.pointerId, point)
      if (press.points.size === 2) {
        const now = [...press.points.values()] as CanvasPinch
        apply(pinchTransform(press.from, press.start as CanvasPinch, now, minZoom, maxZoom))
        return
      }
      const dx = point.x - press.start[0]!.x
      const dy = point.y - press.start[0]!.y
      if (!canvas.hasAttribute('data-panning')) {
        if (Math.hypot(dx, dy) < DRAG_SLOP) return
        // Only now: a captured pointer takes the click away from what is under it.
        canvas.setPointerCapture(event.pointerId)
        canvas.setAttribute('data-panning', '')
      }
      apply({ ...transform, x: press.from.x + dx, y: press.from.y + dy })
    })
    for (const type of ['pointerup', 'pointercancel'] as const)
      canvas.addEventListener(type, (event) => {
        if (!press?.points.delete(event.pointerId)) return
        if (press.points.size > 0) return restart(press)
        press = undefined
        canvas.removeAttribute('data-panning')
      })

    canvas.addEventListener('keydown', (event) => {
      const arrow = ARROWS[event.key]
      if (!arrow || event.defaultPrevented || event.target !== canvas || event.metaKey || event.ctrlKey || event.altKey) return
      event.preventDefault()
      apply({ ...transform, x: transform.x + arrow[0] * KEY_STEP, y: transform.y + arrow[1] * KEY_STEP })
    })
  })
}
