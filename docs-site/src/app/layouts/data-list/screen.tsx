'use client'

import * as React from 'react'
import {
  Button,
  Checkbox,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
  EmptyState,
  Field,
  HighlightText,
  IconButton,
  Input,
  NativeSelect,
  PageHeader,
  Pagination,
  SearchBar,
  Sheet,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
  Skeleton,
  Snackbar,
  StatusBadge,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  buttonVariants,
  cn,
} from '@refraction-ui/react'

/* ---------------------------------------------------------------- */
/*  Sample data                                                      */
/* ---------------------------------------------------------------- */

/** Every status, in the order an order goes through them, with the colour of its dot. */
const STATUS_DOT = {
  Draft: 'neutral',
  'Awaiting approval': 'warning',
  Ordered: 'info',
  Late: 'destructive',
  Received: 'success',
  Cancelled: 'muted',
} as const

type Status = keyof typeof STATUS_DOT

interface Order {
  id: string
  item: string
  supplier: string
  status: Status
  due: string
  total: number
}

const ORDERS: Order[] = [
  { id: 'PO-1048', item: 'Meeting room chairs, 24', supplier: 'Tidewell Seating', status: 'Awaiting approval', due: '2026-04-14', total: 3480 },
  { id: 'PO-1047', item: 'Oak table tops, 12', supplier: 'Alderbrook Timber', status: 'Awaiting approval', due: '2026-04-21', total: 5136 },
  { id: 'PO-1046', item: 'Letterhead and envelopes', supplier: 'Quillmark Paper', status: 'Draft', due: '2026-04-09', total: 412.5 },
  { id: 'PO-1045', item: 'Pendant lights for the canteen', supplier: 'Lumen & Shade', status: 'Ordered', due: '2026-04-02', total: 1874.4 },
  { id: 'PO-1044', item: 'Lunch for the open day, 80 people', supplier: 'Fig & Barley Catering', status: 'Awaiting approval', due: '2026-04-17', total: 1160 },
  { id: 'PO-1043', item: 'Floor sockets and fitting', supplier: 'Copperline Electrical', status: 'Late', due: '2026-03-20', total: 2298.75 },
  { id: 'PO-1042', item: 'Recycled copier paper, 40 boxes', supplier: 'Quillmark Paper', status: 'Ordered', due: '2026-03-31', total: 958 },
  { id: 'PO-1041', item: 'Desk lamps, 30', supplier: 'Lumen & Shade', status: 'Received', due: '2026-03-18', total: 1347 },
  { id: 'PO-1040', item: 'Bar stools, 10', supplier: 'Tidewell Seating', status: 'Late', due: '2026-03-19', total: 1290 },
  { id: 'PO-1039', item: 'Birch shelving, 6 bays', supplier: 'Alderbrook Timber', status: 'Ordered', due: '2026-04-07', total: 2744.6 },
  { id: 'PO-1038', item: 'Coffee and fruit, April', supplier: 'Fig & Barley Catering', status: 'Draft', due: '2026-04-01', total: 636 },
  { id: 'PO-1037', item: 'Emergency lighting check', supplier: 'Copperline Electrical', status: 'Received', due: '2026-03-12', total: 480 },
  { id: 'PO-1036', item: 'Stacking chairs, 60', supplier: 'Tidewell Seating', status: 'Received', due: '2026-03-10', total: 4140 },
  { id: 'PO-1035', item: 'Printed notebooks, 500', supplier: 'Quillmark Paper', status: 'Cancelled', due: '2026-03-24', total: 1825 },
  { id: 'PO-1034', item: 'Reception counter in ash', supplier: 'Alderbrook Timber', status: 'Ordered', due: '2026-04-28', total: 7950 },
  { id: 'PO-1033', item: 'Track lights for the showroom', supplier: 'Lumen & Shade', status: 'Received', due: '2026-03-05', total: 3216.8 },
  { id: 'PO-1032', item: 'Workshop breakfast, 25 people', supplier: 'Fig & Barley Catering', status: 'Received', due: '2026-03-03', total: 287.5 },
  { id: 'PO-1031', item: 'Charging points, 4', supplier: 'Copperline Electrical', status: 'Awaiting approval', due: '2026-05-06', total: 6420 },
  { id: 'PO-1030', item: 'Acoustic desk screens, 18', supplier: 'Tidewell Seating', status: 'Received', due: '2026-02-27', total: 2682 },
  { id: 'PO-1029', item: 'Labels and packing tape', supplier: 'Quillmark Paper', status: 'Received', due: '2026-02-25', total: 194.2 },
  { id: 'PO-1028', item: 'Skirting and trim', supplier: 'Alderbrook Timber', status: 'Received', due: '2026-02-20', total: 873.9 },
  { id: 'PO-1027', item: 'Warehouse strip lights, 48', supplier: 'Lumen & Shade', status: 'Received', due: '2026-02-18', total: 2208 },
  { id: 'PO-1026', item: 'Board dinner, 14 people', supplier: 'Fig & Barley Catering', status: 'Cancelled', due: '2026-02-13', total: 910 },
  { id: 'PO-1025', item: 'New fuse board', supplier: 'Copperline Electrical', status: 'Received', due: '2026-02-11', total: 1565.3 },
]

