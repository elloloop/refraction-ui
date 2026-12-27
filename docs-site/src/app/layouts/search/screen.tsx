'use client'

import * as React from 'react'
import {
  Avatar,
  AvatarFallback,
  Badge,
  Button,
  Checkbox,
  EmptyState,
  HighlightText,
  IconButton,
  Input,
  InputGroup,
  InputGroupText,
  Keycap,
  ListItem,
  ListItemAction,
  ListItemGroup,
  NativeSelect,
  RadioGroup,
  RadioItem,
  SegmentedControl,
  SegmentedControlItem,
  Sheet,
  SheetClose,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
  Skeleton,
  buttonVariants,
  cn,
  splitHighlightQuery,
} from '@refraction-ui/react'

/* ---------------------------------------------------------------- data ---- */

type Kind = 'project' | 'document' | 'message' | 'person'

interface Item {
  id: string
  kind: Kind
  title: string
  /** The words around the match, cut by the search service so that the match comes early. */
  excerpt: string
  /** Where the excerpt is from, when the row does not show that part of the object anyway. */
  source?: string
  /** What it belongs to. */
  place?: string
  /** Who wrote or leads it. People have nobody here, and no date. */
  by?: string
  /** Days since it last changed. */
  days?: number
  archived?: boolean
}

const KINDS: { value: Kind; many: string; one: string }[] = [
  { value: 'project', many: 'Projects', one: 'Project' },
  { value: 'document', many: 'Documents', one: 'Document' },
  { value: 'message', many: 'Messages', one: 'Message' },
  { value: 'person', many: 'People', one: 'Person' },
]

const PEOPLE = ['Ada Ferreira', 'Mina Okafor', 'Ruben Castell', 'Tomas Lindqvist']

const ITEMS: Item[] = [
  { id: 'harbour-street-library', kind: 'project', title: 'Harbour Street library', excerpt: 'New public library with a reading room on the water side. Planning decision expected in January.', by: 'Mina Okafor', days: 0 },
  { id: 'north-quay-ferry-terminal', kind: 'project', title: 'North quay ferry terminal', excerpt: 'Waiting hall and ticket office at the harbour’s north quay, built while the ferries keep running.', by: 'Tomas Lindqvist', days: 9 },
  { id: 'orchard-lane-housing', kind: 'project', title: 'Orchard Lane housing', excerpt: 'Twenty-four homes around a shared garden. On site since September.', by: 'Ada Ferreira', days: 2 },
  { id: 'site-survey', kind: 'document', title: 'Harbour Street site survey', excerpt: 'Levels, trees and drains, with the flood line from last winter marked on sheet 3.', place: 'Harbour Street library', by: 'Ruben Castell', days: 3 },
  { id: 'cost-plan', kind: 'document', title: 'Stage 2 cost plan', excerpt: 'Repairs to the harbour wall went from £36,000 to £48,000 after the second survey.', place: 'Harbour Street library', by: 'Ada Ferreira', days: 1 },
  { id: 'planning-statement', kind: 'document', title: 'Planning statement, draft 4', excerpt: 'The reading room faces the harbour, so the south windows need shading from May to August.', place: 'Harbour Street library', by: 'Mina Okafor', days: 6 },
  { id: 'wind-study', kind: 'document', title: 'Wind and spray study', excerpt: 'Spray from the outer harbour reaches the entrance on about 40 days a year.', place: 'North quay ferry terminal', by: 'Tomas Lindqvist', days: 40 },
  { id: 'meeting-notes', kind: 'document', title: 'Meeting notes, 14 November', excerpt: 'The harbour master wants the crane moved before the first ferry on Monday.', source: 'Comment', place: 'North quay ferry terminal', by: 'Ada Ferreira', days: 24 },
  { id: 'lighting-study', kind: 'document', title: 'Reading room lighting study', excerpt: 'Three options for the ceiling, measured at desk height at four in the afternoon.', place: 'Harbour Street library', by: 'Tomas Lindqvist', days: 12 },
  { id: 'fee-proposal', kind: 'document', title: 'Harbour Street fee proposal', excerpt: 'Fees for stages 1 to 4, agreed with the client and closed.', place: 'Harbour Street library', by: 'Mina Okafor', days: 400, archived: true },
  { id: 'message-ruben', kind: 'message', title: 'Ruben Castell in Site team', excerpt: 'Deliveries go through the harbour gate this week, the street side is closed.', by: 'Ruben Castell', days: 0 },
  { id: 'message-ada', kind: 'message', title: 'Ada Ferreira to you', excerpt: 'Can you check the harbour wall figure before I send the cost plan out?', by: 'Ada Ferreira', days: 1 },
  { id: 'message-tomas', kind: 'message', title: 'Tomas Lindqvist in Ferry terminal', excerpt: 'The harbour office asked for one more drawing of the ramp.', by: 'Tomas Lindqvist', days: 5 },
  { id: 'message-mina', kind: 'message', title: 'Mina Okafor in Harbour Street library', excerpt: 'Draft 4 is ready to read. Comments by Thursday, please.', by: 'Mina Okafor', days: 12 },
  { id: 'message-orchard', kind: 'message', title: 'Ada Ferreira in Orchard Lane housing', excerpt: 'The bricks arrive on Tuesday morning, two pallets short.', by: 'Ada Ferreira', days: 2 },
  { id: 'mina-okafor', kind: 'person', title: 'Mina Okafor', excerpt: 'Project lead, Harbour Street library', place: 'Marram Studio' },
  { id: 'joana-brandt', kind: 'person', title: 'Joana Brandt', excerpt: 'Harbour master, North quay ferry terminal', place: 'Outside contact' },
  { id: 'ruben-castell', kind: 'person', title: 'Ruben Castell', excerpt: 'Site architect', place: 'Marram Studio' },
  { id: 'ada-ferreira', kind: 'person', title: 'Ada Ferreira', excerpt: 'Cost consultant', place: 'Marram Studio' },
  { id: 'tomas-lindqvist', kind: 'person', title: 'Tomas Lindqvist', excerpt: 'Architect', place: 'Marram Studio' },
]

