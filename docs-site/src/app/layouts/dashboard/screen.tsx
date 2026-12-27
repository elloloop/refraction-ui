'use client'

import * as React from 'react'
import {
  AppShell,
  BottomNav,
  Button,
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
  EmptyState,
  LineChart,
  NavItem,
  PageHeader,
  SegmentedControl,
  SegmentedControlItem,
  Skeleton,
  StatGrid,
  StatusBadge,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  listItemContentVariants,
} from '@refraction-ui/react'

/* ---------------------------------------------------------------- Sample data */

interface Period {
  id: string
  name: string
  range: string
  /** The period before it: as long, and starting on the same weekday. */
  rangeBefore: string
  step: 'day' | 'week'
  labels: string[]
  sales: number[]
  salesBefore: number[]
  orders: number
  ordersBefore: number
  returns: number
  returnsBefore: number
}

const days = (first: number, last: number, month: string) =>
  Array.from({ length: last - first + 1 }, (_, i) => `${first + i} ${month}`)

const SALES = [
  720, 767, 1168, 1069, 720, 680, 770, 812, 787, 1126, 995, 715, 651, 724, 814, 821, 1219, 1059, 660, 656, 753, 873,
  931, 1380, 1212, 770, 776, 858,
]
const SALES_BEFORE = [
  710, 736, 1041, 1016, 640, 596, 708, 775, 736, 1160, 934, 616, 665, 646, 695, 712, 975, 981, 674, 630, 704, 685, 815,
  1087, 945, 697, 581, 738,
]

const PERIODS: Period[] = [
  {
    id: '7d',
    name: '7 days',
    range: '18 to 24 June',
    rangeBefore: '11 to 17 June',
    step: 'day',
    labels: ['Thu 18', 'Fri 19', 'Sat 20', 'Sun 21', 'Mon 22', 'Tue 23', 'Wed 24'],
    sales: SALES.slice(21),
    salesBefore: SALES.slice(14, 21),
    orders: 131,
    ordersBefore: 114,
    returns: 9,
    returnsBefore: 5,
  },
  {
    id: '4w',
    name: '4 weeks',
    range: '28 May to 24 June',
    rangeBefore: '30 April to 27 May',
    step: 'day',
    labels: [...days(28, 31, 'May'), ...days(1, 24, 'June')],
    sales: SALES,
    salesBefore: SALES_BEFORE,
    orders: 474,
    ordersBefore: 436,
    returns: 26,
    returnsBefore: 21,
  },
  {
    id: '12w',
    name: '12 weeks',
    range: '2 April to 24 June',
    rangeBefore: '8 January to 1 April',
    step: 'week',
    labels: [
      '2 April', '9 April', '16 April', '23 April', '30 April', '7 May',
      '14 May', '21 May', '28 May', '4 June', '11 June', '18 June',
    ],
    sales: [4712, 4988, 5120, 5236, 5447, 5532, 5371, 5548, 5894, 5810, 5982, 6800],
    salesBefore: [4120, 4035, 4210, 4388, 5012, 5240, 4390, 4415, 4530, 4682, 4905, 4876],
    orders: 1291,
    ordersBefore: 1094,
    returns: 63,
    returnsBefore: 58,
  },
]

/** What needs a person now, the costliest to leave first. */
const ATTENTION: { title: string; consequence: string; href: string; icon: IconName }[] = [
  {
    title: '3 orders are past their dispatch date',
    consequence: 'The oldest was promised for 22 June.',
    href: '#orders?show=late',
    icon: 'late',
  },
  {
    title: 'The June payout is on hold',
    consequence: 'Confirm the new bank account by 30 June.',
    href: '#payouts',
    icon: 'payouts',
  },
  {
    title: 'A refund of £64 waits for your approval',
    consequence: 'Order 4796, asked for on 23 June.',
    href: '#order-4796',
    icon: 'refund',
  },
  {
    title: 'The olive serving bowl is out of stock',
    consequence: '14 were sold in the 7 days before.',
    href: '#product-olive-serving-bowl',
    icon: 'products',
  },
]