const STATUSES = Object.keys(STATUS_DOT)
const SUPPLIERS = [...new Set(ORDERS.map((order) => order.supplier))].sort()
const PAGE_SIZE = 10

/** What can be sorted: its heading, the direction of a first press, and both directions in words. */
const SORTS = {
  id: { label: 'Order', first: 'desc', asc: 'Oldest first', desc: 'Newest first' },
  supplier: { label: 'Supplier', first: 'asc', asc: 'Supplier, A to Z', desc: 'Supplier, Z to A' },
  due: { label: 'Due', first: 'asc', asc: 'Due soonest first', desc: 'Due latest first' },
  total: { label: 'Total', first: 'desc', asc: 'Lowest total first', desc: 'Highest total first' },
} as const

type SortKey = keyof typeof SORTS

interface Sort {
  by: SortKey
  direction: 'asc' | 'desc'
}

const NEWEST_FIRST: Sort = { by: 'id', direction: 'desc' }

function inOrder(sort: Sort) {
  return (a: Order, b: Order) => {
    const [x, y] = [a[sort.by], b[sort.by]]
    const order = typeof x === 'number' && typeof y === 'number' ? x - y : String(x).localeCompare(String(y))
    // Equal rows go by number, so they never swap places between two visits.
    return (sort.direction === 'asc' ? order : -order) || b.id.localeCompare(a.id)
  }
}

const money = new Intl.NumberFormat('en-GB', { style: 'currency', currency: 'EUR' })
const day = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'short', timeZone: 'UTC' })
const count = (n: number) => `${n} ${n === 1 ? 'order' : 'orders'}`

function downloadCsv(orders: Order[]) {
  const lines = [
    ['Order', 'Item', 'Supplier', 'Status', 'Due', 'Total'],
    ...orders.map((order) => [order.id, order.item, order.supplier, order.status, order.due, order.total.toFixed(2)]),
  ].map((cells) => cells.map((cell) => `"${cell.replace(/"/g, '""')}"`).join(','))
  const link = document.createElement('a')
  link.href = URL.createObjectURL(new Blob([lines.join('\n')], { type: 'text/csv' }))
  link.download = 'purchase-orders.csv'
  link.click()
  URL.revokeObjectURL(link.href)
}

/* ---------------------------------------------------------------- */
/*  Icons                                                            */
/* ---------------------------------------------------------------- */

const ICONS = {
  plus: 'M12 5v14M5 12h14',
  close: 'M18 6 6 18M6 6l12 12',
  filter: 'M4 6h16M7 12h10M10 18h4',
  arrow: 'M12 19V5M6 11l6-6 6 6',
  more: 'M5 12h.01M12 12h.01M19 12h.01',
  order: 'M7 3h7l5 5v13H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2ZM14 3v5h5M9 13h6M9 17h4',
  search: 'M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM21 21l-4.35-4.35',
  warning: 'M12 4 2.5 20h19L12 4ZM12 10v4M12 17h.01',
}

function Icon({ name, className = 'size-4' }: { name: keyof typeof ICONS; className?: string }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={name === 'more' ? 3 : 2} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" className={cn('shrink-0', className)}>
      <path d={ICONS[name]} />
    </svg>
  )
}

