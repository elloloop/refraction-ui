'use client'

import * as React from 'react'
import {
  Avatar,
  AvatarFallback,
  Button,
  EmptyState,
  Field,
  IconButton,
  ListItem,
  ListItemGroup,
  NativeSelect,
  PaneHeader,
  ResizableDivider,
  ResizableLayout,
  ResizablePane,
  SearchBar,
  SegmentedControl,
  SegmentedControlItem,
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
  Skeleton,
  SkeletonText,
  Snackbar,
  StatusBadge,
  Textarea,
} from '@refraction-ui/react'

/** How long an item stays open before it counts as read, so passing by does not mark it. */
const READ_AFTER_MS = 1000
const SKELETON_ROWS = 6

type Status = 'open' | 'waiting' | 'closed'
type View = 'ready' | 'loading' | 'empty' | 'error'

interface Message {
  from: 'customer' | 'team'
  author: string
  time: string
  text: string
}

interface CustomerRequest {
  id: string
  person: string
  email: string
  subject: string
  status: Status
  isUnread: boolean
  /** How long the person has waited, in words. */
  waited: string
  assignee: string
  order: { number: string; item: string; total: string; delivery: string }
  customerSince: string
  orderCount: number
  messages: Message[]
}

/** The last request that was moved on, as it was before, for Undo. */
interface Finished {
  request: CustomerRequest
  draft: string
  message: string
}

interface FocusMove {
  to: string
  /** Leave the focus alone unless the item has taken the place of the list, as on a phone. */
  onlyIfListHidden?: boolean
}

const statuses: Record<Status, { tab: string; label: string; dot: 'warning' | 'info' | 'success'; none: string }> = {
  open: { tab: 'To answer', label: 'To answer', dot: 'warning', none: 'You’re all caught up' },
  waiting: { tab: 'Waiting', label: 'Waiting for customer', dot: 'info', none: 'Nobody owes you a reply' },
  closed: { tab: 'Closed', label: 'Closed', dot: 'success', none: 'No closed requests yet' },
}

const team = ['Nobody yet', 'Ines Duarte', 'Oskar Lund', 'Priya Nair']

/* ------------------------------------------------------------------ */
/*  The list                                                           */
/* ------------------------------------------------------------------ */

interface RequestListProps {
  requests: CustomerRequest[]
  selectedId: string | undefined
  drafts: Record<string, string>
  rowId: (id: string) => string
  onSelect: (id: string) => void
  onTap: (id: string) => void
  onEnter: (id: string) => void
}

function RequestList({ requests, selectedId, drafts, rowId, onSelect, onTap, onEnter }: RequestListProps) {
  return (
    <ListItemGroup context="listbox" aria-label="Requests" className="p-2">
      {requests.map((request) => (
        <ListItem
          key={request.id}
          id={rowId(request.id)}
          leading={<PersonAvatar name={request.person} />}
          title={
            <>
              {request.isUnread && <span className="sr-only">Unread, </span>}
              {request.person}
            </>
          }
          meta={request.waited}
          subtitle={request.subject}
          trailing={drafts[request.id] ? 'Draft' : undefined}
          emphasized={request.isUnread}
          selected={request.id === selectedId}
          // The arrow keys move the focus, and the focus opens the item.
          onFocus={() => onSelect(request.id)}
          onTap={() => onTap(request.id)}
          onKeyDown={(event) => {
            if (event.key !== 'Enter') return
            event.preventDefault()
            onEnter(request.id)
          }}
        />
      ))}
    </ListItemGroup>
  )
}

function ListSkeleton() {
  return (
    <div className="p-2">
      <span role="status" className="sr-only">
        Loading requests
      </span>
      {Array.from({ length: SKELETON_ROWS }, (_, row) => (
        <div key={row} className="flex h-14 items-center gap-3 px-3">
          <Skeleton shape="circular" width="2rem" height="2rem" />
          <div className="flex flex-1 flex-col gap-2">
            <Skeleton shape="text" width="45%" height="0.75rem" />
            <Skeleton shape="text" width="80%" height="0.75rem" />
          </div>
        </div>
      ))}
    </div>
  )
}

