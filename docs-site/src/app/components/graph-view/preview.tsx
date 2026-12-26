import { GraphView, type GraphEdge, type GraphNode } from '@refraction-ui/react-graph-view'

const nodes: GraphNode[] = [
  { id: 'values', x: 62, y: 92, label: 'Values', state: 'mastered' },
  { id: 'loops', x: 176, y: 34, label: 'Loops', state: 'mastered' },
  { id: 'functions', x: 176, y: 150, label: 'Functions', state: 'mastered' },
  { id: 'arrays', x: 290, y: 34, label: 'Arrays', state: 'mastered' },
  { id: 'recursion', x: 290, y: 150, label: 'Recursion', state: 'highlight' },
  { id: 'sorting', x: 398, y: 34, label: 'Sorting', state: 'in-progress' },
  { id: 'trees', x: 398, y: 92, label: 'Trees', state: 'in-progress' },
  { id: 'graphs', x: 398, y: 150, label: 'Graphs', state: 'not-started' },
  { id: 'search', x: 500, y: 92, label: 'Search', state: 'not-started' },
]

const edge = (source: string, target: string): GraphEdge => ({ id: `${source}-${target}`, source, target })

const edges = [
  edge('values', 'loops'),
  edge('values', 'functions'),
  edge('loops', 'arrays'),
  edge('functions', 'recursion'),
  edge('arrays', 'sorting'),
  edge('arrays', 'trees'),
  edge('recursion', 'trees'),
  edge('recursion', 'graphs'),
  edge('sorting', 'search'),
  edge('trees', 'search'),
  edge('graphs', 'search'),
]

const near: Record<string, [x: number, y: number]> = {
  arrays: [62, 40],
  recursion: [62, 134],
  sorting: [172, 28],
  trees: [172, 87],
  graphs: [172, 146],
  search: [270, 87],
}
const few = nodes.filter(({ id }) => id in near).map((node) => ({ ...node, x: near[node.id][0], y: near[node.id][1] }))

/** What the components page shows for Graph View: what to learn, and what comes before it. */
export default function Preview() {
  return (
    <div className="w-full">
      <GraphView nodes={nodes} edges={edges} aria-label="Learning path" className="stage-lift hidden h-[11.5rem] @md:flex" />
      <GraphView
        nodes={few}
        edges={edges.filter(({ source, target }) => source in near && target in near)}
        aria-label="Learning path"
        className="h-44 @md:hidden"
      />
    </div>
  )
}
