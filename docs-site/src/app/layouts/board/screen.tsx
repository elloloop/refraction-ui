'use client'

import * as React from 'react'
import {
  Avatar,
  AvatarFallback,
  Button,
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
  KanbanCard,
  KanbanColumn,
  NativeSelect,
  PageHeader,
  SegmentedControl,
  SegmentedControlItem,
  Sheet,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
  Skeleton,
  StatusBadge,
  Snackbar,
  Textarea,
  cn,
  kanbanColumnVariants,
} from '@refraction-ui/react'

// ---------------------------------------------------------------------------
// Sample data: the repairs of a small bicycle workshop
// ---------------------------------------------------------------------------

type StageId = 'waiting' | 'repair' | 'test' | 'ready'

interface Stage {
  id: StageId
  /** One short word: on a phone all of them stand side by side. */
  title: string
  /** The most repairs it should hold. Left out where any number is fine. */
  limit?: number
  /** One line under the title, in a stage without a limit. */
  rule?: string
  /** What an empty stage says. */
  empty: string
}

const STAGES: Stage[] = [
  { id: 'waiting', title: 'Waiting', rule: 'Start with the top card.', empty: 'Nothing is waiting.' },
  { id: 'repair', title: 'Repair', limit: 3, empty: 'All three stands are free.' },
  { id: 'test', title: 'Test', limit: 2, empty: 'Move a finished repair here.' },
  { id: 'ready', title: 'Ready', rule: 'Leaves the board when collected.', empty: 'Nothing to collect.' },
]

const MECHANICS = {
  ines: { name: 'Ines Marsh', initials: 'IM' },
  tomas: { name: 'Tomas Bak', initials: 'TB' },
  yuki: { name: 'Yuki Arai', initials: 'YA' },
}
type MechanicId = keyof typeof MECHANICS
const MECHANIC_IDS = Object.keys(MECHANICS) as MechanicId[]

interface Repair {
  id: string
  stage: StageId
  title: string
  bike?: string
  customer?: string
  /** The day it was promised for, as YYYY-MM-DD. */
  due?: string
  minutes?: number
  mechanic?: MechanicId
  /** Why nobody can go on with it. */
  blocked?: string
  notes?: string
}

/** The day of the sample data. In your app, use today's date. */
const TODAY = '2025-05-13'

/** The order here is the order on the board. */
const REPAIRS: Repair[] = [
  { id: '1', stage: 'waiting', title: 'Rear brake rubs on the rim', bike: 'Red city bike', customer: 'Maya Lind', due: '2025-05-13', minutes: 30 },
  { id: '2', stage: 'waiting', title: 'Replace worn chain and cassette', bike: 'Grey road bike', customer: 'Jonas Weber', due: '2025-05-14', minutes: 60 },
  { id: '3', stage: 'waiting', title: 'Front wheel is out of true', bike: 'Blue touring bike', customer: 'Amara Osei', due: '2025-05-15', minutes: 45, mechanic: 'ines' },
  { id: '4', stage: 'waiting', title: 'New bottom bracket', bike: 'Green cargo bike', customer: 'Petra Novak', due: '2025-05-16', minutes: 90, blocked: 'Waiting for a part' },
  { id: '5', stage: 'waiting', title: 'Full service before a long trip', bike: 'Black touring bike', customer: 'Leo Martin', due: '2025-05-20', minutes: 180 },
  { id: '6', stage: 'repair', title: 'Gears skip under load', bike: 'White mountain bike', customer: 'Sofia Reyes', due: '2025-05-12', minutes: 45, mechanic: 'tomas', notes: 'Skips in the two smallest cogs. Check the hanger first.' },
  { id: '7', stage: 'repair', title: 'Fit a new motor cable', bike: 'Silver electric bike', customer: 'Erik Dahl', due: '2025-05-13', minutes: 120, mechanic: 'ines' },
  { id: '8', stage: 'repair', title: 'Straighten the fork', bike: 'Orange gravel bike', customer: 'Nadia Haddad', due: '2025-05-14', minutes: 60, mechanic: 'yuki', blocked: 'Customer to approve price' },
  { id: '9', stage: 'ready', title: 'Puncture and new tube', bike: 'Yellow folding bike', customer: 'Owen Clarke', due: '2025-05-13', minutes: 15, mechanic: 'yuki' },
  { id: '10', stage: 'ready', title: 'Bleed both brakes', bike: 'Black mountain bike', customer: 'Lucia Ferri', due: '2025-05-14', minutes: 60, mechanic: 'tomas' },
]

