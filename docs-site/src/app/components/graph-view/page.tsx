import { GraphViewExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const graphViewProps = [
  {
    name: 'nodes',
    type: 'GraphNode[]',
    description:
      'What to draw: each node has an `id`, a `label`, the place of its middle, `x` and `y` in pixels, and an optional `state`. Without one it is `not-started`.',
  },
  {
    name: 'edges',
    type: 'GraphEdge[]',
    description: 'The arrows: each has an `id`, and the ids of the nodes it joins. It points from `source` to `target`.',
  },
  {
    name: 'onNodeClick',
    type: '(node: GraphNode) => void',
    description:
      'Called when a node is pressed. With it the nodes are buttons; without it they are only text. In Astro, set `interactive` and listen for `rfr-graph-node-click`, whose `detail` holds the `id`.',
  },
  {
    name: 'showLegend',
    type: 'boolean',
    default: 'false',
    description: 'Shows what the colours mean, and how many nodes are in each state.',
  },
  {
    name: 'labels',
    type: 'Partial<GraphViewLabels>',
    default: 'English',
    description:
      'Your own words, or another language: one for each state, `mastered`, `in-progress`, `not-started` and `highlight`, `legend`, the name of the legend for screen readers, and `zoomControls`, `zoomOut`, `zoomIn` and `fit`, those of the zoom buttons.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Knowledge graph'",
    description: 'What the graph is of, for screen readers.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the frame. Set a height here; without one it is 20rem.',
  },
]

const usageCode = `import { GraphView, type GraphEdge, type GraphNode } from '@refraction-ui/react'

const nodes: GraphNode[] = [
  { id: 'arrays', x: 200, y: 60, label: 'Arrays', state: 'mastered' },
  { id: 'searching', x: 100, y: 180, label: 'Searching', state: 'in-progress' },
  { id: 'sorting', x: 300, y: 180, label: 'Sorting', state: 'not-started' },
]

const edges: GraphEdge[] = [
  { id: 'arrays-searching', source: 'arrays', target: 'searching' },
  { id: 'arrays-sorting', source: 'arrays', target: 'sorting' },
]

export function LearningPath() {
  return (
    <GraphView
      nodes={nodes}
      edges={edges}
      showLegend
      aria-label="Learning path"
      className="h-80"
    />
  )
}`

const astroCode = `---
import { GraphView } from '@refraction-ui/astro'

const nodes = [
  { id: 'arrays', x: 200, y: 60, label: 'Arrays', state: 'mastered' },
  { id: 'searching', x: 100, y: 180, label: 'Searching', state: 'in-progress' },
  { id: 'sorting', x: 300, y: 180, label: 'Sorting', state: 'not-started' },
]

const edges = [
  { id: 'arrays-searching', source: 'arrays', target: 'searching' },
  { id: 'arrays-sorting', source: 'arrays', target: 'sorting' },
]
---

<GraphView nodes={nodes} edges={edges} showLegend aria-label="Learning path" class="h-80" />`

const wordsCode = `<GraphView
  nodes={nodes}
  edges={edges}
  showLegend
  labels={{ mastered: 'Done', 'in-progress': 'Under way', 'not-started': 'Planned', highlight: 'Next' }}
/>`

const brandCode = `:root {
  --rfr-graph-view-edge-fg: hsl(var(--primary) / 0.5);
  --rfr-graph-view-node-radius: 999px;
  --rfr-graph-view-node-mastered-bg: hsl(var(--success));
  --rfr-graph-view-node-mastered-fg: hsl(var(--success-foreground));
  --rfr-graph-view-node-mastered-border: hsl(var(--success));
}`

export default function GraphViewPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Graph View</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          What leads to what: topics joined by arrows, each in the colour of how far you are with it. Drag to move
          around, and zoom in and out. You say where each node goes.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Learning path</h2>
        <p className="text-sm text-muted-foreground">
          The topics of a course, and which comes before which. With{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">showLegend</code> a legend counts the
          topics in each state.
        </p>
        <GraphViewExamples section="learning-path" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          Every node has one of four states:{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">mastered</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">in-progress</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">not-started</code> or{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">highlight</code>, for the one to look at.
        </p>
        <GraphViewExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Choose a node</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">onNodeClick</code> the nodes are buttons, which the
          keyboard reaches too. Press a topic to see what comes before it and after it.
        </p>
        <GraphViewExamples section="choose" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own words</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">labels</code> renames the states, or translates them, in
          the legend and for screen readers.
        </p>
        <GraphViewExamples section="words" />
        <CodeBlock code={wordsCode} language="tsx" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The graph follows the theme until you set its custom properties, and the legend follows the nodes.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">graphViewTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={graphViewProps} />
      </section>
    </div>
  )
}
