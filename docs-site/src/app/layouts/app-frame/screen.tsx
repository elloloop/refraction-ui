'use client'

import * as React from 'react'
import {
  AppShell,
  Avatar,
  AvatarFallback,
  BottomNav,
  Button,
  CommandDialog,
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
  EmptyState,
  Field,
  IconButton,
  Input,
  Keycap,
  ListItem,
  ListItemGroup,
  NavItem,
  PageHeader,
  Popover,
  PopoverContent,
  PopoverTrigger,
  Skeleton,
  SkipToContent,
  StatusBadge,
  buttonVariants,
  cn,
  useAppShell,
} from '@refraction-ui/react'

type ScreenState = 'ready' | 'loading' | 'empty' | 'error'

/* ---------------------------------- Data --------------------------------- */

interface Area {
  id: string
  label: string
  icon: string
  /** Under the title, where the name does not say enough. */
  description?: string
  /** What shows up here, for an area with nothing in it yet. */
  empty?: string
  /** The one main action of the area. */
  action?: { label: string; field: string; placeholder: string }
}

/** The most used first. Up to five fit the bottom bar of a phone. */
const AREAS: Area[] = [
  {
    id: 'jobs',
    label: 'Jobs',
    icon: 'M9 5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v2H9zM4 7h16a1 1 0 0 1 1 1v11a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1zM3 13h18',
    empty: 'Repairs you book show up here, with the day and the person who does them.',
    action: { label: 'New job', field: 'What needs doing?', placeholder: 'Replace kitchen tap' },
  },
  {
    id: 'schedule',
    label: 'Schedule',
    icon: 'M4 5h16a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zM3 10h18M8 3v4M16 3v4',
    empty: 'A job shows up here once it has a day and a person.',
    action: { label: 'New visit', field: 'Which job is it for?', placeholder: 'Boiler service' },
  },
  {
    id: 'customers',
    label: 'Customers',
    icon: 'M3 11l9-8 9 8v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1zM9 21v-7h6v7',
    empty: 'The people and buildings you work for show up here.',
    action: { label: 'New customer', field: 'Name', placeholder: 'Linden House' },
  },
  {
    id: 'invoices',
    label: 'Invoices',
    icon: 'M6 3h12a1 1 0 0 1 1 1v17l-3-2-2 2-2-2-2 2-2-2-3 2V4a1 1 0 0 1 1-1zM9 8h6M9 12h6',
    empty: 'What you send shows up here until it is paid, and after.',
    action: { label: 'New invoice', field: 'Who is it for?', placeholder: 'Linden House' },
  },
  {
    id: 'parts',
    label: 'Parts',
    icon: 'M12 3l8.5 4.5v9L12 21l-8.5-4.5v-9zM3.5 7.5 12 12l8.5-4.5M12 12v9',
    empty: 'What you keep in stock shows up here, with how many are left.',
    action: { label: 'New part', field: 'Name of the part', placeholder: 'Radiator valve, 15 mm' },
  },
]

/** At the foot of the sidebar; on a phone, in the account menu. */
const SETTINGS: Area = {
  id: 'settings',
  label: 'Settings',
  icon: 'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM12 2v3M12 19v3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M2 12h3M19 12h3M4.9 19.1 7 17M17 7l2.1-2.1',
  description: 'For everyone in this workspace.',
}

/** In the account menu. */
const YOUR_ACCOUNT: Area = {
  id: 'account',
  label: 'Your account',
  icon: 'M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21v-1a7 7 0 0 1 7-7h2a7 7 0 0 1 7 7v1',
  description: 'Only you see and change these.',
}

const PLACES = [...AREAS, SETTINGS, YOUR_ACCOUNT]

type Workspace = { id: string; name: string; initials: string }

const WORKSPACES: Workspace[] = [
  { id: 'maple', name: 'Maple Row Repairs', initials: 'MR' },
  { id: 'oak', name: 'Oak Lane Lettings', initials: 'OL' },
]

const STATUS = {
  new: { label: 'New', dotColor: 'info' },
  planned: { label: 'Planned', dotColor: 'neutral' },
  active: { label: 'Active', dotColor: 'info' },
  done: { label: 'Done', dotColor: 'success' },
  waiting: { label: 'Waiting', dotColor: 'warning' },
  overdue: { label: 'Overdue', dotColor: 'destructive' },
} as const

