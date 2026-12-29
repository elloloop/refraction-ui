import { HierarchyCanvasExample } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const props = [
  {
    name: 'items',
    type: 'HierarchyItem[]',
    description:
      'The cards to draw: each has an `id`, and the `parentId` of the card above it. A card without a parent is a root, and there may be several. A parent that is missing, or a loop, is an error.',
  },
  {
    name: 'orientation',
    type: "'vertical' | 'horizontal'",
    default: "'vertical'",
    description: 'Whether the tree grows downwards or to the side, which is to the left on a page read from the right.',
  },
  {
    name: 'renderItem',
    type: '(id: string) => ReactNode',
    description: 'Draws the card with this `id`. It gets a box of the size set in `geometry`; fill it.',
  },
  {
    name: 'scale',
    type: 'number',
    default: '1',
    description: 'Size of the whole tree. 0.5 is half of it, 2 is twice.',
  },
  {
    name: 'geometry',
    type: 'Partial<HierarchyGeometry>',
    description:
      'Sizes in pixels: `width` (248) and `height` (164) of a card, `siblingGap` (24), `levelGap` (64), `padding` (24), and `cornerRadius` (8) of the lines.',
  },
  {
    name: 'levelLabel',
    type: '(level: number) => string',
    default: "Level 1, Level 2, …",
    description: 'What a screen reader says after a card, from its level, for another language.',
  },
  {
    name: 'className',
    type: 'string',
    description:
      'Classes for the view that scrolls. Without a height of its own it takes about two thirds of the window: `min(68vh, 680px)`, and at least 360px.',
  },
]

const usage = `import { Card, HierarchyCanvas } from '@refraction-ui/react'

const teams = [
  { id: 'Product' },
  { id: 'Design', parentId: 'Product' },
  { id: 'Engineering', parentId: 'Product' },
]

export function TeamTree() {
  return (
    <HierarchyCanvas
      role="group"
      aria-label="Teams"
      orientation="vertical"
      items={teams}
      geometry={{ width: 200, height: 80 }}
      renderItem={(id) => <Card className="flex h-full items-center p-4">{id}</Card>}
    />
  )
}`

const brandCode = `:root {
  --rfr-hierarchy-canvas-line-fg: hsl(var(--primary));
  --rfr-hierarchy-canvas-line-opacity: 1;
  --rfr-hierarchy-canvas-line-width: 2px;
}`

export default function HierarchyCanvasPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Hierarchy Canvas</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Cards arranged as a tree, such as who reports to whom, joined by lines. It grows downwards or to the side, and
          scrolls both ways.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Teams</h2>
        <p className="text-sm text-muted-foreground">
          The cards are your own: anything goes inside, buttons too. To close a branch, leave its cards out.
        </p>
        <HierarchyCanvasExample />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usage }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The canvas has no surface of its own: a class gives it one. Its lines follow the theme, or these custom
          properties; <code className="text-xs bg-muted px-1 rounded-sm">hierarchyCanvasTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-1 pl-5 text-sm text-muted-foreground">
          <li>
            While it has something to scroll to, the canvas takes the focus, so that the arrow keys scroll it. Give it a{' '}
            <code className="text-xs bg-muted px-1 rounded-sm">role</code> and an{' '}
            <code className="text-xs bg-muted px-1 rounded-sm">aria-label</code>, or{' '}
            <code className="text-xs bg-muted px-1 rounded-sm">{'tabIndex={-1}'}</code> when your own code moves the
            focus between the cards.
          </li>
          <li>
            Screen readers and the Tab key meet the cards in the order of the items, each with its level. The lines are
            not read out.
          </li>
          <li>When the tree changes, the card that has the focus stays in view. Without one, the first root does.</li>
          <li>Choose cards large enough for longer words and larger text.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={props} />
      </section>
    </div>
  )
}
