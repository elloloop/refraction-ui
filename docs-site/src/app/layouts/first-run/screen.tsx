'use client'

import * as React from 'react'
import {
  AdaptiveTabNav,
  Avatar,
  AvatarFallback,
  Button,
  Callout,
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
  Input,
  ListItem,
  ListItemGroup,
  PageHeader,
  ProgressBar,
  Skeleton,
  Snackbar,
  StatusBadge,
  Textarea,
} from '@refraction-ui/react'

/* ------------------------------------------- Sample data: replace it with yours */

const ACCOUNT = 'Northside Repairs'
const YOU = { name: 'Rosa Whitlock', email: 'rosa@northside.example' }

const STATUS_DOT = {
  New: 'info',
  'Waiting for approval': 'pending',
  'In progress': 'primary',
  'Ready to collect': 'success',
} as const

interface Job {
  id: string
  title: string
  customer: string
  status: keyof typeof STATUS_DOT
}

interface Customer {
  name: string
  contact: string
}

const FIRST_JOB: Job = { id: 'job-1', title: 'Touring bike, bent rear wheel', customer: 'Ines Park', status: 'New' }

/** They are only drawn. They are never saved, counted or shown to anybody else. */
const SAMPLE_JOBS: Job[] = [
  { id: 'sample-1', title: 'Road bike, gears slip', customer: 'Elena Marsh', status: 'Waiting for approval' },
  { id: 'sample-2', title: 'City bike, full service', customer: 'Tom Okafor', status: 'In progress' },
  { id: 'sample-3', title: 'Cargo bike, flat battery', customer: 'June Sato', status: 'Ready to collect' },
]

type Task = 'job' | 'customers' | 'people' | 'notifications'

const TASKS: { id: Task; title: string; reason: string; button: string; opens: string }[] = [
  { id: 'job', title: 'Create your first job', reason: 'Start with the repair that is on your bench now.', button: 'New job', opens: 'New job' },
  { id: 'customers', title: 'Import your customers', reason: 'Paste them from a spreadsheet, all at once.', button: 'Import', opens: 'Import customers' },
  { id: 'people', title: 'Invite the people you work with', reason: 'Everybody sees the same jobs, and what is next.', button: 'Invite', opens: 'Invite people' },
  { id: 'notifications', title: 'Turn on notifications', reason: 'Know at once when a customer approves a price.', button: 'Turn on', opens: 'Turn on notifications' },
]

type Area = 'jobs' | 'customers' | 'team'

const AREAS: { id: Area; label: string; icon: React.ReactNode; loading: string; failed: string }[] = [
  {
    id: 'jobs',
    label: 'Jobs',
    icon: <Icon path="M9 3h6v4H9ZM9 5H6a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1h-3M9 12h6M9 16h4" />,
    loading: 'Loading jobs',
    failed: 'Jobs could not be loaded',
  },
  {
    id: 'customers',
    label: 'Customers',
    icon: <Icon path="M4 5a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2ZM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5ZM8 17c.6-1.8 2-2.7 4-2.7s3.4.9 4 2.7" />,
    loading: 'Loading customers',
    failed: 'Customers could not be loaded',
  },
  {
    id: 'team',
    label: 'Team',
    icon: <Icon path="M9 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7ZM2.5 20c.7-3.5 3-5.3 6.5-5.3s5.8 1.8 6.5 5.3M16 4.3a3.5 3.5 0 0 1 0 6.4M18 14.9c1.9.8 3 2.5 3.5 5.1" />,
    loading: 'Loading team',
    failed: 'The team could not be loaded',
  },
]

/* -------------------------------------------------------------------- The screen */

type Answer = 'granted' | 'denied' | 'default'

export interface FirstRunScreenProps {
  /** `empty` is the first second of an account, `ready` a few minutes later. */
  state?: 'ready' | 'loading' | 'empty' | 'error'
  /** Makes the browser ask. In your product: `() => Notification.requestPermission()`. */
  askPermission?: () => Promise<Answer>
}

export default function FirstRunScreen({ state = 'ready', askPermission = async () => 'granted' }: FirstRunScreenProps) {
  return <FirstRun key={state} state={state} askPermission={askPermission} />
}