// ---------------------------------------------------------------------------
// Words and rules
// ---------------------------------------------------------------------------

interface Filters {
  query: string
  mechanic: MechanicId | 'all' | 'nobody'
  due: 'any' | 'late' | 'today'
}

const NO_FILTERS: Filters = { query: '', mechanic: 'all', due: 'any' }

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const MINUTES = [15, 30, 45, 60, 90, 120, 180]

function dayLabel(day: string): string {
  const [, month, date] = day.split('-').map(Number)
  return `${date} ${MONTHS[month - 1]}`
}

function timeLabel(minutes: number): string {
  const hours = Math.floor(minutes / 60)
  const rest = minutes % 60
  return [hours && `${hours} h`, rest && `${rest} min`].filter(Boolean).join(' ')
}

/** A repair that is ready can no longer be late. */
function isLate({ due, stage }: Repair): boolean {
  return due !== undefined && due < TODAY && stage !== 'ready'
}

function dueLabel(repair: Repair): string {
  if (!repair.due) return 'No day promised'
  if (repair.due === TODAY) return 'Due today'
  return isLate(repair) ? `Late, due ${dayLabel(repair.due)}` : `Due ${dayLabel(repair.due)}`
}

function matches(repair: Repair, { query, mechanic, due }: Filters): boolean {
  const text = [repair.title, repair.bike, repair.customer].join(' ').toLowerCase()
  return (
    text.includes(query.trim().toLowerCase()) &&
    (mechanic === 'all' || (repair.mechanic ?? 'nobody') === mechanic) &&
    (due === 'any' || (due === 'late' ? isLate(repair) : repair.due === TODAY))
  )
}

function inStage(repairs: Repair[], stage: StageId): Repair[] {
  return repairs.filter((repair) => repair.stage === stage)
}

/** Every stage has a line here, so the first cards of all columns stand level. */
function stageNote({ limit, rule }: Stage, total: number): string | undefined {
  if (limit === undefined) return rule
  if (total < limit) return `Limit ${limit}. Room for ${limit - total} more.`
  return `${total > limit ? 'Over' : 'Full'}: ${total} of ${limit}. Finish one first.`
}

function stageAccent({ limit }: Stage, total: number): string | undefined {
  if (limit === undefined || total < limit) return undefined
  return total > limit ? 'hsl(var(--destructive))' : 'hsl(var(--warning))'
}

/** A stage in a list to choose from. The limit warns; it does not forbid. */
function stageOption({ limit, title }: Stage, total: number): string {
  return limit !== undefined && total >= limit ? `${title} (full)` : title
}

/** The repairs with one of them put above another, or at the end of the stage. */
function placed(repairs: Repair[], id: string, stage: StageId, above?: string): Repair[] {
  const others = repairs.filter((repair) => repair.id !== id)
  const at = above === undefined ? others.length : others.findIndex((repair) => repair.id === above)
  return [...others.slice(0, at), { ...repairs.find((repair) => repair.id === id)!, stage }, ...others.slice(at)]
}

const titleId = (id: string) => `repair-${id}`
const addId = (stage: StageId) => `add-${stage}`
const NEW_TITLE_ID = 'new-repair-title'

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

export type BoardState = 'ready' | 'loading' | 'empty' | 'error'

export default function BoardLayout({ state = 'ready' }: { state?: BoardState }) {
  // The key starts the screen again when it is shown in another state.
  return <Board key={state} initial={state} />
}

