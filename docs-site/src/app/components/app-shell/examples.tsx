'use client'

import * as React from 'react'
import { AppShell, useAppShell, type AppShellConfig } from '@refraction-ui/react-app-shell'
import { Button } from '@refraction-ui/react-button'
import { NavItem } from '@refraction-ui/react-nav-item'

interface AppShellExamplesProps {
  section: 'layout' | 'phone' | 'details'
}

const DESTINATIONS = [
  {
    label: 'Dashboard',
    path: 'M4 4h7v9H4zM13 4h7v5h-7zM13 11h7v9h-7zM4 15h7v5H4z',
    rows: ['The website moved to review.', 'Two people joined the design team.', 'The spring campaign is done.', 'A new brief waits for an answer.'],
  },
  {
    label: 'Projects',
    path: 'M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
    rows: ['Website, in review', 'Spring campaign, done', 'Mobile app, in progress', 'Annual report, not started'],
  },
  {
    label: 'Team',
    path: 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21v-1a6 6 0 0 1 6-6h2a6 6 0 0 1 6 6v1M17 3.5a4 4 0 0 1 0 7M22 21v-1a6 6 0 0 0-4-5.6',
    rows: ['Design, 9 people', 'Engineering, 12 people', 'Marketing, 4 people', 'Support, 3 people'],
  },
  {
    label: 'Billing',
    path: 'M4 5h16a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zM3 10h18',
    rows: ['October, paid', 'September, paid', 'August, paid', 'July, paid'],
  },
]

type Destination = (typeof DESTINATIONS)[number]['label']

/** Where the reader is, and how to go somewhere else. */
interface Place {
  current: Destination
  onChange: (label: Destination) => void
}

function Icon({ path }: { path: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.75"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={path} />
    </svg>
  )
}

/** The places of the demo, as a list with labels or as icons alone. */
function ShellNav({ current, onChange, iconsOnly = false }: Place & { iconsOnly?: boolean }) {
  return DESTINATIONS.map(({ label, path }) => (
    <NavItem
      key={label}
      label={label}
      icon={<Icon path={path} />}
      collapsed={iconsOnly}
      selected={current === label}
      onTap={() => onChange(label)}
    />
  ))
}

/** The sidebar of the demo: narrowed to its icons it keeps only the mark of the workspace. */
function Places(place: Place) {
  const { state } = useAppShell()
  const iconsOnly = state.sidebarCollapsed && !state.isMobile
  return (
    <>
      <div className="mb-3 flex h-8 shrink-0 items-center gap-2.5 px-2 text-sm font-semibold">
        <span
          aria-hidden="true"
          className="flex size-7 shrink-0 items-center justify-center rounded-[calc(var(--radius)-2px)] bg-primary text-xs text-primary-foreground"
        >
          A
        </span>
        {!iconsOnly && 'Acme'}
      </div>
      <nav aria-label="Main" className="flex flex-col gap-0.5">
        <ShellNav {...place} iconsOnly={iconsOnly} />
      </nav>
    </>
  )
}

/** On a phone the header brings a button for the drawer; on a wider screen this one narrows the sidebar. */
function SidebarToggle() {
  const { api, state } = useAppShell()
  if (state.isMobile) return null
  return (
    <Button
      variant="ghost"
      size="icon-sm"
      className="-ms-2"
      aria-label={state.sidebarCollapsed ? 'Widen the sidebar' : 'Narrow the sidebar'}
      onClick={() => api.toggleSidebar()}
    >
      <Icon path="M4 5h16a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zM9 5v14" />
    </Button>
  )
}

/** Opens the drawer of the shell it stands in, for a picture of it. */
function OpenSidebar() {
  const { api } = useAppShell()
  React.useEffect(() => api.openSidebar(), [api])
  return null
}

/** The room of an icon alone is a square of 2.75rem, the padding around it and the line beside it. */
const WIDTHS: AppShellConfig = { sidebarWidth: '14rem', sidebarCollapsedWidth: 'calc(4.25rem + 1px)' }

/** Makes every window count as a phone. */
export const phone: AppShellConfig = { mobileBreakpoint: 9999 }

const NUMBERS = [
  { label: 'Active projects', value: '12' },
  { label: 'Due this week', value: '5' },
  { label: 'People', value: '28' },
]

