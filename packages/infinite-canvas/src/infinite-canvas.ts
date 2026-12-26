/** Transform state for an infinite canvas viewport. */
export type CanvasTransform = {
  zoom: number
  x: number
  y: number
}

/** Axis-aligned bounding box of canvas content. */
export interface Bounds {
  minX: number
  minY: number
  maxX: number
  maxY: number
}

/**
 * Clamp a zoom level to [min, max].
 *
 * Defaults match common design-tool conventions: 25 % (0.25) to 400 % (4).
 */
export function clampZoom(zoom: number, min = 0.25, max = 4): number {
  return Math.min(Math.max(zoom, min), max)
}

/**
 * Compute the transform that centers `bounds` inside a viewport of size
 * `viewportW × viewportH` with optional uniform `padding` (default 32 px).
 *
 * Returns a `CanvasTransform` clamped to [min, max], [0.25, 4] unless told
 * otherwise.
 */
export function fitTransform(
  bounds: Bounds,
  viewportW: number,
  viewportH: number,
  padding = 32,
  min = 0.25,
  max = 4,
): CanvasTransform {
  const contentW = bounds.maxX - bounds.minX
  const contentH = bounds.maxY - bounds.minY

  if (contentW <= 0 || contentH <= 0 || viewportW <= 0 || viewportH <= 0) {
    return { zoom: 1, x: 0, y: 0 }
  }

  const availW = viewportW - padding * 2
  const availH = viewportH - padding * 2
  const rawZoom = Math.min(availW / contentW, availH / contentH)
  const zoom = clampZoom(rawZoom, min, max)

  // Center the scaled content within the viewport.
  const scaledW = contentW * zoom
  const scaledH = contentH * zoom
  const x = (viewportW - scaledW) / 2 - bounds.minX * zoom
  const y = (viewportH - scaledH) / 2 - bounds.minY * zoom

  return { zoom, x, y }
}

/**
 * The transform at another zoom, with the content under `point` (in viewport
 * pixels) staying where it is.
 */
export function zoomAt(
  t: CanvasTransform,
  zoom: number,
  point: { x: number; y: number },
): CanvasTransform {
  const ratio = zoom / t.zoom
  return {
    zoom,
    x: point.x - (point.x - t.x) * ratio,
    y: point.y - (point.y - t.y) * ratio,
  }
}

/** Where two fingers are, in viewport pixels. */
export type CanvasPinch = [{ x: number; y: number }, { x: number; y: number }]

/**
 * The transform after two fingers went from `start` to `now`: the content that
 * was in the middle between them is still there, and grows as they part.
 */
export function pinchTransform(
  t: CanvasTransform,
  start: CanvasPinch,
  now: CanvasPinch,
  min = 0.25,
  max = 4,
): CanvasTransform {
  const middle = ([a, b]: CanvasPinch) => ({ x: (a.x + b.x) / 2, y: (a.y + b.y) / 2 })
  // Two fingers are never on one spot, but a touch screen may say so.
  const apart = ([a, b]: CanvasPinch) => Math.max(Math.hypot(a.x - b.x, a.y - b.y), 1)
  const was = middle(start)
  const is = middle(now)
  const { zoom, x, y } = zoomAt(t, clampZoom((t.zoom * apart(now)) / apart(start), min, max), was)
  return { zoom, x: x + is.x - was.x, y: y + is.y - was.y }
}

/**
 * Convert a `CanvasTransform` to a CSS `transform` string suitable for the
 * content layer (`transformOrigin: '0 0'`).
 */
export function transformToCss(t: CanvasTransform): string {
  return `translate(${t.x}px, ${t.y}px) scale(${t.zoom})`
}

/** The words of the zoom buttons, which only a screen reader says. */
export interface InfiniteCanvasLabels {
  /** The name of the group of buttons. */
  zoomControls: string
  zoomOut: string
  zoomIn: string
  /** The button that shows everything. */
  fit: string
}

export const INFINITE_CANVAS_DEFAULT_LABELS: Readonly<InfiniteCanvasLabels> = Object.freeze({
  zoomControls: 'Zoom controls',
  zoomOut: 'Zoom out',
  zoomIn: 'Zoom in',
  fit: 'Fit to content',
})

/** Merge partial label overrides over the defaults. */
export function resolveInfiniteCanvasLabels(labels?: Partial<InfiniteCanvasLabels>): InfiniteCanvasLabels {
  return { ...INFINITE_CANVAS_DEFAULT_LABELS, ...labels }
}

export interface CreateInfiniteCanvasOptions {
  zoom?: number
}

export interface InfiniteCanvasAPI {
  /** ARIA attributes to spread on the viewport element. */
  ariaProps: Record<string, string | number | boolean>
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string | number | boolean>
}

/**
 * Build the framework-agnostic props for an infinite canvas viewport.
 *
 * Returns `role="group"` plus data attributes; adapters spread these onto
 * their container element.
 */
export function createInfiniteCanvas(
  options: CreateInfiniteCanvasOptions = {},
): InfiniteCanvasAPI {
  const { zoom = 1 } = options

  return {
    ariaProps: {
      role: 'group',
      'aria-label': 'Canvas',
    },
    dataAttributes: {
      'data-zoom': zoom,
    },
  }
}

/**
 * The box around everything in the content layer, in canvas coordinates. What
 * is hidden from assistive technology, such as a layer of lines, is decoration
 * and does not count.
 */
export function measureCanvasContent(content: HTMLElement, zoom: number): Bounds | undefined {
  const origin = content.getBoundingClientRect()
  const boxes = Array.from(content.children)
    .filter((child) => child.getAttribute('aria-hidden') !== 'true')
    .map((child) => child.getBoundingClientRect())
    .filter((box) => box.width > 0 && box.height > 0)
  if (boxes.length === 0) return undefined
  return {
    minX: (Math.min(...boxes.map((box) => box.left)) - origin.left) / zoom,
    minY: (Math.min(...boxes.map((box) => box.top)) - origin.top) / zoom,
    maxX: (Math.max(...boxes.map((box) => box.right)) - origin.left) / zoom,
    maxY: (Math.max(...boxes.map((box) => box.bottom)) - origin.top) / zoom,
  }
}