function FirstRun({ state, askPermission }: Required<FirstRunScreenProps>) {
  const [load, setLoad] = React.useState(state === 'empty' ? 'ready' : state)
  const [area, setArea] = React.useState<Area>('jobs')
  const [jobs, setJobs] = React.useState<Job[]>(state === 'empty' ? [] : [FIRST_JOB])
  const [samples, setSamples] = React.useState(false)
  const [imported, setImported] = React.useState<Customer[]>([])
  const [invited, setInvited] = React.useState<string[]>([])
  const [notifications, setNotifications] = React.useState<'off' | 'browser' | 'email'>('off')
  // Save this one for each person: a list that was hidden stays hidden.
  const [hidden, setHidden] = React.useState(false)
  const [open, setOpen] = React.useState<Task | null>(null)
  const [notice, setNotice] = React.useState<{ message: string; undo?: () => void } | null>(null)

  // A task is done when the account says so. Nobody ticks it.
  const done: Record<Task, boolean> = {
    job: jobs.length > 0,
    customers: imported.length > 0,
    people: invited.length > 0,
    notifications: notifications !== 'off',
  }
  const left = TASKS.filter((task) => !done[task.id]).length
  const listed = area === 'jobs' && !hidden
  const { label, loading, failed } = AREAS.find(({ id }) => id === area)!

  // The button that was pressed may be gone afterwards. The focus then goes to the page, not to the top of the window.
  const page = React.useRef<HTMLElement>(null)
  const settled = React.useRef(false)
  React.useEffect(() => {
    if (settled.current && document.activeElement === document.body) page.current?.focus({ preventScroll: true })
    settled.current = true
  }, [left, hidden, samples, load])

  const close = () => setOpen(null)

  function createJob(title: string, customer: string) {
    setJobs((current) => [{ id: `job-${current.length + 1}`, title, customer, status: 'New' }, ...current])
    close()
  }

  function importCustomers(found: Customer[]) {
    setImported((current) => [...current, ...found])
    setNotice({
      message: `${countOf(found.length, 'customer')} imported`,
      undo: () => setImported((current) => current.filter((customer) => !found.includes(customer))),
    })
    close()
  }

  function invite(addresses: string[]) {
    setInvited((current) => [...new Set([...current, ...addresses])])
    setNotice({ message: `${countOf(addresses.length, 'invitation')} sent` })
    close()
  }

  function turnOnNotifications(where: 'browser' | 'email') {
    setNotifications(where)
    setNotice({ message: where === 'browser' ? 'Notifications are on' : 'You get an email instead' })
    close()
  }

  function hideList() {
    setHidden(true)
    if (left > 0) setNotice({ message: 'Set-up list hidden', undo: () => setHidden(false) })
  }

  function removeSamples() {
    setSamples(false)
    setNotice({ message: 'Sample jobs removed', undo: () => setSamples(true) })
  }

  return (
    <div className={`min-h-dvh bg-background text-foreground ${FINGER}`}>
      <header className="sticky top-0 z-30 border-b border-border bg-background">
        <div className="mx-auto flex h-14 w-full max-w-3xl items-center gap-4 px-4 sm:px-6">
          <p className="min-w-0 truncate text-sm font-semibold">{ACCOUNT}</p>
          <AdaptiveTabNav aria-label="Main" items={AREAS} active={area} onSelect={setArea} />
          {load === 'ready' && left > 0 && !listed && (
            <Button
              variant="outline"
              size="sm"
              touchTarget
              className="ms-auto shrink-0"
              onClick={() => {
                setArea('jobs')
                setHidden(false)
              }}
            >
              Finish set-up, {left} left
            </Button>
          )}
        </div>
      </header>

      <main
        ref={page}
        tabIndex={-1}
        className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-4 pb-28 pt-6 outline-none sm:px-6 md:pb-10"
      >
        {load === 'loading' && (
          <>
            <PageHeader title={label} />
            <LoadingRows label={loading} withList={listed} />
          </>
        )}

        {load === 'error' && (
          <>
            <PageHeader title={label} />
            <EmptyState
              role="alert"
              tone="danger"
              icon={<Icon path="M12 8v5M12 16.5v.01M10.3 4 2.8 17a2 2 0 0 0 1.7 3h15a2 2 0 0 0 1.7-3L13.7 4a2 2 0 0 0-3.4 0Z" />}
              title={failed}
              description="Check your connection and try again."
              actions={
                <Button variant="outline" onClick={() => setLoad('ready')}>
                  Try again
                </Button>
              }
            />
          </>
        )}

        {load === 'ready' && area === 'jobs' && (
          <>
            <PageHeader
              title={label}
              actions={jobs.length > 0 || samples ? <Button onClick={() => setOpen('job')}>New job</Button> : undefined}
            />
            {listed && <SetUpList done={done} onStart={setOpen} onHide={hideList} />}
            <Jobs
              jobs={jobs}
              samples={samples}
              onCreate={() => setOpen('job')}
              onShowSamples={() => setSamples(true)}
              onRemoveSamples={removeSamples}
            />
          </>
        )}

        {load === 'ready' && area === 'customers' && (
          <Customers customers={withNamesOnJobs(imported, jobs)} onImport={() => setOpen('customers')} />
        )}

        {load === 'ready' && area === 'team' && <Team invited={invited} onInvite={() => setOpen('people')} />}
      </main>

      {open === 'job' && <JobDialog onCreate={createJob} onClose={close} />}
      {open === 'customers' && <ImportDialog onImport={importCustomers} onClose={close} />}
      {open === 'people' && <InviteDialog onInvite={invite} onClose={close} />}
      {open === 'notifications' && (
        <NotificationsDialog askPermission={askPermission} onTurnOn={turnOnNotifications} onClose={close} />
      )}

      <Snackbar
        open={notice !== null}
        message={notice?.message}
        actionLabel={notice?.undo && 'Undo'}
        onAction={notice?.undo}
        onClose={() => setNotice(null)}
        // Above the bar with the areas on a phone.
        className="!bottom-24 md:!bottom-4"
      />
    </div>
  )
}

