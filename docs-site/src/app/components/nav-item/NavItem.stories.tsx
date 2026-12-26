import type * as React from 'react'
import { NavItem } from '@refraction-ui/react-nav-item'
import { CallIcon, ChatIcon, LiveIndicator, NavItemExamples, TaskIcon } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Navigation/NavItem' }
export default meta

export const Basic = { render: () => <NavItemExamples section="basic" /> }
export const Counts = { render: () => <NavItemExamples section="counts" /> }
export const Collapsed = { render: () => <NavItemExamples section="collapsed" /> }
export const Links = { render: () => <NavItemExamples section="links" /> }
export const LiveDot = { render: () => <NavItemExamples section="live" /> }

const card =
  'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-3 [--rfr-nav-item-surface:hsl(var(--card))]'

function Items({ collapsed = false }: { collapsed?: boolean }) {
  return (
    <>
      <NavItem collapsed={collapsed} label="Chats" count={2} icon={<ChatIcon />} selected activeIcon={<ChatIcon filled />} />
      <NavItem collapsed={collapsed} label="Tasks" count={140} icon={<TaskIcon />} />
      <NavItem collapsed={collapsed} label="Calls" icon={<CallIcon />} />
      <NavItem collapsed={collapsed} label="Standup" icon={<CallIcon />} liveDot={<LiveIndicator />} />
      <NavItem collapsed={collapsed} label="A room with a name longer than its column" count={7} icon={<ChatIcon />} />
      <NavItem collapsed={collapsed} label="Archive" count={3} icon={<TaskIcon />} disabled />
      {!collapsed && <NavItem label="No icon" />}
    </>
  )
}

/** Current, counted, live, long and disabled items, as a list and as a rail. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <nav aria-label="Workspace" className={`flex w-64 flex-col gap-1 ${card}`}>
        <Items />
      </nav>
      <nav aria-label="Workspace rail" className={`inline-flex flex-col gap-2 ${card}`}>
        <Items collapsed />
      </nav>
      <nav aria-label="Without a card" className="flex w-64 flex-col gap-1">
        <NavItem label="Home" icon={<TaskIcon />} />
        <NavItem label="Files" count={12} selected icon={<ChatIcon />} />
        <NavItem label="People" icon={<CallIcon />} />
      </nav>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <nav
      aria-label="Workspace"
      className={`flex w-64 flex-col gap-2 ${card}`}
      style={{
        '--rfr-nav-radius': '9999px',
        '--rfr-nav-fg': 'hsl(var(--foreground))',
        '--rfr-nav-bg-hover': 'hsl(var(--primary-soft))',
        '--rfr-nav-fg-hover': 'hsl(var(--primary-soft-foreground))',
        '--rfr-nav-bg-current': 'hsl(var(--primary))',
        '--rfr-nav-fg-current': 'hsl(var(--primary-foreground))',
        '--rfr-nav-font-weight': '600',
        '--rfr-nav-item-height': '3rem',
        '--rfr-nav-item-padding-x': '1.25rem',
        '--rfr-nav-item-indicator-width': '0px',
        '--rfr-nav-item-count-bg': 'hsl(var(--foreground))',
        '--rfr-nav-item-count-fg': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      <NavItem label="Chats" count={2} selected icon={<ChatIcon />} activeIcon={<ChatIcon filled />} />
      <NavItem label="Tasks" count={140} icon={<TaskIcon />} />
      <NavItem label="Calls" icon={<CallIcon />} />
    </nav>
  ),
}
