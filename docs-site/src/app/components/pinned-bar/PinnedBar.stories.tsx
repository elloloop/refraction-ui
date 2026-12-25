import type * as React from 'react'
import { PinnedBar, type PinnedBarItem } from '@refraction-ui/react-pinned-bar'
import { PinnedBarExamples } from './examples'

// Curated from the docs-site examples (real component, real props).
const meta = { title: 'Chat & AI/PinnedBar' }
export default meta

export const Basic = { render: () => <PinnedBarExamples section="basic" /> }
export const Unpin = { render: () => <PinnedBarExamples section="unpin" /> }
export const Collapsed = { render: () => <PinnedBarExamples section="collapsed" /> }
export const SinglePin = { render: () => <PinnedBarExamples section="single" /> }
export const CustomLabels = { render: () => <PinnedBarExamples section="labels" /> }

const nothing = () => {}

const pins: PinnedBarItem[] = [
  { id: 'a', author: 'Ada Lovelace', snippet: 'Standup moves to 10:30 from Monday.' },
  {
    id: 'b',
    author: 'A display name that somebody never thought would have to fit in a strip above a conversation',
    snippet:
      'A message much longer than the one line it is given here, which ends in an ellipsis so the controls beside it stay where they are and can always be pressed.',
  },
]

/** With and without controls, one pin and many, long text, collapsed, and a narrow column. */
export const Everything = {
  render: () => (
    <div className="flex w-[40rem] max-w-full flex-col gap-4">
      <PinnedBar items={pins} />
      <PinnedBar items={pins} defaultIndex={1} onOpen={nothing} onOpenList={nothing} onUnpin={nothing} />
      <PinnedBar items={pins.slice(0, 1)} onOpen={nothing} />
      <PinnedBar items={pins.slice(0, 1)} onOpen={nothing} onUnpin={nothing} />
      <PinnedBar items={pins} defaultCollapsed />
      <div className="w-72">
        <PinnedBar items={pins} defaultIndex={1} onOpen={nothing} onOpenList={nothing} onUnpin={nothing} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex w-[40rem] max-w-full flex-col gap-4"
      style={{
        '--rfr-pinned-bar-bg': 'hsl(var(--primary-soft))',
        '--rfr-pinned-bar-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-pinned-bar-border': 'transparent',
        '--rfr-pinned-bar-accent-border-width': '4px',
        '--rfr-pinned-bar-icon-fg': 'hsl(var(--primary-text))',
        '--rfr-pinned-bar-icon-size': '1.25rem',
        '--rfr-pinned-bar-text-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-pinned-bar-author-font-size': '0.875rem',
        '--rfr-pinned-bar-author-font-weight': '700',
        '--rfr-pinned-bar-padding-y': '0.5rem',
        '--rfr-icon-button-radius': '999px',
        '--rfr-button-ghost-fg': 'hsl(var(--primary-soft-foreground))',
      } as React.CSSProperties}
    >
      <PinnedBar items={pins} onOpen={nothing} onOpenList={nothing} />
      <PinnedBar items={pins} defaultCollapsed />
    </div>
  ),
}
