import * as React from 'react'
import { FlowEditor } from '@refraction-ui/react-flow-editor'
import type { Examples } from '../main'

const nodes = [
  { id: 'start', x: 16, y: 40, width: 130, label: 'Order placed' },
  { id: 'pay', x: 190, y: 130, width: 130, label: 'Take payment' },
  { id: 'ship', x: 16, y: 240, width: 130, label: 'Ship it' },
]
const edges = [
  { id: 'a', source: 'start', target: 'pay', label: 'then' },
  { id: 'b', source: 'pay', target: 'ship' },
]
const nothing = () => {}

function Editable() {
  const [places, setPlaces] = React.useState(nodes)
  const [chosen, setChosen] = React.useState<string>()
  return (
    <FlowEditor
      nodes={places}
      edges={edges}
      selectedId={chosen}
      onNodeClick={setChosen}
      onNodeMove={(id, x, y) => setPlaces((all) => all.map((n) => (n.id === id ? { ...n, x, y } : n)))}
    />
  )
}

const examples: Examples = {
  still: () => <FlowEditor nodes={nodes} edges={edges} selectedId="pay" />,
  editable: () => <Editable />,
  clickable: () => <FlowEditor nodes={nodes} edges={edges} onNodeClick={nothing} selectedId="start" size="sm" />,
  bare: () => (
    <FlowEditor
      nodes={[
        { id: 'a', x: 16, y: 24, label: 'A step with a very long name that has to wrap onto lines and then stop' },
        { id: 'b', x: 120, y: 140, label: 'Done' },
      ]}
      edges={[{ id: 'e', source: 'a', target: 'b', label: 'when approved' }]}
      showGrid={false}
      showControls={false}
      size="sm"
    />
  ),
  empty: () => <FlowEditor nodes={[]} edges={[]} size="lg" />,
  rtl: () => (
    <div dir="rtl">
      <FlowEditor nodes={nodes} edges={edges} />
    </div>
  ),
}

export default examples