interface Entry {
  id: string
  area: string
  /** Left out for what every workspace has. */
  workspace?: string
  title: string
  detail: string
  meta?: string
  status?: keyof typeof STATUS
}

const ENTRIES: Entry[] = [
  { id: 'j1', area: 'jobs', workspace: 'maple', title: 'Boiler service', detail: '14 Rowan Court, Priya Nair', meta: 'Today 10:30', status: 'active' },
  { id: 'j2', area: 'jobs', workspace: 'maple', title: 'Leaking gutter', detail: '3 Mill Street, no one assigned', meta: 'Today 14:00', status: 'waiting' },
  { id: 'j3', area: 'jobs', workspace: 'maple', title: 'Smoke alarm check', detail: 'Linden House, flat 6', meta: 'Yesterday', status: 'overdue' },
  { id: 'j4', area: 'jobs', workspace: 'maple', title: 'Rewire kitchen sockets', detail: '27 Orchard Way, Lena Fischer', meta: 'Tomorrow 09:00', status: 'planned' },
  { id: 'j5', area: 'jobs', workspace: 'oak', title: 'Change of locks', detail: 'Canal Road, flat 2', meta: 'Friday 11:00', status: 'planned' },
  { id: 's1', area: 'schedule', workspace: 'maple', title: 'Priya Nair', detail: 'Boiler service, then two visits', meta: '10:30 to 16:00', status: 'active' },
  { id: 's2', area: 'schedule', workspace: 'maple', title: 'Lena Fischer', detail: 'Rewire kitchen sockets', meta: 'Tomorrow', status: 'planned' },
  { id: 's3', area: 'schedule', workspace: 'oak', title: 'Tom Okafor', detail: 'Change of locks', meta: 'Friday', status: 'planned' },
  { id: 'c1', area: 'customers', workspace: 'maple', title: 'Linden House', detail: '12 flats, 3 open jobs', meta: 'Since 2021' },
  { id: 'c2', area: 'customers', workspace: 'maple', title: 'Rowan Court', detail: '8 flats, 1 open job', meta: 'Since 2023' },
  { id: 'c3', area: 'customers', workspace: 'oak', title: 'Canal Road', detail: '4 flats, 1 open job', meta: 'Since 2024' },
  { id: 'i1', area: 'invoices', workspace: 'maple', title: 'Linden House', detail: 'Invoice 0231, sent 2 December', meta: '$480.00', status: 'overdue' },
  { id: 'i2', area: 'invoices', workspace: 'maple', title: 'Rowan Court', detail: 'Invoice 0230, paid 28 November', meta: '$1,215.00', status: 'done' },
  { id: 'i3', area: 'invoices', workspace: 'oak', title: 'Canal Road', detail: 'Invoice 0077, paid 1 December', meta: '$160.00', status: 'done' },
  { id: 'p1', area: 'parts', workspace: 'maple', title: 'Boiler valve, 22 mm', detail: 'On order, arrives Thursday', meta: '0 left' },
  { id: 'p2', area: 'parts', workspace: 'maple', title: 'Kitchen tap, chrome', detail: 'Shelf B4', meta: '6 left' },
  { id: 'p3', area: 'parts', workspace: 'maple', title: 'Smoke alarm, mains', detail: 'Shelf A1', meta: '14 left' },
  { id: 'p4', area: 'parts', workspace: 'oak', title: 'Door cylinder, 35 mm', detail: 'Office cupboard', meta: '3 left' },
  { id: 'x1', area: 'settings', title: 'Workspace', detail: 'Name, logo and opening hours' },
  { id: 'x2', area: 'settings', title: 'Members', detail: '6 people, 1 invited' },
  { id: 'x3', area: 'settings', title: 'Plan and billing', detail: 'Small team, 6 of 10 places used' },
  { id: 'y1', area: 'account', title: 'Profile', detail: 'Name, photo and password' },
  { id: 'y2', area: 'account', title: 'Notifications', detail: 'What you hear about, and where' },
]

const NOTICES = [
  { id: 'n1', area: 'jobs', text: 'Leaking gutter has no one assigned', when: '5 minutes ago', read: false },
  { id: 'n2', area: 'invoices', text: 'Invoice 0231 is overdue', when: '1 hour ago', read: false },
  { id: 'n3', area: 'schedule', text: 'Priya Nair started Boiler service', when: 'Today 10:34', read: true },
]

