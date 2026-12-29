import * as React from 'react'
import { DiffViewer, type DiffViewerProps } from '@refraction-ui/react-diff-viewer'
import type { Examples } from '../main'

const files: DiffViewerProps['files'] = [
  {
    path: 'src/greet.ts',
    status: 'modified',
    additions: 2,
    deletions: 1,
    original: `export function greet(name: string) {
  return 'Hello ' + name
}

export const planet = 'Earth'
`,
    modified: `export function greet(name: string, mark = '!') {
  return 'Hello ' + name + mark
}

export const planet = 'Earth'
`,
  },
  { path: 'src/util/math.ts', status: 'added', additions: 3, deletions: 0, original: '', modified: 'export function add(a: number, b: number) {\n  return a + b\n}\n' },
  { path: 'notes.md', status: 'deleted', additions: 0, deletions: 2, original: '# Notes\nWritten by Grace Hopper\n', modified: '' },
]

const frame = (children: React.ReactNode, width?: number) => <div style={{ height: 360, width }}>{children}</div>

const examples: Examples = {
  files: () => frame(<DiffViewer files={files} statusBarTitle="typed-greeting" statusBarStatus="2 comments" />),
  inline: () => frame(<DiffViewer files={files} viewMode="inline" />),
  texts: () => frame(<DiffViewer original={'one\ntwo\nthree\n'} modified={'one\n2\nthree\nfour\n'} language="plaintext" />),
  bare: () => frame(<DiffViewer files={files} showSidebar={false} showTabs={false} showStatusBar={false} />),
  dark: () => frame(<DiffViewer theme="dark" files={files} />),
  statuses: () =>
    frame(
      <DiffViewer
        files={[
          { path: 'services/orders/northern_warehouse/inventory_of_every_shelf.ts', status: 'renamed', additions: 0, deletions: 0, original: 'const a = 1\n', modified: 'const a = 1\n' },
          { path: 'b.ts', status: 'added', additions: 1, deletions: 0, original: '', modified: 'const b = 2\n' },
          { path: 'c.ts', status: 'modified', additions: 120, deletions: 48, original: 'const c = 3\n', modified: 'const c = 4\n' },
        ]}
        sidebarWidth={180}
      />,
    ),
  empty: () => frame(<DiffViewer />),
  rtl: () => <div dir="rtl">{frame(<DiffViewer files={files} statusBarTitle="typed-greeting" />)}</div>,
}
export default examples