function EmptyList({ status, query, onClearSearch }: { status: Status; query: string; onClearSearch: () => void }) {
  if (query !== '') {
    return (
      <EmptyState
        role="status"
        title={`No requests match “${query}”`}
        description={`You searched “${statuses[status].tab}”. Check the spelling, or look in another tab.`}
        actions={
          <Button variant="outline" onClick={onClearSearch}>
            Clear search
          </Button>
        }
      />
    )
  }
  return (
    <EmptyState
      role="status"
      tone={status === 'open' ? 'success' : 'neutral'}
      icon={<Icon path={icons.check} />}
      title={statuses[status].none}
      description={status === 'open' ? 'New requests show up here as they arrive.' : undefined}
    />
  )
}

/* ------------------------------------------------------------------ */
/*  The open item                                                      */
/* ------------------------------------------------------------------ */

function Thread({ request, id }: { request: CustomerRequest; id: string }) {
  const scroller = React.useRef<HTMLDivElement>(null)

  // An item opens at its newest message, the one to answer.
  React.useEffect(() => {
    if (scroller.current) scroller.current.scrollTop = scroller.current.scrollHeight
  }, [request.id, request.messages.length])

  return (
    <div
      ref={scroller}
      id={id}
      role="group"
      aria-labelledby={`${id}-subject`}
      tabIndex={0}
      className="min-h-0 flex-1 overflow-y-auto p-4 focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-ring"
    >
      <h3 id={`${id}-subject`} className="max-w-3xl text-xl font-semibold tracking-tight text-balance">
        {request.subject}
      </h3>
      <div className="mt-2 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
        <StatusBadge label={statuses[request.status].label} dotColor={statuses[request.status].dot} />
        <span>Order {request.order.number}</span>
      </div>
      <ol className="mt-6 flex max-w-3xl flex-col gap-4">
        {request.messages.map((message, index) => (
          <li
            key={index}
            className={`flex gap-3 rounded-lg border border-border p-4 ${message.from === 'team' ? 'bg-muted' : 'bg-card'}`}
          >
            <PersonAvatar name={message.author} />
            <div className="min-w-0 flex-1 text-sm">
              <p className="flex flex-wrap items-baseline justify-between gap-x-3">
                <span className="font-medium">{message.author}</span>
                <span className="text-xs text-muted-foreground">{message.time}</span>
              </p>
              <p className="mt-1 leading-relaxed whitespace-pre-line">{message.text}</p>
            </div>
          </li>
        ))}
      </ol>
    </div>
  )
}

interface ReplyBoxProps {
  request: CustomerRequest
  draft: string
  onDraftChange: (draft: string) => void
  onSend: (text: string) => void
  onStatusChange: (status: Status) => void
}

function ReplyBox({ request, draft, onDraftChange, onSend, onStatusChange }: ReplyBoxProps) {
  const [isMissing, setIsMissing] = React.useState(false)
  const field = React.useRef<HTMLTextAreaElement>(null)
  const isClosed = request.status === 'closed'

  function send() {
    if (draft.trim() === '') {
      setIsMissing(true)
      field.current?.focus()
      return
    }
    onSend(draft.trim())
  }

  return (
    <form
      className="border-t border-border p-4"
      onSubmit={(event) => {
        event.preventDefault()
        send()
      }}
    >
      <Field
        className="max-w-3xl"
        label={`Reply to ${firstName(request.person)}`}
        hint={
          isMissing && (
            <span role="alert" className="text-destructive-text">
              Write a reply before you send it.
            </span>
          )
        }
      >
        <Textarea
          ref={field}
          rows={2}
          maxRows={8}
          value={draft}
          aria-invalid={isMissing}
          onChange={(event) => {
            setIsMissing(false)
            onDraftChange(event.target.value)
          }}
          onKeyDown={(event) => {
            if (event.key !== 'Enter' || !(event.metaKey || event.ctrlKey)) return
            event.preventDefault()
            send()
          }}
        />
      </Field>
      <div className="mt-3 flex max-w-3xl items-center gap-3">
        <Button variant="outline" onClick={() => onStatusChange(isClosed ? 'open' : 'closed')}>
          {isClosed ? 'Reopen request' : 'Close request'}
        </Button>
        <span className="ms-auto text-xs text-muted-foreground max-lg:hidden">Ctrl or ⌘ with Enter sends</span>
        <Button type="submit" className="max-lg:ms-auto">
          Send reply
        </Button>
      </div>
    </form>
  )
}