/** A dashboard in a frame. The frame has a transform, so that what is fixed stays inside it. */
export function AppShellDemo({
  className = 'h-[26rem]',
  config,
  mobileNav = false,
  open = false,
}: {
  className?: string
  config?: AppShellConfig
  mobileNav?: boolean
  open?: boolean
}) {
  const [current, onChange] = React.useState(DESTINATIONS[0].label)
  const { rows } = DESTINATIONS.find(({ label }) => label === current)!
  const isDashboard = current === DESTINATIONS[0].label
  return (
    <div className={`overflow-hidden rounded-[var(--radius)] border border-border [transform:translateZ(0)] ${className}`}>
      <AppShell className="h-full" config={{ ...WIDTHS, ...config }}>
        <AppShell.Sidebar className="p-3">
          <Places current={current} onChange={onChange} />
        </AppShell.Sidebar>

        <AppShell.Main>
          <AppShell.Header className="gap-2">
            <SidebarToggle />
            <span className="text-sm font-semibold text-foreground">{current}</span>
            <Button size="sm" className="ms-auto">
              New project
            </Button>
          </AppShell.Header>
          <AppShell.Content>
            {isDashboard && (
              <>
                <div className="grid grid-cols-[repeat(auto-fit,minmax(7rem,1fr))] gap-3">
                  {NUMBERS.map(({ label, value }) => (
                    <div key={label} className="rounded-[var(--radius)] border border-border bg-card p-4">
                      <p className="text-xs text-muted-foreground">{label}</p>
                      <p className="mt-1 text-2xl font-semibold tabular-nums tracking-tight text-card-foreground">{value}</p>
                    </div>
                  ))}
                </div>
                <h3 className="mb-2 mt-6 text-sm font-semibold text-foreground">Recent activity</h3>
              </>
            )}
            <ul className="divide-y divide-border text-sm text-muted-foreground">
              {rows.map((row) => (
                <li key={row} className="py-3">
                  {row}
                </li>
              ))}
            </ul>
          </AppShell.Content>
        </AppShell.Main>

        {mobileNav && (
          <AppShell.MobileNav className="[--rfr-nav-item-indicator-width:0px]">
            <ShellNav current={current} onChange={onChange} iconsOnly />
          </AppShell.MobileNav>
        )}
        <AppShell.Overlay />
        {open && <OpenSidebar />}
      </AppShell>
    </div>
  )
}

/** On a phone the details wait in a drawer, which this button opens. */
function DetailsButton() {
  const { api, state } = useAppShell()
  if (!state.isMobile) return null
  return (
    <Button
      variant="outline"
      size="sm"
      className="ms-auto"
      aria-expanded={state.rightSidebarOpen}
      onClick={() => api.toggleRightSidebar()}
    >
      Details
    </Button>
  )
}

const DETAILS = [
  { label: 'Owner', value: 'Design' },
  { label: 'Due', value: '14 March' },
  { label: 'People', value: '9' },
]

/** A header over everything, details at the other side, and a bar below. */
export function AppShellDetailsDemo({ className = 'h-[24rem]', config }: { className?: string; config?: AppShellConfig }) {
  const [current, onChange] = React.useState<Destination>('Projects')
  const { rows } = DESTINATIONS.find(({ label }) => label === current)!
  return (
    <div className={`overflow-hidden rounded-[var(--radius)] border border-border [transform:translateZ(0)] ${className}`}>
      <AppShell className="h-full" config={{ ...WIDTHS, rightSidebarWidth: '12rem', sidebarDefaultCollapsed: true, ...config }}>
        <AppShell.Header className="gap-2">
          <SidebarToggle />
          <span className="text-sm font-semibold text-foreground">{current}</span>
          <DetailsButton />
        </AppShell.Header>
        <AppShell.Body>
          <AppShell.Sidebar className="p-3">
            <Places current={current} onChange={onChange} />
          </AppShell.Sidebar>
          <AppShell.Content>
            <ul className="divide-y divide-border text-sm text-muted-foreground">
              {rows.map((row) => (
                <li key={row} className="py-3">
                  {row}
                </li>
              ))}
            </ul>
          </AppShell.Content>
          <AppShell.RightSidebar aria-label="Details" className="p-4">
            <dl className="space-y-3 text-sm">
              {DETAILS.map(({ label, value }) => (
                <div key={label}>
                  <dt className="text-xs text-muted-foreground">{label}</dt>
                  <dd className="mt-0.5">{value}</dd>
                </div>
              ))}
            </dl>
          </AppShell.RightSidebar>
        </AppShell.Body>
        <AppShell.Footer className="border-t border-border px-4 py-2 text-xs text-muted-foreground">
          {rows.length} entries
        </AppShell.Footer>
        <AppShell.Overlay />
      </AppShell>
    </div>
  )
}

export function AppShellExamples({ section }: AppShellExamplesProps) {
  if (section === 'layout') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <AppShellDemo />
      </div>
    )
  }

  if (section === 'details') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <AppShellDetailsDemo />
      </div>
    )
  }

  if (section === 'phone') {
    return (
      <div className="flex justify-center rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <AppShellDemo config={phone} mobileNav className="h-[30rem] w-full max-w-80" />
      </div>
    )
  }

  return null
}
