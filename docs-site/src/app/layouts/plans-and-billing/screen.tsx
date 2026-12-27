'use client'

import { useEffect, useId, useRef, useState, type ReactNode } from 'react'
import {
  Badge,
  Button,
  Callout,
  CalloutContent,
  CalloutDescription,
  Card,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  EmptyState,
  Field,
  IconButton,
  Input,
  PageHeader,
  PricingCard,
  ProgressBar,
  SegmentedControl,
  SegmentedControlItem,
  Skeleton,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@refraction-ui/react'

/* ------------------------------------------------------------------ */
/*  Sample data. Amounts are in cents and include tax.                 */
/* ------------------------------------------------------------------ */

type PlanId = 'basic' | 'team' | 'business'
type Interval = 'month' | 'year'

interface Plan {
  name: string
  /** Per seat and month. A year costs ten of them. */
  price: number
  /** GB */
  storage: number
  /** Active projects; null is no limit. */
  projects: number | null
  /** What it has on top of the plan before it. */
  extras: string[]
}

/** From the smallest to the largest. */
const planOrder: PlanId[] = ['basic', 'team', 'business']

const plans: Record<PlanId, Plan> = {
  basic: { name: 'Basic', price: 600, storage: 20, projects: 10, extras: ['Comments and sharing'] },
  team: { name: 'Team', price: 1200, storage: 100, projects: 25, extras: ['Shared templates'] },
  business: { name: 'Business', price: 2400, storage: 1000, projects: null, extras: ['Single sign-on', 'Audit log'] },
}

interface Choice {
  plan: PlanId
  interval: Interval
  seats: number
}

interface Subscription extends Choice {
  renews: string
  /** The part of the paid period that is still to come, 0 to 1. */
  left: number
}

interface PaymentCard {
  last4: string
  expires: string
}

interface Invoice {
  number: string
  date: string
  about: string
  amount: number
  status: 'Paid' | 'Unpaid'
}

const today = '15 February 2027'
const oneMonthOn = '15 March 2027'
const oneYearOn = '15 February 2028'
const billingEmail = 'accounts@harbourstreet.example'
const maxSeats = 500

const currentSubscription: Subscription = {
  plan: 'team',
  interval: 'month',
  seats: 8,
  renews: '1 March 2027',
  left: 14 / 28,
}

const currentCard: PaymentCard = { last4: '4242', expires: '08/2028' }
const sampleCard: PaymentCard = { last4: '1881', expires: '11/2029' }

const pastInvoices: Invoice[] = [
  { number: 'INV-1042', date: '1 February 2027', about: 'Team, 8 seats, February', amount: 9600, status: 'Paid' },
  { number: 'INV-1037', date: '12 January 2027', about: '1 more seat, 12 to 31 January', amount: 774, status: 'Paid' },
  { number: 'INV-1031', date: '1 January 2027', about: 'Team, 7 seats, January', amount: 8400, status: 'Paid' },
  { number: 'INV-1019', date: '1 December 2026', about: 'Team, 7 seats, December', amount: 8400, status: 'Paid' },
  { number: 'INV-1008', date: '1 November 2026', about: 'Team, 7 seats, November', amount: 8400, status: 'Paid' },
  { number: 'INV-1001', date: '1 October 2026', about: 'Team, 5 seats, October', amount: 6000, status: 'Paid' },
]

const usageNow = { members: 7, storage: 64, projects: 22 }
const usageInTrial = { members: 2, storage: 3, projects: 1 }
const trialSeats = 10

/* ------------------------------------------------------------------ */
/*  What a change costs                                                */
/* ------------------------------------------------------------------ */

interface Quote {
  /** Whether the change starts at once or when the paid period ends. */
  starts: 'now' | 'later'
  today: number
  why: string
  /** The date of the next full charge, and what it is from then on. */
  from: string
  total: number
}

const priceOf = (plan: PlanId, interval: Interval) => plans[plan].price * (interval === 'year' ? 10 : 1)
const totalOf = ({ plan, interval, seats }: Choice) => priceOf(plan, interval) * seats

/**
 * More starts now and costs the difference for the days left. Less starts at
 * the renewal, because those days are paid. Work this out on your server and
 * send the result here: the amount shown must be the amount charged.
 */
function quoteFor(current: Subscription | null, next: Choice): Quote {
  const total = totalOf(next)
  if (!current) {
    return {
      starts: 'now',
      today: total,
      why: `The first ${next.interval}`,
      from: next.interval === 'year' ? oneYearOn : oneMonthOn,
      total,
    }
  }
  const less =
    planOrder.indexOf(next.plan) < planOrder.indexOf(current.plan) ||
    next.seats < current.seats ||
    (current.interval === 'year' && next.interval === 'month')
  if (less) {
    return { starts: 'later', today: 0, why: `You have paid until ${current.renews}`, from: current.renews, total }
  }
  const paid = totalOf(current)
  if (current.interval === next.interval) {
    return {
      starts: 'now',
      today: Math.round((total - paid) * current.left),
      why: `The difference in price until ${current.renews}`,
      from: current.renews,
      total,
    }
  }
  const unused = Math.round(paid * current.left)
  return {
    starts: 'now',
    today: total - unused,
    why: `${money(total)} for the year, less ${money(unused)} for the days left on monthly billing`,
    from: oneYearOn,
    total,
  }
}

/** What people notice after a change of plan, with their own numbers in it. */
function changesFor(current: PlanId | null, next: PlanId, usage: typeof usageNow): string[] {
  if (!current) return featuresOf(next)
  if (current === next) return []
  const plan = plans[next]
  const before = plans[current]
  const from = planOrder.indexOf(current)
  const to = planOrder.indexOf(next)
  if (to > from) {
    return [
      `${storageText(plan.storage)} of storage instead of ${storageText(before.storage)}`,
      `${projectsText(plan.projects)} instead of ${before.projects}`,
      ...planOrder.slice(from + 1, to + 1).flatMap((id) => plans[id].extras),
    ]
  }
  return [
    usage.storage > plan.storage
      ? `You use ${storageText(usage.storage)} and ${plan.name} includes ${storageText(plan.storage)}. Every file stays and can be opened. New uploads wait until you are under ${storageText(plan.storage)}.`
      : `${storageText(plan.storage)} of storage instead of ${storageText(before.storage)}`,
    plan.projects !== null && usage.projects > plan.projects
      ? `You have ${usage.projects} active projects and ${plan.name} includes ${plan.projects}. All of them stay open. You can start a new one when you are under ${plan.projects}.`
      : `${projectsText(plan.projects)} instead of ${before.projects ?? 'any number'}`,
    ...planOrder.slice(to + 1, from + 1).flatMap((id) => plans[id].extras.map((extra) => `No ${extra.toLowerCase()}`)),
  ]
}

/* ------------------------------------------------------------------ */
/*  Words                                                              */
/* ------------------------------------------------------------------ */

const dollars = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })
const wholeDollars = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 })

