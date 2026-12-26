import * as React from 'react'
import {
  InfiniteCanvas,
  type CanvasTransform,
  type InfiniteCanvasLabels,
} from '@refraction-ui/react-infinite-canvas'
import {
  createFlowEditor,
  edgeArrowPath,
  edgeMidpoint,
  isNodeDrag,
  moveNodeWithKey,
  nodeById,
  nodeSize,
  flowEditorVariants,
  flowCanvasClass,
  flowNodeVariants,
  flowNodeLabelClass,
  flowEdgePathClass,
  flowEdgeLabelClass,
  type FlowNode,
  type FlowEdge,
} from '@refraction-ui/flow-editor'
import { cn } from '@refraction-ui/shared'

export type { FlowNode, FlowEdge }

export interface FlowEditorProps
  extends Omit<
    React.HTMLAttributes<HTMLDivElement>,
    'onSelect' | 'results' | 'color' | 'content'
  > {
  /** The nodes to render on the canvas. */
  nodes: FlowNode[]
  /** The directed edges connecting nodes. */
  edges: FlowEdge[]
  /**
   * Called when a node is clicked; receives the node's id. Without this and
   * `onNodeMove` the nodes are plain boxes, and no buttons.
   */
  onNodeClick?: (id: string) => void
  /**
   * Called when a node is dragged, or moved with the arrow keys.
   * Receives the node id and the new (x, y) canvas coordinates.
   */
  onNodeMove?: (id: string, x: number, y: number) => void
  /** Override the rendering of individual node boxes. */
  renderNode?: (node: FlowNode) => React.ReactNode
  /** Id of the currently selected node (controlled). */
  selectedId?: string
  /** Controlled zoom level. */
  zoom?: number
  /** Controlled pan offset (x). */
  x?: number
  /** Controlled pan offset (y). */
  y?: number
  /** Called when the canvas is moved or zoomed. A controlled one stays still without it. */
  onTransformChange?: (transform: CanvasTransform) => void
  /** Whether to show the pan/zoom grid. */
  showGrid?: boolean
  /** Whether to show zoom/pan controls. */
  showControls?: boolean
  /** How high the editor is, unless a class or style says so: 16, 24 or 32rem. */
  size?: 'sm' | 'md' | 'lg'
  /** Names of the zoom buttons, in English unless told otherwise. */
  labels?: Partial<InfiniteCanvasLabels>
}

interface NodeDrag {
  pointerId: number
  /** Where the pointer, and the node, started. */
  from: { px: number; py: number; x: number; y: number }
  moving: boolean
}

/**
 * FlowEditor — a node-and-edge diagram editor.
 *
 * Renders inside `<InfiniteCanvas>` so the whole graph is pan/zoomable.
 * Edges are drawn as SVG cubic bezier paths behind the node boxes.
 * With `onNodeMove` a node follows the pointer and the arrow keys.
 */