const ACCOUNT = { name: 'Amara Cole', email: 'amara@example.com', initials: 'AC' }

/* -------------------------------- Helpers -------------------------------- */

const SEARCH = 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4'
const BELL = 'M6 9a6 6 0 0 1 12 0c0 6 2.5 7 2.5 7h-17S6 15 6 9zM10 20a2.2 2.2 0 0 0 4 0'
const PANEL = 'M4 4h16a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM9 4v16'
const PLUS = 'M12 5v14M5 12h14'
const UP_DOWN = 'M8 9l4-4 4 4M8 15l4 4 4-4'
const CHECK = 'M5 12.5l4.5 4.5L19 7.5'
const WARNING = 'M12 4 2.5 20h19zM12 10v4M12 17v.01'

function Icon({ path, className = 'size-5' }: { path: string; className?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.75"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className}
    >
      <path d={path} />
    </svg>
  )
}

function subscribeToHash(onChange: () => void) {
  window.addEventListener('hashchange', onChange)
  return () => window.removeEventListener('hashchange', onChange)
}

/**
 * The area in the address, such as `#jobs`, so that Back and a shared link work.
 * In an app, read the path of your router here and give the links its paths.
 */
function useCurrentArea(): Area {
  const hash = React.useSyncExternalStore(subscribeToHash, () => window.location.hash, () => '')
  return PLACES.find((place) => `#${place.id}` === hash) ?? AREAS[0]
}

function goTo(area: string) {
  window.location.hash = area
}

const needsAttention = (entry: Entry) => entry.status === 'waiting' || entry.status === 'overdue'

/** The buttons of the frame that open a menu or a popover: 44px high, for a finger. */
const triggerClass =
  'inline-flex h-11 shrink-0 items-center rounded-md text-foreground hover:bg-muted focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring'

/* --------------------------------- Screen -------------------------------- */

export default function AppFrameScreen({ state = 'ready' }: { state?: ScreenState }) {
  const [signedOut, setSignedOut] = React.useState(false)

  // The frame belongs to signed-in screens only. Your sign-in screen goes here.
  if (signedOut) {
    return (
      <main className="flex min-h-dvh flex-col items-center justify-center gap-4 bg-background p-4 text-foreground">
        <h1 className="text-xl font-semibold">You are signed out</h1>
        <Button onClick={() => setSignedOut(false)}>Sign in again</Button>
      </main>
    )
  }

  return (
    <AppShell key={state} className="h-dvh bg-background text-foreground">
      <Frame initialState={state} onSignOut={() => setSignedOut(true)} />
    </AppShell>
  )
}

