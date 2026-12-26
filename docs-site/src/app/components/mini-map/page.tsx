import { MiniMapExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const miniMapProps = [
  {
    name: 'items',
    type: 'MiniMapItem[]',
    description:
      'What to draw. Each item has `id`, `x`, `y` and, if you like, `width` and `height`, in the units of your canvas. Without a size it is a dot.',
  },
  {
    name: 'viewport',
    type: 'Rect',
    description:
      'The part of the canvas in view, `{ x, y, width, height }` in the same units. Draws the rectangle.',
  },
  {
    name: 'width',
    type: 'number',
    default: '200',
    description: 'Width of the map in px.',
  },
  {
    name: 'height',
    type: 'number',
    default: '140',
    description: 'Height of the map in px.',
  },
  {
    name: 'padding',
    type: 'number',
    default: '8',
    description: 'The least room in px between the content and each side. The content lies in the middle.',
  },
  {
    name: 'onViewportChange',
    type: '(center: { x: number; y: number }) => void',
    description:
      'Lets people move the view. A click, a drag or an arrow key calls it with the point the view should be centred on. React only.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Minimap'",
    description: 'What the map shows, for people who cannot see it.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the box. In Astro it is `class`.',
  },
]

const usageCode = `import { useRef, useState } from 'react'
import { MiniMap } from '@refraction-ui/react'

const notes = [
  { id: 'tables', x: 40, y: 32, width: 176, height: 128 },
  { id: 'band', x: 640, y: 40, width: 176, height: 128 },
  { id: 'lights', x: 984, y: 416, width: 176, height: 128 },
]

export function Board() {
  const board = useRef<HTMLDivElement>(null)
  const [view, setView] = useState({ x: 0, y: 0, width: 640, height: 320 })

  return (
    <div style={{ position: 'relative', width: 640 }}>
      <div
        ref={board}
        style={{ height: 320, overflow: 'auto' }}
        onScroll={({ currentTarget: el }) =>
          setView((v) => ({ ...v, x: el.scrollLeft, y: el.scrollTop }))
        }
      >
        {/* Your own canvas, larger than this box. */}
        <Notes items={notes} />
      </div>
      <MiniMap
        aria-label="Move around the board"
        items={notes}
        viewport={view}
        onViewportChange={({ x, y }) =>
          board.current?.scrollTo(x - view.width / 2, y - view.height / 2)
        }
        style={{ position: 'absolute', bottom: 16, right: 16 }}
      />
    </div>
  )
}`

const astroCode = `---
import { MiniMap } from '@refraction-ui/astro'

const notes = [
  { id: 'tables', x: 40, y: 32, width: 176, height: 128 },
  { id: 'band', x: 640, y: 40, width: 176, height: 128 },
  { id: 'lights', x: 984, y: 416, width: 176, height: 128 },
]
---
<!-- A still picture, drawn on the server. -->
<MiniMap
  aria-label="All notes and what is in view"
  items={notes}
  viewport={{ x: 0, y: 0, width: 640, height: 320 }}
/>`

const brandCode = `:root {
  --rfr-mini-map-dot-bg: hsl(var(--primary) / 0.5);
  --rfr-mini-map-dot-radius: 999px;
  --rfr-mini-map-viewport-bg: transparent;
  --rfr-mini-map-viewport-border: hsl(var(--foreground));
  --rfr-mini-map-shadow: var(--shadow-md);
}`

export default function MiniMapPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Mini Map</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A small picture of a large canvas: every item as a block, and a rectangle
          around what is in view. Lay it in a corner of a board or an editor.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On a board</h2>
        <p className="text-sm text-muted-foreground">
          Scroll the board and the rectangle follows. Click the map, drag on it or use the
          arrow keys, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onViewportChange</code> gives
          the point the board should be centred on.
        </p>
        <MiniMapExamples section="interactive" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Items only</h2>
        <p className="text-sm text-muted-foreground">
          Without a viewport the map only shows where things lie. It scales the items
          to fit its box and keeps their proportions.
        </p>
        <MiniMapExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">What is in view</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">viewport</code> draws a
          rectangle around the part that is in view. Without{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onViewportChange</code> the
          map is a picture and cannot be moved.
        </p>
        <MiniMapExamples section="viewport" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The map follows the theme. For more, set its own custom properties;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">miniMapTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={miniMapProps} />
      </section>
    </div>
  )
}
