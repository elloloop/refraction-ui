import {
  addedCountStyles,
  deletedCountStyles,
  diffGutterVariants,
  diffLineVariants,
  diffViewerVariants,
  statusBarVariants,
  tabBarVariants,
  tabVariants,
  type DiffLineType,
} from '@refraction-ui/react-diff-viewer'

/** A gap keeps both sides level where only one has a line. */
type CodeLine = [type: DiffLineType | 'gap', number: number | null, code: string]

const before: CodeLine[] = [
  ['same', 12, 'export function total(cart) {'],
  ['del', 13, '  let sum = 0'],
  ['del', 14, '  for (const item of cart) {'],
  ['del', 15, '    sum += item.price'],
  ['del', 16, '  }'],
  ['same', 17, ''],
  ['del', 18, '  if (sum > 50) return sum'],
  ['gap', null, ''],
  ['same', 19, '  return sum + shipping'],
  ['same', 20, '}'],
  ['same', 21, ''],
  ['same', 22, 'export const shipping = 4.9'],
]

const after: CodeLine[] = [
  ['same', 12, 'export function total(cart) {'],
  ['add', 13, '  const sum = cart.reduce('],
  ['add', 14, '    (all, { price, count }) =>'],
  ['add', 15, '      all + price * count, 0,'],
  ['add', 16, '  )'],
  ['same', 17, ''],
  ['add', 18, '  const free = sum >= 50'],
  ['add', 19, '  if (free) return sum'],
  ['same', 20, '  return sum + shipping'],
  ['same', 21, '}'],
  ['same', 22, ''],
  ['same', 23, 'export const shipping = 4.9'],
]

const sign: Record<string, string> = { add: '+', del: '−' }

function Side({ lines, className = '' }: { lines: CodeLine[]; className?: string }) {
  return (
    <div className={`min-w-0 flex-1 overflow-hidden py-3 ${className}`}>
      {lines.map(([type, number, code], i) => (
        <div key={i} className={diffLineVariants({ type })}>
          <span className={`${diffGutterVariants({ type })} w-7`}>{number}</span>
          <span className={`${diffGutterVariants({ type })} mr-1.5 w-4`}>{sign[type] ?? ''}</span>
          {code}
        </div>
      ))}
    </div>
  )
}

const Counts = ({ added, deleted }: { added: number; deleted: number }) => (
  <span className="ml-1 flex gap-1.5 tabular-nums">
    <span className={addedCountStyles}>+{added}</span>
    <span className={deletedCountStyles}>−{deleted}</span>
  </span>
)

/** What the components page shows for DiffViewer: its parts without the editor, which comes from the network. */
export default function Preview() {
  return (
    <div
      className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border [--rfr-diff-viewer-code-font-size:0.75rem] @md:[--rfr-diff-viewer-code-line-height:1.55rem]"
    >
      <div className={diffViewerVariants({ theme: 'light', fullscreen: 'false' })}>
        <div className={tabBarVariants()}>
          <span className={tabVariants({ active: 'true' })}>
            cart.ts
            <Counts added={6} deleted={5} />
          </span>
          <span className={tabVariants({ active: 'false' })}>
            shipping.ts
            <Counts added={2} deleted={0} />
          </span>
          <span className={tabVariants({ active: 'false', className: 'hidden @md:flex' })}>
            cart.test.ts
            <Counts added={18} deleted={3} />
          </span>
        </div>
        <div className="hidden @md:flex">
          <Side lines={before} />
          <Side lines={after} className="border-s border-border" />
        </div>
        <div className="@md:hidden">
          <Side lines={[before[0], before[1], before[3], after[1], after[2], after[3], after[8]]} />
        </div>
        <div className={statusBarVariants({ className: 'hidden @md:flex' })}>
          3 files changed
          <Counts added={26} deleted={8} />
          <span className="ms-auto">TypeScript</span>
        </div>
      </div>
    </div>
  )
}