const money = (cents: number) => dollars.format(cents / 100)
const price = (cents: number) => wholeDollars.format(cents / 100)
const count = (amount: number, word: string) => `${amount} ${word}${amount === 1 ? '' : 's'}`
const storageText = (gb: number) => (gb >= 1000 ? `${gb / 1000} TB` : `${gb} GB`)
const projectsText = (limit: number | null) => (limit === null ? 'Any number of active projects' : `${limit} active projects`)
const cardText = (card: PaymentCard) => `card ending in ${card.last4}`

function featuresOf(id: PlanId): string[] {
  const plan = plans[id]
  const smaller = planOrder[planOrder.indexOf(id) - 1]
  return [
    `${storageText(plan.storage)} of storage`,
    projectsText(plan.projects),
    ...(smaller ? [`Everything in ${plans[smaller].name}`] : []),
    ...plan.extras,
  ]
}

/* ------------------------------------------------------------------ */
/*  The screen                                                         */
/* ------------------------------------------------------------------ */

type ScreenState = 'ready' | 'loading' | 'empty' | 'error'
type ListStatus = 'ready' | 'loading' | 'failed'
type OpenDialog = { kind: 'plan'; choice: Choice } | { kind: 'seats' } | { kind: 'card' } | { kind: 'cancel' }

/**
 * Plan, usage, card and invoices of one workspace. `empty` is a trial that has
 * never paid. `error` is a payment that failed, and a list of invoices that did
 * not load: the two things that go wrong here, each said in its own place.
 */
export default function PlansAndBillingScreen({ state = 'ready' }: { state?: ScreenState }) {
  // Another state starts the sample again.
  return <Screen key={state} state={state} />
}

