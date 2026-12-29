import { FileTree } from '@refraction-ui/react-file-tree'
import type { Examples } from '../main'

const nodes = [
  {
    id: 'src',
    label: 'src',
    children: [
      { id: 'components', label: 'components', children: [{ id: 'button', label: 'button.ts' }] },
      { id: 'index', label: 'index.ts' },
      { id: 'secret', label: 'locked.ts', disabled: true },
    ],
  },
  { id: 'public', label: 'public', children: [] },
  { id: 'readme', label: 'README.md' },
]
const long = [
  {
    id: 'a',
    label: 'a-folder-with-a-very-long-name-that-does-not-fit-on-a-narrow-screen-at-all',
    children: [{ id: 'b', label: 'the-report-of-the-whole-year-written-by-ada-lovelace-and-grace-hopper.md' }],
  },
]

const examples: Examples = {
  basic: () => <FileTree nodes={nodes} defaultExpandedIds={['src']} defaultSelectedId="index" aria-label="Files" />,
  closed: () => <FileTree nodes={nodes} aria-label="Files" />,
  long: () => <FileTree nodes={long} defaultExpandedIds={['a']} defaultSelectedId="b" aria-label="Files" />,
  empty: () => <FileTree nodes={[]} aria-label="Files" />,
  rtl: () => (
    <div dir="rtl">
      <FileTree nodes={nodes} defaultExpandedIds={['src']} defaultSelectedId="index" aria-label="Files" />
    </div>
  ),
}

export default examples