const RECENTLY_OPENED = ['cost-plan', 'harbour-street-library', 'message-ruben']

/** A search service brings its own; this one knows three. */
const SPELLINGS: Record<string, string> = { harbor: 'harbour', libary: 'library', lightning: 'lighting' }

/* -------------------------------------------------------------- search ---- */

const PAGE = 10
const RECENT_MAX = 5

const SORTS = [
  { value: 'best', label: 'Best match' },
  { value: 'newest', label: 'Newest first' },
  { value: 'name', label: 'Name, A to Z' },
] as const
type Sort = (typeof SORTS)[number]['value']

const UPDATED = [
  { value: 'any', label: 'Any time' },
  { value: '7', label: 'Past week' },
  { value: '30', label: 'Past month' },
  { value: '365', label: 'Past year' },
]

interface Filters {
  updated: string
  people: string[]
  archived: boolean
}

const NO_FILTERS: Filters = { updated: 'any', people: [], archived: false }

const countFilters = (filters: Filters) =>
  (filters.updated === 'any' ? 0 : 1) + filters.people.length + (filters.archived ? 1 : 0)

/** Letter case and accents do not count, as in HighlightText. */
const fold = (text: string) => text.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

/** 0 when a term is missing; a match in the title counts three times one in the text. */
function score(item: Item, terms: string[]) {
  const title = fold(item.title)
  const text = fold(item.excerpt)
  let sum = 0
  for (const term of terms) {
    const points = (title.includes(term) ? 3 : 0) + (text.includes(term) ? 1 : 0)
    if (points === 0) return 0
    sum += points
  }
  return sum
}

function findItems(query: string) {
  const terms = splitHighlightQuery(query).map(fold)
  if (terms.length === 0) return []
  return ITEMS.map((item) => ({ item, score: score(item, terms) })).filter((found) => found.score > 0)
}

function passes(item: Item, filters: Filters) {
  if (item.archived && !filters.archived) return false
  if (filters.updated !== 'any' && (item.days === undefined || item.days > Number(filters.updated))) return false
  return filters.people.length === 0 || (item.by !== undefined && filters.people.includes(item.by))
}