/** The board scrolls sideways; the page never does. */
const BOARD = 'flex min-h-64 flex-1 gap-3 overflow-x-auto px-4 pb-4 pt-3 outline-none md:px-6 md:pb-6'
/** As wide as the phone, and from there on between 280 and 352 px. */
const COLUMN = 'max-md:[--rfr-kanban-board-column-width:100%] md:min-w-[17.5rem] md:max-w-[22rem] md:flex-1'

/** Where a dragged card would land. */
interface Drop {
  stage: StageId
  above?: string
}

interface Notice {
  text: string
  /** What Undo brings back. */
  before: Repair[]
  /** Two equal messages in a row are still two messages. */
  nth: number
}

function Board({ initial }: { initial: BoardState }) {
  const [view, setView] = React.useState<'ready' | 'loading' | 'error'>(initial === 'empty' ? 'ready' : initial)
  const [repairs, setRepairs] = React.useState<Repair[]>(initial === 'empty' ? [] : REPAIRS)
  const [filters, setFilters] = React.useState(NO_FILTERS)
  const [phoneStage, setPhoneStage] = React.useState<StageId>('waiting')
  const [addingTo, setAddingTo] = React.useState<StageId>()
  const [openId, setOpenId] = React.useState<string>()
  const [notice, setNotice] = React.useState<Notice>()
  const [draggedId, setDraggedId] = React.useState<string>()
  const [drop, setDrop] = React.useState<Drop>()

  // A card that moves to another column is a new element there, so the focus
  // has to be put back on it once it is drawn.
  const [focus, setFocus] = React.useState<{ id: string }>()
  const board = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    if (!focus) return
    const target = document.getElementById(focus.id)
    target?.focus()
    // On a phone the card may now be in a stage that is not on show.
    if (document.activeElement !== target) board.current?.focus()
  }, [focus])

  const shown = repairs.filter((repair) => matches(repair, filters))
  const filtered = filters.query.trim() !== '' || filters.mechanic !== 'all' || filters.due !== 'any'
  const empty = view === 'ready' && repairs.length === 0 && addingTo === undefined
  const opened = repairs.find((repair) => repair.id === openId)
  const totals = Object.fromEntries(STAGES.map(({ id }) => [id, inStage(repairs, id).length])) as Record<StageId, number>

  function move(id: string, to: StageId, above?: string) {
    const next = placed(repairs, id, to, above)
    const order = (list: Repair[]) => inStage(list, to).map((repair) => repair.id).join()
    if (order(next) === order(repairs)) return
    const stage = STAGES.find((candidate) => candidate.id === to)!
    const total = inStage(next, to).length
    const over = stage.limit !== undefined && total > stage.limit
    const text =
      total === totals[to]
        ? `New order in ${stage.title}`
        : `Moved to ${stage.title}${over ? `: ${total} of ${stage.limit}, over the limit` : ''}`
    setRepairs(next)
    setNotice((last) => ({ text, before: repairs, nth: (last?.nth ?? 0) + 1 }))
  }

  /** Moves with the menu or the keys. The card lands on top, where it is seen. */
  function moveAndFocus(id: string, to: StageId, above: string | undefined = inStage(shown, to)[0]?.id) {
    move(id, to, above)
    setFocus({ id: titleId(id) })
  }

  /** One step up or down among the cards on show. */
  function shift(repair: Repair, by: -1 | 1) {
    const cards = inStage(shown, repair.stage)
    const index = cards.indexOf(repair)
    if (!cards[index + by]) return
    const above = by === -1 ? cards[index - 1] : cards[index + 2]
    move(repair.id, repair.stage, above?.id)
    setFocus({ id: titleId(repair.id) })
  }

  function update(id: string, change: Partial<Repair>) {
    setRepairs(repairs.map((repair) => (repair.id === id ? { ...repair, ...change } : repair)))
    // Undo would take this change back as well.
    setNotice(undefined)
  }

  function startAdding(stage: StageId) {
    setAddingTo(stage)
    setPhoneStage(stage)
    setFocus({ id: NEW_TITLE_ID })
  }

  function add(stage: StageId, title: string) {
    setRepairs([...repairs, { id: String(repairs.length + 1), stage, title }])
    // A filter could hide what was just added.
    setFilters(NO_FILTERS)
    setNotice(undefined)
    setFocus({ id: NEW_TITLE_ID })
  }

  function stopAdding(stage: StageId) {
    setAddingTo(undefined)
    setFocus({ id: addId(stage) })
  }

  function closeSheet() {
    if (openId) setFocus({ id: titleId(openId) })
    setOpenId(undefined)
  }

  return (
    <main className="flex h-dvh flex-col bg-background text-foreground">
      <div className="space-y-4 px-4 pt-4 md:px-6 md:pt-6">
        <PageHeader
          title="Repairs"
          actions={view === 'ready' && !empty ? <Button onClick={() => startAdding('waiting')}>New repair</Button> : undefined}
        />
        {!empty && (
          <FilterRow
            filters={filters}
            disabled={view !== 'ready'}
            result={filtered ? `${shown.length} of ${repairs.length} repairs` : undefined}
            onChange={setFilters}
          />
        )}
        {view === 'ready' && !empty && (
          <SegmentedControl
            aria-label="Stage"
            value={phoneStage}
            onValueChange={(stage) => setPhoneStage(stage as StageId)}
            className="w-full md:hidden"
          >
            {STAGES.map(({ id, title }) => (
              <SegmentedControlItem key={id} value={id}>
                {title} <span className="tabular-nums text-muted-foreground">{inStage(shown, id).length}</span>
              </SegmentedControlItem>
            ))}
          </SegmentedControl>
        )}
      </div>

      {view === 'loading' && <LoadingBoard />}

      {view === 'error' && (
        <Centered>
          <EmptyState
            role="alert"
            tone="danger"
            icon={<AlertIcon />}
            title="The board did not load"
            description="Your repairs are safe. Check the connection and try again."
            actions={<Button onClick={() => setView('ready')}>Try again</Button>}
          />
        </Centered>
      )}

      {empty && (
        <Centered>
          <EmptyState
            icon={<BoardIcon />}
            title="No repairs yet"
            description="Each repair is a card. It moves from Waiting to Ready, so everybody sees what comes next."
            actions={<Button onClick={() => startAdding('waiting')}>New repair</Button>}
          />
        </Centered>
      )}

      {view === 'ready' && filtered && shown.length === 0 && (
        <Centered>
          <EmptyState
            icon={<SearchIcon />}
            title="No repairs match"
            description={`${repairs.length} repairs are hidden by the search and the filters.`}
            actions={
              <Button variant="outline" onClick={() => setFilters(NO_FILTERS)}>
                Clear filters
              </Button>
            }
          />
        </Centered>
      )}

      {view === 'ready' && !empty && (shown.length > 0 || !filtered) && (
        <div ref={board} role="group" aria-label="Repairs by stage" tabIndex={-1} className={BOARD}>
          {STAGES.map((stage) => {
            const cards = inStage(shown, stage.id)
            const dropHere = draggedId !== undefined && drop?.stage === stage.id ? drop : undefined
            return (
              <KanbanColumn
                key={stage.id}
                role="group"
                headingLevel={2}
                aria-label={stage.title}
                def={{
                  id: stage.id,
                  title: stage.title,
                  note: stageNote(stage, totals[stage.id]),
                  accent: stageAccent(stage, totals[stage.id]),
                }}
                count={cards.length}
                // The last child holds the cards. Without a least height it
                // shrinks, and the list in it scrolls under the title.
                className={cn(COLUMN, '[&>:last-child]:min-h-0', stage.id !== phoneStage && 'max-md:hidden')}
                onDragOver={(event) => {
                  if (draggedId === undefined) return
                  event.preventDefault()
                  const above = cardUnder(event, draggedId)
                  if (drop?.stage !== stage.id || drop.above !== above) setDrop({ stage: stage.id, above })
                }}
                onDragLeave={(event) => {
                  if (!event.currentTarget.contains(event.relatedTarget as Node | null)) setDrop(undefined)
                }}
                onDrop={(event) => {
                  if (draggedId === undefined) return
                  event.preventDefault()
                  move(draggedId, stage.id, cardUnder(event, draggedId))
                  setDraggedId(undefined)
                  setDrop(undefined)
                }}
              >
                {cards.length > 0 ? (
                  // The room around the list keeps focus rings and the drop line inside it.
                  <ul className="-m-1.5 flex min-h-0 flex-col gap-2 overflow-y-auto p-1.5">
                    {cards.map((repair, index) => (
                      <li
                        key={repair.id}
                        data-card={repair.id}
                        className={cn(
                          'relative',
                          dropHere?.above === repair.id &&
                            'before:absolute before:inset-x-0 before:-top-[5px] before:h-0.5 before:bg-primary',
                          dropHere && !dropHere.above && index === cards.length - 1 &&
                            'after:absolute after:inset-x-0 after:-bottom-[5px] after:h-0.5 after:bg-primary',
                        )}
                      >
                        <RepairCard
                          repair={repair}
                          totals={totals}
                          first={index === 0}
                          last={index === cards.length - 1}
                          dragged={repair.id === draggedId}
                          onOpen={() => setOpenId(repair.id)}
                          onMove={(to) => moveAndFocus(repair.id, to)}
                          onShift={(by) => shift(repair, by)}
                          onDragStart={() => setDraggedId(repair.id)}
                          onDragEnd={() => {
                            setDraggedId(undefined)
                            setDrop(undefined)
                          }}
                        />
                      </li>
                    ))}
                  </ul>
                ) : (
                  <p
                    className={cn(
                      'rounded-md border border-dashed px-3 py-6 text-center text-sm text-muted-foreground',
                      dropHere ? 'border-primary' : 'border-border',
                    )}
                  >
                    {totals[stage.id] > 0 ? 'No match in this stage.' : stage.empty}
                  </p>
                )}
                {addingTo === stage.id ? (
                  <AddRepair onAdd={(title) => add(stage.id, title)} onCancel={() => stopAdding(stage.id)} />
                ) : (
                  <Button
                    id={addId(stage.id)}
                    variant="ghost"
                    size="sm"
                    touchTarget
                    className="shrink-0 !justify-start [--rfr-button-ghost-fg:hsl(var(--muted-foreground))]"
                    onClick={() => startAdding(stage.id)}
                  >
                    <PlusIcon /> Add repair
                  </Button>
                )}
              </KanbanColumn>
            )
          })}
        </div>
      )}

      <Sheet open={opened !== undefined} onOpenChange={(open) => !open && closeSheet()}>
        {opened && (
          <RepairSheet
            key={opened.id}
            repair={opened}
            totals={totals}
            onStage={(to) => move(opened.id, to, inStage(repairs, to)[0]?.id)}
            onChange={(change) => update(opened.id, change)}
            onClose={closeSheet}
          />
        )}
      </Sheet>

      <Snackbar
        key={notice?.nth}
        open={notice !== undefined}
        message={notice?.text}
        actionLabel="Undo"
        onAction={() => notice && setRepairs(notice.before)}
        onClose={() => setNotice(undefined)}
      />
    </main>
  )
}