const LATEST_ORDERS = [
  { id: 4821, customer: 'Amara Diallo', placed: '24 June, 21:14', status: 'Paid', total: 86 },
  { id: 4820, customer: 'Jonas Lindqvist', placed: '24 June, 19:52', status: 'Refund asked', total: 42.5 },
  { id: 4819, customer: 'Mei Tanaka', placed: '24 June, 18:07', status: 'Sent', total: 128 },
  { id: 4818, customer: 'Rosa Campbell', placed: '24 June, 16:33', status: 'Sent', total: 31 },
  { id: 4817, customer: 'Theo Marsh', placed: '24 June, 15:20', status: 'Sent', total: 57.25 },
]

const AREAS: { label: string; href: string; icon: IconName }[] = [
  { label: 'Overview', href: '#overview', icon: 'overview' },
  { label: 'Orders', href: '#orders', icon: 'orders' },
  { label: 'Products', href: '#products', icon: 'products' },
  { label: 'Customers', href: '#customers', icon: 'customers' },
  { label: 'Payouts', href: '#payouts', icon: 'payouts' },
]

/* -------------------------------------------------------------------- Figures */

const sum = (values: number[]) => values.reduce((total, value) => total + value, 0)

const wholePounds = new Intl.NumberFormat('en-GB', { style: 'currency', currency: 'GBP', maximumFractionDigits: 0 })
const poundsAndPence = new Intl.NumberFormat('en-GB', { style: 'currency', currency: 'GBP' })
const count = new Intl.NumberFormat('en-GB')

interface Figure {
  id: string
  label: string
  /** The page that explains the figure. */
  href: string
  now: number
  before: number
  format: Intl.NumberFormat
  /** Which way is good news: it decides the colour, the arrow only the direction. */
  better: 'more' | 'fewer'
  /** Worked out from sales, so it is missing when they are. */
  needsSales: boolean
}

function figuresOf(period: Period): Figure[] {
  const sales = sum(period.sales)
  const salesBefore = sum(period.salesBefore)
  const query = `?period=${period.id}`
  return [
    {
      id: 'sales',
      label: 'Net sales',
      href: `#sales${query}`,
      now: sales,
      before: salesBefore,
      format: wholePounds,
      better: 'more',
      needsSales: true,
    },
    {
      id: 'orders',
      label: 'Orders',
      href: `#orders${query}`,
      now: period.orders,
      before: period.ordersBefore,
      format: count,
      better: 'more',
      needsSales: false,
    },
    {
      id: 'average',
      label: 'Average order',
      href: `#sales/average-order${query}`,
      now: sales / period.orders,
      before: salesBefore / period.ordersBefore,
      format: poundsAndPence,
      better: 'more',
      needsSales: true,
    },
    {
      id: 'returns',
      label: 'Returns',
      href: `#returns${query}`,
      now: period.returns,
      before: period.returnsBefore,
      format: count,
      better: 'fewer',
      needsSales: false,
    },
  ]
}

/** How far a figure moved, in words. Under 30 of something a percentage exaggerates, so it says how many. */
function Change({ figure: { now, before, format, better } }: { figure: Figure }) {
  const few = format === count && before < 30
  const amount = few ? now - before : Math.round(((now - before) / before) * 100)
  if (amount === 0) return <>Same as before</>
  const up = amount > 0
  return (
    <>
      <span
        className={`inline-flex items-center gap-1 font-medium ${up === (better === 'more') ? 'text-success-text' : 'text-destructive-text'}`}
      >
        <Icon name={up ? 'up' : 'down'} className="size-3" />
        {up ? 'Up' : 'Down'} {Math.abs(amount)}
        {!few && '%'}
      </span>{' '}
      from {format.format(before)}
    </>
  )
}

/** The chart in a sentence, for people who do not read it off the lines. */
function chartSentence({ sales, salesBefore, labels, step }: Period) {
  const ahead = sales.filter((value, i) => value > salesBefore[i]).length
  const top = sales.indexOf(Math.max(...sales))
  const best = step === 'week' ? `the week of ${labels[top]}` : labels[top]
  return `Ahead of the period before on ${ahead} of ${sales.length} ${step}s. Best: ${best}, ${wholePounds.format(sales[top])}.`
}

