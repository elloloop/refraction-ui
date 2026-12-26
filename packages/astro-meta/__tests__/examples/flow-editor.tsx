import { FlowEditor, type FlowEditorProps } from '@refraction-ui/react-flow-editor'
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

/** A diagram at a zoom and place of its owner, which stays there. */
export const placed = <FlowEditor {...props} zoom={0.5} x={20} y={10} />

/** In React the caller moves the nodes, in Astro they move themselves. */
export const movable = {
  react: <FlowEditor {...props} onNodeMove={() => {}} />,
  astro: <AstroFlowEditor {...props} movable />,
} satisfies Pair