function ItemSkeleton() {
  return (
    <div className="flex h-full flex-col">
      <div className="flex h-14 flex-none items-center gap-3 border-b border-border px-4">
        <Skeleton shape="text" width="9rem" height="0.75rem" />
      </div>
      <div className="flex max-w-3xl flex-col gap-6 p-4">
        <Skeleton shape="text" width="60%" height="1.5rem" />
        <SkeletonText lines={4} />
        <SkeletonText lines={3} />
      </div>
    </div>
  )
}

/* ------------------------------------------------------------------ */
/*  The facts beside it                                                */
/* ------------------------------------------------------------------ */

function Facts({ request, onAssign }: { request: CustomerRequest; onAssign: (assignee: string) => void }) {
  return (
    <div className="flex flex-col gap-6 text-sm">
      <Field label="Assigned to">
        <NativeSelect value={request.assignee} onChange={(event) => onAssign(event.target.value)}>
          {team.map((name) => (
            <option key={name}>{name}</option>
          ))}
        </NativeSelect>
      </Field>
      <FactGroup
        title="Order"
        facts={{
          Number: request.order.number,
          Item: request.order.item,
          Total: request.order.total,
          Delivery: request.order.delivery,
        }}
      />
      <FactGroup
        title="Customer"
        facts={{
          Email: request.email,
          'Customer since': request.customerSince,
          Orders: String(request.orderCount),
        }}
      />
    </div>
  )
}

function FactGroup({ title, facts }: { title: string; facts: Record<string, string> }) {
  return (
    <section>
      <h3 className="text-sm font-semibold">{title}</h3>
      <dl className="mt-1 divide-y divide-border">
        {Object.entries(facts).map(([label, value]) => (
          <div key={label} className="flex justify-between gap-4 py-2">
            <dt className="flex-none text-muted-foreground">{label}</dt>
            <dd className="min-w-0 text-end break-words">{value}</dd>
          </div>
        ))}
      </dl>
    </section>
  )
}

/* ------------------------------------------------------------------ */
/*  The screen                                                         */
/* ------------------------------------------------------------------ */

/**
 * A list beside the item that is open, for working through many one after
 * another. It fills the window. Inside an app frame, which has its own `main`,
 * make the outer element a `div` with `h-full` in place of `h-dvh`.
 */