/* ---------------------------------------------------------------- */
/*  Table                                                            */
/* ---------------------------------------------------------------- */

/*
 * One table for every width. Under 768 px a row turns into a compact item of
 * three lines: name and menu; number and supplier; status, date and total.
 * Changing `display` takes a table's meaning away from screen readers, so the
 * parts below also say their roles.
 */
const ROW =
  'data-[state=selected]:bg-muted max-md:grid max-md:grid-cols-[auto_auto_minmax(0,1fr)_auto] max-md:items-center max-md:gap-x-3 max-md:gap-y-1 max-md:p-3'
const CELL = {
  select: 'w-10 pr-0 max-md:col-start-1 max-md:row-start-1 max-md:w-auto max-md:p-0',
  order: 'max-md:col-span-2 max-md:col-start-2 max-md:row-start-1 max-md:p-0',
  supplier: 'max-md:col-span-3 max-md:col-start-2 max-md:row-start-2 max-md:p-0 max-md:text-muted-foreground',
  status: 'whitespace-nowrap max-md:col-start-2 max-md:row-start-3 max-md:p-0',
  due: 'whitespace-nowrap max-md:col-start-3 max-md:row-start-3 max-md:p-0 max-md:text-muted-foreground',
  total: 'max-md:col-start-4 max-md:row-start-3 max-md:p-0',
  menu: 'w-10 pl-0 max-md:col-start-4 max-md:row-start-1 max-md:w-auto max-md:justify-self-end max-md:p-0',
}

/** The box is 16 px; it answers to a press in 44 px. */
const WIDE_PRESS = 'relative align-middle after:absolute after:-inset-3.5'

function SortHead({ by, sort, onSort, disabled, align }: { by: SortKey; sort: Sort; onSort: (by: SortKey) => void; disabled: boolean; align?: 'end' }) {
  const active = sort.by === by
  return (
    <TableHead role="columnheader" align={align} aria-sort={!active ? 'none' : sort.direction === 'asc' ? 'ascending' : 'descending'}>
      <button
        type="button"
        disabled={disabled}
        onClick={() => onSort(by)}
        className={cn(
          'group -mx-1 inline-flex items-center gap-1 rounded-sm px-1 py-1 enabled:cursor-pointer enabled:hover:text-foreground focus-visible:outline-2 focus-visible:outline-ring',
          align === 'end' && 'flex-row-reverse',
          active && 'text-foreground',
        )}
      >
        {SORTS[by].label}
        {/* It keeps its room while hidden, so no column moves when the sort changes. */}
        <Icon
          name="arrow"
          className={cn('size-3', active ? sort.direction === 'desc' && 'rotate-180' : 'opacity-0 group-enabled:group-hover:opacity-50 group-focus-visible:opacity-50')}
        />
      </button>
    </TableHead>
  )
}

