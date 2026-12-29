import { SortableListExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const sortableListProps = [
  {
    name: 'items',
    type: 'T[]',
    description: 'The ordered array of items to render.',
  },
  {
    name: 'getKey',
    type: '(item: T, index: number) => string | number',
    description: 'Returns a key for each item that stays the same when the order changes. It becomes the React key of the row.',
  },
  {
    name: 'renderItem',
    type: '(item: T, meta: { index: number; dragHandleProps: DragHandleProps }) => ReactNode',
    description:
      'Renders the content of a row, next to its grip. To let a second element move the row too, spread `dragHandleProps` on a `<button draggable>` with `touch-action: none`.',
  },
  {
    name: 'onReorder',
    type: '(items: T[]) => void',
    description:
      'Called with the new items array once a drag ends, and at each keyboard move.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Keeps the order as it is: no row can be dragged or moved with the keyboard, and the list is dimmed.',
  },
  {
    name: 'gripLabel',
    type: 'string',
    default: "'Reorder item'",
    description: 'The name of each grip for a screen reader. The content of its row follows it.',
  },
  {
    name: 'movedLabel',
    type: '(position: number, count: number) => string',
    default: "'Moved to 2 of 3'",
    description:
      'What a screen reader says once a row stands in its new place. In Astro it is a text with `{position}` and `{count}`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the list container.',
  },
]

const usageCode = `import * as React from 'react'
import { SortableList } from '@refraction-ui/react'

export function InterviewSteps() {
  const [steps, setSteps] = React.useState([
    { id: 'call', label: 'First call' },
    { id: 'technical', label: 'Technical interview' },
    { id: 'task', label: 'Take-home task' },
    { id: 'final', label: 'Final interview' },
  ])

  return (
    <SortableList
      items={steps}
      getKey={(step) => step.id}
      onReorder={setSteps}
      renderItem={(step) => step.label}
    />
  )
}`

const astroUsageCode = `---
import { SortableList } from '@refraction-ui/astro'

const steps = [
  { id: 'call', label: 'First call' },
  { id: 'technical', label: 'Technical interview' },
  { id: 'task', label: 'Take-home task' },
  { id: 'final', label: 'Final interview' },
]
---

<SortableList id="interview-steps" items={steps} />

<script>
  // The ids from top to bottom, each time a row is moved.
  document.querySelector('#interview-steps')?.addEventListener('rfr-reorder', (event) => {
    console.log((event as CustomEvent<{ ids: string[] }>).detail.ids)
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some lists. */
:root {
  --rfr-sortable-list-gap: 0.625rem;
  --rfr-sortable-list-bg: hsl(var(--primary-soft));
  --rfr-sortable-list-fg: hsl(var(--primary-soft-foreground));
  --rfr-sortable-list-border-width: 0px;
  --rfr-sortable-list-radius: 1.25rem;
  --rfr-sortable-list-height: 3.5rem;
}`

const Key = ({ children }: { children: string }) => (
  <kbd className="rounded-sm border border-border bg-muted px-1 py-0.5 text-xs text-foreground">{children}</kbd>
)

export default function SortableListPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Sortable List</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A vertical list people put in their own order. Each row has a grip to
          drag it by, and the same grip moves the row with the arrow keys.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onReorder</code>{' '}
          receives the items in their new order.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic reorder</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded-sm">items</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">getKey</code>, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">renderItem</code>.
          Drag a row by the grip at its start to move it, with the mouse or with
          a finger.
        </p>
        <SortableListExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With custom row content</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">renderItem</code>{' '}
          returns what a row holds: here the name of a form field, its type, and
          whether it is required.
        </p>
        <SortableListExamples section="custom-row" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keyboard reorder</h2>
        <p className="text-sm text-muted-foreground">
          Move the focus to a grip.{' '}
          <Key>↑</Key> and <Key>↓</Key> move its row by one place, <Key>Home</Key>{' '}
          and <Key>End</Key> to the top or the bottom. A row at either end stays
          there; it never jumps round to the other end. A screen reader says each
          new place.
        </p>
        <SortableListExamples section="keyboard-note" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">disabled</code>{' '}
          the list is dimmed and its order stays as it is, for example once a plan
          is approved.
        </p>
        <SortableListExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colours, corners, sizes and grip of a row, and the place a dragged row will take, are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">sortableListTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={sortableListProps} />
      </section>
    </div>
  )
}
