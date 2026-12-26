import { FlowEditor, type FlowEditorProps, type FlowNode } from '@refraction-ui/react-flow-editor'
import { astroOnly, type Pair } from '../to-astro'

const AstroFlowEditor = astroOnly('FlowEditor')

const props: FlowEditorProps = {
  nodes: [
    { id: 'order', x: 40, y: 68, label: 'Order' },
    { id: 'pay', x: 300, y: 68, label: 'Payment' },
  ],
  edges: [{ id: '1', source: 'order', target: 'pay', label: 'then' }],
  'aria-label': 'An order',
}

const drawn = { selectedId: 'pay', renderNode: (node: FlowNode) => <strong>{node.label}</strong> }

/** In React a node is a button when the caller listens to it, in Astro it is one as it comes. */
export default {
  react: <FlowEditor {...props} {...drawn} onNodeClick={() => {}} />,
  astro: <AstroFlowEditor {...props} {...drawn} />,
} satisfies Pair

/** A diagram to read, whose nodes are no buttons, in the words and at the height of its owner. */
export const still = {
  react: <FlowEditor {...props} selectedId="pay" size="sm" labels={{ zoomIn: 'Vergrößern' }} />,
  astro: <AstroFlowEditor {...props} selectedId="pay" size="sm" labels={{ zoomIn: 'Vergrößern' }} interactive={false} />,
} satisfies Pair

/** A diagram at a zoom and place of its owner, which stays there. */
export const placed = {
  react: <FlowEditor {...props} zoom={0.5} x={20} y={10} onNodeClick={() => {}} />,
  astro: <AstroFlowEditor {...props} zoom={0.5} x={20} y={10} />,
} satisfies Pair

/** In React the caller moves the nodes, in Astro they move themselves. */
export const movable = {
  react: <FlowEditor {...props} onNodeMove={() => {}} />,
  astro: <AstroFlowEditor {...props} movable />,
} satisfies Pair