function Screen({ state }: { state: ScreenState }) {
  const trial = state === 'empty'
  const usage = trial ? usageInTrial : usageNow

  // Give the plans their own address in your app, so that Back and links work.
  const [view, setView] = useState<'overview' | 'plans'>('overview')
  const [dialog, setDialog] = useState<OpenDialog | null>(null)
  const [busy, setBusy] = useState(false)
  const [notice, setNotice] = useState<string | null>(null)

  const [subscription, setSubscription] = useState(trial ? null : currentSubscription)
  const [scheduled, setScheduled] = useState<Choice | null>(null)
  const [ending, setEnding] = useState(false)
  const [card, setCard] = useState(trial ? null : currentCard)
  const [retried, setRetried] = useState(false)
  const [invoices, setInvoices] = useState<Invoice[]>(() => {
    if (trial) return []
    if (state !== 'error') return pastInvoices
    const [february, ...older] = pastInvoices
    return [{ ...february, status: 'Unpaid' }, ...older]
  })

  const [invoicesStatus, setInvoicesStatus] = useState<ListStatus>(state === 'error' ? 'failed' : 'ready')

  const unpaid = invoices.find((invoice) => invoice.status === 'Unpaid')

  const cancelHeading = useId()
  const titleRef = useRef<HTMLSpanElement>(null)
  const noticeRef = useRef<HTMLDivElement>(null)
  const moved = useRef(false)
  const timers = useRef<number[]>([])

  useEffect(() => () => timers.current.forEach((timer) => window.clearTimeout(timer)), [])

  // The button that was pressed is gone, so the focus goes to what took its place.
  useEffect(() => {
    if (moved.current) titleRef.current?.focus()
  }, [view])
  useEffect(() => {
    if (notice) noticeRef.current?.focus()
  }, [notice])

  function go(next: 'overview' | 'plans') {
    moved.current = true
    setNotice(null)
    setView(next)
  }

  /** Stands in for a request to your server. */
  function request(done: () => void) {
    timers.current.push(window.setTimeout(done, 500))
  }

  /** The dialog stays open until the server has answered. */
  function send(done: () => void) {
    setBusy(true)
    setNotice(null)
    request(() => {
      setBusy(false)
      setDialog(null)
      done()
    })
  }

  function charge(about: string, amount: number) {
    setInvoices((all) => [
      { number: `INV-${all[0] ? Number(all[0].number.slice(4)) + 1 : 1001}`, date: today, about, amount, status: 'Paid' },
      ...all,
    ])
  }

  function change(next: Choice) {
    const quote = quoteFor(subscription, next)
    const plan = plans[next.plan].name
    const payWith = card ?? sampleCard
    send(() => {
      moved.current = true
      setView('overview')
      if (quote.starts === 'later') {
        setScheduled(next)
        setNotice(
          `${plan} with ${count(next.seats, 'seat')} starts on ${quote.from}, for ${money(quote.total)} a ${next.interval}. Nothing changes and nothing is charged before then.`,
        )
        return
      }
      setScheduled(null)
      setCard(payWith)
      setSubscription({
        ...next,
        renews: quote.from,
        left: subscription && subscription.interval === next.interval ? subscription.left : 1,
      })
      charge(`${plan}, ${count(next.seats, 'seat')}, from ${today}`, quote.today)
      setNotice(
        `You are on ${plan} with ${count(next.seats, 'seat')}. ${money(quote.today)} was charged to the ${cardText(payWith)}.`,
      )
    })
  }

  function saveCard() {
    send(() => {
      setCard(sampleCard)
      setRetried(false)
      if (unpaid) {
        setInvoices((all) => all.map((invoice) => ({ ...invoice, status: 'Paid' })))
        setNotice(`The February invoice is paid. ${money(unpaid.amount)} was charged to the ${cardText(sampleCard)}.`)
      } else {
        setNotice(`Your next charges go to the ${cardText(sampleCard)}. Nothing was charged today.`)
      }
    })
  }

  function cancelPlan() {
    if (!subscription) return
    send(() => {
      setScheduled(null)
      setEnding(true)
      setNotice(`${plans[subscription.plan].name} ends on ${subscription.renews}. You can resume it until then.`)
    })
  }

  function resume() {
    if (!subscription) return
    setEnding(false)
    setNotice(
      `${plans[subscription.plan].name} carries on. The next charge is ${money(totalOf(subscription))} on ${subscription.renews}.`,
    )
  }

  function undoScheduled() {
    if (!subscription) return
    setScheduled(null)
    setNotice(`You stay on ${plans[subscription.plan].name} with ${count(subscription.seats, 'seat')}.`)
  }

  /** "Keep Team" also takes back a move to another plan that is waiting. */
  function keepPlan() {
    go('overview')
    if (scheduled && (scheduled.plan !== subscription?.plan || scheduled.interval !== subscription.interval)) {
      undoScheduled()
    }
  }

  function loadInvoices() {
    setInvoicesStatus('loading')
    request(() => setInvoicesStatus('ready'))
  }

  return (
    // The widths below are those of this element, so the screen fits beside any side navigation.
    <main className="@container bg-background text-foreground">
      <div className="mx-auto flex max-w-5xl flex-col gap-8 px-4 py-6 @2xl:px-6 @5xl:px-8 @5xl:py-8">
        <div className="flex flex-col items-start gap-2">
          {view === 'plans' && (
            <Button variant="ghost" size="sm" touchTarget className="-ml-3" onClick={() => go('overview')}>
              <Icon path="M19 12H5M12 19l-7-7 7-7" />
              Plan and billing
            </Button>
          )}
          <PageHeader
            title={
              <span ref={titleRef} tabIndex={-1} className="outline-none">
                {view === 'plans' ? (subscription ? 'Change plan' : 'Choose a plan') : 'Plan and billing'}
              </span>
            }
            description={
              view === 'plans'
                ? 'You see what a change costs, and confirm it, before anything is charged.'
                : 'Harbour Street Architects. Amounts are in US dollars and include tax.'
            }
          />
        </div>

        {state === 'loading' && <Loading />}

        {state !== 'loading' && view === 'plans' && (
          <PlanChoice
            subscription={subscription}
            seats={subscription?.seats ?? usage.members}
            onKeep={keepPlan}
            onChoose={(choice) => setDialog({ kind: 'plan', choice })}
          />
        )}

        {state !== 'loading' && view === 'overview' && (
          <>
            {notice && (
              <Callout ref={noticeRef} variant="success" role="status" tabIndex={-1} className="outline-none">
                <CalloutContent>{notice}</CalloutContent>
              </Callout>
            )}

            {unpaid && card && (
              <Callout variant="destructive">
                <CalloutContent>
                  <h2 className="font-semibold">Your February payment did not go through</h2>
                  <CalloutDescription>
                    {retried
                      ? `The bank declined the ${cardText(card)} again. Use another card, or ask your bank why.`
                      : `The bank declined the ${cardText(card)} for ${money(unpaid.amount)}. We try it again on 18 February 2027.`}{' '}
                    If the invoice is still unpaid on 22 February 2027, the workspace becomes read-only. Nothing is
                    deleted.
                  </CalloutDescription>
                  <div className="mt-3 flex flex-wrap gap-2">
                    <Button size="sm" touchTarget disabled={busy} onClick={() => setDialog({ kind: 'card' })}>
                      Change card
                    </Button>
                    <Button
                      size="sm" touchTarget
                      variant="outline"
                      loading={busy && !dialog}
                      onClick={() => send(() => setRetried(true))}
                    >
                      Try this card again
                    </Button>
                  </div>
                </CalloutContent>
              </Callout>
            )}

            <div className="grid gap-4 @3xl:grid-cols-5 @3xl:gap-6">
              <PlanCard
                subscription={subscription}
                scheduled={scheduled}
                ending={ending}
                unpaid={Boolean(unpaid)}
                onChange={() => go('plans')}
                onResume={resume}
                onUndo={undoScheduled}
              />
              <NextCharge
                subscription={subscription}
                scheduled={scheduled}
                ending={ending}
                unpaid={unpaid}
                card={card}
                onChangeCard={() => setDialog({ kind: 'card' })}
              />
            </div>

            <Usage
              usage={usage}
              plan={plans[subscription?.plan ?? 'team']}
              seats={subscription?.seats ?? trialSeats}
              seatsNote={unpaid && !ending ? 'You can change seats once the February invoice is paid.' : undefined}
              onChangeSeats={subscription && !ending ? () => setDialog({ kind: 'seats' }) : undefined}
            />

            <Invoices invoices={invoices} status={invoicesStatus} onRetry={loadInvoices} />

            {subscription && !ending && (
              <section
                aria-labelledby={cancelHeading}
                className="flex flex-col items-start gap-4 border-t border-border pt-8 @2xl:flex-row @2xl:justify-between @2xl:gap-8"
              >
                <div className="max-w-xl">
                  <h2 id={cancelHeading} className="text-lg font-semibold">
                    Cancel plan
                  </h2>
                  <p className="mt-1 text-sm text-muted-foreground">
                    {plans[subscription.plan].name} stays on until {subscription.renews}. After that the workspace is
                    read-only, and your files are kept for 90 days.
                  </p>
                </div>
                <Button variant="outline" onClick={() => setDialog({ kind: 'cancel' })}>
                  Cancel plan
                </Button>
              </section>
            )}
          </>
        )}
      </div>

      {dialog?.kind === 'plan' && (
        <PlanDialog
          current={subscription}
          next={dialog.choice}
          card={card}
          scheduled={scheduled}
          usage={usage}
          busy={busy}
          onClose={() => setDialog(null)}
          onConfirm={() => change(dialog.choice)}
        />
      )}
      {dialog?.kind === 'seats' && subscription && card && (
        <SeatsDialog
          current={subscription}
          members={usage.members}
          card={card}
          scheduled={scheduled}
          busy={busy}
          onClose={() => setDialog(null)}
          onConfirm={(seats) => change({ plan: subscription.plan, interval: subscription.interval, seats })}
        />
      )}
      {dialog?.kind === 'card' && (
        <Modal
          title="Change card"
          description={
            unpaid
              ? `The ${money(unpaid.amount)} for February is charged to the new card when you save it.`
              : 'The new card is used from the next charge on. Nothing is charged today.'
          }
          busy={busy}
          onClose={() => setDialog(null)}
          footer={
            <Button loading={busy} onClick={saveCard}>
              {unpaid ? `Save card and pay ${money(unpaid.amount)}` : 'Save card'}
            </Button>
          }
        >
          <CardForm />
        </Modal>
      )}
      {dialog?.kind === 'cancel' && subscription && (
        <Modal
          title={`Cancel ${plans[subscription.plan].name}?`}
          description={`Everything works as now until ${subscription.renews}, and you can resume the plan until then.`}
          cancelLabel={`Keep ${plans[subscription.plan].name}`}
          busy={busy}
          onClose={() => setDialog(null)}
          footer={
            <Button loading={busy} onClick={cancelPlan}>
              Cancel plan
            </Button>
          }
        >
          <BulletList
            items={[
              `After ${subscription.renews} everyone can still open and download files, but not add or change them.`,
              'Files are kept for 90 days after that, then deleted.',
              unpaid
                ? `The ${money(unpaid.amount)} for February is still to be paid. Nothing is charged after it.`
                : `Nothing more is charged. What you have paid until ${subscription.renews} is not refunded.`,
            ]}
          />
        </Modal>
      )}
    </main>
  )
}

