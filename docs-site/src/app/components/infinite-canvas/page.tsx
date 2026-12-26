import { InfiniteCanvasExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const infiniteCanvasProps = [
  { name: 'children', type: 'React.ReactNode', description: 'What is on the canvas, each thing with a `left` and `top` of its own.' },
  { name: 'showGrid', type: 'boolean', default: 'false', description: 'Dots in the background that move and grow with the content.' },
  { name: 'showControls', type: 'boolean', default: 'false', description: 'Buttons to zoom out, to zoom in and to show everything.' },
  {
    name: 'contentBounds',
    type: 'Bounds',
    description: 'The part the last button shows, as `minX`, `minY`, `maxX` and `maxY`. Left out, it shows everything there is.',
  },
  {
    name: 'pan',
    type: 'boolean',
    default: 'true',
    description: 'Lets people move the canvas by dragging it, with two fingers or with the arrow keys.',
  },
  { name: 'minZoom', type: 'number', default: '0.25', description: 'How far people can zoom out. 1 is the real size.' },
  { name: 'maxZoom', type: 'number', default: '4', description: 'How far people can zoom in.' },
  { name: 'zoom', type: 'number', description: 'The zoom, when you keep it yourself.' },
  { name: 'x', type: 'number', description: 'How far the content is moved to the right, in pixels, when you keep it yourself.' },
  { name: 'y', type: 'number', description: 'How far the content is moved down, in pixels, when you keep it yourself.' },
  {
    name: 'onTransformChange',
    type: '(transform: CanvasTransform) => void',
    description:
      'Called with `zoom`, `x` and `y` when somebody moves or zooms the canvas. In Astro listen for `rfr-canvas-change`, which has them in `event.detail`.',
  },
  {
    name: 'labels',
    type: 'Partial<InfiniteCanvasLabels>',
    default: 'English',
    description:
      'The names of the buttons for screen readers, in your own words or another language: `zoomOut`, `zoomIn`, `fit`, and `zoomControls` for the three together.',
  },
  { name: 'aria-label', type: 'string', default: "'Canvas'", description: 'What the canvas is of, for screen readers.' },
  { name: 'className', type: 'string', description: 'Classes for the canvas. Give it a height.' },
]

const usageCode = `import { InfiniteCanvas, StickyNote } from '@refraction-ui/react'

export function Board() {
  return (
    <InfiniteCanvas showGrid showControls className="h-80 w-full">
      <StickyNote color="yellow" text="What did the guests miss last year?" author="Imani" x={40} y={48} />
      <StickyNote color="blue" text="Breakfast by the water" author="Theo" x={320} y={32} />
      <div className="absolute left-80 top-48 rounded-lg border border-border bg-card p-3">
        Anything else, at a place of its own
      </div>
    </InfiniteCanvas>
  )
}`

const astroCode = `---
import { InfiniteCanvas, StickyNote } from '@refraction-ui/astro'
---

<InfiniteCanvas id="board" showGrid showControls class="h-80 w-full">
  <StickyNote color="yellow" text="What did the guests miss last year?" author="Imani" x={40} y={48} />
  <StickyNote color="blue" text="Breakfast by the water" author="Theo" x={320} y={32} />
</InfiniteCanvas>

<script>
  document.getElementById('board')?.addEventListener('rfr-canvas-change', (event) => {
    const { zoom, x, y } = (event as CustomEvent).detail
    localStorage.setItem('board', JSON.stringify({ zoom, x, y }))
  })
</script>`

const fitCode = `<InfiniteCanvas
  showGrid
  showControls
  contentBounds={{ minX: 40, minY: 52, maxX: 936, maxY: 268 }}
  className="h-80 w-full"
>
  {steps}
</InfiniteCanvas>`

const controlledCode = `import { useState, type ReactNode } from 'react'
import { Button, InfiniteCanvas } from '@refraction-ui/react'

const days = ['Friday', 'Saturday', 'Sunday']

export function Trip({ children }: { children: ReactNode }) {
  const [view, setView] = useState({ zoom: 1, x: 0, y: 0 })

  return (
    <>
      {days.map((day, i) => (
        <Button key={day} variant="ghost" onClick={() => setView({ zoom: 1, x: i * -480, y: 0 })}>
          {day}
        </Button>
      ))}
      <InfiniteCanvas {...view} onTransformChange={setView} showGrid className="h-72 w-full">
        {children}
      </InfiniteCanvas>
    </>
  )
}`

const brandCode = `/* Once for the whole app, or on any element around a canvas. */
:root {
  --rfr-infinite-canvas-bg: hsl(var(--muted));
  --rfr-infinite-canvas-grid-fg: hsl(var(--primary) / 0.5);
  --rfr-infinite-canvas-grid-gap: 2rem;
  --rfr-infinite-canvas-controls-radius: 999px;
  --rfr-infinite-canvas-button-radius: 999px;
}`

export default function InfiniteCanvasPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Infinite Canvas</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A surface without edges for whiteboards, maps and diagrams. People drag it to look around and zoom in and out;
          you put anything on it, at a place of its own.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A whiteboard</h2>
        <p className="text-sm text-muted-foreground">
          Drag it, or use the arrow keys. Scroll or pinch to zoom in where the pointer is. The buttons zoom too, and the
          last one shows everything at once.
        </p>
        <InfiniteCanvasExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Wider than the page</h2>
        <p className="text-sm text-muted-foreground">
          The last button brings into view what <code className={code}>contentBounds</code> says, here all six steps.
          Left out, it is whatever the canvas holds.
        </p>
        <InfiniteCanvasExamples section="fit" />
        <CodeBlock code={fitCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Taking people somewhere</h2>
        <p className="text-sm text-muted-foreground">
          Keep <code className={code}>zoom</code>, <code className={code}>x</code> and <code className={code}>y</code>{' '}
          yourself to jump to a place, or to save where somebody was. Pass{' '}
          <code className={code}>onTransformChange</code> as well, or the canvas stays still.
        </p>
        <InfiniteCanvasExamples section="controls" />
        <CodeBlock code={controlledCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The surface, the dots and the buttons are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>infiniteCanvasTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={infiniteCanvasProps} />
      </section>
    </div>
  )
}
