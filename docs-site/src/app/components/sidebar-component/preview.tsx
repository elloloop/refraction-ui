import type { CSSProperties } from 'react'
import { Sidebar } from '@refraction-ui/react-sidebar'
import { Letter } from '../cast'
import { workspace } from './examples'

const look = {
  '--rfr-sidebar-width': '8.75rem',
  '--rfr-sidebar-padding': '0.5rem',
  '--rfr-sidebar-section-gap': '0.5rem',
  '--rfr-sidebar-item-height': '1.875rem',
  '--rfr-sidebar-item-padding-x': '0.625rem',
  '--rfr-sidebar-icon-size': '1.125rem',
} as CSSProperties

/** What the components page shows for Sidebar: beside the page it opened. */
export default function Preview() {
  return (
    <div className="flex w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <Sidebar sections={workspace} currentPath="/inbox" className="flex!" style={look} />
      <div className="min-w-0 flex-1 px-3 pt-3">
        <p className="mb-1 text-sm font-semibold text-foreground">Inbox</p>
        <Letter who="grace" line="Parts arrived" />
        <Letter who="alan" line="Table for six" />
        <Letter who="ada" line="Your notes" />
      </div>
    </div>
  )
}