/** The card a dragged one would push down: the first whose middle is below the pointer. */
function cardUnder(event: React.DragEvent<HTMLElement>, draggedId: string): string | undefined {
  const cards = Array.from(event.currentTarget.querySelectorAll<HTMLElement>('[data-card]'))
  return cards.find((card) => {
    const { top, height } = card.getBoundingClientRect()
    return card.dataset.card !== draggedId && event.clientY < top + height / 2
  })?.dataset.card
}

// ---------------------------------------------------------------------------
// Parts
// ---------------------------------------------------------------------------

function FilterRow({
  filters,
  disabled,
  result,
  onChange,
}: {
  filters: Filters
  disabled: boolean
  /** How many match. Left out while nothing is filtered. */
  result?: string
  onChange: (filters: Filters) => void
}) {
  return (
    <div role="search" className="grid grid-cols-2 items-center gap-2 md:flex">
      <div className="col-span-2 md:w-72">
        <Input
          type="search"
          aria-label="Search repairs"
          placeholder="Search work, bike or customer"
          leadingIcon={<SearchIcon />}
          disabled={disabled}
          value={filters.query}
          onChange={(event) => onChange({ ...filters, query: event.target.value })}
        />
      </div>
      <NativeSelect
        aria-label="Mechanic"
        containerClassName="md:w-44"
        disabled={disabled}
        value={filters.mechanic}
        onChange={(event) => onChange({ ...filters, mechanic: event.target.value as Filters['mechanic'] })}
      >
        <option value="all">All mechanics</option>
        {MECHANIC_IDS.map((id) => (
          <option key={id} value={id}>
            {MECHANICS[id].name}
          </option>
        ))}
        <option value="nobody">Nobody yet</option>
      </NativeSelect>
      <NativeSelect
        aria-label="Promised for"
        containerClassName="md:w-36"
        disabled={disabled}
        value={filters.due}
        onChange={(event) => onChange({ ...filters, due: event.target.value as Filters['due'] })}
      >
        <option value="any">Any day</option>
        <option value="late">Late</option>
        <option value="today">Due today</option>
      </NativeSelect>
      <p role="status" className={cn('text-sm text-muted-foreground', !result && 'sr-only')}>
        {result}
      </p>
      {result && (
        <Button variant="ghost" size="sm" className="justify-self-end" onClick={() => onChange(NO_FILTERS)}>
          Clear filters
        </Button>
      )}
    </div>
  )
}