function sortItems(found: { item: Item; score: number }[], sort: Sort) {
  const age = (item: Item) => item.days ?? Number.MAX_SAFE_INTEGER
  return [...found]
    .sort((a, b) => {
      if (sort === 'name') return a.item.title.localeCompare(b.item.title)
      if (sort === 'best' && a.score !== b.score) return b.score - a.score
      return age(a.item) - age(b.item)
    })
    .map(({ item }) => item)
}

/** Other searches that do find something: the words spelled right, then each word alone. */
function suggestionsFor(query: string) {
  const terms = splitHighlightQuery(query).map(fold)
  const spelled = terms.map((term) => SPELLINGS[term] ?? term)
  return [...new Set([spelled.join(' '), ...spelled])]
    .filter((suggestion) => suggestion !== terms.join(' '))
    .map((suggestion) => ({
      query: suggestion,
      count: findItems(suggestion).filter(({ item }) => passes(item, NO_FILTERS)).length,
    }))
    .filter((suggestion) => suggestion.count > 0)
    .slice(0, 3)
}

function ago(days: number) {
  if (days === 0) return 'Today'
  if (days === 1) return 'Yesterday'
  if (days < 14) return `${days} days ago`
  if (days < 60) return `${Math.floor(days / 7)} weeks ago`
  if (days < 365) return `${Math.floor(days / 30)} months ago`
  return 'Over a year ago'
}

const plural = (count: number) => `${count} ${count === 1 ? 'result' : 'results'}`

/* --------------------------------------------------------------- icons ---- */

function Icon({ children, className = 'size-4' }: { children: React.ReactNode; className?: string }) {
  return (
    <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.75} strokeLinecap="round" strokeLinejoin="round" className={cn('shrink-0', className)}>
      {children}
    </svg>
  )
}

const SearchIcon = ({ className }: { className?: string }) => (
  <Icon className={className}><circle cx="11" cy="11" r="7" /><path d="m20 20-3.9-3.9" /></Icon>
)
const CloseIcon = () => <Icon><path d="M6 6l12 12M18 6 6 18" /></Icon>
const ClockIcon = () => <Icon><circle cx="12" cy="12" r="8.5" /><path d="M12 7.5V12l3 2" /></Icon>
const FilterIcon = () => <Icon><path d="M4 7h16M7 12h10M10 17h4" /></Icon>
const WarningIcon = () => <Icon className="size-6"><path d="M12 4 3 19.5h18L12 4Z" /><path d="M12 10.5v4M12 17h.01" /></Icon>

const KIND_ICONS: Record<Exclude<Kind, 'person'>, React.ReactNode> = {
  project: <path d="M3.5 7.5v10a2 2 0 0 0 2 2h13a2 2 0 0 0 2-2V9.5a2 2 0 0 0-2-2H12l-2-3H5.5a2 2 0 0 0-2 2v1Z" />,
  document: <><path d="M6 3.5h8l4.5 4.5v12.5H6z" /><path d="M13.5 3.5V8.5h5M9 12.5h6M9 16h6" /></>,
  message: <path d="M4 5.5h16v11h-8.5L7 20v-3.5H4z" />,
}

/* -------------------------------------------------------------- screen ---- */

export type SearchLayoutState = 'ready' | 'loading' | 'empty' | 'error'

export interface SearchLayoutProps {
  /** `empty` is the screen before anybody has typed. */
  state?: SearchLayoutState
}

/** Results across projects, documents, messages and people, in one ranked list. */
export default function SearchLayout({ state = 'ready' }: SearchLayoutProps) {
  return <SearchScreen key={state} state={state} />
}

