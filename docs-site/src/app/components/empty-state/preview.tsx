import type * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { EmptyState } from '@refraction-ui/react-empty-state'
import { Glyph } from '../cast'

const look = {
  '--rfr-empty-state-padding-y': '0',
  '--rfr-empty-state-icon-size': '2.75rem',
  '--rfr-empty-state-icon-gap': '0.625rem',
  '--rfr-empty-state-icon-bg': 'hsl(var(--category-4-wash, var(--accent)))',
  '--rfr-empty-state-title-font-size': '1rem',
  '--rfr-empty-state-actions-gap': '0.75rem',
} as React.CSSProperties

/** What the components page shows for Empty State: where a list of messages will be. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-dashed border-foreground/20 bg-card p-4" style={look}>
      <EmptyState
        icon={<Glyph name="inbox" className="size-5 text-primary-text" />}
        title="No messages yet"
        description="They will show up here."
        actions={<Button size="sm">Write one</Button>}
      />
    </div>
  )
}