/** What an arrow key does together with Shift. */
const STEPS: Record<string, { along: 'board' | 'column'; by: -1 | 1 } | undefined> = {
  ArrowLeft: { along: 'board', by: -1 },
  ArrowRight: { along: 'board', by: 1 },
  ArrowUp: { along: 'column', by: -1 },
  ArrowDown: { along: 'column', by: 1 },
}
const MOVE_KEYS = Object.keys(STEPS)
  .map((key) => `Shift+${key}`)
  .join(' ')

function RepairCard({
  repair,
  totals,
  first,
  last,
  dragged,
  onOpen,
  onMove,
  onShift,
  onDragStart,
  onDragEnd,
}: {
  repair: Repair
  totals: Record<StageId, number>
  first: boolean
  last: boolean
  dragged: boolean
  onOpen: () => void
  onMove: (to: StageId) => void
  onShift: (by: -1 | 1) => void
  onDragStart: () => void
  onDragEnd: () => void
}) {
  const mechanic = repair.mechanic && MECHANICS[repair.mechanic]

  return (
    <KanbanCard
      clickable
      role="group"
      aria-label={repair.title}
      draggable
      className={cn('space-y-2', dragged && 'opacity-50')}
      onDragStart={(event) => {
        event.dataTransfer.effectAllowed = 'move'
        // Some browsers start no drag that carries nothing.
        event.dataTransfer.setData('text/plain', repair.title)
        onDragStart()
      }}
      onDragEnd={onDragEnd}
      onClick={(event) => {
        const target = event.target as HTMLElement
        // The open menu is drawn outside the card, and its clicks still arrive here.
        if (event.currentTarget.contains(target) && !target.closest('[data-menu]')) onOpen()
      }}
      onKeyDown={(event) => {
        if (!event.shiftKey || !event.currentTarget.contains(event.target as Node)) return
        const step = STEPS[event.key]
        if (!step) return
        event.preventDefault()
        if (step.along === 'column') return onShift(step.by)
        const beside = STAGES[STAGES.findIndex(({ id }) => id === repair.stage) + step.by]
        if (beside) onMove(beside.id)
      }}
    >
      <div className="flex items-start gap-1">
        {/* The pointer goes through the button to the card, as a browser may
            refuse to start a drag on a button. The card opens on a click too. */}
        <button
          id={titleId(repair.id)}
          type="button"
          aria-keyshortcuts={MOVE_KEYS}
          className="pointer-events-none min-w-0 flex-1 rounded-sm text-start font-medium focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
        >
          {repair.title}
        </button>
        <div data-menu className="-me-1 -mt-1 shrink-0">
          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <IconButton icon={<DotsIcon />} label={`Move ${repair.title}`} variant="ghost" size="xs" minTapTarget={44} showTooltip={false} />
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              <DropdownMenuLabel>Move to</DropdownMenuLabel>
              {STAGES.map((stage) => (
                <DropdownMenuItem key={stage.id} disabled={stage.id === repair.stage} onSelect={() => onMove(stage.id)}>
                  {stage.id === repair.stage ? `${stage.title} (now)` : stageOption(stage, totals[stage.id])}
                </DropdownMenuItem>
              ))}
              <DropdownMenuSeparator />
              <DropdownMenuItem disabled={first} onSelect={() => onShift(-1)}>
                Move up
              </DropdownMenuItem>
              <DropdownMenuItem disabled={last} onSelect={() => onShift(1)}>
                Move down
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </div>
      </div>
      {(repair.bike || repair.customer) && (
        <p className="text-xs text-muted-foreground">{[repair.bike, repair.customer].filter(Boolean).join(', ')}</p>
      )}
      {repair.blocked && (
        <StatusBadge label={repair.blocked} dotColor="warning" className="self-start" />
      )}
      <div className="flex min-h-6 items-center gap-3 text-xs text-muted-foreground">
        <span className={cn(isLate(repair) && 'font-medium text-destructive-text')}>{dueLabel(repair)}</span>
        {repair.minutes && repair.stage !== 'ready' && <span>{timeLabel(repair.minutes)}</span>}
        {mechanic && (
          <Avatar size="xs" aria-label={mechanic.name} title={mechanic.name} className="ms-auto">
            <AvatarFallback>{mechanic.initials}</AvatarFallback>
          </Avatar>
        )}
      </div>
    </KanbanCard>
  )
}

