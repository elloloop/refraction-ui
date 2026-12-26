'use client'

import { DiffViewer, type DiffFile } from '@refraction-ui/react-diff-viewer'

/** Lines short enough to be read in two columns beside the list of files. */
const CHANGES: DiffFile[] = [
  {
    path: 'src/cart.ts',
    status: 'modified',
    additions: 5,
    deletions: 2,
    original: `const shipping = 4.9

export function total(cart) {
  let sum = 0
  for (const item of cart) {
    sum += item.price
  }
  return sum + shipping
}`,
    modified: `const shipping = 4.9
const freeFrom = 50

export function total(cart) {
  let sum = 0
  for (const item of cart) {
    sum += lineTotal(item)
  }
  return sum < freeFrom
    ? sum + shipping
    : sum
}`,
  },
  {
    path: 'src/cart/line-total.ts',
    status: 'added',
    additions: 11,
    deletions: 0,
    original: '',
    modified: `interface Item {
  price: number
  count: number
}

export function lineTotal({
  price,
  count,
}: Item) {
  return price * count
}`,
  },
  {
    path: 'src/legacy/round.js',
    status: 'deleted',
    additions: 0,
    deletions: 6,
    original: `// Always down, so a sum
// could be a cent too low.
exports.round = (price) => {
  const cents = price * 100
  return Math.floor(cents)
}`,
    modified: '',
  },
]

/** A dozen lines need no map beside them. */
const editorOptions = { minimap: { enabled: false } }

const key = 'rounded-sm bg-muted px-1 font-mono'

function SideBySide() {
  return (
    <div>
      <div className="h-[360px] overflow-hidden rounded-lg border border-border">
        <DiffViewer files={CHANGES} editorOptions={editorOptions} theme="light" sidebarWidth={200} statusBarTitle="free-shipping" />
      </div>
      <p className="mt-3 text-xs text-muted-foreground">
        <kbd className={key}>j</kbd> and <kbd className={key}>k</kbd> go to the next and the previous file,{' '}
        <kbd className={key}>b</kbd> hides the list, and <kbd className={key}>v</kbd> changes between two columns and one.
      </p>
    </div>
  )
}

function Inline() {
  return (
    <div className="h-[380px] overflow-hidden rounded-lg border border-border">
      <DiffViewer files={CHANGES} editorOptions={editorOptions} viewMode="inline" theme="light" showSidebar={false} />
    </div>
  )
}

interface DiffViewerExamplesProps {
  section: 'basic' | 'inline'
}

export function DiffViewerExamples({ section }: DiffViewerExamplesProps) {
  return section === 'basic' ? <SideBySide /> : <Inline />
}
