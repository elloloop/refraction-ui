/** A node in the flow editor canvas. */
export type FlowNode = {
  id: string
  x: number
  y: number
  width?: number
  height?: number
  label: string
  selected?: boolean
}

/** A directed edge connecting two nodes. */
export type FlowEdge = {
  id: string
  source: string
  target: string
  label?: string
}

/** Default node dimensions used when width/height are not specified. */
const DEFAULT_NODE_WIDTH = 160
const DEFAULT_NODE_HEIGHT = 48

/** The size a node is drawn at. */
export function nodeSize(node: FlowNode): { width: number; height: number } {
  return { width: node.width ?? DEFAULT_NODE_WIDTH, height: node.height ?? DEFAULT_NODE_HEIGHT }
}

/**
 * Compute the center point of a node in canvas coordinates.
 * Uses the node's explicit dimensions when available, otherwise falls back to
 * the default box size.
 */
export function nodeCenter(node: FlowNode): { x: number; y: number } {
  const { width, height } = nodeSize(node)
  return { x: node.x + width / 2, y: node.y + height / 2 }
}

/**
 * Find a node by id. Returns `undefined` when not found; callers must guard.
 */
export function nodeById(
  nodes: FlowNode[],
  id: string,
): FlowNode | undefined {
  return nodes.find((n) => n.id === id)
}

/**
 * Produce an SVG cubic-bezier path `d` string between the anchor points of two
 * nodes. The control handles extend horizontally from each anchor so the curve
 * is smooth regardless of relative position.
 *
 * Source anchor: right-center of the source node.
 * Target anchor: left-center of the target node.
 */
export function edgePath(source: FlowNode, target: FlowNode): string {
  const x1 = source.x + nodeSize(source).width
  const y1 = source.y + nodeSize(source).height / 2
  const x2 = target.x
  const y2 = target.y + nodeSize(target).height / 2

  const dx = Math.abs(x2 - x1)
  const handleLen = Math.max(dx * 0.5, 40)

  const cx1 = x1 + handleLen
  const cy1 = y1
  const cx2 = x2 - handleLen
  const cy2 = y2

  return `M ${x1} ${y1} C ${cx1} ${cy1}, ${cx2} ${cy2}, ${x2} ${y2}`
}

/**
 * The line of `edgePath` with an arrowhead where it meets the target. Both are
 * one path, so the head always has the colour and the width of its line.
 */
export function edgeArrowPath(source: FlowNode, target: FlowNode): string {
  const x = target.x
  const y = target.y + nodeSize(target).height / 2
  return `${edgePath(source, target)} M ${x - 7} ${y - 5} L ${x} ${y} L ${x - 7} ${y + 5}`
}

/** Pixels a press may wander before it is a drag and no longer a click. */
const DRAG_SLOP = 4
/** How far an arrow key moves a node. */
const KEY_STEP = 8

const ARROWS: Record<string, readonly [number, number]> = {
  ArrowLeft: [-1, 0],
  ArrowRight: [1, 0],
  ArrowUp: [0, -1],
  ArrowDown: [0, 1],
}

/** Whether a pointer that went this many pixels since it was pressed drags the node. */
export function isNodeDrag(dx: number, dy: number): boolean {
  return Math.hypot(dx, dy) >= DRAG_SLOP
}

/** Where a key takes a node, or `undefined` for a key that moves none. */
export function moveNodeWithKey(
  node: Pick<FlowNode, 'x' | 'y'>,
  event: { key: string; altKey?: boolean; ctrlKey?: boolean; metaKey?: boolean },
): { x: number; y: number } | undefined {
  const arrow = ARROWS[event.key]
  if (!arrow || event.altKey || event.ctrlKey || event.metaKey) return undefined
  return { x: node.x + arrow[0] * KEY_STEP, y: node.y + arrow[1] * KEY_STEP }
}

/** The middle of an edge, where its label is. */
export function edgeMidpoint(source: FlowNode, target: FlowNode): { x: number; y: number } {
  return {
    x: (source.x + nodeSize(source).width + target.x) / 2,
    y: (source.y + nodeSize(source).height / 2 + target.y + nodeSize(target).height / 2) / 2,
  }
}

/**
 * Compute the bounding box that contains all nodes. Useful for fitting the
 * viewport to content. Returns zeros when the node list is empty.
 */
export function contentBounds(nodes: FlowNode[]): {
  minX: number
  minY: number
  maxX: number
  maxY: number
} {
  if (nodes.length === 0) {
    return { minX: 0, minY: 0, maxX: 0, maxY: 0 }
  }

  let minX = Infinity
  let minY = Infinity
  let maxX = -Infinity
  let maxY = -Infinity

  for (const node of nodes) {
    const { width: w, height: h } = nodeSize(node)
    if (node.x < minX) minX = node.x
    if (node.y < minY) minY = node.y
    if (node.x + w > maxX) maxX = node.x + w
    if (node.y + h > maxY) maxY = node.y + h
  }

  return { minX, minY, maxX, maxY }
}

/** Accessibility and data attributes for the root flow editor container. */
export interface FlowEditorAPI {
  ariaProps: Record<string, string | number | boolean>
  dataAttributes: Record<string, string>
}

/**
 * Return the framework-agnostic root attributes for a FlowEditor.
 * Adapters spread `ariaProps` and `dataAttributes` on the outermost element.
 */
export function createFlowEditor(): FlowEditorAPI {
  return {
    ariaProps: {
      role: 'group',
      'aria-label': 'Flow editor',
    },
    dataAttributes: {
      'data-flow-editor': 'true',
    },
  }
}
