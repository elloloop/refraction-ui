import { GraphView } from '@refraction-ui/react-graph-view'
import type { Examples } from '../main'

const nodes = [
  { id: 'count', x: 16, y: 40, label: 'Counting', state: 'mastered' as const },
  { id: 'add', x: 170, y: 40, label: 'Adding', state: 'in-progress' as const },
  { id: 'multiply', x: 16, y: 150, label: 'Multiplying', state: 'not-started' as const },
  { id: 'fraction', x: 170, y: 150, label: 'Fractions', state: 'highlight' as const },
]
const edges = [
  { id: 'a', source: 'count', target: 'add' },
  { id: 'b', source: 'add', target: 'multiply' },
  { id: 'c', source: 'multiply', target: 'fraction' },
]
const nothing = () => {}

const examples: Examples = {
  states: () => <GraphView nodes={nodes} edges={edges} />,
  legend: () => <GraphView nodes={nodes} edges={edges} showLegend />,
  clickable: () => <GraphView nodes={nodes} edges={edges} onNodeClick={nothing} />,
  plain: () => (
    <GraphView
      nodes={[
        { id: 'a', x: 16, y: 30, label: 'Ada Lovelace wrote the first published computer program' },
        { id: 'b', x: 120, y: 160, label: 'Notes' },
        { id: 'c', x: 600, y: 420, label: 'Far away' },
      ]}
      edges={[
        { id: 'x', source: 'a', target: 'b' },
        { id: 'y', source: 'b', target: 'c' },
      ]}
    />
  ),
  empty: () => <GraphView nodes={[]} edges={[]} showLegend />,
  rtl: () => (
    <div dir="rtl">
      <GraphView nodes={nodes} edges={edges} showLegend />
    </div>
  ),
}

export default examples