/* ------------------------------------------------------------------ */
/*  Overview                                                           */
/* ------------------------------------------------------------------ */

function PlanCard({
  subscription,
  scheduled,
  ending,
  unpaid,
  onChange,
  onResume,
  onUndo,
}: {
  subscription: Subscription | null
  scheduled: Choice | null
  ending: boolean
  unpaid: boolean
  onChange: () => void
  onResume: () => void
  onUndo: () => void
}) {
  const heading = useId()
  return (
    <Card asChild padding="default" className="flex flex-col gap-5 @3xl:col-span-3">
      <section aria-labelledby={heading}>
        <div>
          <h2 id={heading} className="text-sm font-medium text-muted-foreground">
            Current plan
          </h2>
          <p className="mt-1 text-2xl font-semibold tracking-tight">
            {subscription ? plans[subscription.plan].name : 'Team trial'}
          </p>
          <p className="mt-1 text-sm text-muted-foreground">
            {!subscription
              ? 'Free until 28 February 2027. After that the workspace is read-only until you choose a plan. You are not charged unless you do.'
              : ending
                ? `Ends on ${subscription.renews}. You can resume it until then.`
                : `${count(subscription.seats, 'seat')} at ${price(priceOf(subscription.plan, subscription.interval))} a ${subscription.interval}. Renews on ${subscription.renews}.`}
          </p>
        </div>

        {subscription && scheduled && (
          <div className="flex flex-wrap items-center justify-between gap-x-4 gap-y-2 rounded-lg bg-muted px-4 py-3 text-sm">
            <p>
              Changes to {plans[scheduled.plan].name} with {count(scheduled.seats, 'seat')}, billed{' '}
              {scheduled.interval === 'year' ? 'yearly' : 'monthly'}, on {subscription.renews}.
            </p>
            <Button variant="outline" size="sm" touchTarget onClick={onUndo}>
              Undo this change
            </Button>
          </div>
        )}

        <div className="mt-auto flex flex-wrap items-center gap-x-4 gap-y-2">
          {ending ? (
            <Button variant={unpaid ? 'outline' : 'default'} onClick={onResume}>
              Resume plan
            </Button>
          ) : (
            <Button variant={unpaid ? 'outline' : 'default'} disabled={unpaid} onClick={onChange}>
              {subscription ? 'Change plan' : 'Choose a plan'}
            </Button>
          )}
          {unpaid && !ending && (
            <p className="text-sm text-muted-foreground">You can change plan once the February invoice is paid.</p>
          )}
        </div>
      </section>
    </Card>
  )
}

