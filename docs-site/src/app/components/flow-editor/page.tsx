import { FlowEditorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const flowEditorProps = [
  {
    name: 'nodes',
    type: 'FlowNode[]',
    description: 'The boxes. Each has an `id`, a `label` and the `x` and `y` of its top left corner; `width`, `height` and `selected` are optional.',
  },
  {
    name: 'edges',
    type: 'FlowEdge[]',
    description: 'The arrows. Each has an `id` and points from the node `source` to the node `target`, with an optional `label` on it.',
  },
  {
    name: 'onNodeClick',
    type: '(id: string) => void',
    description: 'Called with the id of the node that was clicked. Without this and `onNodeMove` the nodes are text to read and not buttons. In Astro they are buttons as they come; set `interactive={false}` there.',
  },
  {
    name: 'onNodeMove',
    type: '(id: string, x: number, y: number) => void',
    description: 'Called while a node is dragged, or moved with the arrow keys, with its new place. Without it nodes stay where they are.',
  },
  {
    name: 'renderNode',
    type: '(node: FlowNode) => React.ReactNode',
    description: 'What a node shows in place of its label.',
  },
  {
    name: 'selectedId',
    type: 'string',
    description: 'Id of the selected node. Its line takes the primary colour.',
  },
  {
    name: 'zoom / x / y',
    type: 'number',
    description: 'Zoom and place of the canvas, when you keep them yourself. Left out, the editor keeps them.',
  },
  {
    name: 'onTransformChange',
    type: '(transform: CanvasTransform) => void',
    description: 'Called with `zoom`, `x` and `y` when the reader moves or zooms the canvas. With a `zoom`, `x` or `y` of yours, the canvas stays still without it. Astro sends an `rfr-canvas-change` event instead.',
  },
  {
    name: 'showGrid',
    type: 'boolean',
    default: 'true',
    description: 'Shows the dot grid of the canvas.',
  },
  {
    name: 'showControls',
    type: 'boolean',
    default: 'true',
    description: 'Shows the buttons to zoom out, zoom in and fit the diagram.',
  },
  {
    name: 'size',
    type: "'sm' | 'md' | 'lg'",
    default: "'md'",
    description: 'How high the editor is: 16, 24 or 32rem. A height in `className` or `style` goes first.',
  },
  {
    name: 'labels',
    type: 'Partial<InfiniteCanvasLabels>',
    description: 'Names of the zoom buttons, for another language: `zoomControls`, `zoomOut`, `zoomIn` and `fit`.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Flow editor'",
    description: 'What a screen reader calls the diagram. Say what it shows.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the editor.',
  },
]

const usageCode = `import { useState } from 'react'
import { FlowEditor, type FlowEdge, type FlowNode } from '@refraction-ui/react'

const start: FlowNode[] = [
  { id: 'shop', x: 48, y: 96, label: 'Shop' },
  { id: 'payments', x: 312, y: 96, label: 'Payments' },
]

const edges: FlowEdge[] = [
  { id: 'e1', source: 'shop', target: 'payments', label: 'charge' },
]

export function Architecture() {
  const [nodes, setNodes] = useState(start)
  const [selectedId, setSelectedId] = useState<string>()

  return (
    <FlowEditor
      nodes={nodes}
      edges={edges}
      selectedId={selectedId}
      onNodeClick={setSelectedId}
      onNodeMove={(id, x, y) =>
        setNodes((nodes) => nodes.map((node) => (node.id === id ? { ...node, x, y } : node)))
      }
      aria-label="Architecture diagram"
    />
  )
}`

const astroCode = `---
import { FlowEditor } from '@refraction-ui/astro'

const nodes = [
  { id: 'shop', x: 48, y: 96, label: 'Shop' },
  { id: 'payments', x: 312, y: 96, label: 'Payments' },
]
const edges = [{ id: 'e1', source: 'shop', target: 'payments', label: 'charge' }]
---

<!-- \`movable\` takes the place of onNodeMove: a node moves itself, and tells of it. -->
<FlowEditor nodes={nodes} edges={edges} selectedId="payments" movable aria-label="Architecture diagram" />

<script>
  document.addEventListener('rfr-flow-node-move', (event) => {
    const { id, x, y } = (event as CustomEvent).detail
    console.log(id, x, y)
  })
</script>`

const viewportCode = `const [view, setView] = useState({ zoom: 0.8, x: 24, y: 24 })

<FlowEditor nodes={nodes} edges={edges} {...view} onTransformChange={setView} />`

const brandCode = `:root {
  --rfr-flow-editor-edge-fg: hsl(var(--primary));
  --rfr-flow-editor-edge-width: 2px;
  --rfr-flow-editor-node-radius: 999px;
  --rfr-flow-editor-node-shadow: var(--shadow-md);
  --rfr-flow-editor-node-border: transparent;
}`

export default function FlowEditorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Flow Editor</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A canvas for flows, architecture diagrams and decision trees. Pan and zoom to look around; select a node, drag
          it, or move it with the arrow keys, and its arrows follow.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Nodes of your own</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">renderNode</code> draws what is in a node. Click a step to
          select it, or drag it.
        </p>
        <FlowEditorExamples section="order" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Architecture diagram</h2>
        <p className="text-sm text-muted-foreground">
          As it comes, a node shows its label, and an arrow can have one too.
        </p>
        <FlowEditorExamples section="architecture" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Decision tree</h2>
        <p className="text-sm text-muted-foreground">
          Say on the line which answer leads where. Without{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onNodeMove</code> the nodes stay in place, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">{'showControls={false}'}</code> leaves out the zoom buttons.
        </p>
        <FlowEditorExamples section="decision-tree" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Selected node</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded-sm">selectedId</code> or set{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">selected: true</code> on the node itself, as
          “In review” has here.
        </p>
        <FlowEditorExamples section="selected-node" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Where the reader is</h2>
        <p className="text-sm text-muted-foreground">
          Keep the zoom and the place yourself to save them with the diagram, or to show one part of it.
        </p>
        <CodeBlock code={viewportCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The editor follows the theme. For more, set its own custom properties;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">flowEditorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={flowEditorProps} />
      </section>
    </div>
  )
}
