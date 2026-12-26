import type * as React from 'react'
import { JumpToLatest, type JumpToLatestController } from '@refraction-ui/react-jump-to-latest'
import { JumpToLatestExamples } from './examples'

// Curated from the docs-site examples (real component, real props).
const meta = { title: 'Chat & AI/JumpToLatest' }
export default meta

export const PlainScroller = {
  render: () => <JumpToLatestExamples section="plain" />,
}
export const WithVirtualList = {
  render: () => <JumpToLatestExamples section="virtual-list" />,
}
export const FirstUnread = {
  render: () => <JumpToLatestExamples section="first-unread" />,
}

/** A reader who scrolled away from the end, with this many messages missed. */
const away = (newCount: number): JumpToLatestController => ({
  atEnd: false,
  newCount,
  firstUnreadKey: null,
  firstUnreadIndex: null,
  jump: () => {},
  jumpToFirstUnread: () => {},
  getScrollElement: () => null,
})

/** Nothing new, one, many, a long label, and over a list, which must not show through. */
export const Everything = {
  render: () => (
    <div className="flex flex-col items-start gap-4">
      <JumpToLatest controller={away(0)} />
      <JumpToLatest controller={away(1)} />
      <JumpToLatest controller={away(1284)} />
      <JumpToLatest controller={away(0)} latestLabel="Zu den neuesten Nachrichten springen" />
      <div className="relative w-96 max-w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-sm text-foreground">
        <p>The deploy finished and the dashboards look healthy, so we can close the incident channel now.</p>
        <p className="mt-3">Thanks, everyone. Notes are in the description, and the retro is on Thursday.</p>
        <p className="mt-3">One more thing: the checklist has a new section for this kind of change.</p>
        <JumpToLatest controller={away(3)} className="absolute bottom-3 left-1/2 -translate-x-1/2" />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap gap-4"
      style={{
        '--rfr-jump-to-latest-bg': 'hsl(var(--popover))',
        '--rfr-jump-to-latest-fg': 'hsl(var(--popover-foreground))',
        '--rfr-jump-to-latest-border': 'hsl(var(--primary))',
        '--rfr-jump-to-latest-border-width': '2px',
        '--rfr-jump-to-latest-radius': '0.625rem',
        '--rfr-jump-to-latest-shadow': 'none',
        '--rfr-jump-to-latest-font-weight': '700',
        '--rfr-jump-to-latest-font-size': '1rem',
        '--rfr-jump-to-latest-icon-size': '1.25rem',
        '--rfr-jump-to-latest-gap': '0.625rem',
        '--rfr-jump-to-latest-padding-end': '1.25rem',
      } as React.CSSProperties}
    >
      <JumpToLatest controller={away(3)} />
      <JumpToLatest controller={away(0)} />
    </div>
  ),
}