// In an app the query, the kind, the filters and the sort live in the address, so that a
// search can be shared and Back returns to it. Give the field `autoFocus` when the page
// opens without a query. Ask the server 200 ms after the last key, and keep the old
// results on the screen until the new ones are there.
function SearchScreen({ state }: { state: SearchLayoutState }) {
  const [query, setQuery] = React.useState(state === 'empty' ? '' : 'harbour')
  const [kind, setKind] = React.useState<Kind | 'all'>('all')
  const [filters, setFilters] = React.useState(NO_FILTERS)
  const [sort, setSort] = React.useState<Sort>('best')
  const [limit, setLimit] = React.useState(PAGE)
  const [recent, setRecent] = React.useState(['harbour', 'cost plan', 'lighting', 'mina okafor'])
  const [failed, setFailed] = React.useState(state === 'error')
  const loading = state === 'loading'

  const fieldRef = React.useRef<HTMLInputElement>(null)
  const headingRef = React.useRef<HTMLHeadingElement>(null)
  const listRef = React.useRef<HTMLOListElement>(null)
  /** The row that gets the focus once it is there, after "Show more". */
  const nextRow = React.useRef<number | null>(null)

  const words = query.trim()
  const terms = React.useMemo(() => splitHighlightQuery(words), [words])
  const view = words === '' ? 'before' : loading ? 'loading' : failed ? 'error' : 'results'

  const found = React.useMemo(() => findItems(words), [words])
  // Archived things are left out until somebody asks for them, so they are not in the total.
  const total = found.filter(({ item }) => !item.archived || filters.archived).length
  const refined = found.filter(({ item }) => passes(item, filters))
  const shown = sortItems(refined.filter(({ item }) => kind === 'all' || item.kind === kind), sort)
  const countOf = (value: Kind) => refined.filter(({ item }) => item.kind === value).length

  // "/" goes to the field from anywhere on the page but another field.
  React.useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key !== '/' || event.defaultPrevented || event.metaKey || event.ctrlKey || event.altKey) return
      if (event.target instanceof HTMLElement && event.target.closest('input, textarea, select, [contenteditable], [role=dialog]')) return
      event.preventDefault()
      fieldRef.current?.focus()
      fieldRef.current?.select()
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [])

  React.useEffect(() => {
    if (nextRow.current === null) return
    listRef.current?.querySelectorAll<HTMLElement>('[data-result]')[nextRow.current]?.focus()
    nextRow.current = null
  }, [limit])

  const changeQuery = (next: string) => {
    setQuery(next)
    setLimit(PAGE)
  }
  const refine = (next: Partial<Filters>) => {
    setFilters((now) => ({ ...now, ...next }))
    setLimit(PAGE)
  }
  const remember = (search: string) => {
    if (search === '') return
    setRecent((now) => [search, ...now.filter((other) => fold(other) !== fold(search))].slice(0, RECENT_MAX))
  }
  /** Runs a search that was offered. The button that was pressed goes away, so the focus moves on. */
  const run = (next: string) => {
    changeQuery(next)
    remember(next)
    headingRef.current?.focus()
  }

  // Up and Down walk from the field through the results and back.
  const onArrow = (event: React.KeyboardEvent) => {
    if (event.key !== 'ArrowDown' && event.key !== 'ArrowUp') return
    const stops = [fieldRef.current, ...(listRef.current?.querySelectorAll<HTMLElement>('[data-result]') ?? [])]
    const from = stops.indexOf(event.target as HTMLInputElement)
    const next = from === -1 ? undefined : stops[from + (event.key === 'ArrowDown' ? 1 : -1)]
    if (!next) return
    event.preventDefault()
    next.focus()
  }

  const status = {
    before: 'Projects, documents, messages and people in Marram Studio',
    loading: 'Searching…',
    error: '',
    results: shown.length === total ? plural(total) : `${shown.length} of ${plural(total)}`,
  }[view]

  const active = countFilters(filters)

  return (
    <div className="min-h-screen bg-background text-foreground" onKeyDown={onArrow}>
      <header className="sticky top-0 z-40 border-b border-border bg-background">
        <div className="mx-auto grid h-16 w-full max-w-6xl grid-cols-[minmax(0,1fr)] items-center gap-x-10 px-4 sm:grid-cols-[minmax(0,1fr)_auto] sm:gap-x-4 sm:px-6 lg:grid-cols-[14rem_minmax(0,1fr)_auto] lg:gap-x-10">
          <span className="hidden truncate text-sm font-semibold lg:block">Marram Studio</span>
          <form
            role="search"
            className="min-w-0 max-w-3xl"
            onSubmit={(event) => {
              event.preventDefault()
              remember(words)
              // Puts the keyboard of a phone away, so that the results are in view.
              if (view === 'results') headingRef.current?.focus()
            }}
          >
            <InputGroup>
              <InputGroupText><SearchIcon /></InputGroupText>
              <Input
                ref={fieldRef}
                type="search"
                size="lg"
                enterKeyHint="search"
                autoComplete="off"
                spellCheck={false}
                value={query}
                onChange={(event) => changeQuery(event.target.value)}
                aria-label="Search projects, documents, messages and people"
                placeholder="Search projects, documents, messages, people"
                className="flex-1 [&::-webkit-search-cancel-button]:hidden"
              />
              {query === '' ? (
                <InputGroupText aria-hidden="true"><span className="hidden lg:inline-flex"><Keycap legend="/" size="sm" /></span></InputGroupText>
              ) : (
                <IconButton
                  icon={<CloseIcon />}
                  label="Clear search"
                  size="sm"
                  minTapTarget={44}
                  variant="ghost"
                  showTooltip={false}
                  className="mr-1.5 self-center"
                  onClick={() => {
                    changeQuery('')
                    fieldRef.current?.focus()
                  }}
                />
              )}
            </InputGroup>
          </form>
          <Avatar size="sm" aria-label="Signed in as Mina Okafor" className="hidden sm:flex"><AvatarFallback>MO</AvatarFallback></Avatar>
        </div>
      </header>

      <main className="mx-auto grid w-full max-w-6xl gap-x-10 px-4 pb-16 pt-6 sm:px-6 lg:grid-cols-[14rem_minmax(0,1fr)] lg:pt-8">
        {view !== 'before' && (
          <aside aria-label="Filters" className="hidden lg:block">
            <div className="sticky top-24">
              <div className="mb-5 flex h-8 items-center justify-between">
                <h2 className="text-sm font-semibold">Filters</h2>
                {active > 0 && <Button variant="ghost" size="sm" onClick={() => refine(NO_FILTERS)}>Clear filters</Button>}
              </div>
              <Refinements filters={filters} onChange={refine} />
            </div>
          </aside>
        )}

        <div className="min-w-0 max-w-3xl lg:col-start-2">
          <h1 ref={headingRef} tabIndex={-1} className="break-words text-xl font-semibold tracking-tight outline-none">
            {view === 'before' ? 'Search' : <>Results for “{words}”</>}
          </h1>
          <p role="status" className="mt-1 min-h-5 text-sm leading-5 tabular-nums text-muted-foreground">{status}</p>

          {view === 'before' ? (
            <BeforeTyping
              recent={recent}
              onRun={run}
              onRemove={(gone) => {
                setRecent((now) => now.filter((other) => other !== gone))
                headingRef.current?.focus()
              }}
              onClear={() => {
                setRecent([])
                headingRef.current?.focus()
              }}
            />
          ) : (
            <>
              <div className="mt-5 flex flex-wrap items-center justify-between gap-3">
                <SegmentedControl
                  aria-label="Kind"
                  value={kind}
                  onValueChange={(next) => {
                    setKind(next as Kind | 'all')
                    setLimit(PAGE)
                  }}
                  className="max-lg:[--rfr-segmented-control-item-height:2.75rem]"
                >
                  <SegmentedControlItem value="all">
                    All {view === 'results' && <KindCount>{refined.length}</KindCount>}
                  </SegmentedControlItem>
                  {KINDS.map(({ value, many }) => (
                    <SegmentedControlItem key={value} value={value} disabled={view === 'results' && kind !== value && countOf(value) === 0}>
                      {many} {view === 'results' && <KindCount>{countOf(value)}</KindCount>}
                    </SegmentedControlItem>
                  ))}
                </SegmentedControl>

                <div className="flex w-full items-center justify-between gap-3 max-lg:[--input-height:2.75rem] lg:w-auto">
                  <FilterSheet active={active} count={shown.length} onClear={() => refine(NO_FILTERS)}>
                    <Refinements filters={filters} onChange={refine} touch />
                  </FilterSheet>
                  <NativeSelect
                    aria-label="Sort by"
                    value={sort}
                    disabled={view !== 'results' || shown.length < 2}
                    onChange={(event) => {
                      setSort(event.target.value as Sort)
                      setLimit(PAGE)
                    }}
                    containerClassName="w-40"
                  >
                    {SORTS.map(({ value, label }) => <option key={value} value={value}>{label}</option>)}
                  </NativeSelect>
                </div>
              </div>

              <section aria-label="Results" aria-busy={view === 'loading'} className="mt-4 [--rfr-highlight-text-bg:hsl(var(--warning)/0.28)] [--rfr-highlight-text-fg:hsl(var(--foreground))]">
                {view === 'loading' && <LoadingRows />}

                {view === 'error' && (
                  <EmptyState
                    role="alert"
                    icon={<WarningIcon />}
                    tone="danger"
                    title="Results could not be loaded"
                    description="Your words and filters are still here. Check your connection and try again."
                    actions={
                      <Button
                        variant="outline"
                        onClick={() => {
                          setFailed(false)
                          headingRef.current?.focus()
                        }}
                      >
                        Try again
                      </Button>
                    }
                  />
                )}

                {view === 'results' && shown.length === 0 && (
                  <NoResults
                    words={words}
                    hidden={total}
                    archived={found.length - total}
                    kind={active === 0 ? KINDS.find(({ value }) => value === kind)?.many : undefined}
                    onRun={run}
                    onWiden={(next) => {
                      setKind('all')
                      refine(next)
                      headingRef.current?.focus()
                    }}
                    onClear={() => {
                      changeQuery('')
                      fieldRef.current?.focus()
                    }}
                  />
                )}

                {view === 'results' && shown.length > 0 && (
                  <>
                    <ol ref={listRef} className="-mx-3">
                      {shown.slice(0, limit).map((item) => (
                        <ResultRow key={item.id} item={item} terms={terms} showKind={kind === 'all'} onOpen={() => remember(words)} />
                      ))}
                    </ol>
                    {shown.length > limit && (
                      <Button
                        variant="outline"
                        className="mt-4 w-full sm:w-auto"
                        onClick={() => {
                          nextRow.current = limit
                          setLimit(limit + PAGE)
                        }}
                      >
                        Show {Math.min(PAGE, shown.length - limit)} more
                      </Button>
                    )}
                  </>
                )}
              </section>
            </>
          )}
        </div>
      </main>
    </div>
  )
}