export const FlowEditor = React.forwardRef<HTMLDivElement, FlowEditorProps>(
  function FlowEditor(
    {
      nodes,
      edges,
      onNodeClick,
      onNodeMove,
      renderNode,
      selectedId,
      zoom,
      x,
      y,
      onTransformChange,
      showGrid = true,
      showControls = true,
      size = 'md',
      labels,
      className,
      ...props
    },
    ref,
  ) {
    const api = createFlowEditor()
    const interactive = Boolean(onNodeClick || onNodeMove)

    // A pixel on the screen is less of the canvas the further it is zoomed in.
    const zoomRef = React.useRef(1)
    const isControlled = zoom !== undefined || x !== undefined || y !== undefined
    if (isControlled) zoomRef.current = zoom ?? 1
    const dragRef = React.useRef<NodeDrag | null>(null)
    const [draggingId, setDraggingId] = React.useState<string | null>(null)

    const handleTransformChange = (next: CanvasTransform) => {
      if (!isControlled) zoomRef.current = next.zoom
      onTransformChange?.(next)
    }

    const handlePointerDown = (event: React.PointerEvent<HTMLDivElement>, node: FlowNode) => {
      dragRef.current = null
      if (!onNodeMove || event.button !== 0) return
      // The press is for the node, and the canvas stays where it is.
      event.stopPropagation()
      dragRef.current = {
        pointerId: event.pointerId,
        from: { px: event.clientX, py: event.clientY, x: node.x, y: node.y },
        moving: false,
      }
    }

    const handlePointerMove = (event: React.PointerEvent<HTMLDivElement>, node: FlowNode) => {
      const drag = dragRef.current
      if (!drag || drag.pointerId !== event.pointerId || event.buttons === 0) return
      const dx = event.clientX - drag.from.px
      const dy = event.clientY - drag.from.py
      if (!drag.moving) {
        if (!isNodeDrag(dx, dy)) return
        drag.moving = true
        event.currentTarget.setPointerCapture(event.pointerId)
        setDraggingId(node.id)
      }
      onNodeMove?.(node.id, drag.from.x + dx / zoomRef.current, drag.from.y + dy / zoomRef.current)
    }

    const handleClick = (node: FlowNode) => {
      // The click a browser sends at the end of a drag chose nothing.
      const dragged = dragRef.current?.moving
      dragRef.current = null
      if (!dragged) onNodeClick?.(node.id)
    }

    const handleKeyDown = (event: React.KeyboardEvent<HTMLDivElement>, node: FlowNode) => {
      // Keys pressed in something `renderNode` drew are its own.
      if (event.target !== event.currentTarget) return
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault()
        onNodeClick?.(node.id)
        return
      }
      const next = onNodeMove && moveNodeWithKey(node, event)
      if (!next) return
      event.preventDefault()
      onNodeMove(node.id, next.x, next.y)
    }

    return (
      <div
        ref={ref}
        className={cn(flowEditorVariants({ size }), className)}
        {...(api.ariaProps as React.HTMLAttributes<HTMLDivElement>)}
        {...api.dataAttributes}
        {...props}
      >
        <InfiniteCanvas
          showGrid={showGrid}
          showControls={showControls}
          labels={labels}
          zoom={zoom}
          x={x}
          y={y}
          onTransformChange={isControlled && !onTransformChange ? undefined : handleTransformChange}
          className={flowCanvasClass}
        >
          {/* The lines lie behind the nodes, and reach as far as those do. */}
          <svg
            width={1}
            height={1}
            className="pointer-events-none absolute left-0 top-0 overflow-visible"
            aria-hidden="true"
          >
            {edges.map((edge) => {
              const src = nodeById(nodes, edge.source)
              const tgt = nodeById(nodes, edge.target)
              if (!src || !tgt) return null
              const middle = edgeMidpoint(src, tgt)
              return (
                <g key={edge.id}>
                  <path d={edgeArrowPath(src, tgt)} className={flowEdgePathClass} />
                  {edge.label != null && (
                    <text
                      x={middle.x}
                      y={middle.y}
                      textAnchor="middle"
                      className={flowEdgeLabelClass}
                    >
                      {edge.label}
                    </text>
                  )}
                </g>
              )
            })}
          </svg>

          {/* Node layer — positioned absolutely by x/y */}
          {nodes.map((node) => {
            const isSelected = node.selected || node.id === selectedId
            return (
              <div
                key={node.id}
                // A node that nobody listens to is no button, only text.
                {...(interactive
                  ? {
                      role: 'button',
                      tabIndex: 0,
                      'aria-pressed': Boolean(isSelected),
                      'aria-label': node.label,
                    }
                  : { 'aria-current': isSelected ? true : undefined })}
                className={flowNodeVariants({
                  selected: isSelected ? 'true' : 'false',
                  interactive: interactive ? 'true' : 'false',
                  draggable: onNodeMove ? 'true' : 'false',
                })}
                data-dragging={draggingId === node.id ? '' : undefined}
                style={{ left: node.x, top: node.y, ...nodeSize(node) }}
                onClick={() => handleClick(node)}
                onKeyDown={(e) => handleKeyDown(e, node)}
                onPointerDown={(e) => handlePointerDown(e, node)}
                onPointerMove={(e) => handlePointerMove(e, node)}
                onPointerUp={() => setDraggingId(null)}
                onPointerCancel={() => {
                  dragRef.current = null
                  setDraggingId(null)
                }}
              >
                {renderNode ? (
                  renderNode(node)
                ) : (
                  <span className={flowNodeLabelClass}>{node.label}</span>
                )}
              </div>
            )
          })}
        </InfiniteCanvas>
      </div>
    )
  },
)