export default function ListDetailScreen({ state = 'ready' }: { state?: View }) {
  const uid = React.useId()
  const listId = `${uid}-list`
  const itemId = `${uid}-item`
  const rowId = (id: string) => `${uid}-row-${id}`

  const [requests, setRequests] = React.useState(sampleRequests)
  const [status, setStatus] = React.useState<Status>('open')
  const [query, setQuery] = React.useState('')
  const [selectedId, setSelectedId] = React.useState<string | null>(sampleRequests[0].id)
  /** On a phone, whether the item is on screen rather than the list. */
  const [isReading, setIsReading] = React.useState(false)
  const [drafts, setDrafts] = React.useState<Record<string, string>>({})
  const [finished, setFinished] = React.useState<Finished | null>(null)
  const [areFactsShown, setAreFactsShown] = React.useState(true)
  const [isSheetOpen, setIsSheetOpen] = React.useState(false)
  const [hasRetried, setHasRetried] = React.useState(false)
  const [focusMove, setFocusMove] = React.useState<FocusMove | null>(null)

  const view = state === 'error' && hasRetried ? 'ready' : state
  const visible = view === 'ready' ? requests.filter((request) => request.status === status && matches(request, query)) : []
  const selected = view === 'ready' ? requests.find((request) => request.id === selectedId) : undefined
  const position = visible.findIndex((request) => request.id === selected?.id)
  const openCount = requests.filter((request) => request.status === 'open').length
  const unreadId = selected?.isUnread ? selected.id : null

  React.useEffect(() => setHasRetried(false), [state])

  React.useEffect(() => {
    if (unreadId === null) return
    const timer = setTimeout(() => {
      if (!isHidden(itemId)) setRequests(withChange(unreadId, { isUnread: false }))
    }, READ_AFTER_MS)
    return () => clearTimeout(timer)
  }, [unreadId, isReading, itemId])

  // After the render, because only then is the target on the screen, and the
  // button that was pressed may be gone.
  React.useEffect(() => {
    if (focusMove === null || (focusMove.onlyIfListHidden && !isHidden(listId))) return
    const target = document.getElementById(focusMove.to) ?? document.getElementById(listId)
    target?.focus()
  }, [focusMove, listId])

  function openItem(id: string, onlyIfListHidden = false) {
    setSelectedId(id)
    setIsReading(true)
    setFocusMove({ to: itemId, onlyIfListHidden })
  }

  function backToList() {
    setIsReading(false)
    if (selected) setFocusMove({ to: rowId(selected.id) })
  }

  /** Opens the item `by` places further down the list, and keeps its row in sight. */
  function step(by: number) {
    const next = visible[position + by]
    if (!next) return
    const row = document.getElementById(rowId(next.id))
    setSelectedId(next.id)
    row?.scrollIntoView({ block: 'nearest' })
    if (document.getElementById(listId)?.contains(document.activeElement)) row?.focus()
  }

  /** Changes a request. Where that takes it out of the list, the one below it opens. */
  function moveOn(request: CustomerRequest, change: Partial<CustomerRequest>, message: string) {
    setFinished({ request, draft: drafts[request.id] ?? '', message })
    setRequests(withChange(request.id, change))
    if (position === -1 || change.status === status) return
    const next = visible[position + 1] ?? visible[position - 1]
    if (next) {
      openItem(next.id)
    } else {
      setSelectedId(null)
      setIsReading(false)
      setFocusMove({ to: listId })
    }
  }

  function sendReply(request: CustomerRequest, text: string) {
    const reply: Message = { from: 'team', author: 'Ines Duarte', time: 'Just now', text }
    const change = { status: 'waiting' as const, waited: 'Just now', isUnread: false, messages: [...request.messages, reply] }
    moveOn(request, change, `Reply sent to ${request.person}`)
    setDrafts({ ...drafts, [request.id]: '' })
  }

  function undo({ request, draft }: Finished) {
    setRequests(withChange(request.id, request))
    setDrafts({ ...drafts, [request.id]: draft })
    openItem(request.id)
  }

  function onKeyDown(event: React.KeyboardEvent) {
    const isTyping = event.target instanceof Element && event.target.closest('input, textarea, select') !== null
    if (isTyping || event.altKey || event.ctrlKey || event.metaKey) return
    if (event.key === 'j') step(1)
    if (event.key === 'k') step(-1)
  }

  const facts = selected && (
    <Facts request={selected} onAssign={(assignee) => setRequests(withChange(selected.id, { assignee }))} />
  )

  return (
    <main className="flex h-dvh bg-background text-foreground">
      {/* `persistKey` on the layout keeps the width of the list between visits. */}
      <ResizableLayout
        className="relative min-w-0 flex-1"
        defaultSizes={[30, 70]}
        minSizes={[24, 50]}
        maxSizes={[50, 76]}
        onKeyDown={onKeyDown}
      >
        {/* On a phone the item lies over the list, which so keeps its place. */}
        <ResizablePane
          index={0}
          className={`max-md:!basis-full md:min-w-70 ${isReading ? 'max-md:invisible' : ''}`}
        >
          <section aria-label="Request list" aria-busy={view === 'loading'} className="flex h-full flex-col">
            <PaneHeader
              headingLevel={1}
              title="Requests"
              subtitle={view === 'ready' ? `${openCount} to answer, longest wait first` : undefined}
            />
            <div className="flex flex-col gap-2 border-b border-border p-3">
              <SearchBar
                aria-label="Search requests"
                placeholder="Name, subject or order"
                debounceMs={0}
                value={query}
                onValueChange={setQuery}
              />
              <SegmentedControl
                aria-label="Show requests"
                className="w-full"
                value={status}
                onValueChange={(value) => setStatus(value as Status)}
              >
                {Object.entries(statuses).map(([value, { tab }]) => (
                  <SegmentedControlItem key={value} value={value}>
                    {tab}
                  </SegmentedControlItem>
                ))}
              </SegmentedControl>
            </div>
            <div id={listId} tabIndex={-1} className="min-h-0 flex-1 overflow-y-auto focus:outline-none">
              {view === 'loading' && <ListSkeleton />}
              {view === 'error' && (
                <EmptyState
                  role="alert"
                  tone="danger"
                  icon={<Icon path={icons.alert} />}
                  title="Requests could not be loaded"
                  description="Check your connection and try again."
                  actions={
                    <Button
                      variant="outline"
                      onClick={() => {
                        setHasRetried(true)
                        setFocusMove({ to: listId })
                      }}
                    >
                      Try again
                    </Button>
                  }
                />
              )}
              {(view === 'ready' || view === 'empty') && visible.length === 0 && (
                <EmptyList
                  status={status}
                  query={view === 'empty' ? '' : query.trim()}
                  onClearSearch={() => {
                    setQuery('')
                    setFocusMove({ to: listId })
                  }}
                />
              )}
              {visible.length > 0 && (
                <RequestList
                  requests={visible}
                  selectedId={selected?.id}
                  drafts={drafts}
                  rowId={rowId}
                  onSelect={setSelectedId}
                  onTap={(id) => openItem(id, true)}
                  onEnter={openItem}
                />
              )}
            </div>
          </section>
        </ResizablePane>

        <ResizableDivider index={0} aria-label="Width of the list" className="max-md:hidden" />

        <ResizablePane
          index={1}
          className={`bg-background max-md:absolute max-md:inset-0 ${isReading ? '' : 'max-md:invisible'}`}
          onKeyDown={(event) => {
            if (event.key === 'Escape' && !event.defaultPrevented) backToList()
          }}
        >
          {view === 'loading' && <ItemSkeleton />}
          {view === 'ready' && !selected && visible.length > 0 && (
            <div className="flex h-full items-center justify-center">
              <EmptyState
                icon={<Icon path={icons.inbox} />}
                title="No request is open"
                description="Choose one from the list. The arrow keys go through them one by one."
              />
            </div>
          )}
          {selected && (
            <section aria-label="Open request" className="flex h-full flex-col">
              <PaneHeader
                leading={
                  <IconButton
                    className="md:hidden"
                    icon={<Icon path={icons.back} />}
                    label="Back to requests"
                    onClick={backToList}
                  />
                }
                title={selected.person}
                subtitle={
                  position === -1
                    ? statuses[selected.status].label
                    : `${position + 1} of ${visible.length} in ${statuses[status].tab}`
                }
                actions={
                  <>
                    <IconButton
                      icon={<Icon path={icons.up} />}
                      label="Previous request"
                      aria-keyshortcuts="k"
                      disabled={position < 1}
                      onClick={() => step(-1)}
                    />
                    <IconButton
                      icon={<Icon path={icons.down} />}
                      label="Next request"
                      aria-keyshortcuts="j"
                      disabled={position === visible.length - 1}
                      onClick={() => step(1)}
                    />
                    <IconButton
                      className="max-xl:hidden"
                      icon={<Icon path={icons.panel} />}
                      label="Details beside the request"
                      pressed={areFactsShown}
                      onClick={() => setAreFactsShown(!areFactsShown)}
                    />
                    <IconButton
                      className="xl:hidden"
                      icon={<Icon path={icons.panel} />}
                      label="Show details"
                      aria-haspopup="dialog"
                      onClick={(event) => {
                        // Safari leaves a clicked button without focus, and the sheet gives it back to what had it.
                        event.currentTarget.focus()
                        setIsSheetOpen(true)
                      }}
                    />
                  </>
                }
              />
              <Thread request={selected} id={itemId} />
              <ReplyBox
                key={selected.id}
                request={selected}
                draft={drafts[selected.id] ?? ''}
                onDraftChange={(draft) => setDrafts({ ...drafts, [selected.id]: draft })}
                onSend={(text) => sendReply(selected, text)}
                onStatusChange={(next) =>
                  moveOn(selected, { status: next }, next === 'closed' ? 'Request closed' : 'Request reopened')
                }
              />
            </section>
          )}
        </ResizablePane>
      </ResizableLayout>

      {areFactsShown && (selected || view === 'loading') && (
        <section aria-label="Details" className="flex w-80 flex-none flex-col border-s border-border max-xl:hidden">
          <PaneHeader title="Details" />
          <div className="min-h-0 flex-1 overflow-y-auto p-4">{facts ?? <SkeletonText lines={8} />}</div>
        </section>
      )}

      {selected && (
        <Sheet open={isSheetOpen} onOpenChange={setIsSheetOpen}>
          <SheetContent>
            <SheetHeader>
              <SheetTitle>Details</SheetTitle>
              <SheetDescription>{selected.person}</SheetDescription>
            </SheetHeader>
            {facts}
          </SheetContent>
        </Sheet>
      )}

      <Snackbar
        // On a phone it stays clear of the reply box.
        className="max-md:!bottom-48"
        open={finished !== null}
        message={finished?.message}
        actionLabel="Undo"
        onAction={() => finished && undo(finished)}
        onClose={() => setFinished(null)}
      />
    </main>
  )
}

