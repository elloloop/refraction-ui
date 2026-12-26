'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import {
  CollapsibleRail,
  RailBackdrop,
  RailEdgeToggle,
  useCollapsibleRail,
  type RailTone,
} from '@refraction-ui/react-collapsible-rail'
import { Glyph, Letter, type GlyphName } from '../cast'

interface CollapsibleRailExamplesProps {
  section: 'default' | 'tertiary'
}

const EVENTS = [
  { at: '09:30', what: 'Planning', hue: 'bg-category-1' },
  { at: '11:00', what: 'Call with the printer', hue: 'bg-category-2' },
  { at: '14:30', what: 'Site visit', hue: 'bg-category-3' },
]

const SETTINGS = [
  { name: 'Language', value: 'English' },
  { name: 'Time zone', value: 'London' },
  { name: 'Week starts on', value: 'Monday' },
]

function Day() {
  return (
    <ul className="space-y-3">
      {EVENTS.map(({ at, what, hue }) => (
        <li key={at} className="flex items-stretch gap-3 text-sm">
          <span className={`w-1 rounded-full ${hue}`} />
          <span className="min-w-0">
            <span className="block truncate font-medium leading-5 text-foreground">{what}</span>
            <span className="block text-xs tabular-nums leading-4 text-muted-foreground">{at}</span>
          </span>
        </li>
      ))}
    </ul>
  )
}

function Letters() {
  return (
    <div className="divide-y divide-border">
      <Letter who="grace" line="The proofs are back, two notes" meta="09:12" />
      <Letter who="alan" line="Can we move Thursday?" meta="08:40" />
      <Letter who="katherine" line="Numbers for the third quarter" meta="Mon" />
    </div>
  )
}

function Preferences() {
  return (
    <dl className="divide-y divide-border text-sm">
      {SETTINGS.map(({ name, value }) => (
        <div key={name} className="flex justify-between gap-4 py-2.5">
          <dt className="text-muted-foreground">{name}</dt>
          <dd className="text-foreground">{value}</dd>
        </div>
      ))}
    </dl>
  )
}

const ITEMS: { label: string; icon: GlyphName; title: string; page: () => React.ReactNode }[] = [
  { label: 'Home', icon: 'home', title: 'Today', page: Day },
  { label: 'Inbox', icon: 'inbox', title: 'Inbox', page: Letters },
  { label: 'Calendar', icon: 'calendar', title: 'Thursday 12 March', page: Day },
  { label: 'Settings', icon: 'settings', title: 'Settings', page: Preferences },
]

/** What an entry looks like, with the properties every navigation shares. */
const entry = {
  base: 'flex min-h-10 items-center gap-3 rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] px-3 text-sm transition-[color,background-color] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline-offset:-2px]',
  default: {
    mark: 'bg-primary text-primary-foreground',
    ring: 'focus-visible:[outline:2px_solid_var(--rfr-nav-ring,hsl(var(--ring)))]',
    current:
      'bg-[var(--rfr-nav-bg-current,hsl(var(--accent)))] text-[color:var(--rfr-nav-fg-current,hsl(var(--accent-foreground)))] font-semibold',
    other:
      'text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))] font-medium hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-nav-fg-hover,hsl(var(--foreground)))]',
  },
  tertiary: {
    mark: 'bg-[hsl(var(--tertiary-foreground,var(--accent)))] text-[color:hsl(var(--tertiary,var(--accent-foreground)))]',
    ring: 'focus-visible:[outline:2px_solid_var(--rfr-nav-ring,hsl(var(--tertiary-foreground,var(--accent))))]',
    current:
      'bg-[var(--rfr-nav-bg-current,hsl(var(--tertiary-foreground,var(--accent))))] text-[color:var(--rfr-nav-fg-current,hsl(var(--tertiary,var(--accent-foreground))))] font-semibold',
    other:
      'text-[color:var(--rfr-nav-fg,hsl(var(--tertiary-foreground,var(--accent))))] font-medium hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--tertiary-foreground,var(--accent))/0.12))]',
  },
}

export interface RailDemoProps {
  tone?: RailTone
  storageKey?: string
  defaultCollapsed?: boolean
  className?: string
}

/** A rail beside a content pane, in a bounded frame so the docs page keeps its own layout. */
export function RailDemo({ tone = 'default', storageKey, defaultCollapsed, className = 'h-80' }: RailDemoProps) {
  const rail = useCollapsibleRail({ storageKey, defaultCollapsed })
  const { collapsed, open, mobile } = rail.state
  const [current, setCurrent] = React.useState(ITEMS[0].label)
  const { title, page: Page } = ITEMS.find((item) => item.label === current)!
  const look = entry[tone]
  const surface =
    tone === 'tertiary'
      ? 'bg-[hsl(var(--tertiary,var(--accent-foreground)))] text-[color:hsl(var(--tertiary-foreground,var(--accent)))]'
      : 'border-e border-border bg-card text-card-foreground'

  return (
    <div
      className={`relative flex overflow-hidden rounded-lg border border-border bg-background text-foreground [transform:translateZ(0)] ${className}`}
    >
      {mobile && open && <RailBackdrop aria-label="Close navigation" onClick={rail.closeMobile} />}
      <CollapsibleRail
        collapsed={collapsed}
        open={open}
        mobile={mobile}
        expandedWidth="13rem"
        collapsedWidth="3.75rem"
        className={surface}
        onClick={rail.onChromeClick}
      >
        <RailEdgeToggle tone={tone} collapsed={collapsed} open={open} onClick={rail.toggle} />
        <div className="flex h-12 items-center gap-2.5 px-4 text-sm font-semibold">
          <span
            aria-hidden="true"
            className={`flex size-7 shrink-0 items-center justify-center rounded-md text-xs ${look.mark}`}
          >
            N
          </span>
          <span className={collapsed ? 'sr-only' : 'truncate'}>Northwind</span>
        </div>
        <nav aria-label="Workspace" className="flex flex-col gap-0.5 p-2">
          {ITEMS.map((item) => (
            <a
              key={item.label}
              href={`#${item.label.toLowerCase()}`}
              title={collapsed ? item.label : undefined}
              aria-current={current === item.label ? 'page' : undefined}
              onClick={(event) => {
                event.preventDefault()
                setCurrent(item.label)
                rail.closeMobile()
              }}
              className={`${entry.base} ${look.ring} ${current === item.label ? look.current : look.other}`}
            >
              <Glyph name={item.icon} className="size-5 shrink-0" />
              <span className={collapsed ? 'sr-only' : 'truncate'}>{item.label}</span>
            </a>
          ))}
        </nav>
      </CollapsibleRail>
      <div className="min-w-0 flex-1 space-y-3 p-6 sm:ps-8">
        {mobile && (
          <Button variant="outline" onClick={rail.openMobile}>
            Open navigation
          </Button>
        )}
        <h3 className="text-base font-semibold">{title}</h3>
        <Page />
      </div>
    </div>
  )
}

export function CollapsibleRailExamples({ section }: CollapsibleRailExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      <RailDemo
        tone={section}
        defaultCollapsed={section === 'tertiary'}
        storageKey={section === 'tertiary' ? 'rfr-docs-collapsible-rail-tertiary' : 'rfr-docs-collapsible-rail'}
      />
    </div>
  )
}