/* --------------------------------------------------------------------- Screen */

const LINK =
  "[@media(pointer:coarse)]:relative [@media(pointer:coarse)]:before:absolute [@media(pointer:coarse)]:before:inset-x-0 [@media(pointer:coarse)]:before:-inset-y-3.5 [@media(pointer:coarse)]:before:content-[''] rounded-sm text-sm font-medium text-primary-text underline-offset-4 hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"

export interface DashboardScreenProps {
  state?: 'ready' | 'loading' | 'empty' | 'error'
}

export default function DashboardScreen({ state = 'ready' }: DashboardScreenProps) {
  return (
    <AppShell className="h-dvh" config={{ mobileNavPosition: 'none' }}>
      <AppShell.Sidebar className="w-56 p-3 max-md:hidden">
        <div className="mb-3 flex h-9 items-center px-3 text-sm font-semibold">Juniper Lane</div>
        <nav aria-label="Main" className="flex flex-col gap-0.5">
          {AREAS.map(({ label, href, icon }) => (
            <NavItem key={href} asChild label={label} icon={<Icon name={icon} />} selected={href === '#overview'}>
              <a href={href} />
            </NavItem>
          ))}
        </nav>
      </AppShell.Sidebar>

      <AppShell.Main>
        <AppShell.Content
          maxWidth="6xl"
          // One inset for cards, rows and table cells, so that their text starts on one line.
          className="[--inset:1rem] sm:[--inset:1.5rem] [--rfr-card-padding:var(--inset)] [--rfr-card-title-font-size:1rem] [--rfr-list-item-padding-x:var(--inset)] [--rfr-table-padding-x:var(--inset)] max-md:pb-24"
        >
          {state === 'empty' ? <NoOrdersYet /> : <Overview state={state} />}
        </AppShell.Content>
      </AppShell.Main>

      <BottomNav
        aria-label="Main"
        currentPath="#overview"
        tabs={AREAS.map(({ label, href, icon }) => ({ label, href, icon: <Icon name={icon} /> }))}
      />
    </AppShell>
  )
}