function NextCharge({
  subscription,
  scheduled,
  ending,
  unpaid,
  card,
  onChangeCard,
}: {
  subscription: Subscription | null
  scheduled: Choice | null
  ending: boolean
  unpaid: Invoice | undefined
  card: PaymentCard | null
  onChangeCard: () => void
}) {
  const heading = useId()
  const next = subscription && !ending ? (scheduled ?? subscription) : null
  const regular = subscription && next ? `${money(totalOf(next))} on ${subscription.renews}` : null
  return (
    <Card asChild padding="default" className="flex flex-col gap-5 @3xl:col-span-2">
      <section aria-labelledby={heading}>
        <div>
          <h2 id={heading} className="text-sm font-medium text-muted-foreground">
            Next charge
          </h2>
          <p className="mt-1 text-2xl font-semibold tracking-tight tabular-nums">
            {unpaid ? money(unpaid.amount) : next ? money(totalOf(next)) : 'Nothing due'}
          </p>
          <p className="mt-1 text-sm text-muted-foreground">
            {unpaid
              ? `On 18 February 2027, for the February invoice. ${regular ? `Then ${regular}.` : 'Nothing after that.'}`
              : subscription && next
                ? `On ${subscription.renews}, for ${count(next.seats, 'seat')} on ${plans[next.plan].name}.`
                : subscription
                  ? 'Your plan ends and is not renewed.'
                  : 'The trial needs no card.'}
          </p>
        </div>
        {card && (
          <div className="mt-auto flex flex-wrap items-center justify-between gap-x-4 gap-y-3 border-t border-border pt-4 text-sm">
            <p>
              Card ending in {card.last4}
              <span className="block text-muted-foreground">Expires {card.expires}</span>
            </p>
            {/* With an unpaid invoice this is the main action, in the message at the top. */}
            {!unpaid && (
              <Button variant="outline" size="sm" touchTarget onClick={onChangeCard}>
                Change card
              </Button>
            )}
          </div>
        )}
      </section>
    </Card>
  )
}

function Usage({
  usage,
  plan,
  seats,
  seatsNote,
  onChangeSeats,
}: {
  usage: typeof usageNow
  plan: Plan
  seats: number
  /** Why the seats cannot be changed now. */
  seatsNote?: string
  onChangeSeats?: () => void
}) {
  const heading = useId()
  return (
    <section aria-labelledby={heading} className="flex flex-col gap-4">
      <h2 id={heading} className="text-lg font-semibold">
        Usage
      </h2>
      <Card padding="default" className="grid gap-8 @2xl:grid-cols-3">
        <Meter
          label="Seats"
          used={usage.members}
          limit={seats}
          text={`${usage.members} of ${seats}`}
          note={usage.members < seats ? `${count(seats - usage.members, 'seat')} free` : 'All seats are taken'}
        >
          {onChangeSeats && (
            <Button variant="outline" size="sm" touchTarget className="mt-3" disabled={Boolean(seatsNote)} onClick={onChangeSeats}>
              Change seats
            </Button>
          )}
          {onChangeSeats && seatsNote && <p className="mt-2 text-sm text-muted-foreground">{seatsNote}</p>}
        </Meter>
        <Meter
          label="Storage"
          used={usage.storage}
          limit={plan.storage}
          text={`${storageText(usage.storage)} of ${storageText(plan.storage)}`}
          note={`${storageText(plan.storage - usage.storage)} left`}
          warn
        />
        <Meter
          label="Active projects"
          used={usage.projects}
          limit={plan.projects}
          text={plan.projects === null ? `${usage.projects}` : `${usage.projects} of ${plan.projects}`}
          note={plan.projects === null ? 'No limit on Business' : `${count(plan.projects - usage.projects, 'project')} left`}
          warn
        />
      </Card>
    </section>
  )
}

function Meter({
  label,
  used,
  limit,
  text,
  note,
  warn = false,
  children,
}: {
  label: string
  used: number
  limit: number | null
  text: string
  note: string
  /** Say so from four fifths of the limit on. */
  warn?: boolean
  children?: ReactNode
}) {
  const near = warn && limit !== null && used >= limit * 0.8
  return (
    <div className="flex flex-col items-start">
      <div className="flex w-full flex-wrap items-baseline justify-between gap-x-3">
        <h3 className="text-sm font-medium">{label}</h3>
        <p className="text-sm tabular-nums">{text}</p>
      </div>
      {limit !== null && (
        <ProgressBar
          value={used}
          max={limit}
          size="sm"
          aria-label={label}
          aria-valuetext={text}
          className={near ? 'mt-2 w-full [--rfr-progress-display-bar-bg:hsl(var(--warning))]' : 'mt-2 w-full'}
        />
      )}
      <p className={near ? 'mt-2 text-sm text-warning-text' : 'mt-2 text-sm text-muted-foreground'}>
        {near ? `Nearly full: ${note}` : note}
      </p>
      {children}
    </div>
  )
}

