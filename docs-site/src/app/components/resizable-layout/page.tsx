import { ResizableLayoutExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const layoutProps = [
  {
    name: 'orientation',
    type: "'horizontal' | 'vertical'",
    default: "'horizontal'",
    description: 'Whether panes are arranged in a row or a column.',
  },
  {
    name: 'defaultSizes',
    type: 'number[]',
    default: '[50, 50]',
    description: 'Initial size of each pane, as a percentage. Length must match the pane count.',
  },
  {
    name: 'minSizes',
    type: 'number[]',
    description: 'Minimum percentage each pane may shrink to while dragging.',
  },
  {
    name: 'maxSizes',
    type: 'number[]',
    description: 'Maximum percentage each pane may grow to while dragging.',
  },
  {
    name: 'persistKey',
    type: 'string',
    description: 'localStorage key to persist sizes across reloads.',
  },
  {
    name: 'onSizesChange',
    type: '(sizes: number[]) => void',
    description: 'Called with the new sizes whenever a divider moves. React only.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the container.',
  },
]

const paneProps = [
  {
    name: 'index',
    type: 'number',
    description: 'Zero-based position of the pane in the layout. Required.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the pane.',
  },
  {
    name: 'orientation',
    type: "'horizontal' | 'vertical'",
    default: "'horizontal'",
    description: 'Astro only: the same as on the layout. In React the pane follows its layout.',
  },
]

const dividerProps = [
  {
    name: 'index',
    type: 'number',
    description: 'Index of the divider, sitting between pane[index] and pane[index + 1]. Required.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the draggable handle.',
  },
  {
    name: 'orientation',
    type: "'horizontal' | 'vertical'",
    default: "'horizontal'",
    description: 'Astro only: the same as on the layout. In React the divider follows its layout.',
  },
]

const usageCode = `import {
  ResizableLayout,
  ResizablePane,
  ResizableDivider,
} from '@refraction-ui/react'

export function MyComponent() {
  return (
    <ResizableLayout defaultSizes={[35, 65]} minSizes={[20, 40]} className="h-56">
      <ResizablePane index={0}>The list of notes</ResizablePane>
      <ResizableDivider index={0} aria-label="Width of the list" />
      <ResizablePane index={1}>The note itself</ResizablePane>
    </ResizableLayout>
  )
}`

const astroUsageCode = `---
import { ResizableDivider, ResizableLayout, ResizablePane } from '@refraction-ui/astro'
---

<ResizableLayout defaultSizes={[35, 65]} minSizes={[20, 40]} class="h-56">
  <ResizablePane index={0}>The list of notes</ResizablePane>
  <ResizableDivider index={0} aria-label="Width of the list" />
  <ResizablePane index={1}>The note itself</ResizablePane>
</ResizableLayout>`

const brandCode = `:root {
  --rfr-resizable-divider-color: transparent;
  --rfr-resizable-divider-hover: hsl(var(--accent-foreground));
  --rfr-resizable-divider-size: 3px;
}`

export default function ResizableLayoutPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Resizable Layout</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A flex container of panes separated by draggable dividers, using pointer events for
          mouse and touch.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Horizontal</h2>
        <p className="text-sm text-muted-foreground">
          Drag the divider to resize. Each pane is addressed by its{' '}
          <code className="text-xs bg-muted px-1 rounded">index</code>, and the divider sits between two panes. With the
          keyboard, the arrow keys, Home and End move a divider that has the focus.
        </p>
        <ResizableLayoutExamples section="horizontal" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Vertical</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">orientation=&quot;vertical&quot;</code> to stack panes and drag vertically.
          In Astro, give it to every <code className="text-xs bg-muted px-1 rounded">ResizablePane</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">ResizableDivider</code> as well.
        </p>
        <ResizableLayoutExamples section="vertical" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Multiple panes &amp; persistence</h2>
        <p className="text-sm text-muted-foreground">
          Add more panes and dividers, and pass <code className="text-xs bg-muted px-1 rounded">persistKey</code> to remember
          sizes in the browser: drag a divider here, then reload the page.
        </p>
        <ResizableLayoutExamples section="persisted" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The line between two panes is drawn from custom properties. The part that can be grabbed is always wider
          than the line. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">resizableLayoutTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ResizableLayout props</h2>
        <PropsTable props={layoutProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ResizablePane props</h2>
        <PropsTable props={paneProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ResizableDivider props</h2>
        <PropsTable props={dividerProps} />
      </section>
    </div>
  )
}