function Overview({ state }: { state: 'ready' | 'loading' | 'error' }) {
  // In a product the period belongs in the address, so that a link or a reload keeps it.
  const [periodId, setPeriodId] = React.useState('4w')
  const [salesFailed, setSalesFailed] = React.useState(state === 'error')
  React.useEffect(() => setSalesFailed(state === 'error'), [state])
  const chartTitle = React.useRef<HTMLHeadingElement>(null)
  const id = React.useId()

  const period = PERIODS.find((one) => one.id === periodId)!
  const loading = state === 'loading'

  function retrySales() {
    setSalesFailed(false)
    // The button that was pressed goes away; the focus goes to what replaces it.
    chartTitle.current?.focus()
  }

  return (
    <div className="grid gap-6" aria-busy={loading}>
      <PageHeader
        title="Overview"
        description={
          <span aria-live="polite">
            {period.range}, compared with {period.rangeBefore}. Whole days only, updated today at 06:00.
          </span>
        }
        actions={
          <SegmentedControl aria-label="Period" value={periodId} onValueChange={setPeriodId}>
            {PERIODS.map(({ id: value, name }) => (
              <SegmentedControlItem key={value} value={value}>
                {name}
              </SegmentedControlItem>
            ))}
          </SegmentedControl>
        }
      />
      <p role="status" className="sr-only">
        {loading ? 'Loading the figures' : ''}
      </p>

      <StatGrid
        aria-label="Key numbers"
        variant="card"
        layout="label-first"
        columns={4}
        className="max-sm:grid-cols-2"
        items={figuresOf(period).map((figure) => {
          const missing = salesFailed && figure.needsSales
          return {
            id: figure.id,
            props: { className: 'relative hover:[--rfr-stat-grid-card-bg:hsl(var(--muted))]' },
            // The link covers its whole card.
            label: (
              <a
                href={figure.href}
                className="outline-none after:absolute after:inset-0 after:rounded-[var(--radius)] focus-visible:after:outline-2 focus-visible:after:outline-ring"
              >
                {figure.label}
              </a>
            ),
            value: loading ? (
              <Skeleton width="60%" height="1.875rem" />
            ) : missing ? (
              <span aria-hidden="true">–</span>
            ) : (
              figure.format.format(figure.now)
            ),
            description: loading ? (
              <Skeleton shape="text" width="80%" />
            ) : missing ? (
              'Could not be loaded'
            ) : (
              <Change figure={figure} />
            ),
          }
        })}
      />

      <div className="grid gap-6 xl:grid-cols-3">
        {/* Before the chart, so that on a phone what needs a person comes first. */}
        <Card asChild className="overflow-hidden xl:col-start-3 xl:row-start-1">
          <section aria-labelledby={`${id}-attention`}>
            <CardHeader>
              <CardTitle as="h2" id={`${id}-attention`}>
                Needs attention
              </CardTitle>
              <CardDescription>Open now, whatever the period.</CardDescription>
            </CardHeader>
            {loading ? (
              <div aria-hidden="true">
                {ATTENTION.map(({ href }) => (
                  <LoadingLines key={href} className="min-h-15 border-t border-border-subtle px-[var(--inset)]" />
                ))}
              </div>
            ) : ATTENTION.length === 0 ? (
              <CardContent className="text-sm">Nothing needs you now.</CardContent>
            ) : (
              <ul className="m-0 list-none p-0">
                {ATTENTION.map(({ title, consequence, href, icon }) => (
                  <li key={href} className="flex border-t border-border-subtle">
                    <a href={href} className={`${listItemContentVariants({ interactive: 'true' })} hover:bg-muted`}>
                      <Icon name={icon} className={`size-5 shrink-0 ${icon === 'late' ? 'text-warning-text' : 'text-muted-foreground'}`} />
                      <span className="min-w-0 flex-1 text-sm">
                        <span className="block font-medium">{title}</span>
                        <span className="block text-muted-foreground">{consequence}</span>
                      </span>
                      <Icon name="next" className="size-4 shrink-0 text-muted-foreground rtl:-scale-x-100" />
                    </a>
                  </li>
                ))}
              </ul>
            )}
          </section>
        </Card>

        <Card asChild className="min-w-0 xl:col-span-2 xl:col-start-1 xl:row-start-1">
          <section aria-labelledby={`${id}-sales`}>
            <CardHeader>
              <div className="flex items-baseline justify-between gap-4">
                <CardTitle as="h2" id={`${id}-sales`} ref={chartTitle} tabIndex={-1}>
                  Net sales by {period.step}
                </CardTitle>
                <a href={`#sales?period=${period.id}`} className={`${LINK} shrink-0`}>
                  Sales report
                </a>
              </div>
              {loading ? (
                <Skeleton shape="text" width="60%" />
              ) : (
                !salesFailed && <CardDescription>{chartSentence(period)}</CardDescription>
              )}
            </CardHeader>
            <CardContent>
              {loading ? (
                <Skeleton width="100%" height={310} />
              ) : salesFailed ? (
                <EmptyState
                  role="alert"
                  tone="danger"
                  icon={<Icon name="late" />}
                  title="Sales could not be loaded"
                  description="Everything else on this page is up to date."
                  actions={
                    <Button variant="outline" onClick={retrySales}>
                      Try again
                    </Button>
                  }
                />
              ) : (
                <LineChart
                  height={280}
                  ariaLabel={`Net sales by ${period.step}, ${period.range} and ${period.rangeBefore}`}
                  labels={period.labels}
                  series={[
                    { id: 'now', name: period.range, data: period.sales },
                    { id: 'before', name: period.rangeBefore, data: period.salesBefore, color: 'hsl(var(--muted-foreground))' },
                  ]}
                  formatValue={(value) => wholePounds.format(value)}
                />
              )}
            </CardContent>
          </section>
        </Card>
      </div>

      <Card asChild className="overflow-hidden">
        <section aria-labelledby={`${id}-orders`}>
          <CardHeader>
            <div className="flex items-baseline justify-between gap-4">
              <CardTitle as="h2" id={`${id}-orders`}>
                Latest orders
              </CardTitle>
              <a href={`#orders?period=${period.id}`} className={`${LINK} shrink-0`}>
                See all {count.format(period.orders)} orders
              </a>
            </div>
          </CardHeader>
          <Table
            aria-labelledby={`${id}-orders`}
            // On a phone the columns move together; the outer edges stay in line with the heading.
            className="max-sm:[--rfr-table-padding-x:0.5rem] max-sm:[&_:is(th,td):first-child]:ps-[var(--inset)] max-sm:[&_:is(th,td):last-child]:pe-[var(--inset)]"
          >
            <TableHeader>
              <TableRow>
                <TableHead>Order</TableHead>
                <TableHead className="max-sm:hidden">Placed</TableHead>
                <TableHead>Status</TableHead>
                <TableHead align="end">Total</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {LATEST_ORDERS.map(({ id: order, customer, placed, status, total }) =>
                loading ? (
                  <TableRow key={order} aria-hidden="true">
                    <TableCell colSpan={4}>
                      <LoadingLines className="h-10" />
                    </TableCell>
                  </TableRow>
                ) : (
                  <TableRow key={order}>
                    <TableCell>
                      <a
                        href={`#order-${order}`}
                        className="group rounded-sm focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
                      >
                        <span className="block font-medium underline-offset-4 group-hover:underline">{customer}</span>
                        <span className="block text-muted-foreground">Order {order}</span>
                      </a>
                    </TableCell>
                    <TableCell className="text-muted-foreground max-sm:hidden">{placed}</TableCell>
                    <TableCell>
                      <StatusBadge label={status} variant={status === 'Refund asked' ? 'warning' : 'secondary'} />
                    </TableCell>
                    <TableCell align="end" numeric>
                      {poundsAndPence.format(total)}
                    </TableCell>
                  </TableRow>
                ),
              )}
            </TableBody>
          </Table>
        </section>
      </Card>
    </div>
  )
}