function Invoices({
  invoices,
  status,
  onRetry,
}: {
  invoices: Invoice[]
  status: ListStatus
  onRetry?: () => void
}) {
  const heading = useId()
  return (
    <section aria-labelledby={heading} aria-busy={status === 'loading'} className="flex flex-col gap-4">
      <div>
        <h2 id={heading} className="text-lg font-semibold">
          Invoices
        </h2>
        <p className="mt-1 text-sm break-words text-muted-foreground">We email each one to {billingEmail}.</p>
      </div>
      {status === 'failed' ? (
        <EmptyState
          role="alert"
          bordered
          tone="danger"
          icon={<Icon path="M12 8v5M12 16.5h.01M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18Z" size={24} />}
          title="Invoices could not be loaded"
          description="Check your connection and try again. Your plan and your payments are not affected."
          actions={
            <Button variant="outline" onClick={onRetry}>
              Try again
            </Button>
          }
        />
      ) : status === 'ready' && invoices.length === 0 ? (
        <EmptyState
          bordered
          icon={<Icon path="M6 3h12v18l-3-2-3 2-3-2-3 2ZM9 8h6M9 12h6" size={24} />}
          title="No invoices yet"
          description="Each payment gets one, and you can download it here."
        />
      ) : (
        <Card className="overflow-hidden">
          <Table aria-label="Invoices">
            <TableHeader>
              <TableRow>
                <TableHead>Date</TableHead>
                <TableHead className={wideCell}>For</TableHead>
                <TableHead align="end">Amount</TableHead>
                <TableHead className={wideCell}>Status</TableHead>
                <TableHead align="end">
                  <span className="sr-only">Download</span>
                </TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {status === 'loading'
                ? Array.from({ length: 6 }, (_, row) => <InvoicePlaceholder key={row} />)
                : invoices.map((invoice) => <InvoiceRow key={invoice.number} invoice={invoice} />)}
            </TableBody>
          </Table>
        </Card>
      )}
    </section>
  )
}

/** A phone has no room for these. What they say is under the date and the amount there. */
const wideCell = 'hidden @2xl:table-cell'

function InvoiceRow({ invoice }: { invoice: Invoice }) {
  const text = `Invoice ${invoice.number}\n${invoice.date}\n${invoice.about}\n${money(invoice.amount)}, tax included\n${invoice.status}\n`
  return (
    <TableRow>
      <TableCell>
        {invoice.date}
        <span className="block text-muted-foreground">{invoice.number}</span>
        <span className="block text-muted-foreground @2xl:hidden">{invoice.about}</span>
      </TableCell>
      <TableCell className={wideCell}>{invoice.about}</TableCell>
      <TableCell align="end" numeric>
        {money(invoice.amount)}
        <span className="mt-1 block @2xl:hidden">
          <InvoiceStatus status={invoice.status} />
        </span>
      </TableCell>
      <TableCell className={wideCell}>
        <InvoiceStatus status={invoice.status} />
      </TableCell>
      <TableCell align="end">
        {/* Link to the PDF on your server here. */}
        <Button asChild variant="ghost" size="sm" touchTarget>
          <a
            href={`data:text/plain;charset=utf-8,${encodeURIComponent(text)}`}
            download={`${invoice.number}.txt`}
            aria-label={`Download ${invoice.number}`}
          >
            <Icon path="M12 3v12M7 10l5 5 5-5M5 21h14" />
            <span className="hidden @2xl:inline">Download</span>
          </a>
        </Button>
      </TableCell>
    </TableRow>
  )
}

function InvoicePlaceholder() {
  return (
    <TableRow>
      <TableCell>
        <Skeleton shape="text" width={112} height={16} className="my-0.5" />
        <Skeleton shape="text" width={72} height={16} className="mt-1 mb-0.5" />
      </TableCell>
      <TableCell className={wideCell}>
        <Skeleton shape="text" width="70%" height={16} />
      </TableCell>
      <TableCell align="end">
        <Skeleton shape="text" width={56} height={16} className="ml-auto" />
      </TableCell>
      <TableCell className={wideCell}>
        <Skeleton shape="text" width={40} height={16} />
      </TableCell>
      <TableCell />
    </TableRow>
  )
}

function InvoiceStatus({ status }: { status: Invoice['status'] }) {
  return (
    <Badge size="sm" variant={status === 'Paid' ? 'secondary' : 'destructive'}>
      {status}
    </Badge>
  )
}

