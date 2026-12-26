import type * as React from 'react'
import { ThreadSummary } from '@refraction-ui/react-thread-summary'
import { ThreadSummaryExamples } from './examples'

// Curated from the docs-site examples (real props/content).
const meta = { title: 'Chat & AI/ThreadSummary' }
export default meta

export const UnderAMessage = {
  render: () => <ThreadSummaryExamples section="in-message" />,
}
export const NarrowRow = { render: () => <ThreadSummaryExamples section="narrow" /> }
export const AvatarSizes = { render: () => <ThreadSummaryExamples section="sizes" /> }

const portrait =
  'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="teal"/><circle cx="20" cy="16" r="7" fill="white"/><circle cx="20" cy="38" r="13" fill="white"/></svg>'

const people = [
  { id: 'mw', name: 'Mary Watson' },
  { id: 'gw', name: 'Greta Wong', src: portrait },
  { id: 'ww', name: 'Walter Moss' },
  { id: 'ii', name: 'Ida Iles' },
]

/** Every size, wide initials, no faces, no detail, disabled, long text and a narrow column. */
export const Everything = {
  render: () => (
    <div className="flex flex-col items-start gap-3">
      {(['xs', 'sm', 'md', 'lg', 'xl'] as const).map((size) => (
        <ThreadSummary key={size} participants={people} avatarSize={size} maxAvatars={4} label="12 replies" detail={`Last reply 2 h ago · ${size}`} />
      ))}
      <ThreadSummary label="1 reply" />
      <ThreadSummary participants={people.slice(0, 1)} label="1 reply" detail="Just now" />
      <ThreadSummary participants={people} label="4 replies" detail="Thread locked" disabled />
      <div className="w-40">
        <ThreadSummary participants={people} label="1,204 replies" detail="Last reply from someone in another time zone, a while ago" />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-thread-summary-bg': 'hsl(var(--primary-soft))',
        '--rfr-thread-summary-bg-hover': 'hsl(var(--accent))',
        '--rfr-thread-summary-label-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-thread-summary-label-font-weight': '700',
        '--rfr-thread-summary-detail-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-thread-summary-radius': '999px',
        '--rfr-thread-summary-padding-x': '0.75rem',
        '--rfr-thread-summary-padding-y': '0.5rem',
        '--rfr-thread-summary-gap': '0.75rem',
        '--rfr-thread-summary-font-size': '0.875rem',
        '--rfr-avatar-radius': '0.375rem',
        '--rfr-avatar-bg': 'hsl(var(--primary))',
        '--rfr-avatar-fg': 'hsl(var(--primary-foreground))',
        '--rfr-avatar-group-border': 'hsl(var(--primary-soft))',
      } as React.CSSProperties}
    >
      <ThreadSummary participants={people} label="12 replies" detail="Last reply 2 h ago" />
    </div>
  ),
}
