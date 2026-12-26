import { FileTree, type FileTreeNode } from '@refraction-ui/react-file-tree'

const nodes: FileTreeNode[] = [
  {
    id: 'app',
    label: 'app',
    children: [
      {
        id: 'checkout',
        label: 'checkout',
        children: [
          { id: 'page', label: 'page.tsx' },
          { id: 'total', label: 'total.ts' },
        ],
      },
      { id: 'layout', label: 'layout.tsx' },
    ],
  },
  { id: 'readme', label: 'README.md' },
]

/** What the components page shows for File Tree. */
export default function Preview() {
  return (
    <div className="w-full max-w-60 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-1.5">
      <FileTree nodes={nodes} defaultExpandedIds={['app', 'checkout']} defaultSelectedId="total" />
    </div>
  )
}