function OrderRow({
  order,
  words,
  selected,
  onSelect,
  onApprove,
  onDuplicate,
  onCancel,
}: {
  order: Order
  words: string[]
  selected: boolean
  onSelect: (on: boolean) => void
  onApprove: () => void
  onDuplicate: () => void
  onCancel: () => void
}) {
  return (
    <TableRow role="row" data-state={selected ? 'selected' : undefined} className={ROW}>
      <TableCell role="cell" className={CELL.select}>
        <Checkbox aria-label={`Select ${order.id}`} checked={selected} onCheckedChange={(on) => onSelect(on === true)} className={WIDE_PRESS} />
      </TableCell>
      <TableCell role="cell" className={CELL.order}>
        <a href={`#${order.id}`} className="[@media(pointer:coarse)]:relative [@media(pointer:coarse)]:before:absolute [@media(pointer:coarse)]:before:inset-x-0 [@media(pointer:coarse)]:before:-inset-y-3.5 [@media(pointer:coarse)]:before:content-[''] font-medium text-foreground underline-offset-4 hover:underline">
          <HighlightText text={order.item} query={words} />
        </a>
        <span className="block text-xs text-muted-foreground max-md:hidden">
          <HighlightText text={order.id} query={words} />
        </span>
      </TableCell>
      <TableCell role="cell" className={CELL.supplier}>
        <span className="md:hidden">
          <HighlightText text={order.id} query={words} /> ·{' '}
        </span>
        <HighlightText text={order.supplier} query={words} />
      </TableCell>
      <TableCell role="cell" className={CELL.status}>
        <StatusBadge label={order.status} dotColor={STATUS_DOT[order.status]} />
      </TableCell>
      <TableCell role="cell" className={CELL.due}>
        <span className="md:hidden">Due </span>
        <time dateTime={order.due}>{day.format(new Date(`${order.due}T00:00:00Z`))}</time>
      </TableCell>
      <TableCell role="cell" numeric align="end" className={CELL.total}>
        {money.format(order.total)}
      </TableCell>
      <TableCell role="cell" className={CELL.menu}>
        <DropdownMenu>
          <DropdownMenuTrigger aria-label={`Actions for ${order.id}`} className={buttonVariants({ variant: 'ghost', size: 'icon-sm', touchTarget: 'true' })}>
            <Icon name="more" />
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end" aria-label={`Actions for ${order.id}`}>
            {order.status === 'Awaiting approval' && <DropdownMenuItem onSelect={onApprove}>Approve</DropdownMenuItem>}
            <DropdownMenuItem onSelect={onDuplicate}>Duplicate</DropdownMenuItem>
            <DropdownMenuItem onSelect={() => downloadCsv([order])}>Export</DropdownMenuItem>
            {order.status !== 'Received' && order.status !== 'Cancelled' && (
              <>
                <DropdownMenuSeparator />
                <DropdownMenuItem onSelect={onCancel} className="text-destructive-text [--rfr-menu-item-fg-active:hsl(var(--destructive-text,var(--destructive)))]">
                  Cancel order
                </DropdownMenuItem>
              </>
            )}
          </DropdownMenuContent>
        </DropdownMenu>
      </TableCell>
    </TableRow>
  )
}

/** Grey rows with the height and the places of the real ones. */
function LoadingRow({ index }: { index: number }) {
  return (
    <TableRow className={ROW}>
      <TableCell className={CELL.select}>
        <Skeleton shape="rounded" className="size-4" />
      </TableCell>
      <TableCell className={CELL.order}>
        <Skeleton width={`${[75, 60, 85, 50][index % 4]}%`} className="h-4" />
        <Skeleton width="4rem" className="mt-1.5 h-3 max-md:hidden" />
      </TableCell>
      <TableCell className={CELL.supplier}>
        <Skeleton width={`${[70, 85, 60][index % 3]}%`} className="h-4" />
      </TableCell>
      <TableCell className={CELL.status}>
        <Skeleton shape="rounded" width="6rem" className="h-5" />
      </TableCell>
      <TableCell className={CELL.due}>
        <Skeleton width="3rem" className="h-4" />
      </TableCell>
      <TableCell align="end" className={CELL.total}>
        <Skeleton width="4.5rem" className="ml-auto h-4" />
      </TableCell>
      <TableCell className={CELL.menu}>
        <div className="size-8" />
      </TableCell>
    </TableRow>
  )
}

/* ---------------------------------------------------------------- */
/*  New order                                                        */
/* ---------------------------------------------------------------- */

type NewOrder = Pick<Order, 'item' | 'supplier' | 'due'>

const NEW_ORDER_FIELDS = ['item', 'supplier', 'due'] as const