function KindCount({ children }: { children: React.ReactNode }) {
  return <span className="tabular-nums text-xs font-normal text-muted-foreground">{children}</span>
}

/* ------------------------------------------------------------- filters ---- */

interface RefinementsProps {
  filters: Filters
  onChange: (next: Partial<Filters>) => void
  /** Rows 44px high, for a finger. */
  touch?: boolean
}

function Refinements({ filters, onChange, touch = false }: RefinementsProps) {
  const id = React.useId()
  const row = touch ? 'py-3' : 'py-1.5'
  const legend = 'mb-1 text-sm font-medium'

  const check = (key: string, label: string, checked: boolean, onCheckedChange: (checked: boolean) => void) => (
    <label key={key} htmlFor={`${id}-${key}`} className={cn('flex cursor-pointer items-center gap-2 text-sm leading-5', row)}>
      <Checkbox id={`${id}-${key}`} checked={checked} onCheckedChange={(next) => onCheckedChange(next === true)} />
      {label}
    </label>
  )

  return (
    <div className={cn('flex flex-col', touch ? 'gap-4' : 'gap-6')}>
      <fieldset>
        <legend className={legend}>Updated</legend>
        <RadioGroup value={filters.updated} onValueChange={(updated) => onChange({ updated })} className="gap-0">
          {UPDATED.map(({ value, label }) => <RadioItem key={value} value={value} className={row}>{label}</RadioItem>)}
        </RadioGroup>
      </fieldset>
      <fieldset>
        <legend className={legend}>From</legend>
        {PEOPLE.map((name) =>
          check(name.replace(' ', '-'), name, filters.people.includes(name), (checked) =>
            onChange({ people: checked ? [...filters.people, name] : filters.people.filter((other) => other !== name) }),
          ),
        )}
      </fieldset>
      <fieldset>
        <legend className={legend}>Archive</legend>
        {check('archived', 'Include archived', filters.archived, (archived) => onChange({ archived }))}
      </fieldset>
    </div>
  )
}