/** Asks for the one thing a card cannot do without. The rest is filled in on the opened card. */
function AddRepair({ onAdd, onCancel }: { onAdd: (title: string) => void; onCancel: () => void }) {
  const [title, setTitle] = React.useState('')
  const [missing, setMissing] = React.useState(false)

  return (
    <form
      className="shrink-0 space-y-2"
      onSubmit={(event) => {
        event.preventDefault()
        const words = title.trim()
        setMissing(!words)
        if (!words) return
        onAdd(words)
        setTitle('')
      }}
      onKeyDown={(event) => {
        if (event.key === 'Escape') onCancel()
      }}
    >
      <Field label="What needs doing?">
        <Input
          id={NEW_TITLE_ID}
          autoComplete="off"
          aria-invalid={missing || undefined}
          value={title}
          onChange={(event) => setTitle(event.target.value)}
        />
      </Field>
      {missing && (
        <p role="alert" className="text-xs text-destructive-text">
          Write what needs doing, such as “New brake pads”.
        </p>
      )}
      <div className="flex gap-2">
        <Button type="submit" variant="secondary" size="sm" touchTarget>
          Add
        </Button>
        <Button variant="ghost" size="sm" touchTarget onClick={onCancel}>
          Cancel
        </Button>
      </div>
    </form>
  )
}

