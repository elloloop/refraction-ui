import * as React from 'react'
import {
  clampZoom,
  fitTransform,
  zoomAt,
  pinchTransform,
  transformToCss,
  createInfiniteCanvas,
  measureCanvasContent,
  resolveInfiniteCanvasLabels,
  infiniteCanvasVariants,
  canvasGridStyle,
  canvasContentClass,
  canvasControlsClass,
  canvasZoomButtonVariants,
  canvasZoomIconClass,
  canvasIconPaths,
  type CanvasPinch,
  type CanvasTransform,
  type Bounds,
  type InfiniteCanvasLabels,
} from '@refraction-ui/infinite-canvas'
import { cn } from '@refraction-ui/shared'

export type { CanvasTransform, Bounds, InfiniteCanvasLabels }

export interface InfiniteCanvasProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** Controlled zoom level. */
  zoom?: number
  /** Controlled pan offset (x). */
  x?: number
  /** Controlled pan offset (y). */
  y?: number
  /**
   * Whether a drag, two fingers and the arrow keys move the canvas (default
   * true). A controlled one needs `onTransformChange` for it.
   */
  pan?: boolean
  /** Minimum zoom level (default 0.25). */
  minZoom?: number
  /** Maximum zoom level (default 4). */
  maxZoom?: number
  /** Show a dot-grid background. */
  showGrid?: boolean
  /** Show the zoom-controls overlay (−, +, fit). */
  showControls?: boolean
  /** Called when the wheel, a drag, a pinch, a key or a zoom button changes the transform. */
  onTransformChange?: (transform: CanvasTransform) => void
  /** Content bounds used by the fit control. Measured from the content when left out. */
  contentBounds?: Bounds
  /** The names of the zoom buttons in your own words, or another language. */
  labels?: Partial<InfiniteCanvasLabels>
}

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

interface Press {
  /** The pointers on the canvas: one drags it, a second finger pinches. */
  points: Map<number, { x: number; y: number }>
  touch: boolean
  /** Where they were, and the canvas with them, when the last of them came or went. */
  start: { x: number; y: number }[]
  from: CanvasTransform
}

function ControlButton({
  label,
  icon,
  disabled = false,
  onPress,
}: {
  label: string
  icon: keyof typeof canvasIconPaths
  disabled?: boolean
  onPress: () => void
}) {
  return (
    <button
      type="button"
      className={canvasZoomButtonVariants()}
      aria-label={label}
      title={label}
      aria-disabled={disabled || undefined}
      onClick={disabled ? undefined : onPress}
    >
      <svg
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={1.75}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
        className={canvasZoomIconClass}
      >
        <path d={canvasIconPaths[icon]} />
      </svg>
    </button>
  )
}

/**
 * InfiniteCanvas — a pan/zoom viewport foundation.
 *
 * Renders a `role="group"` container that clips children and applies a CSS
 * transform to a content layer, enabling infinite-canvas interactions
 * (whiteboard, system-design diagram, goal-graph).
 *
 * Supports controlled (`zoom`/`x`/`y`) and uncontrolled usage. The wheel and
 * two fingers zoom around the pointer; dragging and the arrow keys move the
 * canvas. A controlled canvas without `onTransformChange` is a still picture,
 * and leaves the wheel to the page.
 */
