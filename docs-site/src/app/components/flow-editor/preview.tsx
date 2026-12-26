import { FlowEditor, type FlowEdge, type FlowNode } from '@refraction-ui/react-flow-editor'
import { OrderStep } from './order-step'

const size = { width: 148, height: 54 }

const nodes: FlowNode[] = [
  { id: 'order', x: 18, y: 160, ...size, label: 'New order' },
  { id: 'stock', x: 206, y: 82, ...size, label: 'Check stock' },
  { id: 'wait', x: 206, y: 250, ...size, label: 'Back order' },
  { id: 'pay', x: 394, y: 34, ...size, label: 'Payment', selected: true },
  { id: 'ship', x: 394, y: 142, ...size, label: 'Delivery' },
  { id: 'thanks', x: 394, y: 250, ...size, label: 'Follow up' },
]

const edges: FlowEdge[] = [
  { id: '1', source: 'order', target: 'stock' },
  { id: '2', source: 'order', target: 'wait' },
  { id: '3', source: 'stock', target: 'pay', label: 'yes' },
  { id: '4', source: 'stock', target: 'ship' },
  { id: '5', source: 'wait', target: 'thanks' },
]

const small: FlowNode[] = [
  { ...nodes[0], x: 8, y: 72 },
  { ...nodes[3], x: 164, y: 14 },
  { ...nodes[4], x: 164, y: 130 },
]

const smallEdges: FlowEdge[] = [
  { id: '1', source: 'order', target: 'pay' },
  { id: '2', source: 'order', target: 'ship' },
]

/** What the components page shows for Flow Editor: what happens to an order. */
export default function Preview() {
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <FlowEditor
        nodes={nodes}
        edges={edges}
        renderNode={(node) => <OrderStep {...node} />}
        aria-label="What happens to an order"
        className="hidden h-[24.5rem] @md:flex"
      />
      <FlowEditor
        nodes={small}
        edges={smallEdges}
        showControls={false}
        renderNode={(node) => <OrderStep {...node} />}
        aria-label="What happens to an order"
        className="h-[12.5rem] @md:hidden"
      />
    </div>
  )
}