/* --------------------------------------------------------------- The set-up list */

function SetUpList({
  done,
  onStart,
  onHide,
}: {
  done: Record<Task, boolean>
  onStart: (task: Task) => void
  onHide: () => void
}) {
  const heading = React.useId()
  const count = TASKS.filter((task) => done[task.id]).length
  const next = TASKS.find((task) => !done[task.id])

  return (
    <Card asChild padding="compact">
      <section aria-labelledby={heading}>
        <div className="flex items-center gap-x-3">
          <div className="flex min-w-0 flex-1 flex-wrap items-baseline gap-x-3">
            <h2 id={heading} className="text-base font-semibold">
              {next ? `Set up ${ACCOUNT}` : `${ACCOUNT} is set up`}
            </h2>
            <p role="status" className="text-sm text-muted-foreground">
              {count} of {TASKS.length} done
            </p>
          </div>
          <Button variant={next ? 'ghost' : 'outline'} size="sm" touchTarget onClick={onHide}>
            {next ? 'Hide' : 'Close'}
          </Button>
        </div>

        {next && (
          <>
            <ProgressBar aria-label="Set-up" size="sm" value={count} max={TASKS.length} className="mt-3" />
            <ol className="mt-1">
              {TASKS.map((task) => (
                <li
                  key={task.id}
                  className="flex min-h-14 items-center gap-3 border-t border-border-subtle py-2 first:border-t-0 last:pb-0"
                >
                  <TaskMark done={done[task.id]} />
                  <div className="min-w-0 flex-1 text-sm">
                    <p className={done[task.id] ? 'text-muted-foreground' : 'font-medium'}>
                      <span className="sr-only">{done[task.id] ? 'Done: ' : 'To do: '}</span>
                      {task.title}
                    </p>
                    {!done[task.id] && (
                      <p className={`text-muted-foreground ${task === next ? '' : 'hidden sm:block'}`}>{task.reason}</p>
                    )}
                  </div>
                  {!done[task.id] && (
                    <Button
                      variant="outline"
                      size="sm"
                      touchTarget
                      aria-label={task.opens}
                      onClick={() => onStart(task.id)}
                    >
                      {task.button}
                    </Button>
                  )}
                </li>
              ))}
            </ol>
          </>
        )}
      </section>
    </Card>
  )
}

function TaskMark({ done }: { done: boolean }) {
  return (
    <span className={done ? 'text-success-text' : 'text-muted-foreground'}>
      <Icon path={`M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z${done ? 'M8 12.3l2.7 2.7L16 9.5' : ''}`} />
    </span>
  )
}

/* --------------------------------------------------------------------- The areas */

