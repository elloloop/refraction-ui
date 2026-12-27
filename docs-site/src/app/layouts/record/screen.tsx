'use client'

import * as React from 'react'
import {
  Avatar,
  AvatarFallback,
  Breadcrumbs,
  Button,
  Card,
  CardContent,
  CardHeader,
  CardTitle,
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
  IconButton,
  Input,
  NativeSelect,
  PageHeader,
  Skeleton,
  Snackbar,
  StatusBadge,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  Textarea,
  Timeline,
} from '@refraction-ui/react'

type Status = 'Draft' | 'To pack' | 'Packed' | 'Shipped' | 'Canceled'
type FactName = 'shipBy' | 'delivery' | 'assignee' | 'reference' | 'note'

interface Line {
  sku: string
  name: string
  quantity: number
  /** Cents. */
  price: number
}

interface Entry {
  id: string
  time: string
  title: string
  description?: string
}

interface Order extends Record<FactName, string> {
  status: Status
  lines: Line[]
  history: Entry[]
}

const PLACED_ON = '2026-05-04'

const DELIVERY: Record<string, { label: string; price: number }> = {
  standard: { label: 'Standard', price: 1200 },
  express: { label: 'Express', price: 2800 },
  pickup: { label: 'Pickup', price: 0 },
}

const DELIVERY_OPTIONS = Object.fromEntries(Object.entries(DELIVERY).map(([value, { label }]) => [value, label]))

const PEOPLE = {
  '': 'Nobody',
  nora: 'Nora Lindqvist',
  samuel: 'Samuel Adeyemi',
  mei: 'Mei Tanaka',
}

const DOT: Record<Status, 'muted' | 'warning' | 'info' | 'success'> = {
  Draft: 'muted',
  'To pack': 'warning',
  Packed: 'info',
  Shipped: 'success',
  Canceled: 'muted',
}

/** The one main action of each status. A status without one has no main button. */
const NEXT_STEP: Partial<Record<Status, { label: string; status: Status; entry: string; message: string }>> = {
  'To pack': {
    label: 'Mark as packed',
    status: 'Packed',
    entry: 'You marked the order as packed',
    message: 'Order marked as packed',
  },
  Packed: {
    label: 'Mark as shipped',
    status: 'Shipped',
    entry: 'You marked the order as shipped',
    message: 'Order marked as shipped',
  },
}

const LINES: Line[] = [
  { sku: 'GLV-M-100', name: 'Nitrile gloves, medium, box of 100', quantity: 12, price: 950 },
  { sku: 'ROL-50', name: 'Couch roll, 50 m', quantity: 6, price: 725 },
  { sku: 'THM-02', name: 'Digital thermometer', quantity: 3, price: 2400 },
]

const ORDER: Order = {
  status: 'To pack',
  shipBy: '2026-05-08',
  delivery: 'standard',
  assignee: 'samuel',
  reference: 'PO-7714',
  note: '',
  lines: LINES,
  history: [
    {
      id: 'address',
      time: 'May 5, 2026, 9:20 AM',
      title: 'Nora Lindqvist changed the delivery address',
      description: 'Side entrance instead of the main door',
    },
    {
      id: 'assigned',
      time: 'May 4, 2026, 2:05 PM',
      title: 'Nora Lindqvist assigned the order to Samuel Adeyemi',
    },
    {
      id: 'invoice',
      time: 'May 4, 2026, 10:14 AM',
      title: 'Invoice 20931 sent',
      description: 'To accounts@harborstreet.example',
    },
    {
      id: 'placed',
      time: 'May 4, 2026, 10:12 AM',
      title: 'Miriam Okafor placed the order',
      description: 'On the website',
    },
  ],
}

const DRAFT: Order = {
  status: 'Draft',
  shipBy: '',
  delivery: 'standard',
  assignee: '',
  reference: '',
  note: '',
  lines: [],
  history: [{ id: 'started', time: 'May 4, 2026, 10:12 AM', title: 'Nora Lindqvist started the order' }],
}

// A fixed language and time zone: the server and the browser write the same words.
const dollars = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })
const days = new Intl.DateTimeFormat('en-US', { dateStyle: 'medium', timeZone: 'UTC' })

const money = (cents: number) => dollars.format(cents / 100)
const day = (date: string) => (date ? days.format(new Date(date)) : '')

function totals(order: Order) {
  const items = order.lines.reduce((sum, line) => sum + line.quantity * line.price, 0)
  const delivery = items > 0 ? DELIVERY[order.delivery].price : 0
  const tax = Math.round(items * 0.08)
  return { items, delivery, tax, total: items + delivery + tax }
}

