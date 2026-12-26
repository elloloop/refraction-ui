import { describe, it, expect } from 'vitest'
import {
  nodeCenter,
  nodeSize,
  edgePath,
  edgeArrowPath,
  edgeMidpoint,
  flowEditorTokens,
  flowNodeLabelClass,
  flowNodeVariants,
  contentBounds,
  createFlowEditor,
  nodeById,
  isNodeDrag,
  moveNodeWithKey,
} from '../src/index.js'
import type { FlowNode } from '../src/index.js'

const makeNode = (overrides: Partial<FlowNode> = {}): FlowNode => ({
  id: 'a',
  x: 0,
  y: 0,
  label: 'Node A',
  ...overrides,
})

describe('nodeCenter', () => {
  it('uses default dimensions when width/height are absent', () => {
    const center = nodeCenter(makeNode({ x: 0, y: 0 }))
    // Default: 160×48 → center at (80, 24)
    expect(center).toEqual({ x: 80, y: 24 })
  })

  it('uses explicit dimensions', () => {
    const center = nodeCenter(makeNode({ x: 10, y: 20, width: 100, height: 40 }))
    expect(center).toEqual({ x: 60, y: 40 })
  })
})

describe('nodeById', () => {
  it('returns the matching node', () => {
    const nodes = [makeNode({ id: 'a' }), makeNode({ id: 'b' })]
    expect(nodeById(nodes, 'b')?.id).toBe('b')
  })

  it('returns undefined for unknown ids', () => {
    expect(nodeById([makeNode()], 'z')).toBeUndefined()
  })
})

describe('edgePath', () => {
  it('returns a string starting with M', () => {
    const src = makeNode({ id: 'a', x: 0, y: 0 })
    const tgt = makeNode({ id: 'b', x: 300, y: 0 })
    const d = edgePath(src, tgt)
    expect(typeof d).toBe('string')
    expect(d.trimStart().startsWith('M')).toBe(true)
  })

  it('contains a cubic bezier command C', () => {
    const src = makeNode({ id: 'a', x: 0, y: 0 })
    const tgt = makeNode({ id: 'b', x: 200, y: 100 })
    expect(edgePath(src, tgt)).toContain('C')
  })
})

describe('edgeArrowPath', () => {
  it('ends in an arrowhead that points at the side of the target', () => {
    const src = makeNode({ id: 'a', x: 0, y: 0 })
    const tgt = makeNode({ id: 'b', x: 300, y: 100, height: 60 })
    expect(edgeArrowPath(src, tgt)).toBe(`${edgePath(src, tgt)} M 293 125 L 300 130 L 293 135`)
  })
})

describe('contentBounds', () => {
  it('returns zeros for an empty node list', () => {
    expect(contentBounds([])).toEqual({ minX: 0, minY: 0, maxX: 0, maxY: 0 })
  })

  it('computes bounds across all nodes', () => {
    const nodes: FlowNode[] = [
      makeNode({ id: 'a', x: 10, y: 20, width: 160, height: 48 }),
      makeNode({ id: 'b', x: 200, y: 5, width: 160, height: 48 }),
    ]
    const bounds = contentBounds(nodes)
    expect(bounds.minX).toBe(10)
    expect(bounds.minY).toBe(5)
    expect(bounds.maxX).toBe(360) // 200 + 160
    expect(bounds.maxY).toBe(68)  // 20 + 48
  })
})

describe('createFlowEditor', () => {
  it('exposes group role and aria-label', () => {
    const { ariaProps } = createFlowEditor()
    expect(ariaProps['role']).toBe('group')
    expect(ariaProps['aria-label']).toBe('Flow editor')
  })

  it('includes data-flow-editor attribute', () => {
    const { dataAttributes } = createFlowEditor()
    expect(dataAttributes['data-flow-editor']).toBe('true')
  })
})

describe('moving a node', () => {
  it('takes a press that hardly wanders for a click', () => {
    expect(isNodeDrag(2, -2)).toBe(false)
    expect(isNodeDrag(-3, 3)).toBe(true)
  })

  it('goes with the arrow keys, and leaves every other key alone', () => {
    const node = makeNode({ x: 40, y: 40 })
    expect(moveNodeWithKey(node, { key: 'ArrowRight' })).toEqual({ x: 48, y: 40 })
    expect(moveNodeWithKey(node, { key: 'ArrowUp' })).toEqual({ x: 40, y: 32 })
    expect(moveNodeWithKey(node, { key: 'Home' })).toBeUndefined()
    expect(moveNodeWithKey(node, { key: 'ArrowRight', metaKey: true })).toBeUndefined()
  })
})

describe('edgeMidpoint', () => {
  it('is halfway between the two sides an edge joins', () => {
    const source = makeNode({ x: 0, y: 0 })
    const target = makeNode({ id: 'b', x: 260, y: 100, height: 100 })
    expect(nodeSize(source)).toEqual({ width: 160, height: 48 })
    expect(edgeMidpoint(source, target)).toEqual({ x: 210, y: 87 })
  })
})

describe('look', () => {
  it('draws a selected node with a line of its own', () => {
    expect(flowNodeVariants({ selected: 'true' })).toContain('--rfr-flow-editor-node-border-selected')
    expect(flowNodeVariants()).not.toContain('--rfr-flow-editor-node-border-selected')
  })

  it('gives the line around a node a width of its own, in both places it is drawn', () => {
    const width = flowEditorTokens.tokens.nodeBorderWidth
    expect(flowNodeVariants({ selected: 'true' }).split(`var(${width.variable},${width.fallback})`)).toHaveLength(3)
  })

  it('lets a long name take two lines', () => {
    expect(flowNodeLabelClass).toContain('line-clamp-2')
    expect(flowNodeLabelClass).not.toContain('truncate')
  })

  it('shows hover and focus only on a node that can be used', () => {
    expect(flowNodeVariants()).toMatch(/focus-visible:.*hover:/)
    expect(flowNodeVariants({ interactive: 'false' })).not.toMatch(/focus-visible:|hover:/)
  })

  it('names every property after the component', () => {
    for (const { variable } of Object.values(flowEditorTokens.tokens)) {
      expect(variable).toMatch(/^--rfr-flow-editor-/)
    }
  })
})