function Jobs({
  jobs,
  samples,
  onCreate,
  onShowSamples,
  onRemoveSamples,
}: {
  jobs: Job[]
  samples: boolean
  onCreate: () => void
  onShowSamples: () => void
  onRemoveSamples: () => void
}) {
  const heading = React.useId()
  if (jobs.length === 0 && !samples) {
    return (
      <Region label="All jobs">
        <EmptyState
          icon={AREAS[0].icon}
          title="No jobs yet"
          description="Each repair you take in gets a job here, with its customer, its price and what happens next."
          actions={
            <>
              <Button onClick={onCreate}>New job</Button>
              <Button variant="outline" onClick={onShowSamples}>
                Show sample jobs
              </Button>
            </>
          }
        />
      </Region>
    )
  }

  // A card with the same edges as the set-up list above it, and a heading of its own.
  return (
    <Card asChild padding="compact">
      <section aria-labelledby={heading} className="flex flex-col gap-3">
        <h2 id={heading} className="text-base font-semibold">
          All jobs
        </h2>
      {jobs.length > 0 && (
        <ListItemGroup context="navigation" aria-label="Jobs" className="-mx-3">
          {jobs.map((job) => (
            <JobRow key={job.id} job={job} />
          ))}
        </ListItemGroup>
      )}
      {samples && (
        <>
          <div className="flex flex-wrap items-center justify-between gap-2">
            <p className="text-sm text-muted-foreground">{SAMPLE_JOBS.length} samples to look around with. Only you see them.</p>
            <Button variant="outline" size="sm" touchTarget onClick={onRemoveSamples}>
              Remove samples
            </Button>
          </div>
          <ListItemGroup context="navigation" aria-label="Sample jobs" className="-mx-3">
            {SAMPLE_JOBS.map((job) => (
              <JobRow key={job.id} job={job} sample />
            ))}
          </ListItemGroup>
        </>
      )}
      </section>
    </Card>
  )
}

/** Give it `onTap` to open the job. */
function JobRow({ job, sample = false }: { job: Job; sample?: boolean }) {
  return (
    <ListItem
      title={job.title}
      subtitle={[sample && 'Sample', job.customer].filter(Boolean).join(' · ') || 'No customer yet'}
      trailing={<StatusBadge label={job.status} dotColor={STATUS_DOT[job.status]} />}
    />
  )
}

function Customers({ customers, onImport }: { customers: Customer[]; onImport: () => void }) {
  const button = <Button onClick={onImport}>Import customers</Button>
  return (
    <>
      <PageHeader title="Customers" actions={customers.length > 0 ? button : undefined} />
      <Region label="All customers">
        {customers.length === 0 ? (
          <EmptyState
            icon={AREAS[1].icon}
            title="No customers yet"
            description="How to reach each customer, and everything you have repaired for them, is kept here."
            actions={button}
          />
        ) : (
          <ListItemGroup context="navigation" aria-label="Customers">
            {customers.map(({ name, contact }) => (
              <ListItem key={`${name} ${contact}`} leading={<Initials name={name} />} title={name} subtitle={contact || 'No contact details yet'} />
            ))}
          </ListItemGroup>
        )}
      </Region>
    </>
  )
}

function Team({ invited, onInvite }: { invited: string[]; onInvite: () => void }) {
  const button = <Button onClick={onInvite}>Invite people</Button>
  return (
    <>
      <PageHeader title="Team" actions={invited.length > 0 ? button : undefined} />
      <Region label="Everybody on the team">
        {invited.length === 0 ? (
          <EmptyState
            icon={AREAS[2].icon}
            title="Only you so far"
            description="The people you invite see every job and can change it. You can remove them at any time."
            actions={button}
          />
        ) : (
          <ListItemGroup context="navigation" aria-label="Team">
            <ListItem leading={<Initials name={YOU.name} />} title={`${YOU.name} (you)`} subtitle={YOU.email} />
            {invited.map((address) => (
              <ListItem
                key={address}
                leading={<Initials name={address} />}
                title={address}
                trailing={<StatusBadge label="Invited" dotColor="pending" />}
              />
            ))}
          </ListItemGroup>
        )}
      </Region>
    </>
  )
}

/** The part of a page with its data. The heading is there for people who go from heading to heading. */
function Region({ label, children }: { label: string; children: React.ReactNode }) {
  const heading = React.useId()
  return (
    <section aria-labelledby={heading} className="flex flex-col gap-4">
      <h2 id={heading} className="sr-only">
        {label}
      </h2>
      {children}
    </section>
  )
}