/** The headings and the shapes of what is coming, so nothing moves when it arrives. */
function Loading() {
  return (
    <div aria-busy="true" className="flex flex-col gap-8">
      <p role="status" className="sr-only">
        Loading your plan and invoices
      </p>
      <div className="grid gap-4 @3xl:grid-cols-5 @3xl:gap-6">
        <Card padding="default" className="@3xl:col-span-3">
          <h2 className="text-sm font-medium text-muted-foreground">Current plan</h2>
          <Skeleton shape="text" width={96} height={24} className="mt-2" />
          <Skeleton shape="text" width="80%" height={16} className="mt-2.5" />
          <Skeleton shape="rounded" width={120} height={40} className="mt-5" />
        </Card>
        <Card padding="default" className="@3xl:col-span-2">
          <h2 className="text-sm font-medium text-muted-foreground">Next charge</h2>
          <Skeleton shape="text" width={96} height={24} className="mt-2" />
          <Skeleton shape="text" width="80%" height={16} className="mt-2.5" />
          <Skeleton shape="rounded" width="100%" height={48} className="mt-8" />
        </Card>
      </div>
      <section className="flex flex-col gap-4">
        <h2 className="text-lg font-semibold">Usage</h2>
        <Card padding="default" className="grid gap-8 @2xl:grid-cols-3">
          {['Seats', 'Storage', 'Active projects'].map((label) => (
            <div key={label}>
              <h3 className="text-sm font-medium">{label}</h3>
              <Skeleton shape="text" width="100%" height={8} className="mt-2" />
              <Skeleton shape="text" width={96} height={16} className="mt-2.5" />
            </div>
          ))}
        </Card>
      </section>
      <Invoices invoices={[]} status="loading" />
    </div>
  )
}

/* ------------------------------------------------------------------ */
/*  Comparing plans                                                    */
/* ------------------------------------------------------------------ */

function PlanChoice({
  subscription,
  seats,
  onKeep,
  onChoose,
}: {
  subscription: Subscription | null
  seats: number
  onKeep: () => void
  onChoose: (choice: Choice) => void
}) {
  const [interval, setInterval] = useState<Interval>(subscription?.interval ?? 'month')
  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
        <SegmentedControl
          aria-label="Billing period"
          value={interval}
          onValueChange={(value) => setInterval(value as Interval)}
        >
          <SegmentedControlItem value="month">Monthly</SegmentedControlItem>
          <SegmentedControlItem value="year">Yearly</SegmentedControlItem>
        </SegmentedControl>
        <p className="text-sm text-muted-foreground">A year costs as much as 10 months.</p>
      </div>
      <div className="grid gap-4 @3xl:grid-cols-3">
        {planOrder.map((id) => {
          const plan = plans[id]
          const mine = subscription?.plan === id
          const same = mine && subscription?.interval === interval
          const choice = { plan: id, interval, seats }
          return (
            <PricingCard
              key={id}
              className="p-5"
              name={plan.name}
              badge={mine ? 'Your plan' : undefined}
              featured={mine}
              price={price(priceOf(id, interval))}
              period={`per seat a ${interval}`}
              description={`${money(totalOf(choice))} a ${interval} for your ${count(seats, 'seat')}`}
              features={featuresOf(id)}
              ctaVariant="outline"
              cta={
                !subscription
                  ? `Choose ${plan.name}`
                  : same
                    ? `Keep ${plan.name}`
                    : mine
                      ? `Switch to ${interval === 'year' ? 'yearly' : 'monthly'}`
                      : `Switch to ${plan.name}`
              }
              onCtaClick={same ? onKeep : () => onChoose(choice)}
            />
          )
        })}
      </div>
    </div>
  )
}

/* ------------------------------------------------------------------ */
/*  Dialogs                                                            */
/* ------------------------------------------------------------------ */