/** The filters of a phone, from the bottom, and of a tablet, from the side. They work at once, so the button only says what is behind it. */
function FilterSheet({ active, count, onClear, children }: { active: number; count: number; onClear: () => void; children: React.ReactNode }) {
  const [open, setOpen] = React.useState(false)
  const [side, setSide] = React.useState<'bottom' | 'right'>('bottom')
  const onOpenChange = (next: boolean) => {
    if (next) setSide(window.innerWidth < 768 ? 'bottom' : 'right')
    setOpen(next)
  }
  return (
    <Sheet open={open} onOpenChange={onOpenChange} side={side}>
      <SheetTrigger className={cn(buttonVariants({ variant: 'outline' }), 'lg:hidden')}>
        <FilterIcon />
        Filters{' '}
        {active > 0 && <Badge size="sm" variant="secondary" asChild><span>{active} <span className="sr-only">on</span></span></Badge>}
      </SheetTrigger>
      <SheetContent>
        <SheetHeader>
          <SheetTitle>Filters</SheetTitle>
          <SheetDescription>The results change as you choose.</SheetDescription>
        </SheetHeader>
        {children}
        <SheetFooter>
          {active > 0 && <Button variant="ghost" size="lg" onClick={onClear}>Clear filters</Button>}
          <SheetClose className={buttonVariants({ size: 'lg' })}>{count === 0 ? 'Close' : `Show ${plural(count)}`}</SheetClose>
        </SheetFooter>
      </SheetContent>
    </Sheet>
  )
}

