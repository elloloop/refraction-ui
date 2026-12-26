import * as React from 'react'
import {
  contentBounds,
  miniScale,
  miniOffset,
  itemRectInMini,
  viewportRectInMini,
  clipToMini,
  createMiniMap,
  miniMapVariants,
  miniMapContentClass,
  miniMapDotClass,
  miniMapViewportClass,
  type MiniMapItem,
  type Rect,
} from '@refraction-ui/mini-map'
import { cn } from '@refraction-ui/shared'

export type { MiniMapItem, Rect }

export interface MiniMapProps
  extends Omit<
    React.HTMLAttributes<HTMLDivElement>,
    'onSelect' | 'results' | 'color' | 'content'
  > {
  /** Items to render as dots on the minimap. */
  items: MiniMapItem[]
  /** Current viewport in world coordinates. Renders a viewport indicator rect. */
  viewport?: Rect
  /** Width of the minimap box in px. */
  width?: number
  /** Height of the minimap box in px. */
  height?: number
  /** The least room in px between the content and each side. */
  padding?: number
  /**
   * Called when the user clicks or drags in the minimap, or presses an arrow
   * key on it, with the new world-space viewport center `{ x, y }`.
   */
  onViewportChange?: (center: { x: number; y: number }) => void
}

const ARROWS: Record<string, [number, number]> = {
  ArrowLeft: [-1, 0],
  ArrowRight: [1, 0],
  ArrowUp: [0, -1],
  ArrowDown: [0, 1],
}

/**
 * MiniMap — a canvas/editor overview map.
 *
 * Renders each `MiniMapItem` as a positioned dot and an optional `viewport`
 * as an indicator rectangle, which a click, a drag and the arrow keys move when
 * `onViewportChange` is given. All scale math lives in the headless
 * `@refraction-ui/mini-map` core; the React layer only handles event binding
 * and rendering. SSR-safe (no `Math.random` or `Date.now`).
 */
export const MiniMap = React.forwardRef<HTMLDivElement, MiniMapProps>(
  function MiniMap(
    {
      items,
      viewport,
      width = 200,
      height = 140,
      padding = 8,
      onViewportChange,
      className,
      style,
      onPointerDown,
      onPointerMove,
      onPointerUp,
      onPointerCancel,
      onKeyDown,
      ...props
    },
    ref,
  ) {
    const isDragging = React.useRef(false)
    const interactive = onViewportChange !== undefined

    const bounds = React.useMemo(() => contentBounds(items), [items])
    const scale = miniScale(bounds, width, height, padding)
    const start = miniOffset(bounds, scale, width, height)
    const viewportRect =
      viewport && clipToMini(viewportRectInMini(viewport, bounds, scale, start), width, height)

    const { ariaProps, dataAttributes } = createMiniMap()

    const moveTo = (e: React.PointerEvent<HTMLDivElement>) => {
      const box = e.currentTarget.getBoundingClientRect()
      onViewportChange?.({
        x: (e.clientX - box.left - start.x) / scale + bounds.x,
        y: (e.clientY - box.top - start.y) / scale + bounds.y,
      })
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      const arrow = ARROWS[e.key]
      if (!onViewportChange || !viewport || !arrow) return
      if (e.defaultPrevented || e.metaKey || e.ctrlKey || e.altKey) return
      e.preventDefault()
      // A tenth of what is in view.
      onViewportChange({
        x: viewport.x + viewport.width * (0.5 + arrow[0] * 0.1),
        y: viewport.y + viewport.height * (0.5 + arrow[1] * 0.1),
      })
    }

    return (
      <div
        ref={ref}
        className={cn(miniMapVariants({ interactive: interactive ? 'true' : 'false' }), className)}
        {...ariaProps}
        // A picture cannot be operated; a group can.
        role={interactive ? 'group' : ariaProps.role}
        tabIndex={interactive ? 0 : undefined}
        {...dataAttributes}
        {...props}
        style={{ width, height, ...style }}
        onPointerDown={(e) => {
          onPointerDown?.(e)
          if (!interactive || e.defaultPrevented || e.button > 0) return
          isDragging.current = true
          e.currentTarget.setPointerCapture(e.pointerId)
          moveTo(e)
        }}
        onPointerMove={(e) => {
          onPointerMove?.(e)
          if (isDragging.current) moveTo(e)
        }}
        onPointerUp={(e) => {
          onPointerUp?.(e)
          isDragging.current = false
        }}
        onPointerCancel={(e) => {
          onPointerCancel?.(e)
          isDragging.current = false
        }}
        onKeyDown={handleKeyDown}
      >
        <div className={miniMapContentClass}>
          {items.map((item) => {
            const dot = itemRectInMini(item, bounds, scale, start)
            return (
              <span
                key={item.id}
                className={miniMapDotClass}
                style={{
                  left: `${dot.x}px`,
                  top: `${dot.y}px`,
                  width: `${dot.width}px`,
                  height: `${dot.height}px`,
                }}
                aria-hidden="true"
              />
            )
          })}
          {viewportRect && (
            <span
              className={miniMapViewportClass}
              style={{
                left: `${viewportRect.x}px`,
                top: `${viewportRect.y}px`,
                width: `${viewportRect.width}px`,
                height: `${viewportRect.height}px`,
              }}
              aria-hidden="true"
            />
          )}
        </div>
      </div>
    )
  },
)
