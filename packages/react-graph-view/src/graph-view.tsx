import * as React from 'react'
import { InfiniteCanvas } from '@refraction-ui/react-infinite-canvas'
import {
  createGraphView,
  graphArrowPath,
  nodeById,
  summarizeStates,
  resolveGraphViewLabels,
  graphNodeVariants,
  graphNodeLabelClass,
  graphEdgeClass,
  graphCanvasClass,
  graphLegendClass,
  graphLegendChipVariants,
  graphLegendCountClass,
  graphViewHeightClass,
  graphViewVariants,
  type GraphNode,
  type GraphEdge,
  type GraphNodeState,
  type GraphViewLabels,
} from '@refraction-ui/graph-view'
import { cn } from '@refraction-ui/shared'

export type { GraphNode, GraphEdge, GraphNodeState, GraphViewLabels }

/** Order in which legend states are rendered. */
const LEGEND_ORDER: GraphNodeState[] = ['mastered', 'in-progress', 'not-started', 'highlight']

export interface GraphViewProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect' | 'color' | 'content' | 'results'> {
  /** Nodes to render. */
  nodes: GraphNode[]
  /** Directed edges connecting nodes. */
  edges: GraphEdge[]
  /** Called when a node is clicked. With it the nodes are buttons. */
  onNodeClick?: (node: GraphNode) => void
  /** Show a legend summarising mastery-state counts. */
  showLegend?: boolean
  /** Your own words for the states, the legend and the zoom buttons, or another language. */
  labels?: Partial<GraphViewLabels>
}

/**
 * GraphView — a read-only knowledge / dependency graph rendered inside an
 * InfiniteCanvas (pan + zoom). Concept nodes are coloured by mastery state;
 * edges are SVG curves. An optional legend shows per-state node counts.
 *
 * The component is intentionally read-only: clicking a node fires `onNodeClick`
 * but never mutates the `nodes` array — the caller owns the data.
 */
export const GraphView = React.forwardRef<HTMLDivElement, GraphViewProps>(
  function GraphView({ nodes, edges, onNodeClick, showLegend = false, labels, className, ...props }, ref) {
    const api = createGraphView()
    const words = resolveGraphViewLabels(labels)
    const summary = React.useMemo(() => summarizeStates(nodes), [nodes])

    // Build a lookup map for resolving edge endpoints.
    const nodeMap = React.useMemo(() => {
      const m = new Map<string, GraphNode>()
      for (const n of nodes) m.set(n.id, n)
      return m
    }, [nodes])

    return (
      <div
        ref={ref}
        className={cn(graphViewVariants(), graphViewHeightClass, className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        <InfiniteCanvas showGrid showControls labels={labels} className={graphCanvasClass}>
          {/* The lines lie behind the nodes, and reach as far as those do. */}
          <svg
            width={1}
            height={1}
            aria-hidden="true"
            className="pointer-events-none absolute left-0 top-0 overflow-visible"
          >
            {edges.map((edge) => {
              const source = nodeMap.get(edge.source) ?? nodeById(nodes, edge.source)
              const target = nodeMap.get(edge.target) ?? nodeById(nodes, edge.target)
              if (!source || !target) return null
              return (
                <path
                  key={edge.id}
                  d={graphArrowPath(source, target)}
                  className={graphEdgeClass}
                />
              )
            })}
          </svg>

          {/* Node chips positioned absolutely */}
          {nodes.map((node) => {
            const state: GraphNodeState = node.state ?? 'not-started'
            const place = { left: node.x, top: node.y }
            const label = <span className={graphNodeLabelClass}>{node.label}</span>
            // A node nothing happens on is no button: the keyboard skips it.
            if (!onNodeClick) {
              return (
                <span key={node.id} data-state={state} className={graphNodeVariants({ state })} style={place}>
                  {label}
                  <span className="sr-only">, {words[state]}</span>
                </span>
              )
            }
            return (
              <button
                key={node.id}
                type="button"
                aria-label={node.label}
                aria-description={words[state]}
                data-state={state}
                className={graphNodeVariants({ state, interactive: 'true' })}
                style={place}
                onClick={() => onNodeClick(node)}
              >
                {label}
              </button>
            )
          })}
        </InfiniteCanvas>

        {/* Optional legend */}
        {showLegend && nodes.length > 0 && (
          <div
            role="list"
            aria-label={words.legend}
            className={graphLegendClass}
          >
            {LEGEND_ORDER.filter((s) => summary[s] > 0).map((s) => (
              <span
                key={s}
                role="listitem"
                className={graphLegendChipVariants({ state: s })}
              >
                {words[s]}
                <span className={graphLegendCountClass}>{summary[s]}</span>
              </span>
            ))}
          </div>
        )}
      </div>
    )
  },
)