function Modal({
  title,
  description,
  cancelLabel = 'Cancel',
  busy,
  onClose,
  footer,
  children,
}: {
  title: string
  description: string
  cancelLabel?: string
  busy: boolean
  onClose: () => void
  footer: ReactNode
  children: ReactNode
}) {
  return (
    <Dialog
      open
      onOpenChange={(open) => {
        if (!open && !busy) onClose()
      }}
    >
      <DialogOverlay />
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          <DialogDescription>{description}</DialogDescription>
        </DialogHeader>
        {children}
        <DialogFooter>
          <Button variant="outline" disabled={busy} onClick={onClose}>
            {cancelLabel}
          </Button>
          {footer}
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}

function PlanDialog({
  current,
  next,
  card,
  scheduled,
  usage,
  busy,
  onClose,
  onConfirm,
}: {
  current: Subscription | null
  next: Choice
  card: PaymentCard | null
  scheduled: Choice | null
  usage: typeof usageNow
  busy: boolean
  onClose: () => void
  onConfirm: () => void
}) {
  const quote = quoteFor(current, next)
  const name = plans[next.plan].name
  const billed = next.interval === 'year' ? 'yearly' : 'monthly'
  const changes = changesFor(current?.plan ?? null, next.plan, usage)
  const target = current?.plan === next.plan ? `${billed} billing` : name
  return (
    <Modal
      title={current ? `Switch to ${target}?` : `Start ${name}?`}
      description={`${count(next.seats, 'seat')}, billed ${billed}.`}
      busy={busy}
      onClose={onClose}
      footer={
        <Button loading={busy} onClick={onConfirm}>
          {quote.starts === 'later'
            ? `Switch on ${quote.from}`
            : `Pay ${money(quote.today)} and ${current ? 'switch' : 'start'}`}
        </Button>
      }
    >
      <CostSummary quote={quote} interval={next.interval} card={card} />
      {changes.length > 0 && (
        <div className="text-sm">
          <h3 className="font-medium">
            {!current ? `${name} includes` : quote.starts === 'later' ? `What changes on ${quote.from}` : 'What changes now'}
          </h3>
          <BulletList items={changes} className="mt-2" />
        </div>
      )}
      {scheduled && <Replaces scheduled={scheduled} />}
      {!card && <CardForm />}
    </Modal>
  )
}

function SeatsDialog({
  current,
  members,
  card,
  scheduled,
  busy,
  onClose,
  onConfirm,
}: {
  current: Subscription
  members: number
  card: PaymentCard
  scheduled: Choice | null
  busy: boolean
  onClose: () => void
  onConfirm: (seats: number) => void
}) {
  const [text, setText] = useState(String(current.seats))
  const input = useRef<HTMLInputElement>(null)
  const seats = Number(text)
  const problem =
    text === '' || !Number.isInteger(seats)
      ? 'Enter a whole number.'
      : seats < members
        ? `${count(members, 'member')} use a seat, so ${members} is the lowest. Remove a member to go lower.`
        : seats > maxSeats
          ? `${maxSeats} seats is the most you can buy here. Write to support for more.`
          : null
  const quote = quoteFor(current, { ...current, seats: problem ? current.seats : seats })
  const difference = Math.abs(seats - current.seats)

  function confirm() {
    if (problem) input.current?.focus()
    else if (difference === 0) onClose()
    else onConfirm(seats)
  }

  return (
    <Modal
      title="Change seats"
      description={`${price(priceOf(current.plan, current.interval))} per seat a ${current.interval} on ${plans[current.plan].name}.`}
      busy={busy}
      onClose={onClose}
      footer={
        <Button loading={busy} onClick={confirm}>
          {problem
            ? 'Change seats'
            : difference === 0
              ? `Keep ${count(current.seats, 'seat')}`
              : quote.starts === 'later'
                ? `Remove ${count(difference, 'seat')} on ${quote.from}`
                : `Pay ${money(quote.today)} and add ${count(difference, 'seat')}`}
        </Button>
      }
    >
      <Field label="Seats" hint={problem ? undefined : `${count(members, 'member')} use one now.`}>
        {(control) => (
          <>
            <div className="flex items-center gap-2">
              <IconButton
                variant="outline"
                showTooltip={false}
                label="One seat fewer"
                icon={<Icon path="M5 12h14" />}
                disabled={!Number.isInteger(seats) || seats <= members}
                onClick={() => setText(String(seats - 1))}
              />
              <Input
                {...control}
                ref={input}
                type="number"
                inputMode="numeric"
                min={members}
                max={maxSeats}
                className="w-24 text-center tabular-nums"
                value={text}
                aria-invalid={problem ? true : undefined}
                aria-describedby={problem ? `${control.id}-problem` : control['aria-describedby']}
                onChange={(event) => setText(event.target.value)}
                onKeyDown={(event) => {
                  if (event.key === 'Enter') confirm()
                }}
              />
              <IconButton
                variant="outline"
                showTooltip={false}
                label="One seat more"
                icon={<Icon path="M5 12h14M12 5v14" />}
                disabled={!Number.isInteger(seats) || seats >= maxSeats}
                onClick={() => setText(String(seats + 1))}
              />
            </div>
            {problem && (
              <p id={`${control.id}-problem`} role="alert" className="text-sm text-destructive-text">
                {problem}
              </p>
            )}
          </>
        )}
      </Field>
      {!problem && difference > 0 && (
        <>
          <CostSummary quote={quote} interval={current.interval} card={card} />
          {scheduled && <Replaces scheduled={scheduled} />}
        </>
      )}
    </Modal>
  )
}

/** Today, from when on, and with what: the three things to know before saying yes. */
function CostSummary({ quote, interval, card }: { quote: Quote; interval: Interval; card: PaymentCard | null }) {
  return (
    <dl className="rounded-lg border border-border text-sm">
      <CostRow label="Today" value={money(quote.today)} note={quote.why} />
      <CostRow label={`From ${quote.from}`} value={`${money(quote.total)} a ${interval}`} />
      {card && <CostRow label="Paid with" value={`Card ending in ${card.last4}`} />}
    </dl>
  )
}

function CostRow({ label, value, note }: { label: string; value: string; note?: string }) {
  return (
    <div className="flex flex-wrap justify-between gap-x-4 border-b border-border px-4 py-3 last:border-b-0">
      <dt className="text-muted-foreground">{label}</dt>
      <dd className="font-medium tabular-nums">{value}</dd>
      {note && <dd className="mt-0.5 basis-full text-muted-foreground">{note}</dd>}
    </div>
  )
}

function Replaces({ scheduled }: { scheduled: Choice }) {
  return (
    <p className="text-sm text-muted-foreground">
      This replaces the change to {plans[scheduled.plan].name} with {count(scheduled.seats, 'seat')} that you planned.
    </p>
  )
}

function BulletList({ items, className = '' }: { items: string[]; className?: string }) {
  return (
    <ul className={`list-disc space-y-1.5 pl-5 text-sm text-muted-foreground ${className}`}>
      {items.map((item) => (
        <li key={item}>{item}</li>
      ))}
    </ul>
  )
}

/** The payment provider's own card form goes here, in the provider's frame: no card number reaches your page. */
function CardForm() {
  return (
    <div className="rounded-lg border border-dashed border-border bg-muted p-4 text-sm">
      <p className="font-medium">Card form of your payment provider</p>
      <p className="mt-1 text-muted-foreground">
        This is a sample, so there is nothing to type. It uses a test card ending in {sampleCard.last4}.
      </p>
    </div>
  )
}

function Icon({ path, size = 16 }: { path: string; size?: number }) {
  return (
    <svg
      aria-hidden="true"
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d={path} />
    </svg>
  )
}
