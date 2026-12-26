import * as React from 'react'
import { VirtualList } from '@refraction-ui/react-virtual-list'
import { VirtualListExamples } from './examples'

// Curated from the docs-site examples (real component, real props).
const meta = { title: 'Data Display/VirtualList' }
export default meta

export const Basic = { render: () => <VirtualListExamples section="basic" /> }
export const BottomAnchoredChat = {
  render: () => <VirtualListExamples section="chat" />,
}
export const ScrollToIndex = {
  render: () => <VirtualListExamples section="scroll-to" />,
}

const rows = Array.from({ length: 500 }, (_, i) => ({
  id: i,
  text:
    i % 4 === 1
      ? 'A row that runs over several lines, so its height differs from the one above it and the list has to measure it before it knows where the next one goes.'
      : `Row ${i + 1}`,
}))

function Rows({ count, label }: { count: number; label: string }) {
  return (
    <VirtualList
      items={rows.slice(0, count)}
      getItemKey={(row) => row.id}
      renderItem={(row) => <p className="px-4 py-2 text-sm text-foreground">{row.text}</p>}
      estimatedItemSize={36}
      className="h-48 rounded-[var(--card-radius,var(--radius))] border border-border bg-card"
      aria-label={label}
    />
  )
}

/** Puts the keyboard focus on the list in it, to show its ring. */
function Focused({ children }: { children: React.ReactNode }) {
  const root = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    root.current?.querySelector<HTMLElement>('[tabindex="0"]')?.focus({ focusVisible: true } as FocusOptions)
  }, [])
  return <div ref={root}>{children}</div>
}

/** Full, almost empty and empty; the first one has the focus. */
export const Everything = {
  render: () => (
    <div className="grid w-[40rem] max-w-full gap-6">
      <Focused>
        <Rows count={500} label="Five hundred rows" />
      </Focused>
      <Rows count={2} label="Two rows" />
      <Rows count={0} label="No rows" />
    </div>
  ),
}

/** Another ring, from the custom property alone. Drawn without the focus, which only one list on a page can have. */
export const Branded = {
  render: () => (
    <div
      className="w-[40rem] max-w-full [&_[tabindex]]:[outline-offset:2px] [&_[tabindex]]:[outline:2px_solid_var(--rfr-virtual-list-ring)]"
      style={{ '--rfr-virtual-list-ring': 'hsl(var(--success))' } as React.CSSProperties}
    >
      <Rows count={500} label="Five hundred rows" />
    </div>
  ),
}