function Frame({ initialState, onSignOut }: { initialState: ScreenState; onSignOut: () => void }) {
  const { api, state: shell } = useAppShell()
  const area = useCurrentArea()
  const [workspace, setWorkspace] = React.useState(WORKSPACES[0])
  const [status, setStatus] = React.useState(initialState === 'empty' ? 'ready' : initialState)
  const [entries, setEntries] = React.useState(() =>
    initialState === 'empty' ? ENTRIES.filter((entry) => entry.workspace === undefined) : ENTRIES,
  )
  const [found, setFound] = React.useState<string>()
  const [searching, setSearching] = React.useState(false)
  const [creating, setCreating] = React.useState(false)
  const contentRef = React.useRef<HTMLDivElement>(null)

  // A tablet starts with the 64px rail; whoever wants the names opens it again.
  const { isTablet, sidebarCollapsed: collapsed } = shell
  React.useEffect(() => (isTablet ? api.collapseSidebar() : api.expandSidebar()), [api, isTablet])

  const inWorkspace = entries.filter((entry) => (entry.workspace ?? workspace.id) === workspace.id)
  const visible = inWorkspace.filter((entry) => entry.area === area.id)
  const isEmpty = status === 'ready' && visible.length === 0
  const waiting = status === 'ready' ? visible.filter(needsAttention).length : 0

  const create = area.action && (
    <Button onClick={() => setCreating(true)}>
      <Icon path={PLUS} className="size-4" />
      {area.action.label}
    </Button>
  )

  function link(place: Area) {
    return (
      <NavItem
        key={place.id}
        asChild
        label={place.label}
        icon={<Icon path={place.icon} />}
        count={inWorkspace.filter((entry) => entry.area === place.id && needsAttention(entry)).length}
        formatCountLabel={(count) => `${count} waiting for you`}
        selected={place.id === area.id}
        collapsed={collapsed}
      >
        <a href={`#${place.id}`} />
      </NavItem>
    )
  }

  function switchTo(next: Workspace) {
    setWorkspace(next)
    setFound(undefined)
  }

  return (
    <>
      <SkipToContent
        onClick={(event) => {
          // The address holds the area, so the link moves the focus and nothing else.
          event.preventDefault()
          contentRef.current?.focus()
        }}
      />
      {/* On a phone the areas are in the bottom bar, and in one place only. */}
      <AppShell.Sidebar className={cn('gap-3 pb-3 pt-1.5 max-md:hidden', collapsed ? 'items-center px-2' : 'px-3')}>
        <WorkspaceSwitcher current={workspace} collapsed={collapsed} onChange={switchTo} />
        <div className="flex flex-col gap-0.5">{AREAS.map(link)}</div>
        <div className="mt-auto">{link(SETTINGS)}</div>
      </AppShell.Sidebar>

      <AppShell.Main>
        {/* Not AppShell.Header: on a phone that one always has the button of a drawer. */}
        <header className="flex h-14 shrink-0 items-center gap-1 border-b border-border bg-background px-2 md:gap-3 md:px-4">
          <div className="hidden md:block">
            <IconButton
              label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
              icon={<Icon path={PANEL} />}
              iconSize={20}
              minTapTarget={44}
              aria-expanded={!collapsed}
              aria-controls={api.sidebarAriaProps.id}
              onClick={() => (collapsed ? api.expandSidebar() : api.collapseSidebar())}
            />
          </div>
          <div className="min-w-0 flex-1 md:hidden">
            <WorkspaceSwitcher current={workspace} onChange={switchTo} />
          </div>
          <div className="md:hidden">
            <IconButton
              label="Search"
              icon={<Icon path={SEARCH} />}
              iconSize={20}
              minTapTarget={44}
              onClick={() => setSearching(true)}
            />
          </div>
          <div className="hidden min-w-0 flex-1 md:block">
            <Button
              variant="outline"
              touchTarget
              className="w-full max-w-md !justify-start !font-normal !text-muted-foreground"
              onClick={() => setSearching(true)}
            >
              <Icon path={SEARCH} className="size-4" />
              <span className="me-auto">Search or jump to…</span>
              <span className="flex gap-1">
                <Keycap size="sm" legend="Mod" />
                <Keycap size="sm" legend="K" />
              </span>
            </Button>
          </div>
          <Notifications />
          <AccountMenu onSignOut={onSignOut} />
        </header>

        {/* The key brings a new area in at its top. */}
        <AppShell.Content key={`${workspace.id}/${area.id}`}>
          <div
            ref={contentRef}
            id="main-content"
            tabIndex={-1}
            className="mx-auto flex max-w-6xl flex-col gap-6 outline-none"
          >
            <PageHeader
              title={area.label}
              description={waiting > 0 ? `${waiting} waiting for you` : area.description}
              // Where there is nothing yet, the action is in the middle instead.
              actions={isEmpty ? undefined : create}
            />
            {status === 'loading' && <LoadingRows label={area.label} />}
            {status === 'error' && (
              <div role="alert">
                <EmptyState
                  bordered
                  tone="danger"
                  icon={<Icon path={WARNING} className="size-6" />}
                  title={`${area.label} could not be loaded`}
                  description="The connection was lost. Nothing you saved is gone."
                  actions={
                    <Button variant="outline" onClick={() => setStatus('ready')}>
                      Try again
                    </Button>
                  }
                />
              </div>
            )}
            {isEmpty && (
              <EmptyState
                bordered
                icon={<Icon path={area.icon} className="size-6" />}
                title={`No ${area.label.toLowerCase()} yet`}
                description={area.empty}
                actions={create}
              />
            )}
            {status === 'ready' && !isEmpty && <Rows entries={visible} found={found} label={area.label} />}
          </div>
        </AppShell.Content>

        {/* In the column and not over it, so that the content ends above the bar. */}
        <BottomNav
          className="!static shrink-0"
          currentPath={`#${area.id}`}
          tabs={AREAS.map(({ id, label, icon }) => ({ label, href: `#${id}`, icon: <Icon path={icon} /> }))}
        />
      </AppShell.Main>

      <Search
        open={searching}
        onOpenChange={setSearching}
        entries={inWorkspace}
        onSelect={(id) => {
          setFound(id)
          goTo(inWorkspace.find((entry) => entry.id === id)?.area ?? id)
        }}
      />

      {area.action && (
        <CreateDialog
          area={area}
          action={area.action}
          open={creating}
          onOpenChange={setCreating}
          onCreate={(title) => {
            const id = `new-${entries.length}`
            setEntries([
              { id, area: area.id, workspace: workspace.id, title, detail: 'Added just now', status: 'new' },
              ...entries,
            ])
            setStatus('ready')
            setCreating(false)
          }}
        />
      )}
    </>
  )
}