const RING =
  'rounded-md focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px]'
const LINK = `${RING} [@media(pointer:coarse)]:relative [@media(pointer:coarse)]:before:absolute [@media(pointer:coarse)]:before:inset-x-0 [@media(pointer:coarse)]:before:-inset-y-3.5 [@media(pointer:coarse)]:before:content-[''] font-medium text-foreground underline decoration-border underline-offset-4 hover:decoration-current`
const VALUE = 'flex min-h-8 items-center gap-2 py-1 text-sm font-medium break-words [@media(pointer:coarse)]:min-h-11'

// The regions of the page, for the page itself and for its loading state. They follow the room the page has, not
// the window, so that it also fits beside a menu.
const FACTS = 'mt-6 grid grid-cols-2 gap-x-6 gap-y-3 border-y border-border py-4 @3xl:grid-cols-4'
const BODY = 'mt-6 grid items-start gap-6 @5xl:grid-cols-[minmax(0,1fr)_20rem] @5xl:grid-rows-[auto_1fr]'
const SIDE = 'min-w-0 @5xl:col-start-2 @5xl:row-span-2 @5xl:row-start-1'
const SIDE_SECTIONS = 'grid gap-8 @3xl:grid-cols-3 @5xl:grid-cols-1'
const UNDER_MAIN = '@5xl:col-start-1 @5xl:row-start-2'

function Icon({ path, className = 'size-4' }: { path: string; className?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={`shrink-0 ${className}`}
    >
      <path d={path} />
    </svg>
  )
}

const MORE = 'M5 12h.01M12 12h.01M19 12h.01'
const PENCIL = 'M16.5 4.5l3 3L8 19l-4 1 1-4z'
const BOX = 'M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8'
const WARNING = 'M12 4L2.5 20h19zM12 10v4M12 17h.01'

interface FactProps {
  label: string
  /** The stored value: an ISO date, the key of an option, or the text itself. */
  value: string
  /** The value in words, when that is not the stored value. */
  shown?: string
  /** What an empty value offers, such as "Add a reference". */
  add?: string
  type?: 'text' | 'date'
  min?: string
  options?: Record<string, string>
  /** What is wrong with a new value, or nothing. */
  check?: (value: string) => string | undefined
  /** Leave it out for a fact that nobody can change here. */
  onSave?: (value: string) => void
}