/* ------------------------------------------------------------------ */
/*  Small parts                                                        */
/* ------------------------------------------------------------------ */

const icons = {
  back: 'M15 18l-6-6 6-6',
  up: 'M18 15l-6-6-6 6',
  down: 'M6 9l6 6 6-6',
  panel: 'M4 5h16v14H4zM15 5v14',
  inbox: 'M4 13h4l2 3h4l2-3h4M4 13l3-8h10l3 8v6H4z',
  check: 'M5 12l5 5L20 7',
  alert: 'M12 8v5M12 16.5v.01M12 3l9.5 17h-19z',
}

function Icon({ path }: { path: string }) {
  return (
    <svg
      className="size-full max-h-6 max-w-6"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={path} />
    </svg>
  )
}

/** The name is always written beside it, so a screen reader skips the initials. */
function PersonAvatar({ name }: { name: string }) {
  const initials = name
    .split(' ')
    .map((part) => part[0])
    .join('')
  return (
    <Avatar size="sm" aria-hidden="true">
      <AvatarFallback>{initials}</AvatarFallback>
    </Avatar>
  )
}

const firstName = (name: string) => name.split(' ')[0]

const matches = ({ person, subject, order }: CustomerRequest, query: string) =>
  `${person} ${subject} ${order.number}`.toLowerCase().includes(query.trim().toLowerCase())