/* -------------------------------- The frame ------------------------------- */

function WorkspaceSwitcher({
  current,
  collapsed = false,
  onChange,
}: {
  current: Workspace
  collapsed?: boolean
  onChange: (workspace: Workspace) => void
}) {
  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        aria-label={`${current.name}, switch workspace`}
        className={cn(triggerClass, collapsed ? 'w-11 justify-center' : 'w-full gap-2 px-1.5 text-start')}
      >
        <Avatar size="sm" shape="square">
          <AvatarFallback>{current.initials}</AvatarFallback>
        </Avatar>
        {!collapsed && (
          <>
            <span className="min-w-0 flex-1 truncate text-sm font-semibold">{current.name}</span>
            <Icon path={UP_DOWN} className="size-4 shrink-0 text-muted-foreground" />
          </>
        )}
      </DropdownMenuTrigger>
      <DropdownMenuContent>
        <DropdownMenuLabel>Workspaces</DropdownMenuLabel>
        {WORKSPACES.map((workspace) => (
          <DropdownMenuItem
            key={workspace.id}
            aria-current={workspace.id === current.id ? 'true' : undefined}
            onSelect={() => onChange(workspace)}
          >
            <span className="me-auto">{workspace.name}</span>
            {workspace.id === current.id && <Icon path={CHECK} className="size-4" />}
          </DropdownMenuItem>
        ))}
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

function Notifications() {
  const [open, setOpen] = React.useState(false)
  const [notices, setNotices] = React.useState(NOTICES)
  const unread = notices.filter((notice) => !notice.read).length

  return (
    <Popover open={open} onOpenChange={setOpen} placement="bottom">
      <PopoverTrigger
        aria-label={unread > 0 ? `Notifications, ${unread} unread` : 'Notifications'}
        className={cn(triggerClass, 'relative w-11 justify-center')}
      >
        <Icon path={BELL} />
        {unread > 0 && (
          <span
            aria-hidden="true"
            className="absolute end-1 top-1 flex h-4 min-w-4 items-center justify-center rounded-full bg-primary px-1 text-[0.625rem] font-semibold leading-none text-primary-foreground"
          >
            {unread}
          </span>
        )}
      </PopoverTrigger>
      <PopoverContent aria-label="Notifications" className="w-80 p-2">
        <div className="flex h-10 items-center justify-between ps-3">
          <h2 className="text-sm font-semibold">Notifications</h2>
          {unread > 0 && (
            <Button
              variant="ghost"
              size="sm"
              onClick={() => setNotices(notices.map((notice) => ({ ...notice, read: true })))}
            >
              Mark all read
            </Button>
          )}
        </div>
        <ListItemGroup context="navigation">
          {notices.map((notice) => (
            <ListItem
              key={notice.id}
              title={notice.text}
              subtitle={notice.when}
              emphasized={!notice.read}
              semanticLabel={`${notice.read ? '' : 'Unread: '}${notice.text}, ${notice.when}`}
              onTap={() => {
                setNotices(notices.map((other) => (other === notice ? { ...other, read: true } : other)))
                setOpen(false)
                goTo(notice.area)
              }}
            />
          ))}
        </ListItemGroup>
      </PopoverContent>
    </Popover>
  )
}

function AccountMenu({ onSignOut }: { onSignOut: () => void }) {
  const { state: shell } = useAppShell()
  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        aria-label={`Account of ${ACCOUNT.name}`}
        className={cn(triggerClass, 'w-11 justify-center !rounded-full')}
      >
        <Avatar size="sm">
          <AvatarFallback>{ACCOUNT.initials}</AvatarFallback>
        </Avatar>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end">
        <DropdownMenuLabel>
          <span className="block text-sm text-foreground">{ACCOUNT.name}</span>
          {ACCOUNT.email}
        </DropdownMenuLabel>
        <DropdownMenuSeparator />
        <DropdownMenuItem onSelect={() => goTo(YOUR_ACCOUNT.id)}>{YOUR_ACCOUNT.label}</DropdownMenuItem>
        {/* From a tablet up it is in the sidebar. */}
        {shell.isMobile && <DropdownMenuItem onSelect={() => goTo(SETTINGS.id)}>{SETTINGS.label}</DropdownMenuItem>}
        <DropdownMenuItem onSelect={onSignOut}>Sign out</DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

function Search({
  open,
  onOpenChange,
  entries,
  onSelect,
}: {
  open: boolean
  onOpenChange: (open: boolean) => void
  entries: Entry[]
  onSelect: (id: string) => void
}) {
  const [query, setQuery] = React.useState('')
  const matches = (text: string) => text.toLowerCase().includes(query.trim().toLowerCase())
  const icons = new Map(PLACES.map((place) => [place.id, <Icon key={place.id} path={place.icon} />]))

  return (
    <CommandDialog
      open={open}
      onOpenChange={onOpenChange}
      title="Search this workspace"
      onQueryChange={setQuery}
      onSelect={(item) => onSelect(item.id)}
      groups={[
        {
          id: 'places',
          heading: 'Go to',
          items: PLACES.filter((place) => matches(place.label)).map(({ id, label }) => ({ id, label, icon: icons.get(id) })),
        },
        {
          id: 'entries',
          heading: 'In this workspace',
          items: entries
            .filter((entry) => query.trim() !== '' && (matches(entry.title) || matches(entry.detail)))
            .map(({ id, title, detail, area }) => ({ id, label: title, description: detail, icon: icons.get(area) })),
        },
      ]}
    />
  )
}

/* -------------------- The area inside: any other layout goes here -------------------- */

function Rows({ entries, found, label }: { entries: Entry[]; found?: string; label: string }) {
  // The time and the status have a column each, as wide in every row, so that both line up.
  const timed = entries.some((entry) => entry.meta)
  const marked = entries.some((entry) => entry.status)
  return (
    <div className="rounded-lg border border-border bg-card p-1.5 text-card-foreground">
      <ListItemGroup context="navigation" aria-label={label}>
        {entries.map(({ id, title, detail, meta, status }) => (
          <ListItem
            key={id}
            title={title}
            subtitle={detail}
            selected={id === found}
            trailing={
              <span className="flex flex-col items-end gap-1 sm:flex-row sm:items-center sm:gap-4">
                {timed && <span className="text-xs tabular-nums text-muted-foreground sm:w-32 sm:text-end">{meta}</span>}
                {marked && <span className="flex justify-end sm:w-24 sm:justify-start">{status && <StatusBadge {...STATUS[status]} />}</span>}
              </span>
            }
          />
        ))}
      </ListItemGroup>
    </div>
  )
}

function LoadingRows({ label }: { label: string }) {
  return (
    <div role="status" aria-label={`Loading ${label.toLowerCase()}`} className="rounded-lg border border-border bg-card p-1.5">
      {['45%', '60%', '35%', '50%'].map((width) => (
        <div key={width} className="flex h-14 flex-col justify-center gap-2 px-3">
          <Skeleton height="0.875rem" width={width} />
          <Skeleton height="0.75rem" width="30%" />
        </div>
      ))}
    </div>
  )
}

function CreateDialog({
  area,
  action,
  open,
  onOpenChange,
  onCreate,
}: {
  area: Area
  action: NonNullable<Area['action']>
  open: boolean
  onOpenChange: (open: boolean) => void
  onCreate: (title: string) => void
}) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogOverlay>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{action.label}</DialogTitle>
            <DialogDescription>It goes to the top of {area.label}. Add the rest later.</DialogDescription>
          </DialogHeader>
          <form
            className="grid gap-5"
            onSubmit={(event) => {
              event.preventDefault()
              onCreate(String(new FormData(event.currentTarget).get('title')).trim())
            }}
          >
            <Field label={action.field}>
              <Input name="title" placeholder={action.placeholder} required pattern=".*\S.*" />
            </Field>
            <DialogFooter>
              <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
              <Button type="submit">Save</Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </DialogOverlay>
    </Dialog>
  )
}