/** One fact: its label, and its value, which turns into a field where it stands. */
function Fact({ label, value, shown = value, add, type = 'text', min, options, check, onSave }: FactProps) {
  const id = React.useId()
  const [draft, setDraft] = React.useState<string | null>(null)
  const [problem, setProblem] = React.useState<string>()
  const opener = React.useRef<HTMLButtonElement>(null)
  const control = React.useRef<HTMLElement | null>(null)
  const returnFocus = React.useRef(false)
  const editing = draft !== null && onSave !== undefined

  React.useEffect(() => {
    if (editing) control.current?.focus()
    else if (returnFocus.current) opener.current?.focus()
    returnFocus.current = false
  }, [editing])

  /** The keyboard goes back to the value, unless the person has already gone elsewhere. */
  function close(focus: 'back' | 'elsewhere') {
    returnFocus.current = focus === 'back'
    setDraft(null)
    setProblem(undefined)
  }

  function save(focus: 'back' | 'elsewhere') {
    if (draft === null || !onSave) return
    const next = draft.trim()
    const found = check?.(next)
    if (found) {
      setProblem(found)
      if (focus === 'back') control.current?.focus()
      return
    }
    if (next !== value) onSave(next)
    close(focus)
  }

  const field = {
    ref: (node: HTMLElement | null) => {
      control.current = node
    },
    value: draft ?? '',
    onChange: (event: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => setDraft(event.target.value),
    'aria-labelledby': `${id}-label`,
    'aria-describedby': problem ? `${id}-problem` : undefined,
    'aria-invalid': problem ? true : undefined,
  }

  return (
    <div className="min-w-0">
      <dt id={`${id}-label`} className="text-xs text-muted-foreground">
        {label}
      </dt>
      <dd>
        {editing ? (
          <form
            noValidate
            onSubmit={(event) => {
              event.preventDefault()
              save('back')
            }}
            onBlur={({ currentTarget, relatedTarget }) => {
              // Another window took the focus, or a button of this form did: still editing.
              const inside = [relatedTarget, document.activeElement].some((element) => currentTarget.contains(element))
              if (!inside) save('elsewhere')
            }}
            onKeyDown={(event) => {
              if (event.key !== 'Escape') return
              // Only this field closes, not the sheet or dialog the page may be in.
              event.preventDefault()
              event.stopPropagation()
              close('back')
            }}
            className="relative flex min-h-8 items-center [@media(pointer:coarse)]:min-h-11"
          >
            {options ? (
              <NativeSelect {...field} size="sm" containerClassName="w-full">
                {Object.entries(options).map(([key, words]) => (
                  <option key={key} value={key}>
                    {words}
                  </option>
                ))}
              </NativeSelect>
            ) : (
              <Input {...field} size="sm" type={type} min={min} />
            )}
            {/* Over the page, not in it: when the field closes, whatever the person is pressing stays where it is. */}
            <div className="absolute start-0 top-full z-10 mt-1 flex w-max max-w-full flex-col gap-1 rounded-md border border-border bg-popover p-1 text-popover-foreground shadow-md">
              {problem && (
                <p id={`${id}-problem`} role="alert" className="px-1 pt-1 text-sm text-destructive-text">
                  {problem}
                </p>
              )}
              {/* A press on a button keeps the focus in the field, or Cancel would first leave it and save. */}
              <div className="flex gap-1" onMouseDown={(event) => event.preventDefault()}>
                <Button type="submit" size="sm" variant="secondary" touchTarget>
                  Save
                </Button>
                <Button size="sm" variant="ghost" touchTarget onClick={() => close('back')}>
                  Cancel
                </Button>
              </div>
            </div>
          </form>
        ) : onSave ? (
          <button
            ref={opener}
            type="button"
            aria-label={shown ? `Edit ${label}: ${shown}` : `${label}: ${add}`}
            onClick={() => setDraft(value)}
            className={`group -mx-2 w-[calc(100%+1rem)] justify-between px-2 text-left hover:bg-accent hover:text-accent-foreground ${VALUE} ${RING}`}
          >
            <span className={shown ? 'min-w-0' : 'min-w-0 font-normal text-muted-foreground'}>{shown || add}</span>
            <Icon
              path={PENCIL}
              className="size-3.5 opacity-0 group-hover:opacity-100 group-focus-visible:opacity-100 [@media(hover:none)]:opacity-100"
            />
          </button>
        ) : (
          <span className={VALUE}>{shown || 'None'}</span>
        )}
      </dd>
    </div>
  )
}

function Section({ title, className = '', children }: { title: string; className?: string; children: React.ReactNode }) {
  const id = React.useId()
  return (
    <section aria-labelledby={id} className={`min-w-0 ${className}`}>
      <h2 id={id} className="mb-3 text-base font-semibold leading-6">
        {title}
      </h2>
      {children}
    </section>
  )
}

function Items({ order, onAdd }: { order: Order; onAdd: () => void }) {
  const sums = totals(order)
  const parts: [string, number][] = [
    ['Items', sums.items],
    ['Delivery', sums.delivery],
    ['Sales tax, 8%', sums.tax],
  ]
  return (
    <Card className="min-w-0 [--rfr-table-padding-x:1.25rem]">
      <CardHeader className="py-4">
        <CardTitle as="h2">Items</CardTitle>
      </CardHeader>
      {order.lines.length === 0 ? (
        <CardContent>
          <EmptyState
            icon={<Icon path={BOX} className="size-6" />}
            title="No items yet"
            description="Add what the customer wants. The order can be packed once it has an item."
            actions={<Button onClick={onAdd}>Add items</Button>}
          />
        </CardContent>
      ) : (
        <>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Item</TableHead>
                <TableHead align="end" className="hidden @xl:table-cell">
                  Quantity
                </TableHead>
                <TableHead align="end" className="hidden @xl:table-cell">
                  Price
                </TableHead>
                <TableHead align="end">Total</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {order.lines.map((line) => (
                <TableRow key={line.sku}>
                  <TableCell>
                    <span className="block font-medium">{line.name}</span>
                    <span className="block text-muted-foreground">
                      {line.sku}
                      <span className="tabular-nums @xl:hidden">
                        {' · '}
                        {line.quantity} × {money(line.price)}
                      </span>
                    </span>
                  </TableCell>
                  <TableCell align="end" numeric className="hidden @xl:table-cell">
                    {line.quantity}
                  </TableCell>
                  <TableCell align="end" numeric className="hidden @xl:table-cell">
                    {money(line.price)}
                  </TableCell>
                  <TableCell align="end" numeric>
                    {money(line.quantity * line.price)}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
          <CardContent className="pt-4">
            <dl className="ml-auto grid max-w-xs grid-cols-[1fr_auto] gap-x-6 gap-y-2 text-sm">
              {parts.map(([label, cents]) => (
                <React.Fragment key={label}>
                  <dt className="text-muted-foreground">{label}</dt>
                  <dd className="text-right tabular-nums">{money(cents)}</dd>
                </React.Fragment>
              ))}
              <dt className="font-semibold">Total</dt>
              <dd className="text-right font-semibold tabular-nums">{money(sums.total)}</dd>
            </dl>
          </CardContent>
        </>
      )}
    </Card>
  )
}

function Activity({ history, onNote }: { history: Entry[]; onNote: (text: string) => void }) {
  const [text, setText] = React.useState('')
  const [missing, setMissing] = React.useState(false)
  const field = React.useRef<HTMLTextAreaElement>(null)

  function add(event: React.FormEvent) {
    event.preventDefault()
    const note = text.trim()
    setMissing(!note)
    if (note) {
      onNote(note)
      setText('')
    } else {
      field.current?.focus()
    }
  }

  return (
    <Section title="Activity" className={UNDER_MAIN}>
      <form noValidate onSubmit={add} className="flex flex-col items-start gap-3">
        <Field
          label="Note for the team"
          hint="The customer does not see it."
          error={missing && 'Write the note first.'}
          className="w-full"
        >
          <Textarea
            ref={field}
            rows={2}
            value={text}
            onChange={(event) => {
              setText(event.target.value)
              setMissing(false)
            }}
          />
        </Field>
        <Button type="submit" size="sm" variant="outline" touchTarget>
          Add note
        </Button>
      </form>
      <Timeline aria-label="History, newest first" className="mt-6" items={history} />
    </Section>
  )
}

const RELATED = [
  { name: 'Order 10377', about: 'Shipped Mar 12, 2026', href: '#order-10377' },
  { name: 'Order 10291', about: 'Shipped Jan 20, 2026', href: '#order-10291' },
]
const INVOICE = { name: 'Invoice 20931', about: 'Sent May 4, 2026', href: '#invoice-20931' }

function Contact() {
  return (
    <Section title="Contact">
      <div className="flex items-center gap-3">
        <Avatar aria-hidden="true">
          <AvatarFallback>MO</AvatarFallback>
        </Avatar>
        <div className="min-w-0 text-sm">
          <p className="font-medium">Miriam Okafor</p>
          <p className="text-muted-foreground">Practice manager</p>
        </div>
      </div>
      <ul className="mt-3 flex flex-col gap-2 text-sm">
        <li>
          <a href="mailto:miriam@harborstreet.example" className={`${LINK} break-words`}>
            miriam@<wbr />harborstreet.example
          </a>
        </li>
        <li>
          <a href="tel:+15550100142" className={LINK}>
            (555) 010-0142
          </a>
        </li>
      </ul>
      <address className="mt-3 text-sm not-italic text-muted-foreground">
        18 Harbor Street, side entrance
        <br />
        Westmere
      </address>
    </Section>
  )
}

function Related({ invoiced }: { invoiced: boolean }) {
  return (
    <Section title="Related">
      <ul className="flex flex-col gap-3 text-sm">
        {(invoiced ? [INVOICE, ...RELATED] : RELATED).map(({ name, about, href }) => (
          <li key={name}>
            <a href={href} className={LINK}>
              {name}
            </a>
            <p className="text-muted-foreground">{about}</p>
          </li>
        ))}
      </ul>
    </Section>
  )
}

function Bars({ widths }: { widths: string[] }) {
  return (
    <div className="flex min-w-0 flex-col gap-4">
      {widths.map((width, index) => (
        <Skeleton key={index} shape="text" width={width} className="max-w-full" />
      ))}
    </div>
  )
}

/** The page with its headings and labels but without its values, so that nothing jumps when they arrive. */
function LoadingOrder() {
  return (
    <div aria-busy="true">
      <p role="status" className="sr-only">
        Loading order 10482
      </p>
      <dl className={FACTS}>
        {['Ship by', 'Delivery', 'Assigned to', 'Total'].map((label) => (
          <div key={label}>
            <dt className="text-xs text-muted-foreground">{label}</dt>
            <dd className={VALUE}>
              <Skeleton shape="text" width="7rem" className="max-w-full" />
            </dd>
          </div>
        ))}
      </dl>
      <div className={BODY}>
        <Card className="min-w-0">
          <CardHeader className="py-4">
            <CardTitle as="h2">Items</CardTitle>
          </CardHeader>
          <CardContent>
            <Bars widths={['60%', '30%', '50%', '30%', '55%', '30%', '100%', '100%', '100%']} />
          </CardContent>
        </Card>
        <Card padding="default" className={SIDE}>
          <div className={SIDE_SECTIONS}>
            {['Details', 'Contact', 'Related'].map((title) => (
              <Section key={title} title={title}>
                <Bars widths={['9rem', '12rem', '8rem', '10rem']} />
              </Section>
            ))}
          </div>
        </Card>
        <Section title="Activity" className={UNDER_MAIN}>
          <Bars widths={['8rem', '16rem', '8rem', '14rem']} />
        </Section>
      </div>
    </div>
  )
}

interface Notice {
  message: string
  undo?: () => void
}

export type RecordState = 'ready' | 'loading' | 'empty' | 'error'

export interface RecordScreenProps {
  state?: RecordState
}

/** The page of one order: what it is, where it stands, what to do next, and everything known about it. */
export default function RecordScreen({ state = 'ready' }: RecordScreenProps) {
  return <OrderPage key={state} state={state} />
}

function OrderPage({ state }: { state: RecordState }) {
  const [failed, setFailed] = React.useState(state === 'error')
  const [order, setOrder] = React.useState(state === 'empty' ? DRAFT : ORDER)
  const [notice, setNotice] = React.useState<Notice>()
  const [canceling, setCanceling] = React.useState(false)
  const page = React.useRef<HTMLElement>(null)

  const shown = state !== 'loading' && !failed
  const open = order.status !== 'Shipped' && order.status !== 'Canceled'
  const nextStep = NEXT_STEP[order.status]

  /** Every change of the order goes through here, so every change is in its history. */
  function change(values: Partial<Order>, entry: Pick<Entry, 'title' | 'description'>, message?: string) {
    const before = order
    const id = `change-${order.history.length}`
    setOrder({ ...order, ...values, history: [{ id, time: 'Just now', ...entry }, ...order.history] })
    // Undo brings back the order as it was, so it is only offered until the next change.
    setNotice(message ? { message, undo: () => setOrder(before) } : undefined)
  }

  function fact(name: FactName, label: string, words: (value: string) => string = (value) => value) {
    const value = order[name]
    return {
      label,
      value,
      shown: words(value),
      onSave: open
        ? (next: string) =>
            change(
              { [name]: next } as Partial<Order>,
              {
                title: `You changed ${label.toLowerCase()}`,
                description: `From ${words(value) || 'nothing'} to ${words(next) || 'nothing'}`,
              },
            )
        : undefined,
    }
  }

  /** For a press after which its button is gone: the keyboard stays on the page. */
  const keepFocus = () => page.current?.focus()

  async function copyLink() {
    try {
      await navigator.clipboard.writeText(window.location.href)
      setNotice({ message: 'Link copied' })
    } catch {
      setNotice({ message: 'The link could not be copied. Copy it from the address bar.' })
    }
  }

  return (
    <main
      ref={page}
      tabIndex={-1}
      className="@container min-h-dvh bg-background text-foreground outline-none [--rfr-card-padding:1.25rem] [--rfr-card-title-font-size:var(--font-size-base,1rem)] [--rfr-page-header-title-font-size:var(--font-size-2xl,1.5rem)]"
    >
      <div className="mx-auto max-w-6xl px-4 pb-16 pt-4 @3xl:px-6 @3xl:pt-6">
        <Breadcrumbs items={[{ label: 'Orders', href: '#orders' }, { label: 'Order 10482' }]} />
        <PageHeader
          className="mt-3"
          title="Order 10482"
          description={
            shown ? (
              <span className="flex flex-wrap items-center gap-x-2 gap-y-1">
                <StatusBadge label={order.status} dotColor={DOT[order.status]} />
                <a href="#customer" className={LINK}>
                  Harbor Street Clinic
                </a>
                <span>
                  {state === 'empty' ? 'Started' : 'Placed'} {day(PLACED_ON)}
                </span>
              </span>
            ) : failed ? undefined : (
              <Skeleton shape="text" width="16rem" className="max-w-full" />
            )
          }
          actions={
            shown ? (
              <>
                <DropdownMenu>
                  <DropdownMenuTrigger asChild>
                    <IconButton variant="outline" label="More actions" icon={<Icon path={MORE} />} />
                  </DropdownMenuTrigger>
                  <DropdownMenuContent align="end">
                    <DropdownMenuItem onSelect={copyLink}>Copy link</DropdownMenuItem>
                    {order.lines.length > 0 && (
                      <DropdownMenuItem onSelect={() => window.print()}>Print packing slip</DropdownMenuItem>
                    )}
                    {open && (
                      <>
                        <DropdownMenuSeparator />
                        <DropdownMenuItem
                          data-variant="destructive"
                          className="text-destructive-text [--rfr-menu-item-fg-active:hsl(var(--destructive-text))]"
                          onSelect={() => setCanceling(true)}
                        >
                          Cancel order…
                        </DropdownMenuItem>
                      </>
                    )}
                  </DropdownMenuContent>
                </DropdownMenu>
                {nextStep && (
                  <Button
                    onClick={() => {
                      change({ status: nextStep.status }, { title: nextStep.entry }, nextStep.message)
                      if (!NEXT_STEP[nextStep.status]) keepFocus()
                    }}
                  >
                    {nextStep.label}
                  </Button>
                )}
              </>
            ) : undefined
          }
        />

        {state === 'loading' && <LoadingOrder />}

        {failed && (
          <EmptyState
            className="mt-10"
            tone="danger"
            icon={<Icon path={WARNING} className="size-6" />}
            title="This order could not be loaded"
            description="Nothing in it has changed. Check your connection and try again."
            role="alert"
            actions={
              <Button
                variant="outline"
                onClick={() => {
                  setFailed(false)
                  keepFocus()
                }}
              >
                Try again
              </Button>
            }
          />
        )}

        {shown && (
          <>
            <dl className={FACTS}>
              <Fact
                {...fact('shipBy', 'Ship by', day)}
                add="Choose a date"
                type="date"
                min={PLACED_ON}
                check={(value) =>
                  value && value >= PLACED_ON ? undefined : `Choose ${day(PLACED_ON)} or a later date.`
                }
              />
              <Fact {...fact('delivery', 'Delivery', (value) => DELIVERY[value].label)} options={DELIVERY_OPTIONS} />
              <Fact
                {...fact('assignee', 'Assigned to', (value) => (value ? PEOPLE[value as keyof typeof PEOPLE] : ''))}
                add="Choose a person"
                options={PEOPLE}
              />
              <Fact label="Total" value={money(totals(order).total)} />
            </dl>

            <div className={BODY}>
              <Items
                order={order}
                onAdd={() => {
                  change(
                    { status: 'To pack', lines: LINES },
                    { title: `You added ${LINES.length} items` },
                    `${LINES.length} items added`,
                  )
                  keepFocus()
                }}
              />
              <Card asChild padding="default" className={SIDE}>
                <aside aria-label="About this order">
                  <div className={SIDE_SECTIONS}>
                    <Section title="Details">
                      <dl className="flex flex-col gap-2">
                        <Fact label="Payment" value={state === 'empty' ? 'Not invoiced yet' : 'Due Jun 3, 2026'} />
                        <Fact {...fact('reference', 'Customer reference')} add="Add a reference" />
                        <Fact {...fact('note', 'Delivery note')} add="Add a note for the driver" />
                      </dl>
                    </Section>
                    <Contact />
                    <Related invoiced={state !== 'empty'} />
                  </div>
                </aside>
              </Card>
              <Activity
                history={order.history}
                onNote={(description) => change({}, { title: 'You added a note', description })}
              />
            </div>
          </>
        )}
      </div>

      <Dialog open={canceling} onOpenChange={setCanceling}>
        <DialogOverlay />
        <DialogContent role="alertdialog">
          <DialogHeader>
            <DialogTitle>Cancel order 10482?</DialogTitle>
            <DialogDescription>
              Its items go back into stock. A canceled order cannot be opened again.
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button variant="outline" onClick={() => setCanceling(false)}>
              Keep order
            </Button>
            <Button
              variant="destructive"
              onClick={() => {
                change({ status: 'Canceled' }, { title: 'You canceled the order' })
                setCanceling(false)
              }}
            >
              Cancel order
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      <Snackbar
        open={notice !== undefined}
        message={notice?.message}
        actionLabel={notice?.undo && 'Undo'}
        onAction={() => {
          notice?.undo?.()
          keepFocus()
        }}
        onClose={() => setNotice(undefined)}
      />
    </main>
  )
}