/** As high as what comes in its place. No count: nobody knows it yet. */
function LoadingRows({ label, withList }: { label: string; withList: boolean }) {
  return (
    <div aria-busy="true" className="flex flex-col gap-6">
      <p role="status" className="sr-only">
        {label}
      </p>
      {withList && (
        <Card padding="compact">
          <Skeleton width="14rem" height="1.25rem" />
          {TASKS.map((task) => (
            <div key={task.id} className="flex min-h-14 items-center gap-3">
              <Skeleton shape="circular" width="1.25rem" height="1.25rem" />
              <Skeleton width="60%" />
            </div>
          ))}
        </Card>
      )}
      <div className="flex flex-col">
        {SAMPLE_JOBS.map((job) => (
          <div key={job.id} className="flex h-14 flex-col justify-center gap-2 px-3">
            <Skeleton width="45%" />
            <Skeleton width="25%" />
          </div>
        ))}
      </div>
    </div>
  )
}

/* ------------------------------------------------------------------- The dialogs */

function JobDialog({ onCreate, onClose }: { onCreate: (title: string, customer: string) => void; onClose: () => void }) {
  const [title, setTitle] = React.useState('')
  const [customer, setCustomer] = React.useState('')
  const [submitted, setSubmitted] = React.useState(false)
  const first = React.useRef<HTMLInputElement>(null)
  const problem = submitted && !title.trim() ? 'Enter what you repair' : undefined

  return (
    <TaskDialog
      title="New job"
      description="These two are enough to start. Add the price, photos and notes later."
      submit="Create job"
      onClose={onClose}
      onSubmit={() => {
        if (title.trim()) return onCreate(title.trim(), customer.trim())
        setSubmitted(true)
        first.current?.focus()
      }}
    >
      <Field label="Repair" error={problem}>
        <Input
          ref={first}
          value={title}
          onChange={(event) => setTitle(event.target.value)}
          placeholder="City bike, new brake pads"
          autoComplete="off"
          aria-invalid={problem ? true : undefined}
        />
      </Field>
      <Field label="Customer (optional)">
        <Input value={customer} onChange={(event) => setCustomer(event.target.value)} autoComplete="off" />
      </Field>
    </TaskDialog>
  )
}

function ImportDialog({ onImport, onClose }: { onImport: (customers: Customer[]) => void; onClose: () => void }) {
  const [text, setText] = React.useState('')
  const [submitted, setSubmitted] = React.useState(false)
  const field = React.useRef<HTMLTextAreaElement>(null)
  const found = readCustomers(text)
  const problem = submitted && found.length === 0 ? 'Paste at least one name' : undefined

  return (
    <TaskDialog
      title="Import customers"
      description="Copy the rows from your spreadsheet and paste them here: the name first, then an email address or a phone number."
      submit={found.length > 0 ? `Import ${countOf(found.length, 'customer')}` : 'Import customers'}
      onClose={onClose}
      onSubmit={() => {
        if (found.length > 0) return onImport(found)
        setSubmitted(true)
        field.current?.focus()
      }}
    >
      <Field
        label="Customers"
        error={problem}
        hint={
          <span role="status">
            {found.length > 0 ? `${countOf(found.length, 'customer')} found` : 'One customer on each line'}
          </span>
        }
      >
        <Textarea
          ref={field}
          rows={5}
          maxRows={10}
          value={text}
          onChange={(event) => setText(event.target.value)}
          placeholder="Elena Marsh, elena@example.com"
          autoComplete="off"
          spellCheck={false}
          aria-invalid={problem ? true : undefined}
        />
      </Field>
    </TaskDialog>
  )
}

function InviteDialog({ onInvite, onClose }: { onInvite: (addresses: string[]) => void; onClose: () => void }) {
  const [text, setText] = React.useState('')
  const [submitted, setSubmitted] = React.useState(false)
  const field = React.useRef<HTMLInputElement>(null)
  const addresses = [...new Set(text.split(/[\s,;]+/).filter(Boolean))]
  const wrong = addresses.find((address) => !/^[^@]+@[^@]+\.[^@.]+$/.test(address))
  const problem = !submitted
    ? undefined
    : wrong
      ? `Write ${wrong} as a full address, like sam@example.com`
      : addresses.length === 0
        ? 'Enter an email address, like sam@example.com'
        : undefined

  return (
    <TaskDialog
      title="Invite people"
      description="They get an email with a link. They see every job and can change it."
      submit={addresses.length > 1 ? 'Send invitations' : 'Send invitation'}
      onClose={onClose}
      onSubmit={() => {
        if (addresses.length > 0 && !wrong) return onInvite(addresses)
        setSubmitted(true)
        field.current?.focus()
      }}
    >
      <Field label="Email addresses" hint="Put a comma between two addresses" error={problem}>
        <Input
          ref={field}
          inputMode="email"
          autoCapitalize="off"
          autoComplete="off"
          spellCheck={false}
          value={text}
          onChange={(event) => setText(event.target.value)}
          aria-invalid={problem ? true : undefined}
        />
      </Field>
    </TaskDialog>
  )
}