/** Before the first order there is nothing to compare: one step forward, not a page of zeros. */
function NoOrdersYet() {
  return (
    <div className="grid gap-6">
      <PageHeader title="Overview" />
      <EmptyState
        bordered
        icon={<Icon name="orders" />}
        title="No orders yet"
        description="Sales, orders and anything that needs you show here from the first order on. To get one, the shop needs something to sell."
        actions={
          <Button asChild>
            <a href="#products/new">Add a product</a>
          </Button>
        }
      />
    </div>
  )
}

/** A row that is still loading, two lines in the height of the row to come. */
function LoadingLines({ className }: { className: string }) {
  return (
    <div className={`grid content-center gap-2 ${className}`}>
      <Skeleton shape="text" width="45%" />
      <Skeleton shape="text" width="65%" />
    </div>
  )
}

const ICONS = {
  overview: 'M3 21h18M6 21v-8M12 21V4M18 21V10',
  orders: 'M6 8h12l1 13H5L6 8ZM9 8V7a3 3 0 0 1 6 0v1',
  products: 'm12 3 8 4.5v9L12 21l-8-4.5v-9L12 3ZM4 7.5l8 4.5 8-4.5M12 12v9',
  customers:
    'M9 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7ZM2.5 20a6.5 6.5 0 0 1 13 0M16 4.3a3.5 3.5 0 0 1 0 6.4M18 14.2a6.5 6.5 0 0 1 3.5 5.8',
  payouts: 'm12 3 9 5v2H3V8l9-5ZM5 10v8M10 10v8M14 10v8M19 10v8M3 21h18',
  late: 'M12 4 2.5 20h19L12 4ZM12 10v4M12 17h.01',
  refund: 'M9 14 4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3',
  next: 'm9 6 6 6-6 6',
  up: 'M12 19V5M6 11l6-6 6 6',
  down: 'M12 5v14M6 13l6 6 6-6',
}

type IconName = keyof typeof ICONS

function Icon({ name, className }: { name: IconName; className?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className ?? 'size-5'}
    >
      <path d={ICONS[name]} />
    </svg>
  )
}