function RepairSheet({
  repair,
  totals,
  onStage,
  onChange,
  onClose,
}: {
  repair: Repair
  totals: Record<StageId, number>
  onStage: (to: StageId) => void
  onChange: (change: Partial<Repair>) => void
  onClose: () => void
}) {
  return (
    <SheetContent className="flex flex-col gap-4 overflow-y-auto">
      <SheetHeader>
        <SheetTitle>{repair.title}</SheetTitle>
        <SheetDescription>{repair.blocked ?? 'Changes are saved as you make them.'}</SheetDescription>
      </SheetHeader>
      <div className="grid grid-cols-2 gap-4">
        <Field label="Stage">
          <NativeSelect value={repair.stage} onChange={(event) => onStage(event.target.value as StageId)}>
            {STAGES.map((stage) => (
              <option key={stage.id} value={stage.id}>
                {stage.id === repair.stage ? stage.title : stageOption(stage, totals[stage.id])}
              </option>
            ))}
          </NativeSelect>
        </Field>
        <Field label="Mechanic">
          <NativeSelect
            value={repair.mechanic ?? ''}
            onChange={(event) => onChange({ mechanic: (event.target.value || undefined) as MechanicId | undefined })}
          >
            <option value="">Nobody yet</option>
            {MECHANIC_IDS.map((id) => (
              <option key={id} value={id}>
                {MECHANICS[id].name}
              </option>
            ))}
          </NativeSelect>
        </Field>
        <Field label="Promised for">
          <Input type="date" value={repair.due ?? ''} onChange={(event) => onChange({ due: event.target.value || undefined })} />
        </Field>
        <Field label="Work">
          <NativeSelect
            value={repair.minutes ?? ''}
            onChange={(event) => onChange({ minutes: Number(event.target.value) || undefined })}
          >
            <option value="">Not estimated</option>
            {MINUTES.map((minutes) => (
              <option key={minutes} value={minutes}>
                {timeLabel(minutes)}
              </option>
            ))}
          </NativeSelect>
        </Field>
      </div>
      <Field label="Bike">
        <Input value={repair.bike ?? ''} onChange={(event) => onChange({ bike: event.target.value })} />
      </Field>
      <Field label="Customer">
        <Input value={repair.customer ?? ''} onChange={(event) => onChange({ customer: event.target.value })} />
      </Field>
      <Field label="Notes">
        <Textarea rows={4} value={repair.notes ?? ''} onChange={(event) => onChange({ notes: event.target.value })} />
      </Field>
      <SheetFooter>
        <Button variant="outline" onClick={onClose}>
          Close
        </Button>
      </SheetFooter>
    </SheetContent>
  )
}