/* ------------------------------------------------------------- results ---- */

function KindMark({ item }: { item: Item }) {
  if (item.kind === 'person') {
    const initials = item.title.split(' ').map((name) => name[0]).join('')
    return <Avatar size="md" aria-hidden="true" className="shrink-0"><AvatarFallback>{initials}</AvatarFallback></Avatar>
  }
  return (
    <span aria-hidden="true" className="flex size-10 shrink-0 items-center justify-center rounded-md bg-muted text-muted-foreground">
      <Icon className="size-5">{KIND_ICONS[item.kind]}</Icon>
    </span>
  )
}

interface ResultRowProps {
  item: Item
  terms?: string[]
  /** Off while one kind is chosen, as every row is then the same. */
  showKind?: boolean
  onOpen?: () => void
}

/** A link, so that it opens in a new tab like any other. The whole row answers to a press. */
function ResultRow({ item, terms = [], showKind = true, onOpen }: ResultRowProps) {
  const facts = [
    showKind && KINDS.find(({ value }) => value === item.kind)?.one,
    item.place,
    // A message has its author in the title.
    item.kind !== 'message' && item.by,
    item.archived && 'Archived',
    item.days !== undefined && ago(item.days),
  ].filter(Boolean)

  return (
    <li className="relative flex gap-3 rounded-lg px-3 py-3 hover:bg-muted/60 has-[a:focus-visible]:[outline:2px_solid_hsl(var(--ring))]">
      <KindMark item={item} />
      <div className="min-w-0 flex-1">
        <h2 className="break-words text-base font-medium leading-6">
          <a href={`#/${item.kind}/${item.id}`} data-result="" onClick={onOpen} className="outline-none after:absolute after:inset-0 after:content-['']">
            <HighlightText text={item.title} query={terms} />
          </a>
        </h2>
        <p className="line-clamp-2 text-sm leading-5 text-muted-foreground">
          {item.source && <span className="font-medium text-foreground">{item.source}: </span>}
          <HighlightText text={item.excerpt} query={terms} />
        </p>
        <p className="mt-1 text-xs leading-4 text-muted-foreground">{facts.join(' · ')}</p>
      </div>
    </li>
  )
}

function LoadingRows() {
  return (
    <div aria-hidden="true">
      {['58%', '42%', '66%', '50%', '38%', '61%'].map((width) => (
        <div key={width} className="flex gap-3 py-3">
          <Skeleton shape="rounded" width={40} height={40} className="shrink-0" />
          <div className="flex-1 space-y-2 py-1">
            <Skeleton shape="text" width={width} />
            <Skeleton shape="text" width="92%" />
            <Skeleton shape="text" width="30%" />
          </div>
        </div>
      ))}
    </div>
  )
}