function NewOrderForm({ onSave, onCancel }: { onSave: (order: NewOrder) => void; onCancel: () => void }) {
  const [values, setValues] = React.useState<NewOrder>({ item: '', supplier: '', due: '' })
  const [submitted, setSubmitted] = React.useState(false)
  const isMissing = (field: keyof NewOrder) => !values[field].trim()

  const submit = (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    setSubmitted(true)
    const missing = NEW_ORDER_FIELDS.find(isMissing)
    if (!missing) return onSave({ ...values, item: values.item.trim() })
    const control = event.currentTarget.elements.namedItem(missing)
    if (control instanceof HTMLElement) control.focus()
  }

  const control = (field: keyof NewOrder) => ({
    name: field,
    value: values[field],
    onChange: (event: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => setValues({ ...values, [field]: event.target.value }),
  })
  const missing = (field: keyof NewOrder, problem: string) => submitted && isMissing(field) && problem

  return (
    <form noValidate onSubmit={submit} className="grid gap-5">
      <Field label="What are you ordering?" hint="The supplier sees this as the title." error={missing('item', 'Enter what you are ordering.')}>
        <Input {...control('item')} placeholder="Desk lamps, 30" autoComplete="off" />
      </Field>
      <Field label="Supplier" error={missing('supplier', 'Choose a supplier.')}>
        <NativeSelect {...control('supplier')} containerClassName="w-full">
          <option value="" disabled>
            Choose a supplier
          </option>
          {SUPPLIERS.map((supplier) => (
            <option key={supplier}>{supplier}</option>
          ))}
        </NativeSelect>
      </Field>
      <Field label="Delivery due" error={missing('due', 'Choose the day you need it.')}>
        <Input {...control('due')} type="date" />
      </Field>
      <DialogFooter>
        <Button variant="outline" onClick={onCancel}>
          Cancel
        </Button>
        <Button type="submit">Save draft</Button>
      </DialogFooter>
    </form>
  )
}

/* ---------------------------------------------------------------- */
/*  Screen                                                           */
/* ---------------------------------------------------------------- */

type ScreenState = 'ready' | 'loading' | 'empty' | 'error'

function PurchaseOrders({ state }: { state: ScreenState }) {
  const [view, setView] = React.useState<ScreenState>(state === 'empty' ? 'ready' : state)
  const [orders, setOrders] = React.useState<Order[]>(state === 'empty' ? [] : ORDERS)
  // In a product these five live in the address, so Back and a shared link show the same rows.
  const [query, setQuery] = React.useState('')
  const [status, setStatus] = React.useState('')
  const [supplier, setSupplier] = React.useState('')
  const [sort, setSort] = React.useState(NEWEST_FIRST)
  const [page, setPage] = React.useState(1)
  const [selected, setSelected] = React.useState<ReadonlySet<string>>(new Set())
  const [creating, setCreating] = React.useState(false)
  const [filtering, setFiltering] = React.useState(false)
  const [notice, setNotice] = React.useState<{ message: string; undo?: () => void } | null>(null)
  const list = React.useRef<HTMLDivElement>(null)
  const retry = React.useRef<ReturnType<typeof setTimeout>>(undefined)
  React.useEffect(() => () => clearTimeout(retry.current), [])

  const ready = view === 'ready'
  const filters = [
    { label: 'Status', all: 'All statuses', options: STATUSES, value: status, set: setStatus },
    { label: 'Supplier', all: 'All suppliers', options: SUPPLIERS, value: supplier, set: setSupplier },
  ]
  const applied = filters.filter((filter) => filter.value)
  const words = query.toLowerCase().split(/\s+/).filter(Boolean)
  const matching = orders
    .filter((order) => {
      const text = `${order.id} ${order.item} ${order.supplier}`.toLowerCase()
      return (!status || order.status === status) && (!supplier || order.supplier === supplier) && words.every((word) => text.includes(word))
    })
    .sort(inOrder(sort))
  const pages = Math.max(1, Math.ceil(matching.length / PAGE_SIZE))
  const shownPage = Math.min(page, pages)
  const start = (shownPage - 1) * PAGE_SIZE
  const rows = matching.slice(start, start + PAGE_SIZE)
  const selectedRows = rows.filter((order) => selected.has(order.id)).length
  const selectedOrders = matching.filter((order) => selected.has(order.id))
  const toApprove = selectedOrders.filter((order) => order.status === 'Awaiting approval')

  /** Other rows are on show now: go to the first page, and keep nothing selected out of sight. */
  const startOver = () => {
    setPage(1)
    setSelected(new Set())
  }
  /** The button that was pressed is about to go: keep the keyboard's place at the rows. */
  const focusRows = () => list.current?.focus({ preventScroll: true })
  const clearSelection = () => {
    setSelected(new Set())
    focusRows()
  }
  const clearFilters = () => {
    for (const filter of filters) filter.set('')
    startOver()
  }
  const clearAll = () => {
    setQuery('')
    clearFilters()
  }
  const sortBy = (by: SortKey) => {
    setSort({ by, direction: sort.by !== by ? SORTS[by].first : sort.direction === 'asc' ? 'desc' : 'asc' })
    setPage(1)
  }
  const goTo = (next: number) => {
    setPage(next)
    const box = list.current
    if (box && box.getBoundingClientRect().top < 0) box.scrollIntoView()
  }
  const select = (ids: string[], on: boolean) => {
    const next = new Set(selected)
    for (const id of ids) {
      if (on) next.add(id)
      else next.delete(id)
    }
    setSelected(next)
  }
  const moveTo = (changed: Order[], next: Status, message: string) => {
    const ids = new Set(changed.map((order) => order.id))
    setOrders(orders.map((order) => (ids.has(order.id) ? { ...order, status: next } : order)))
    setNotice({ message, undo: () => setOrders(orders) })
  }
  const add = (order: NewOrder & { total: number }, message: (id: string) => string) => {
    const id = `PO-${Math.max(1000, ...orders.map((known) => Number(known.id.slice(3)))) + 1}`
    setOrders([{ ...order, id, status: 'Draft' }, ...orders])
    setNotice({ message: message(id) })
    // The new order is now the first row, whatever was on show.
    clearAll()
    setSort(NEWEST_FIRST)
  }

  const newOrder = (
    <Button onClick={() => setCreating(true)} touchTarget>
      <Icon name="plus" /> New order
    </Button>
  )
  const isEmpty = ready && orders.length === 0

  return (
    <main className="min-h-dvh bg-background text-foreground">
      <div className="mx-auto flex w-full max-w-7xl flex-col gap-4 p-4 md:p-6">
        <PageHeader
          className="max-sm:flex-nowrap"
          title={
            <>
              Purchase orders
              {ready && !isEmpty && <span className="font-normal tabular-nums text-muted-foreground"> {orders.length}</span>}
            </>
          }
          actions={isEmpty ? undefined : newOrder}
        />

        {!isEmpty && (
          <div className="flex items-center gap-2">
            <SearchBar
              aria-label="Search orders"
              placeholder="Search number, item or supplier"
              value={query}
              onValueChange={(value) => {
                setQuery(value)
                startOver()
              }}
              debounceMs={0}
              disabled={!ready}
              className="min-w-0 flex-1 md:max-w-72"
            />
            {filters.map((filter) => (
              <NativeSelect
                key={filter.label}
                aria-label={filter.label}
                value={filter.value}
                onChange={(event) => {
                  filter.set(event.target.value)
                  startOver()
                }}
                disabled={!ready}
                containerClassName="w-44 max-md:hidden"
              >
                <option value="">{filter.all}</option>
                {filter.options.map((option) => (
                  <option key={option}>{option}</option>
                ))}
              </NativeSelect>
            ))}
            <Sheet open={filtering} onOpenChange={setFiltering} side="bottom">
              <SheetTrigger disabled={!ready} className={cn(buttonVariants({ variant: 'outline', touchTarget: 'true' }), 'md:hidden')}>
                <Icon name="filter" /> Filters
                {applied.length > 0 && <span className="tabular-nums text-muted-foreground">{applied.length}</span>}
              </SheetTrigger>
              <SheetContent>
                <SheetHeader>
                  <SheetTitle>Filter and sort</SheetTitle>
                  <SheetDescription>{matching.length === 1 ? '1 order matches' : `${matching.length} orders match`}</SheetDescription>
                </SheetHeader>
                <div className="grid gap-4">
                  {filters.map((filter) => (
                    <Field key={filter.label} label={filter.label}>
                      <NativeSelect
                        size="lg"
                        value={filter.value}
                        onChange={(event) => {
                          filter.set(event.target.value)
                          startOver()
                        }}
                        containerClassName="w-full"
                      >
                        <option value="">{filter.all}</option>
                        {filter.options.map((option) => (
                          <option key={option}>{option}</option>
                        ))}
                      </NativeSelect>
                    </Field>
                  ))}
                  <Field label="Sort by">
                    <NativeSelect
                      size="lg"
                      value={`${sort.by} ${sort.direction}`}
                      onChange={(event) => {
                        const [by, direction] = event.target.value.split(' ') as [SortKey, Sort['direction']]
                        setSort({ by, direction })
                        setPage(1)
                      }}
                      containerClassName="w-full"
                    >
                      {(Object.keys(SORTS) as SortKey[]).flatMap((by) =>
                        [SORTS[by].first, SORTS[by].first === 'asc' ? ('desc' as const) : ('asc' as const)].map((direction) => (
                          <option key={`${by} ${direction}`} value={`${by} ${direction}`}>
                            {SORTS[by][direction]}
                          </option>
                        )),
                      )}
                    </NativeSelect>
                  </Field>
                </div>
                <SheetFooter>
                  <Button variant="outline" size="lg" onClick={clearFilters}>
                    Clear filters
                  </Button>
                  <Button size="lg" onClick={() => setFiltering(false)}>
                    Show {count(matching.length)}
                  </Button>
                </SheetFooter>
              </SheetContent>
            </Sheet>
          </div>
        )}

        {ready && applied.length > 0 && (
          <div role="group" aria-label="Applied filters" className="flex flex-wrap items-center gap-2">
            {applied.map((filter) => (
              <Button
                key={filter.label}
                aria-label={`Remove ${filter.label}: ${filter.value}`}
                variant="secondary"
                size="sm"
                onClick={() => {
                  filter.set('')
                  startOver()
                  focusRows()
                }}
              >
                {filter.label}: {filter.value}
                <Icon name="close" className="size-3.5" />
              </Button>
            ))}
            <Button
              variant="ghost"
              size="sm"
              onClick={() => {
                clearFilters()
                focusRows()
              }}
            >
              Clear filters
            </Button>
          </div>
        )}

        <p role="status" className="sr-only">
          {view === 'loading' ? 'Loading orders' : ready ? (selectedOrders.length > 0 ? `${selectedOrders.length} selected` : count(matching.length)) : ''}
        </p>

        <div ref={list} tabIndex={-1} className="scroll-mt-4 overflow-hidden outline-none rounded-lg border border-border bg-card text-card-foreground">
          {isEmpty ? (
            <EmptyState
              icon={<Icon name="order" className="size-6" />}
              title="No purchase orders yet"
              description="An order says what you are buying, from whom and by when. Once it is approved, the supplier gets it by email."
              actions={newOrder}
            />
          ) : view === 'error' ? (
            <EmptyState
              role="alert"
              tone="danger"
              icon={<Icon name="warning" className="size-6" />}
              title="The orders did not load"
              description="The server did not answer within 10 seconds. Nothing is lost."
              actions={
                <Button
                  variant="outline"
                  onClick={() => {
                    setView('loading')
                    focusRows()
                    retry.current = setTimeout(() => setView('ready'), 900)
                  }}
                >
                  Try again
                </Button>
              }
            />
          ) : ready && rows.length === 0 ? (
            <EmptyState
              icon={<Icon name="search" className="size-6" />}
              title={words.length > 0 ? `No orders match “${query.trim()}”` : 'No orders match these filters'}
              description={applied.length > 0 ? `Only orders with ${applied.map((filter) => `${filter.label.toLowerCase()} “${filter.value}”`).join(' and ')} were searched.` : 'Check the spelling, or search for fewer words.'}
              actions={
                <Button
                  variant="outline"
                  onClick={() => {
                    clearAll()
                    focusRows()
                  }}
                >
                  Clear search and filters
                </Button>
              }
            />
          ) : (
            <Table role="table" aria-label="Purchase orders" aria-busy={!ready} className="max-md:block">
              <TableHeader role="rowgroup" className="max-md:hidden">
                <TableRow role="row">
                  <TableHead role="columnheader" className="w-10 pr-0">
                    <Checkbox
                      aria-label="Select all orders on this page"
                      checked={selectedRows === 0 ? false : selectedRows === rows.length || 'indeterminate'}
                      onCheckedChange={(on) => select(rows.map((order) => order.id), on === true)}
                      disabled={!ready}
                      className={WIDE_PRESS}
                    />
                  </TableHead>
                  <SortHead by="id" sort={sort} onSort={sortBy} disabled={!ready} />
                  <SortHead by="supplier" sort={sort} onSort={sortBy} disabled={!ready} />
                  <TableHead role="columnheader">Status</TableHead>
                  <SortHead by="due" sort={sort} onSort={sortBy} disabled={!ready} />
                  <SortHead by="total" sort={sort} onSort={sortBy} disabled={!ready} align="end" />
                  <TableHead role="columnheader" className="w-10 pl-0">
                    <span className="sr-only">Actions</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              {ready ? (
                <TableBody role="rowgroup" className="max-md:block">
                  {rows.map((order) => (
                    <OrderRow
                      key={order.id}
                      order={order}
                      words={words}
                      selected={selected.has(order.id)}
                      onSelect={(on) => select([order.id], on)}
                      onApprove={() => moveTo([order], 'Ordered', `${order.id} approved`)}
                      onDuplicate={() => add(order, (id) => `${id} made from ${order.id}`)}
                      onCancel={() => moveTo([order], 'Cancelled', `${order.id} cancelled`)}
                    />
                  ))}
                </TableBody>
              ) : (
                <TableBody aria-hidden="true" className="max-md:block">
                  {Array.from({ length: 8 }, (_, index) => (
                    <LoadingRow key={index} index={index} />
                  ))}
                </TableBody>
              )}
            </Table>
          )}
        </div>

        {ready && rows.length > 0 && (
          <div className="flex flex-wrap items-center justify-between gap-3">
            <p className="text-sm tabular-nums text-muted-foreground">
              {start + 1}–{start + rows.length} of {matching.length}
            </p>
            {pages > 1 && <Pagination aria-label="Pages of orders" page={shownPage} totalPages={pages} onPageChange={goTo} />}
          </div>
        )}

        {selectedOrders.length > 0 && (
          <div
            role="region"
            aria-label="Selected orders"
            className="sticky bottom-4 z-10 mx-auto flex w-full max-w-xl flex-wrap items-center gap-x-3 gap-y-2 rounded-lg border border-border bg-popover p-2 pl-4 text-sm text-popover-foreground shadow-lg"
          >
            <span className="font-medium tabular-nums">{selectedOrders.length} selected</span>
            {selectedOrders.length < matching.length && (
              <Button variant="link" size="sm" className="px-0" onClick={() => select(matching.map((order) => order.id), true)}>
                Select all {matching.length}
              </Button>
            )}
            <div className="ml-auto flex items-center gap-2">
              {toApprove.length > 0 && (
                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => {
                    moveTo(toApprove, 'Ordered', `${count(toApprove.length)} approved`)
                    clearSelection()
                  }}
                >
                  Approve {toApprove.length}
                </Button>
              )}
              <Button
                variant="outline"
                size="sm"
                onClick={() => {
                  downloadCsv(selectedOrders)
                  setNotice({ message: `${count(selectedOrders.length)} exported` })
                  clearSelection()
                }}
              >
                Export {selectedOrders.length}
              </Button>
              <IconButton icon={<Icon name="close" />} label="Clear selection" size="sm" onClick={clearSelection} />
            </div>
          </div>
        )}
      </div>

      <Dialog open={creating} onOpenChange={setCreating}>
        <DialogOverlay />
        <DialogContent>
          <DialogHeader>
            <DialogTitle>New purchase order</DialogTitle>
            <DialogDescription>It is saved as a draft. You add lines and prices on the order’s own page.</DialogDescription>
          </DialogHeader>
          <NewOrderForm
            onCancel={() => setCreating(false)}
            onSave={(order) => {
              add({ ...order, total: 0 }, (id) => `${id} saved as a draft`)
              setCreating(false)
            }}
          />
        </DialogContent>
      </Dialog>

      <Snackbar
        open={notice !== null}
        message={notice?.message}
        actionLabel={notice?.undo && 'Undo'}
        onAction={notice?.undo}
        onClose={() => setNotice(null)}
      />
    </main>
  )
}

export default function DataListScreen({ state = 'ready' }: { state?: ScreenState }) {
  // A new key starts the screen over, so every state begins with its own data.
  return <PurchaseOrders key={state} state={state} />
}
