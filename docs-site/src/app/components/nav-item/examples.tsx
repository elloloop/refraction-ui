'use client'

import * as React from 'react'
import { LiveDot } from '@refraction-ui/react-live-dot'
import { NavItem } from '@refraction-ui/react-nav-item'
import { Glyph, Letter, type CastMember } from '../cast'

interface NavItemExamplesProps {
  section: 'basic' | 'counts' | 'collapsed' | 'links' | 'live'
}

/** Minimal inline icons so the examples carry no icon-library dependency. */
export function ChatIcon({ filled = false }: { filled?: boolean }) {
  return (
    <svg viewBox="0 0 24 24" fill={filled ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="2">
      <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" />
    </svg>
  )
}

export function TaskIcon({ filled = false }: { filled?: boolean }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
      <rect x="3" y="3" width="18" height="18" rx="2" fill="currentColor" fillOpacity={filled ? 0.25 : 0} />
      <path d="m9 12 2 2 4-4" />
    </svg>
  )
}

export function CallIcon({ filled = false }: { filled?: boolean }) {
  return (
    <svg viewBox="0 0 24 24" fill={filled ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="2">
      <path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1.9.4 1.8.7 2.7a2 2 0 0 1-.5 2.1L8 9.8a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.7.7a2 2 0 0 1 1.7 2z" />
    </svg>
  )
}

export function LiveIndicator() {
  return <LiveDot live color="destructive" />
}

interface Destination {
  id: string
  label: string
  count?: number
  Icon: (props: { filled?: boolean }) => React.ReactElement
  /** What the page beside the navigation shows. */
  lines: { who: CastMember; line: string; meta: string }[]
}

const destinations: Destination[] = [
  {
    id: 'chats',
    label: 'Chats',
    count: 2,
    Icon: ChatIcon,
    lines: [
      { who: 'grace', line: 'The build is green again.', meta: '10:42' },
      { who: 'katherine', line: 'The numbers for Friday are in.', meta: '10:15' },
      { who: 'alan', line: 'Shall we go through it at three?', meta: '9:58' },
    ],
  },
  {
    id: 'tasks',
    label: 'Tasks',
    count: 140,
    Icon: TaskIcon,
    lines: [
      { who: 'barbara', line: 'Review the release notes', meta: 'Today' },
      { who: 'margaret', line: 'Run the landing checks twice', meta: 'Today' },
      { who: 'edsger', line: 'Shorten the search page', meta: 'Friday' },
    ],
  },
  {
    id: 'calls',
    label: 'Calls',
    Icon: CallIcon,
    lines: [
      { who: 'ada', line: '24 minutes', meta: 'Today' },
      { who: 'grace', line: 'Missed call', meta: 'Today' },
      { who: 'alan', line: '6 minutes', meta: 'Monday' },
    ],
  },
]

const frame =
  'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8 [--rfr-nav-item-surface:hsl(var(--card))]'

/** A small app: the items beside the page they lead to. */
function Workspace({ collapsed = false }: { collapsed?: boolean }) {
  const [current, setCurrent] = React.useState('chats')
  const page = destinations.find(({ id }) => id === current) ?? destinations[0]
  return (
    <div className="mx-auto flex min-h-56 max-w-xl overflow-hidden rounded-[var(--radius)] border border-border">
      <nav
        aria-label="Workspace"
        className={`flex shrink-0 flex-col border-e border-border p-2 ${collapsed ? 'gap-2' : 'w-36 gap-1 sm:w-52'}`}
      >
        {destinations.map(({ id, label, count, Icon }) => (
          <NavItem
            key={id}
            label={label}
            count={count}
            collapsed={collapsed}
            selected={current === id}
            icon={<Icon />}
            activeIcon={<Icon filled />}
            onTap={() => setCurrent(id)}
          />
        ))}
      </nav>
      <div className="min-w-0 flex-1 bg-background px-4 py-3">
        <p className="pb-1 text-sm font-semibold text-foreground">{page.label}</p>
        {page.lines.map((line) => (
          <Letter key={line.who} {...line} />
        ))}
      </div>
    </div>
  )
}

export function NavItemExamples({ section }: NavItemExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={frame}>
        <Workspace />
      </div>
    )
  }

  if (section === 'counts') {
    return (
      <div className={frame}>
        <div className="mx-auto flex max-w-64 flex-col gap-1">
          <NavItem label="Mentions" count={7} icon={<Glyph name="bell" />} />
          <NavItem label="Inbox" count={1200} icon={<Glyph name="inbox" />} />
          <NavItem label="Drafts" count={12} maxCount={9} icon={<Glyph name="file" />} />
          <NavItem
            label="Reviews"
            count={3}
            icon={<Glyph name="check" />}
            formatCountLabel={(_, display) => `${display} open`}
          />
        </div>
      </div>
    )
  }

  if (section === 'collapsed') {
    return (
      <div className={frame}>
        <Workspace collapsed />
      </div>
    )
  }

  if (section === 'links') {
    return (
      <div className={frame}>
        <nav aria-label="Workspace, as links" className="mx-auto flex max-w-64 flex-col gap-1">
          <NavItem asChild label="Chats" count={2} selected icon={<ChatIcon />} activeIcon={<ChatIcon filled />}>
            <a href="#chats" />
          </NavItem>
          <NavItem asChild label="Calls" icon={<CallIcon />}>
            <a href="#calls" />
          </NavItem>
        </nav>
      </div>
    )
  }

  if (section === 'live') {
    return (
      <div className={frame}>
        <div className="flex items-start justify-center gap-8">
          <div className="flex w-56 min-w-0 flex-col gap-1">
            <NavItem
              label="Standup"
              icon={<CallIcon />}
              liveDot={<LiveIndicator />}
              semanticLabel="Standup, call in progress"
            />
          </div>
          <div className="inline-flex flex-col gap-2">
            <NavItem
              label="Standup"
              collapsed
              icon={<CallIcon />}
              liveDot={<LiveIndicator />}
              semanticLabel="Standup, call in progress"
            />
          </div>
        </div>
      </div>
    )
  }

  return null
}
