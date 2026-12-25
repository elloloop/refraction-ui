'use client'

import * as React from 'react'
import { FlowEditor } from '@refraction-ui/react-flow-editor'
import type { FlowNode, FlowEdge } from '@refraction-ui/react-flow-editor'
import { OrderStep } from './order-step'

interface FlowEditorExamplesProps {
  section: 'order' | 'architecture' | 'decision-tree' | 'selected-node'
}

export function FlowEditorExamples({ section }: FlowEditorExamplesProps) {
  if (section === 'order') {
    return <OrderExample />
  }
  if (section === 'architecture') {
    return <ArchitectureExample />
  }
  if (section === 'decision-tree') {
    return <DecisionTreeExample />
  }
  if (section === 'selected-node') {
    return <SelectedNodeExample />
  }
  return null
}

/** Moves one of the nodes, for `onNodeMove`. */
const move = (nodes: FlowNode[], id: string, x: number, y: number) =>
  nodes.map((node) => (node.id === id ? { ...node, x, y } : node))

const STEP = { width: 176, height: 56 }

const ORDER_NODES: FlowNode[] = [
  { id: 'order', x: 48, y: 168, ...STEP, label: 'New order' },
  { id: 'stock', x: 312, y: 96, ...STEP, label: 'Check stock' },
  { id: 'wait', x: 312, y: 264, ...STEP, label: 'Back order' },
  { id: 'pay', x: 576, y: 48, ...STEP, label: 'Payment' },
  { id: 'ship', x: 576, y: 156, ...STEP, label: 'Delivery' },
  { id: 'thanks', x: 576, y: 264, ...STEP, label: 'Follow up' },
]

const ORDER_EDGES: FlowEdge[] = [
  { id: 'e1', source: 'order', target: 'stock' },
  { id: 'e2', source: 'order', target: 'wait' },
  { id: 'e3', source: 'stock', target: 'pay' },
  { id: 'e4', source: 'stock', target: 'ship' },
  { id: 'e5', source: 'wait', target: 'thanks' },
]

/** Steps with an icon and a line of text, drawn by `renderNode`; each can be selected and moved. */
function OrderExample() {
  const [nodes, setNodes] = React.useState(ORDER_NODES)
  const [selectedId, setSelectedId] = React.useState('pay')
  return (
    <FlowEditor
      nodes={nodes}
      edges={ORDER_EDGES}
      selectedId={selectedId}
      onNodeClick={setSelectedId}
      onNodeMove={(id, x, y) => setNodes((prev) => move(prev, id, x, y))}
      renderNode={(node) => <OrderStep {...node} />}
      aria-label="What happens to an order"
    />
  )
}

const ARCH_NODES: FlowNode[] = [
  { id: 'client', x: 48, y: 168, label: 'Client' },
  { id: 'api', x: 312, y: 168, label: 'API gateway' },
  { id: 'auth', x: 576, y: 72, label: 'Auth service' },
  { id: 'db', x: 576, y: 264, label: 'Database' },
]

const ARCH_EDGES: FlowEdge[] = [
  { id: 'e1', source: 'client', target: 'api', label: 'HTTPS' },
  { id: 'e2', source: 'api', target: 'auth', label: 'verify' },
  { id: 'e3', source: 'api', target: 'db', label: 'query' },
]

function ArchitectureExample() {
  const [nodes, setNodes] = React.useState(ARCH_NODES)
  const [selectedId, setSelectedId] = React.useState<string | undefined>()
  const selected = nodes.find((node) => node.id === selectedId)
  return (
    <div className="space-y-3">
      <FlowEditor
        nodes={nodes}
        edges={ARCH_EDGES}
        selectedId={selectedId}
        onNodeClick={(id) => setSelectedId((prev) => (prev === id ? undefined : id))}
        onNodeMove={(id, x, y) => setNodes((prev) => move(prev, id, x, y))}
        aria-label="System architecture diagram"
      />
      <p className="text-sm text-muted-foreground" aria-live="polite">
        {selected ? (
          <>
            Selected: <span className="font-medium text-foreground">{selected.label}</span>
          </>
        ) : (
          'Nothing selected.'
        )}
      </p>
    </div>
  )
}

const DECISION_NODES: FlowNode[] = [
  { id: 'start', x: 48, y: 120, label: 'Start', width: 104 },
  { id: 'q1', x: 288, y: 120, label: 'Signed in?' },
  { id: 'login', x: 616, y: 48, label: 'Show sign-in' },
  { id: 'dash', x: 616, y: 192, label: 'Show dashboard' },
]

const DECISION_EDGES: FlowEdge[] = [
  { id: 'e1', source: 'start', target: 'q1' },
  { id: 'e2', source: 'q1', target: 'login', label: 'No' },
  { id: 'e3', source: 'q1', target: 'dash', label: 'Yes' },
]

function DecisionTreeExample() {
  return (
    <FlowEditor
      nodes={DECISION_NODES}
      edges={DECISION_EDGES}
      showControls={false}
      aria-label="What a visitor sees first"
      className="h-72"
    />
  )
}

const SELECTED_NODES: FlowNode[] = [
  { id: 'draft', x: 48, y: 96, label: 'Draft' },
  { id: 'review', x: 332, y: 96, label: 'In review', selected: true },
  { id: 'live', x: 616, y: 96, label: 'Published' },
]

const SELECTED_EDGES: FlowEdge[] = [
  { id: 'e1', source: 'draft', target: 'review' },
  { id: 'e2', source: 'review', target: 'live' },
]

function SelectedNodeExample() {
  return (
    <FlowEditor
      nodes={SELECTED_NODES}
      edges={SELECTED_EDGES}
      showControls={false}
      aria-label="From draft to published"
      className="h-60"
    />
  )
}