/** Says what the person gets before the browser asks, because the browser asks only once. */
function NotificationsDialog({
  askPermission,
  onTurnOn,
  onClose,
}: {
  askPermission: () => Promise<Answer>
  onTurnOn: (where: 'browser' | 'email') => void
  onClose: () => void
}) {
  const [blocked, setBlocked] = React.useState(false)

  async function submit() {
    if (blocked) return onTurnOn('email')
    const answer = await askPermission()
    if (answer === 'granted') onTurnOn('browser')
    // Closing the browser's question is no answer: this dialog stays, and can ask again.
    if (answer === 'denied') setBlocked(true)
  }

  return (
    <TaskDialog
      title="Turn on notifications"
      description="You get one when a customer approves or declines a price, and for nothing else."
      submit={blocked ? 'Email me instead' : 'Turn on notifications'}
      cancel="Not now"
      onClose={onClose}
      onSubmit={submit}
    >
      {blocked ? (
        <Callout variant="warning" role="alert">
          Your browser blocks notifications from this site. You can allow them in the site settings, beside the address.
        </Callout>
      ) : (
        <p className="text-sm">Your browser asks next. Choose “Allow”.</p>
      )}
    </TaskDialog>
  )
}

function TaskDialog({
  title,
  description,
  submit,
  cancel = 'Cancel',
  onSubmit,
  onClose,
  children,
}: {
  title: string
  description: string
  submit: string
  cancel?: string
  onSubmit: () => void
  onClose: () => void
  children: React.ReactNode
}) {
  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogOverlay />
      {/* At the top on a phone, so that the keyboard does not cover the buttons. */}
      <DialogContent className={`max-md:!top-4 max-md:!translate-y-0 ${FINGER}`}>
        <form
          noValidate
          className="grid gap-5"
          onSubmit={(event) => {
            event.preventDefault()
            onSubmit()
          }}
        >
          <DialogHeader>
            <DialogTitle>{title}</DialogTitle>
            <DialogDescription>{description}</DialogDescription>
          </DialogHeader>
          {children}
          <DialogFooter>
            <Button variant="outline" onClick={onClose}>
              {cancel}
            </Button>
            <Button type="submit">{submit}</Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}

/* ------------------------------------------------------------------- Small parts */

/** Controls of 44 px where a finger presses them, and text that does not make a phone zoom in. */
const FINGER =
  '[@media(pointer:coarse)]:[--input-height:2.75rem] [@media(pointer:coarse)]:[--rfr-input-font-size:1rem] [@media(pointer:coarse)]:[--rfr-textarea-font-size:1rem]'

function Initials({ name }: { name: string }) {
  const letters = name.split(' ').map((word) => word[0])
  return (
    <Avatar size="sm" aria-hidden="true">
      <AvatarFallback>{letters.slice(0, 2).join('').toUpperCase()}</AvatarFallback>
    </Avatar>
  )
}

function Icon({ path }: { path: string }) {
  return (
    <svg
      width="20"
      height="20"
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

const countOf = (count: number, noun: string) => `${count} ${noun}${count === 1 ? '' : 's'}`

/** One customer a line. A spreadsheet puts a tab between two cells, a file a comma. */
function readCustomers(text: string): Customer[] {
  return text
    .split('\n')
    .map((line) => line.split(/[\t,;]/).map((cell) => cell.trim()))
    .filter(([name]) => name)
    .map(([name, contact = '']) => ({ name, contact }))
}

/** The people named on a job are customers too, once each. */
function withNamesOnJobs(imported: Customer[], jobs: Job[]): Customer[] {
  const known = new Set(imported.map(({ name }) => name))
  const named = new Set(jobs.map(({ customer }) => customer).filter((name) => name && !known.has(name)))
  return [...imported, ...[...named].map((name) => ({ name, contact: '' }))]
}