interface NoResultsProps {
  words: string
  /** How many match the words and are held back by the filters or the kind. */
  hidden: number
  /** How many more match in the archive. */
  archived: number
  /** The chosen kind, when it is all that holds them back. */
  kind?: string
  onRun: (query: string) => void
  /** Shows all kinds, with these filters. */
  onWiden: (filters: Filters) => void
  onClear: () => void
}

function NoResults({ words, hidden, archived, kind, onRun, onWiden, onClear }: NoResultsProps) {
  if (hidden > 0) {
    return (
      <EmptyState
        icon={<FilterIcon />}
        title={kind ? `No ${kind.toLowerCase()} match “${words}”` : 'Nothing matches with these filters'}
        description={`“${words}” has ${plural(hidden)} ${kind ? 'of other kinds' : 'without them'}.`}
        actions={<Button variant="outline" onClick={() => onWiden(NO_FILTERS)}>{kind ? 'Show all kinds' : 'Clear filters'}</Button>}
      />
    )
  }
  if (archived > 0) {
    return (
      <EmptyState
        icon={<SearchIcon className="size-6" />}
        title={`Only the archive matches “${words}”`}
        description={`${plural(archived)} ${archived === 1 ? 'is' : 'are'} archived and left out until you ask.`}
        actions={<Button variant="outline" onClick={() => onWiden({ ...NO_FILTERS, archived: true })}>Include archived</Button>}
      />
    )
  }
  const suggestions = suggestionsFor(words)
  return (
    <EmptyState
      icon={<SearchIcon className="size-6" />}
      title={`Nothing matches “${words}”`}
      description={
        suggestions.length > 0
          ? 'These searches do find something:'
          : 'Check the spelling, or use fewer words. Things you cannot open are not listed here.'
      }
      actions={
        suggestions.length > 0 ? (
          suggestions.map(({ query, count }) => (
            <Button key={query} variant="outline" onClick={() => onRun(query)}>
              {query} <span className="font-normal tabular-nums text-muted-foreground">{plural(count)}</span>
            </Button>
          ))
        ) : (
          <Button variant="outline" onClick={onClear}>Clear search</Button>
        )
      }
    />
  )
}

/* ------------------------------------------------------- before typing ---- */

interface BeforeTypingProps {
  recent: string[]
  onRun: (query: string) => void
  onRemove: (query: string) => void
  onClear: () => void
}

function BeforeTyping({ recent, onRun, onRemove, onClear }: BeforeTypingProps) {
  return (
    <div className="mt-8 flex flex-col gap-8">
      <section aria-labelledby="recent-searches">
        <div className="mb-1 flex h-8 items-center justify-between">
          <h2 id="recent-searches" className="text-sm font-semibold">Recent searches</h2>
          {recent.length > 0 && <Button variant="ghost" size="sm" onClick={onClear}>Clear all</Button>}
        </div>
        {recent.length === 0 ? (
          <p className="text-sm text-muted-foreground">Searches you run show up here.</p>
        ) : (
          <ListItemGroup context="navigation" aria-labelledby="recent-searches" className="-mx-3">
            {recent.map((query) => (
              <ListItem
                key={query}
                density="compact"
                leading={<span className="text-muted-foreground"><ClockIcon /></span>}
                title={query}
                onTap={() => onRun(query)}
                action={<ListItemAction aria-label={`Remove “${query}” from recent searches`} onClick={() => onRemove(query)}><CloseIcon /></ListItemAction>}
              />
            ))}
          </ListItemGroup>
        )}
      </section>

      <section aria-labelledby="recently-opened">
        <h2 id="recently-opened" className="mb-1 flex h-8 items-center text-sm font-semibold">Recently opened</h2>
        <ol className="-mx-3">
          {RECENTLY_OPENED.map((id) => ITEMS.find((item) => item.id === id)).map((item) => item && <ResultRow key={item.id} item={item} />)}
        </ol>
      </section>
    </div>
  )
}
