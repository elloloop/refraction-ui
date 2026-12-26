import { GraphView } from '@refraction-ui/react-graph-view'
import type { ComponentProps } from 'react'
import { astroOnly, type Pair } from '../to-astro'

const AstroGraphView = astroOnly('GraphView')

const graph: ComponentProps<typeof GraphView> = {
  nodes: [
    { id: 'trees', x: 60, y: 32, label: 'Trees', state: 'mastered' },
    { id: 'graphs', x: 180, y: 32, label: 'Graphs' },
  ],
  edges: [{ id: '1', source: 'trees', target: 'graphs' }],
  showLegend: true,
}

/** A page of HTML holds no function, so in Astro a prop makes the nodes buttons. */
export const pressable: Pair = {
  react: <GraphView {...graph} onNodeClick={() => {}} />,
  astro: <AstroGraphView {...graph} interactive />,
}

const german = { mastered: 'Gelernt', 'not-started': 'Offen', legend: 'Legende' }

export const translated: Pair = {
  react: <GraphView {...graph} labels={german} />,
  astro: <AstroGraphView {...graph} labels={german} />,
}