const withChange = (id: string, change: Partial<CustomerRequest>) => (requests: CustomerRequest[]) =>
  requests.map((request) => (request.id === id ? { ...request, ...change } : request))

function isHidden(id: string): boolean {
  const element = document.getElementById(id)
  return element === null || getComputedStyle(element).visibility === 'hidden'
}

/* ------------------------------------------------------------------ */
/*  Sample data                                                        */
/* ------------------------------------------------------------------ */

const sampleRequests: CustomerRequest[] = [
  {
    id: 'r1',
    person: 'Maya Lindqvist',
    email: 'maya.lindqvist@example.com',
    subject: 'Desk lamp arrived with a cracked shade',
    status: 'open',
    isUnread: false,
    waited: '2 days',
    assignee: 'Ines Duarte',
    order: { number: '48213', item: 'Arc desk lamp, sand', total: '€89.00', delivery: 'Delivered 12 May' },
    customerSince: 'March 2023',
    orderCount: 6,
    messages: [
      {
        from: 'customer',
        author: 'Maya Lindqvist',
        time: '12 May, 18:42',
        text: 'Hello, my lamp came today and the glass shade has a crack from the rim to the base. The box had no dents, so it may have been packed that way.\n\nCan I get a new shade, or do I have to send the whole lamp back?',
      },
      {
        from: 'team',
        author: 'Ines Duarte',
        time: '13 May, 09:10',
        text: 'Hi Maya, I’m sorry about that. Could you send a photo of the crack and of the label on the base? Then I can order the right shade.',
      },
      {
        from: 'customer',
        author: 'Maya Lindqvist',
        time: '13 May, 12:27',
        text: 'The label says A-140, sand. The crack is about 6 cm long, on the side of the switch. I’m at home all week if you send a new one.',
      },
    ],
  },
  {
    id: 'r2',
    person: 'Tomás Rivera',
    email: 'tomas.rivera@example.com',
    subject: 'Change the delivery address before Friday',
    status: 'open',
    isUnread: true,
    waited: '1 day',
    assignee: 'Nobody yet',
    order: { number: '48377', item: 'Oak shelf, 90 cm (2)', total: '€156.00', delivery: 'Leaves on 16 May' },
    customerSince: 'May 2025',
    orderCount: 1,
    messages: [
      {
        from: 'customer',
        author: 'Tomás Rivera',
        time: '13 May, 16:05',
        text: 'We are moving on Friday. Can you send the shelves to 14 Mill Lane instead of 3 Station Road? The postcode stays the same.',
      },
    ],
  },
  {
    id: 'r3',
    person: 'Aiko Tanaka',
    email: 'aiko.tanaka@example.com',
    subject: 'Invoice with our company tax number',
    status: 'open',
    isUnread: true,
    waited: '22 hours',
    assignee: 'Oskar Lund',
    order: { number: '48102', item: 'Meeting chair, grey (8)', total: '€1,192.00', delivery: 'Delivered 6 May' },
    customerSince: 'January 2022',
    orderCount: 14,
    messages: [
      {
        from: 'customer',
        author: 'Aiko Tanaka',
        time: '13 May, 17:31',
        text: 'Our accountant needs the invoice for the eight chairs with our tax number on it. Could you issue it again? I can send the number in a reply.',
      },
    ],
  },
  {
    id: 'r4',
    person: 'Samuel Okoro',
    email: 'samuel.okoro@example.com',
    subject: 'One screw short for the bed frame',
    status: 'open',
    isUnread: false,
    waited: '19 hours',
    assignee: 'Priya Nair',
    order: { number: '48290', item: 'Pine bed frame, 160 cm', total: '€329.00', delivery: 'Delivered 13 May' },
    customerSince: 'August 2024',
    orderCount: 3,
    messages: [
      {
        from: 'customer',
        author: 'Samuel Okoro',
        time: '13 May, 20:12',
        text: 'The bag marked C has 11 long screws, and the plan asks for 12. Everything else is there. Can you post me one?',
      },
    ],
  },
  {
    id: 'r5',
    person: 'Elena Petrova',
    email: 'elena.petrova@example.com',
    subject: 'Return a rug that is too large',
    status: 'open',
    isUnread: true,
    waited: '5 hours',
    assignee: 'Nobody yet',
    order: { number: '48155', item: 'Wool rug, 200 × 300 cm', total: '€248.00', delivery: 'Delivered 8 May' },
    customerSince: 'November 2024',
    orderCount: 2,
    messages: [
      {
        from: 'customer',
        author: 'Elena Petrova',
        time: '14 May, 10:20',
        text: 'I measured wrong and the rug does not fit under the table. It has not been walked on. How do I send it back, and can I swap it for the 160 × 230 one?',
      },
    ],
  },
  {
    id: 'r6',
    person: 'Noah Fischer',
    email: 'noah.fischer@example.com',
    subject: 'Is the corner sofa back in stock in June?',
    status: 'open',
    isUnread: true,
    waited: '40 minutes',
    assignee: 'Nobody yet',
    order: { number: '47020', item: 'Side table, walnut', total: '€74.00', delivery: 'Delivered 2 February' },
    customerSince: 'February 2025',
    orderCount: 1,
    messages: [
      {
        from: 'customer',
        author: 'Noah Fischer',
        time: '14 May, 14:44',
        text: 'The page says the green corner sofa is sold out. Do you know yet when it comes back? I would wait until the end of June.',
      },
    ],
  },
  {
    id: 'r7',
    person: 'Grace Mbeki',
    email: 'grace.mbeki@example.com',
    subject: 'Refund for the second mirror',
    status: 'waiting',
    isUnread: false,
    waited: '3 days',
    assignee: 'Oskar Lund',
    order: { number: '47961', item: 'Round mirror, 60 cm (2)', total: '€118.00', delivery: 'Delivered 2 May' },
    customerSince: 'June 2021',
    orderCount: 9,
    messages: [
      {
        from: 'customer',
        author: 'Grace Mbeki',
        time: '10 May, 11:15',
        text: 'I sent one of the two mirrors back last week. When will I see the refund?',
      },
      {
        from: 'team',
        author: 'Oskar Lund',
        time: '11 May, 08:50',
        text: 'Hi Grace, the mirror reached us yesterday. Would you like the €59.00 back on your card, or as credit for your next order?',
      },
    ],
  },
  {
    id: 'r8',
    person: 'Liam Doyle',
    email: 'liam.doyle@example.com',
    subject: 'Which wall plugs fit plasterboard?',
    status: 'closed',
    isUnread: false,
    waited: '6 days',
    assignee: 'Priya Nair',
    order: { number: '47888', item: 'Coat rack, black', total: '€42.00', delivery: 'Delivered 5 May' },
    customerSince: 'April 2025',
    orderCount: 1,
    messages: [
      {
        from: 'customer',
        author: 'Liam Doyle',
        time: '7 May, 19:02',
        text: 'The plugs in the box are for brick. My wall is plasterboard. Which ones do I need?',
      },
      {
        from: 'team',
        author: 'Priya Nair',
        time: '8 May, 09:35',
        text: 'Hi Liam, use hollow-wall anchors for 5 mm screws, rated for 15 kg or more. Any hardware shop has them.',
      },
    ],
  },
]
