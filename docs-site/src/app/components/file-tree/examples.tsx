'use client'

import * as React from 'react'
import { FileTree, type FileTreeNode } from '@refraction-ui/react-file-tree'

const PROJECT: FileTreeNode[] = [
  {
    id: 'app',
    label: 'app',
    children: [
      {
        id: 'app/checkout',
        label: 'checkout',
        children: [
          { id: 'app/checkout/page.tsx', label: 'page.tsx' },
          { id: 'app/checkout/total.ts', label: 'total.ts' },
        ],
      },
      { id: 'app/layout.tsx', label: 'layout.tsx' },
    ],
  },
  {
    id: 'public',
    label: 'public',
    children: [{ id: 'public/logo.svg', label: 'logo.svg' }],
  },
  { id: '.env.local', label: '.env.local', disabled: true },
  { id: 'package.json', label: 'package.json' },
  { id: 'README.md', label: 'README.md' },
]

const FILES: Record<string, string> = {
  'app/checkout/page.tsx': `import { total } from './total'

export default function Checkout({ lines }) {
  return <h1>To pay: {total(lines)}</h1>
}`,
  'app/checkout/total.ts': `/** What the lines of an order cost together. */
export function total(lines) {
  return lines.reduce(
    (sum, line) => sum + line.price * line.count,
    0,
  )
}`,
  'app/layout.tsx': `export default function Layout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  )
}`,
  'public/logo.svg': `<svg viewBox="0 0 24 24">
  <circle cx="12" cy="12" r="9" />
</svg>`,
  'package.json': `{
  "name": "corner-shop",
  "private": true
}`,
  'README.md': `# Corner shop

Bread, milk and the paper, delivered before eight.`,
}

interface FileTreeExamplesProps {
  section: 'basic'
}

export function FileTreeExamples({ section }: FileTreeExamplesProps) {
  if (section === 'basic') return <ProjectExample />
  return null
}

/** A project beside the file that is open. A folder opens in the tree and leaves the file as it is. */
function ProjectExample() {
  const [selected, setSelected] = React.useState<string | null>('app/checkout/total.ts')
  const [file, setFile] = React.useState('app/checkout/total.ts')

  return (
    <div className="grid overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card sm:grid-cols-[15rem_minmax(0,1fr)]">
      <div className="border-b border-border p-2 sm:min-h-80 sm:border-b-0 sm:border-e">
        <FileTree
          nodes={PROJECT}
          defaultExpandedIds={['app', 'app/checkout']}
          selectedId={selected}
          onSelectionChange={(id) => {
            setSelected(id)
            if (id && id in FILES) setFile(id)
          }}
          aria-label="Project files"
        />
      </div>
      <div className="min-w-0">
        <p className="border-b border-border px-4 py-2.5 text-xs text-muted-foreground" aria-live="polite">
          {file}
        </p>
        <pre className="whitespace-pre-wrap p-4 font-mono text-xs leading-5 text-foreground">{FILES[file]}</pre>
      </div>
    </div>
  )
}