const SKELETON_CARDS = [3, 3, 1, 2]

/** The columns stand where they will stand, so nothing jumps when the cards arrive. */
function LoadingBoard() {
  return (
    <div role="status" className={BOARD}>
      <span className="sr-only">Loading repairs</span>
      {STAGES.map((stage, index) => (
        <div key={stage.id} className={cn(kanbanColumnVariants(), COLUMN, 'gap-2', index > 0 && 'max-md:hidden')}>
          <Skeleton shape="text" width="45%" />
          <Skeleton shape="rectangular" height={28} className="mb-1 mt-2" />
          {Array.from({ length: SKELETON_CARDS[index] }, (_, card) => (
            <Skeleton key={card} shape="rectangular" height={104} />
          ))}
        </div>
      ))}
    </div>
  )
}

function Centered({ children }: { children: React.ReactNode }) {
  return <div className="flex flex-1 items-center justify-center p-4">{children}</div>
}

// ---------------------------------------------------------------------------
// Icons
// ---------------------------------------------------------------------------

function Icon({ children }: { children: React.ReactNode }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className="size-4"
    >
      {children}
    </svg>
  )
}

const SearchIcon = () => (
  <Icon>
    <circle cx="11" cy="11" r="7" />
    <path d="m20 20-4-4" />
  </Icon>
)

const PlusIcon = () => (
  <Icon>
    <path d="M12 5v14M5 12h14" />
  </Icon>
)

const DotsIcon = () => (
  <Icon>
    <path d="M5 12h.01M12 12h.01M19 12h.01" />
  </Icon>
)

const BoardIcon = () => (
  <Icon>
    <path d="M5 4v14M12 4v8M19 4v11" />
  </Icon>
)

const AlertIcon = () => (
  <Icon>
    <path d="M12 8v5M12 16.5h.01" />
    <circle cx="12" cy="12" r="9" />
  </Icon>
)
