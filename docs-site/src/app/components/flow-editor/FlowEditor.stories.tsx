import type * as React from 'react'
import { FlowEditor, type FlowEdge, type FlowNode } from '@refraction-ui/react-flow-editor'
import { FlowEditorExamples } from './examples'

const meta = { title: 'Layout/FlowEditor' }
export default meta

export const Order = {
  render: () => <FlowEditorExamples section="order" />,
}

export const Architecture = {
  render: () => <FlowEditorExamples section="architecture" />,
}

export const DecisionTree = {
  render: () => <FlowEditorExamples section="decision-tree" />,
}

export const SelectedNode = {
  render: () => <FlowEditorExamples section="selected-node" />,
}

const nodes: FlowNode[] = [
  { id: 'a', x: 24, y: 72, width: 120, label: 'Order' },
  { id: 'b', x: 232, y: 24, width: 120, label: 'Payment' },
  { id: 'c', x: 232, y: 120, width: 120, label: 'A name longer than its node', selected: true },
]

const edges: FlowEdge[] = [
  { id: '1', source: 'a', target: 'b', label: 'pay' },
  { id: '2', source: 'a', target: 'c' },
]

export const Everything = {
  render: () => (
    <div className="grid gap-6 md:grid-cols-2">
      <FlowEditor nodes={nodes} edges={edges} onNodeClick={() => {}} size="sm" aria-label="Nodes to click" />
      <FlowEditor
        nodes={nodes}
        edges={edges}
        showGrid={false}
        showControls={false}
        aria-label="Without grid and buttons"
        className="h-64"
      />
      <FlowEditor nodes={[]} edges={[]} size="sm" aria-label="Empty" />
      <FlowEditor
        nodes={nodes.map((node) => ({ ...node, height: 56, label: node.id === 'c' ? 'Delivery' : node.label }))}
        edges={edges}
        renderNode={(node) => (
          <span className="block w-full px-3 text-left">
            <span className="block truncate text-sm font-medium">{node.label}</span>
            <span className="block truncate text-xs text-muted-foreground">Service {node.id.toUpperCase()}</span>
          </span>
        )}
        aria-label="Nodes with a content of their own"
        className="h-64"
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
          '--rfr-flow-editor-bg': 'hsl(var(--muted))',
          '--rfr-flow-editor-border': 'transparent',
          '--rfr-flow-editor-grid-fg': 'transparent',
          '--rfr-flow-editor-edge-fg': 'hsl(var(--primary))',
          '--rfr-flow-editor-edge-width': '2px',
          '--rfr-flow-editor-label-fg': 'hsl(var(--foreground))',
          '--rfr-flow-editor-node-radius': '999px',
          '--rfr-flow-editor-node-border-width': '2px',
          '--rfr-flow-editor-node-border': 'transparent',
          '--rfr-flow-editor-node-shadow': 'var(--shadow-md)',
          '--rfr-flow-editor-node-font-weight': '600',
        } as React.CSSProperties
      }
    >
      <FlowEditor nodes={nodes} edges={edges} aria-label="In a brand’s look" className="h-64" />
    </div>
  ),
}
