import type * as React from 'react'
import { GraphView, type GraphEdge, type GraphNode } from '@refraction-ui/react-graph-view'
import { GraphViewExamples } from './examples'

const meta = { title: 'Data Display/GraphView' }
export default meta

export const LearningPath = {
  render: () => <GraphViewExamples section="learning-path" />,
}

export const NodeStates = {
  render: () => <GraphViewExamples section="states" />,
}

export const Choose = {
  render: () => <GraphViewExamples section="choose" />,
}

export const Words = {
  render: () => <GraphViewExamples section="words" />,
}

const nodes: GraphNode[] = [
  { id: 'a', x: 90, y: 40, label: 'Mastered', state: 'mastered' },
  { id: 'b', x: 230, y: 40, label: 'In progress', state: 'in-progress' },
  { id: 'c', x: 90, y: 140, label: 'Not started', state: 'not-started' },
  { id: 'd', x: 230, y: 140, label: 'Highlight', state: 'highlight' },
]

const edges: GraphEdge[] = [
  { id: '1', source: 'a', target: 'c' },
  { id: '2', source: 'b', target: 'c' },
  { id: '3', source: 'b', target: 'd' },
]

export const Everything = {
  render: () => (
    <div className="grid gap-6 md:grid-cols-2">
      <GraphView nodes={nodes} edges={edges} aria-label="To read" className="h-64" />
      <GraphView nodes={nodes} edges={edges} showLegend onNodeClick={() => {}} aria-label="To click" className="h-64" />
      <GraphView nodes={[]} edges={[]} showLegend aria-label="Empty" className="h-64" />
      <GraphView
        nodes={[
          ...nodes,
          { id: 'long', x: 220, y: 210, label: 'A concept with a long name that stays in one line', state: 'highlight' },
        ]}
        edges={[...edges, { id: '4', source: 'c', target: 'long' }]}
        aria-label="A long name"
      />
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={
        {
          '--rfr-graph-view-bg': 'hsl(var(--muted))',
          '--rfr-graph-view-border': 'transparent',
          '--rfr-graph-view-edge-fg': 'hsl(var(--primary))',
          '--rfr-graph-view-edge-width': '2px',
          '--rfr-graph-view-node-radius': '999px',
          '--rfr-graph-view-node-padding-x': '0.875rem',
          '--rfr-graph-view-node-font-size': '0.8125rem',
          '--rfr-graph-view-node-font-weight': '600',
          '--rfr-graph-view-node-not-started-bg': 'hsl(var(--card))',
          '--rfr-graph-view-legend-radius': '1rem',
          '--rfr-graph-view-legend-shadow': 'none',
        } as React.CSSProperties
      }
    >
      <GraphView nodes={nodes} edges={edges} showLegend aria-label="In a brand’s look" className="h-72" />
    </div>
  ),
}