export const InfiniteCanvas = React.forwardRef<HTMLDivElement, InfiniteCanvasProps>(
  function InfiniteCanvas(
    {
      zoom: zoomProp,
      x: xProp,
      y: yProp,
      pan = true,
      minZoom = 0.25,
      maxZoom = 4,
      showGrid = false,
      showControls = false,
      onTransformChange,
      contentBounds,
      labels,
      className,
      style,
      children,
      onPointerDown,
      onPointerMove,
      onPointerUp,
      onPointerCancel,
      onKeyDown,
      ...props
    },
    ref,
  ) {
    const isControlled =
      zoomProp !== undefined || xProp !== undefined || yProp !== undefined

    const [internal, setInternal] = React.useState<CanvasTransform>({
      zoom: 1,
      x: 0,
      y: 0,
    })
    const [panning, setPanning] = React.useState(false)

    const transform: CanvasTransform = isControlled
      ? { zoom: zoomProp ?? 1, x: xProp ?? 0, y: yProp ?? 0 }
      : internal

    const containerRef = React.useRef<HTMLDivElement | null>(null)
    const contentRef = React.useRef<HTMLDivElement | null>(null)
    // Several wheel or pointer events can come before the next render; each has
    // to start from the last one.
    const latest = React.useRef(transform)
    latest.current = transform
    const press = React.useRef<Press | null>(null)

    const apply = (next: CanvasTransform) => {
      if (!isControlled) {
        latest.current = next
        setInternal(next)
      }
      onTransformChange?.(next)
    }

    const canZoom = !isControlled || onTransformChange !== undefined
    const canPan = pan && canZoom

    const zoomTo = (zoom: number, point?: { x: number; y: number }) => {
      const el = containerRef.current
      const next = clampZoom(zoom, minZoom, maxZoom)
      if (!el || next === latest.current.zoom) return
      apply(zoomAt(latest.current, next, point ?? { x: el.clientWidth / 2, y: el.clientHeight / 2 }))
    }

    const handleWheel = (e: WheelEvent) => {
      e.preventDefault()
      const box = containerRef.current!.getBoundingClientRect()
      // A wheel that counts lines, and a pinch, report far smaller numbers.
      const delta = e.deltaY * (e.deltaMode === 1 ? 16 : 1) * (e.ctrlKey ? 5 : 1)
      zoomTo(latest.current.zoom * Math.exp(-delta * 0.001), {
        x: e.clientX - box.left,
        y: e.clientY - box.top,
      })
    }
    const wheel = React.useRef(handleWheel)
    wheel.current = handleWheel

    // React listens to the wheel passively, and the page would scroll as well.
    React.useEffect(() => {
      const el = containerRef.current
      if (!el || !canZoom) return
      const listener = (e: WheelEvent) => wheel.current(e)
      el.addEventListener('wheel', listener, { passive: false })
      return () => el.removeEventListener('wheel', listener)
    }, [canZoom])

    const pointOf = (e: React.PointerEvent<HTMLDivElement>) => {
      const box = e.currentTarget.getBoundingClientRect()
      return { x: e.clientX - box.left, y: e.clientY - box.top }
    }

    /** The pointers that are left go on from where the canvas is now. */
    const restart = (held: Press) => {
      held.start = [...held.points.values()]
      held.from = latest.current
    }

    const handlePointerDown = (e: React.PointerEvent<HTMLDivElement>) => {
      onPointerDown?.(e)
      if (!canPan || e.defaultPrevented || e.button > 1) return
      if ((e.target as Element).closest('input,select,textarea,[contenteditable]')) return
      const held = press.current
      const touch = e.pointerType === 'touch'
      if (!held) {
        const point = pointOf(e)
        press.current = { points: new Map([[e.pointerId, point]]), touch, start: [point], from: latest.current }
      } else if (touch && held.touch && held.points.size === 1) {
        held.points.set(e.pointerId, pointOf(e))
        restart(held)
        for (const id of held.points.keys()) e.currentTarget.setPointerCapture(id)
        setPanning(true)
      }
    }

    const handlePointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
      onPointerMove?.(e)
      const held = press.current
      if (!held?.points.has(e.pointerId)) return
      const point = pointOf(e)
      held.points.set(e.pointerId, point)
      if (held.points.size === 2) {
        const now = [...held.points.values()] as CanvasPinch
        apply(pinchTransform(held.from, held.start as CanvasPinch, now, minZoom, maxZoom))
        return
      }
      const dx = point.x - held.start[0]!.x
      const dy = point.y - held.start[0]!.y
      if (!panning) {
        if (Math.hypot(dx, dy) < DRAG_SLOP) return
        // Only now: a captured pointer takes the click away from what is under it.
        e.currentTarget.setPointerCapture(e.pointerId)
        setPanning(true)
      }
      apply({ ...latest.current, x: held.from.x + dx, y: held.from.y + dy })
    }

    const endPan = (e: React.PointerEvent<HTMLDivElement>) => {
      const held = press.current
      if (!held?.points.delete(e.pointerId)) return
      if (held.points.size > 0) return restart(held)
      press.current = null
      setPanning(false)
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      if (!canPan || e.defaultPrevented || e.target !== e.currentTarget) return
      const arrow = ARROWS[e.key]
      if (!arrow || e.metaKey || e.ctrlKey || e.altKey) return
      e.preventDefault()
      const { zoom, x, y } = latest.current
      apply({ zoom, x: x + arrow[0] * KEY_STEP, y: y + arrow[1] * KEY_STEP })
    }

    const handleFit = () => {
      const el = containerRef.current
      if (!el || !contentRef.current) return
      const bounds = contentBounds ?? measureCanvasContent(contentRef.current, latest.current.zoom)
      apply(
        bounds
          ? fitTransform(bounds, el.clientWidth, el.clientHeight, 32, minZoom, maxZoom)
          : { zoom: 1, x: 0, y: 0 },
      )
    }

    const words = resolveInfiniteCanvasLabels(labels)
    const api = createInfiniteCanvas({ zoom: transform.zoom })

    const setRefs = (node: HTMLDivElement | null) => {
      containerRef.current = node
      if (typeof ref === 'function') ref(node)
      else if (ref) ref.current = node
    }

    return (
      <div
        ref={setRefs}
        className={cn(
          infiniteCanvasVariants({
            grid: showGrid ? 'true' : 'false',
            pan: canPan ? 'true' : 'false',
          }),
          className,
        )}
        tabIndex={canPan ? 0 : undefined}
        data-panning={panning ? '' : undefined}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
        style={showGrid ? { ...canvasGridStyle(transform), ...style } : style}
        onPointerDown={handlePointerDown}
        onPointerMove={handlePointerMove}
        onPointerUp={(e) => {
          onPointerUp?.(e)
          endPan(e)
        }}
        onPointerCancel={(e) => {
          onPointerCancel?.(e)
          endPan(e)
        }}
        onKeyDown={handleKeyDown}
      >
        <div
          ref={contentRef}
          className={canvasContentClass}
          style={{ transform: transformToCss(transform), transformOrigin: '0 0' }}
        >
          {children}
        </div>

        {showControls && (
          <div
            className={canvasControlsClass}
            role="group"
            aria-label={words.zoomControls}
            onPointerDown={(e) => e.stopPropagation()}
          >
            <ControlButton
              label={words.zoomOut}
              icon="zoomOut"
              disabled={transform.zoom <= minZoom}
              onPress={() => zoomTo(latest.current.zoom / 1.25)}
            />
            <ControlButton
              label={words.zoomIn}
              icon="zoomIn"
              disabled={transform.zoom >= maxZoom}
              onPress={() => zoomTo(latest.current.zoom * 1.25)}
            />
            <ControlButton label={words.fit} icon="fit" onPress={handleFit} />
          </div>
        )}
      </div>
    )
  },
)
