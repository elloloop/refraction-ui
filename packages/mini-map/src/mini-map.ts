/** A point in 2-D space. */
export interface Point {
  x: number
  y: number
}

/** A rectangle in 2-D space. */
export interface Rect {
  x: number
  y: number
  width: number
  height: number
}

/** A single item to be represented as a dot on the minimap. */
export interface MiniMapItem {
  id: string
  x: number
  y: number
  width?: number
  height?: number
}

export interface MiniMapAPI {
  /** ARIA attributes to spread on the minimap container element. */
  ariaProps: { role: 'img'; 'aria-label': string }
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Compute the bounding box that encloses all items (using their x/y + optional
 * width/height). Returns a zero-size rect at the origin when `items` is empty.
 */
export function contentBounds(items: MiniMapItem[]): Rect {
  if (items.length === 0) return { x: 0, y: 0, width: 0, height: 0 }

  let minX = Infinity
  let minY = Infinity
  let maxX = -Infinity
  let maxY = -Infinity

  for (const item of items) {
    const right = item.x + (item.width ?? 0)
    const bottom = item.y + (item.height ?? 0)
    if (item.x < minX) minX = item.x
    if (item.y < minY) minY = item.y
    if (right > maxX) maxX = right
    if (bottom > maxY) maxY = bottom
  }

  return { x: minX, y: minY, width: maxX - minX, height: maxY - minY }
}

/**
 * Compute the uniform scale factor that fits `contentRect` into the minimap
 * box (after subtracting `padding` on each side). Content in one line is fitted
 * along that line. Returns 1 when the content is a single point.
 */
export function miniScale(
  contentRect: Rect,
  miniW: number,
  miniH: number,
  padding = 8,
): number {
  const availW = miniW - padding * 2
  const availH = miniH - padding * 2
  if (availW <= 0 || availH <= 0) return 1
  if (contentRect.width === 0 && contentRect.height === 0) return 1
  return Math.min(availW / contentRect.width, availH / contentRect.height)
}

/**
 * Where scaled content starts so that it lies in the middle of the minimap box.
 * Pass it as the `padding` of `worldToMini` and `viewportRectInMini`.
 */
export function miniOffset(
  contentRect: Rect,
  scale: number,
  miniW: number,
  miniH: number,
): Point {
  return {
    x: (miniW - contentRect.width * scale) / 2,
    y: (miniH - contentRect.height * scale) / 2,
  }
}

/**
 * Map a world-space point `{ x, y }` to minimap pixel coordinates.
 *
 * @param point       World coordinate
 * @param contentRect Bounding box of all content (from `contentBounds`)
 * @param scale       Scale factor (from `miniScale`)
 * @param padding     Where content starts in the box: the inset passed to
 *                    `miniScale`, or the point from `miniOffset`
 */
export function worldToMini(
  point: Point,
  contentRect: Rect,
  scale: number,
  padding: number | Point = 8,
): Point {
  const start = typeof padding === 'number' ? { x: padding, y: padding } : padding
  return {
    x: (point.x - contentRect.x) * scale + start.x,
    y: (point.y - contentRect.y) * scale + start.y,
  }
}

/**
 * Where to draw an item. One without a size is a point: its dot lies around it.
 * No dot is smaller than 4 px, so that every item can be seen.
 */
export function itemRectInMini(
  item: MiniMapItem,
  contentRect: Rect,
  scale: number,
  padding: number | Point = 8,
): Rect {
  const { x, y } = worldToMini(item, contentRect, scale, padding)
  const point = Math.min(8, 8 * scale)
  const side = (length?: number) => Math.max(4, length ? length * scale : point)
  const width = side(item.width)
  const height = side(item.height)
  return {
    x: x + ((item.width ?? 0) * scale - width) / 2,
    y: y + ((item.height ?? 0) * scale - height) / 2,
    width,
    height,
  }
}

/**
 * Compute the position and size of the viewport indicator rectangle in
 * minimap coordinates, ready to be applied as CSS `left/top/width/height`.
 */
export function viewportRectInMini(
  viewport: Rect,
  contentRect: Rect,
  scale: number,
  padding: number | Point = 8,
): Rect {
  const { x, y } = worldToMini(
    { x: viewport.x, y: viewport.y },
    contentRect,
    scale,
    padding,
  )
  return {
    x,
    y,
    width: viewport.width * scale,
    height: viewport.height * scale,
  }
}

/**
 * The part of a rectangle that lies in the minimap box, `inset` px from its
 * edge, or `null` when none does. A viewport larger than the content keeps all
 * four lines this way.
 */
export function clipToMini(rect: Rect, miniW: number, miniH: number, inset = 3): Rect | null {
  const x = Math.max(rect.x, inset)
  const y = Math.max(rect.y, inset)
  const width = Math.min(rect.x + rect.width, miniW - inset) - x
  const height = Math.min(rect.y + rect.height, miniH - inset) - y
  return width > 0 && height > 0 ? { x, y, width, height } : null
}

/**
 * Build the framework-agnostic ARIA props for the minimap container.
 *
 * Every adapter spreads `ariaProps` onto its outermost element; `dataAttributes`
 * are available for CSS hooks.
 */
export function createMiniMap(): MiniMapAPI {
  return {
    ariaProps: { role: 'img', 'aria-label': 'Minimap' },
    dataAttributes: { 'data-component': 'mini-map' },
  }
}
