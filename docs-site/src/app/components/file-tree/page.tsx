import { FileTreeExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const fileTreeProps = [
  {
    name: 'nodes',
    type: 'FileTreeNode[]',
    description:
      'The files and folders. Each has an `id` and a `label`; a folder has `children`, which may be empty. `icon` takes the place of the drawn folder or file, and `disabled` greys a row out.',
  },
  {
    name: 'expandedIds',
    type: 'string[]',
    description: 'The ids of the open folders, when your code keeps track of them with `onExpandedChange`.',
  },
  {
    name: 'defaultExpandedIds',
    type: 'string[]',
    description: 'The folders that are open at first, when the tree keeps track itself.',
  },
  {
    name: 'selectedId',
    type: 'string | null',
    description: 'The id of the selected row, when your code keeps track of it with `onSelectionChange`.',
  },
  {
    name: 'defaultSelectedId',
    type: 'string | null',
    description: 'The row that is selected at first, when the tree keeps track itself.',
  },
  {
    name: 'onExpandedChange',
    type: '(ids: string[]) => void',
    description: 'Called with the ids of the open folders when one opens or closes.',
  },
  {
    name: 'onSelectionChange',
    type: '(id: string | null) => void',
    description: 'Called with the id of the row that was chosen.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'File tree'",
    description: 'The name of the tree for a screen reader.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the element around the tree.',
  },
]

const usageCode = `import { useState } from 'react'
import { FileTree, type FileTreeNode } from '@refraction-ui/react'

const nodes: FileTreeNode[] = [
  {
    id: 'src',
    label: 'src',
    children: [{ id: 'src/index.ts', label: 'index.ts' }],
  },
  { id: 'package.json', label: 'package.json' },
]

export function Project() {
  const [selected, setSelected] = useState<string | null>('src/index.ts')

  return (
    <FileTree
      nodes={nodes}
      defaultExpandedIds={['src']}
      selectedId={selected}
      onSelectionChange={setSelected}
      aria-label="Project files"
    />
  )
}`

const astroCode = `---
import { FileTree } from '@refraction-ui/astro'

const nodes = [
  {
    id: 'src',
    label: 'src',
    children: [{ id: 'src/index.ts', label: 'index.ts' }],
  },
  { id: 'package.json', label: 'package.json' },
]
---

<FileTree
  nodes={nodes}
  defaultExpandedIds={['src']}
  defaultSelectedId="src/index.ts"
  aria-label="Project files"
/>

<script>
  document.addEventListener('rfr-file-tree-select', (event) => {
    console.log((event as CustomEvent).detail.id)
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around a tree. */
:root {
  --rfr-file-tree-height: 2.25rem;
  --rfr-file-tree-radius: 9999px;
  --rfr-file-tree-indent: 1.25rem;
  --rfr-file-tree-bg-selected: hsl(var(--primary));
  --rfr-file-tree-fg-selected: hsl(var(--primary-foreground));
}`

export default function FileTreePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">File Tree</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          Files in their folders, as in the side bar of an editor. Folders open and close, one row is selected, and
          all of it works from the keyboard.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A project</h2>
        <p className="text-sm text-muted-foreground">
          Choose a file to read it. A row that is <code className="rounded-sm bg-muted px-1 text-xs">disabled</code>{' '}
          stays in sight but cannot be chosen.
        </p>
        <FileTreeExamples section="basic" />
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
          Rows follow the theme. For more, set the tree&apos;s own custom properties;{' '}
          <code className="rounded-sm bg-muted px-1 text-xs">fileTreeTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>Tab goes to the tree once. The up and down arrow keys, Home and End move between the rows.</li>
          <li>The right arrow key opens a folder and the left one closes it; from right to left the two change places. Enter
            and Space do what a press does: they choose a row, and open or close a folder.</li>
          <li>A screen reader says how deep a row is, whether a folder is open, and which row is selected.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={fileTreeProps} />
      </section>
    </div>
  )
}
