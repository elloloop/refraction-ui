'use client'

import * as React from 'react'
import {
  Badge,
  Breadcrumbs,
  Button,
  Callout,
  CalloutContent,
  CalloutDescription,
  CalloutTitle,
  Card,
  Checkbox,
  DatePicker,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  Field,
  Input,
  InputGroup,
  InputGroupAddon,
  NativeSelect,
  PageHeader,
  RadioGroup,
  RadioItem,
  Skeleton,
  Textarea,
  TimePicker,
} from '@refraction-ui/react'

// ---------------------------------------------------------------------------
// Sample data. Replace it with the object this person edits.
// ---------------------------------------------------------------------------

/** What is in the fields. Numbers stay text until they are saved, so nobody's typing is lost. */
interface Values {
  name: string
  description: string
  category: string
  date: Date | undefined
  /** Minutes since midnight. */
  start: number | null
  /** Minutes. */
  length: string
  room: string
  places: string
  /** Dollars a person. */
  price: string
  waitingList: boolean
  cancellation: string
}

type Name = keyof Values
export type FormErrors = Partial<Record<Name, string>>

const WORKSHOP: Values = {
  name: 'First bowls on the wheel',
  description:
    'Center the clay, open it and pull up the walls. You make two bowls. We glaze and fire them, and you collect them three weeks later.',
  category: 'pottery',
  date: new Date(2027, 2, 13),
  start: 10 * 60,
  length: '150',
  room: 'studio-a',
  places: '12',
  price: '45',
  waitingList: true,
  cancellation: 'week',
}
const BOOKED = 5

/** Only the answers that are right for most new workshops are filled in. */
const NEW_WORKSHOP: Values = {
  name: '',
  description: '',
  category: '',
  date: undefined,
  start: null,
  length: '120',
  room: '',
  places: '',
  price: '',
  waitingList: true,
  cancellation: 'week',
}

const CATEGORIES = [
  { id: 'glass', name: 'Glass' },
  { id: 'jewelry', name: 'Jewelry' },
  { id: 'painting', name: 'Painting' },
  { id: 'pottery', name: 'Pottery' },
  { id: 'printmaking', name: 'Printmaking' },
  { id: 'textiles', name: 'Textiles' },
  { id: 'woodwork', name: 'Woodwork' },
]

const LENGTHS = [
  { id: '60', name: '1 hour' },
  { id: '90', name: '1.5 hours' },
  { id: '120', name: '2 hours' },
  { id: '150', name: '2.5 hours' },
  { id: '180', name: '3 hours' },
  { id: '240', name: '4 hours' },
]

const ROOMS = [
  { id: 'studio-a', name: 'Studio A', seats: 12 },
  { id: 'kiln-room', name: 'Kiln room', seats: 8 },
  { id: 'courtyard', name: 'Courtyard', seats: 20 },
]

const CANCELLATIONS = [
  { id: 'week', name: 'Free until 7 days before' },
  { id: 'day', name: 'Free until 24 hours before' },
  { id: 'never', name: 'No refunds' },
]

const LIST_HREF = '#workshops'
const WORKSHOP_HREF = '#workshops/first-bowls-on-the-wheel'

/**
 * Stands in for your server. It resolves with nothing when the workshop is saved
 * and with one message per field when it refuses a value. It rejects when the
 * server could not be reached.
 */
function sendToServer(values: Values): Promise<FormErrors | void> {
  const isTaken = values.room === 'courtyard' && values.date?.toDateString() === new Date(2027, 2, 13).toDateString()
  return new Promise((resolve) =>
    setTimeout(
      () => resolve(isTaken ? { room: 'Courtyard is taken on March 13. Choose another room or date.' } : undefined),
      900,
    ),
  )
}

// ---------------------------------------------------------------------------
// Rules
// ---------------------------------------------------------------------------

const LABELS: Record<Name, string> = {
  name: 'Name',
  description: 'Short description (optional)',
  category: 'Category',
  date: 'Date',
  start: 'Starts',
  length: 'Length',
  room: 'Room',
  places: 'Places',
  price: 'Price per person',
  waitingList: 'Keep a waiting list when it is full',
  cancellation: 'Cancellation',
}

/** The fields in the order of the page, which is the order of the error summary too. */
const NAMES = Object.keys(LABELS) as Name[]

const NAME_LIMIT = 60
const DESCRIPTION_LIMIT = 300

/** The pickers say this themselves about text they cannot read. */
const UNREADABLE = { date: 'Enter a date like 03/13/2027', start: 'Enter a time like 10:00 AM' }
const unreadable = (name: Name) => (name === 'date' || name === 'start' ? UNREADABLE[name] : undefined)

const errorOf = (name: Name, found: FormErrors, isUnreadable: boolean) =>
  (isUnreadable ? unreadable(name) : undefined) ?? found[name]

/** A picker keeps text it cannot read in its field, and marks the field. */
function holdsUnreadable(fieldId: string) {
  const input = document.getElementById(fieldId) as HTMLInputElement | null
  return Boolean(input?.value) && input?.getAttribute('aria-invalid') === 'true'
}

/** A change of one of these can make the field right or wrong. */
const DEPENDS_ON: Partial<Record<Name, Name[]>> = { room: ['date', 'start', 'length'], places: ['room'] }

/** What has to change before the workshop can be saved. Each message says what to enter. */
function check(values: Values, booked: number): FormErrors {
  const errors: FormErrors = {}
  const name = values.name.trim()
  if (!name) errors.name = 'Enter a name for the workshop'
  else if (name.length > NAME_LIMIT) errors.name = `Shorten the name to ${NAME_LIMIT} characters`

  const tooLong = values.description.length - DESCRIPTION_LIMIT
  if (tooLong > 0) errors.description = `Shorten the description by ${count(tooLong, 'character')}`

  if (!values.category) errors.category = 'Choose a category'
  if (!values.date) errors.date = 'Choose a date'
  if (values.start === null) errors.start = 'Choose a start time'
  if (!values.room) errors.room = 'Choose a room'

  const places = Number(values.places)
  const room = ROOMS.find(({ id }) => id === values.room)
  if (!values.places.trim()) errors.places = 'Enter how many places there are'
  else if (!Number.isInteger(places) || places < 1) errors.places = 'Enter a whole number, 1 or more'
  else if (places < booked) errors.places = `${booked} people have booked. Enter ${booked} or more.`
  else if (room && places > room.seats)
    errors.places = `${room.name} has ${room.seats} seats. Enter ${room.seats} or fewer, or choose a larger room.`

  if (!values.price.trim()) errors.price = 'Enter a price, or 0 for a free workshop'
  else if (!/^\d+(\.\d{1,2})?$/.test(values.price.trim())) errors.price = 'Enter an amount like 45 or 45.50'
  return errors
}

const count = (n: number, one: string) => `${n} ${one}${n === 1 ? '' : 's'}`

// ---------------------------------------------------------------------------
// Formats
// ---------------------------------------------------------------------------

const LOCALE = 'en-US'
const longDate = new Intl.DateTimeFormat(LOCALE, { weekday: 'long', month: 'long', day: 'numeric' })
const clock = new Intl.DateTimeFormat(LOCALE, { hour: 'numeric', minute: '2-digit' })
const timeOf = (minutes: number) => clock.format(new Date(2027, 0, 1, 0, minutes))
const money = (amount: number) =>
  new Intl.NumberFormat(LOCALE, {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: Number.isInteger(amount) ? 0 : 2,
  }).format(amount)

// ---------------------------------------------------------------------------
// The state of the form
// ---------------------------------------------------------------------------

interface FormState {
  values: Values
  saved: Values
  errors: FormErrors
  /** The fields of the error summary. A fixed one stays, so the page keeps still. */
  listed: Name[]
  /** How often a save was refused, and how often the changes were thrown away. */
  refusals: number
  discards: number
}

type FormAction =
  | { type: 'change'; change: Partial<Values>; booked: number }
  | { type: 'leave'; name: Name; isUnreadable: boolean; booked: number }
  | { type: 'refuse'; errors: FormErrors }
  | { type: 'save'; values: Values }
  | { type: 'discard' }

function reduce(state: FormState, action: FormAction): FormState {
  switch (action.type) {
    case 'change': {
      const values = { ...state.values, ...action.change }
      const found = check(values, action.booked)
      const errors = { ...state.errors }
      for (const name of NAMES) {
        const isRelated = DEPENDS_ON[name]?.some((other) => other in action.change) && values[name] !== ''
        // While people type for the first time nothing is wrong yet.
        if (isRelated || (errors[name] && name in action.change)) errors[name] = found[name]
      }
      return { ...state, values, errors }
    }
    case 'leave': {
      const { name } = action
      const error = errorOf(name, check(state.values, action.booked), action.isUnreadable)
      // Another error still on show is the server's, and stays until the value changes.
      const isFixed = !error && state.errors[name] === unreadable(name)
      return error || isFixed ? { ...state, errors: { ...state.errors, [name]: error } } : state
    }
    case 'refuse':
      return {
        ...state,
        errors: action.errors,
        listed: NAMES.filter((name) => action.errors[name]),
        refusals: state.refusals + 1,
      }
    case 'save':
      return { ...state, saved: action.values, errors: {}, listed: [] }
    case 'discard':
      return { ...state, values: state.saved, errors: {}, listed: [], discards: state.discards + 1 }
  }
}

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

export interface FormPageScreenProps {
  /** `empty`: a new workshop. `error`: the last save has failed, and every change is still there. */
  state?: 'ready' | 'loading' | 'empty' | 'error'
  onSave?: (values: Values) => Promise<FormErrors | void>
}

export default function FormPageScreen({ state = 'ready', onSave = sendToServer }: FormPageScreenProps) {
  if (state === 'loading') return <LoadingForm />
  return <WorkshopForm key={state} state={state} onSave={onSave} />
}

function WorkshopForm({ state: screen, onSave }: { state: 'ready' | 'empty' | 'error'; onSave: NonNullable<FormPageScreenProps['onSave']> }) {
  const [isNew, setIsNew] = React.useState(screen === 'empty')
  const booked = screen === 'empty' ? 0 : BOOKED

  const [state, dispatch] = React.useReducer(reduce, null, () => {
    const saved = screen === 'empty' ? NEW_WORKSHOP : WORKSHOP
    const values = screen === 'error' ? { ...saved, places: '10', price: '48' } : saved
    return { values, saved, errors: {}, listed: [], refusals: 0, discards: 0 }
  })
  const { values, saved, errors, listed } = state
  const [status, setStatus] = React.useState<'idle' | 'saving' | 'saved' | 'failed'>(screen === 'error' ? 'failed' : 'idle')
  const [message, setMessage] = React.useState('')
  /** Where people were going when the unsaved changes stopped them. */
  const [leavingTo, setLeavingTo] = React.useState<string | null>(null)

  const changes = NAMES.filter((name) => String(values[name]) !== String(saved[name])).length
  const problems = NAMES.filter((name) => errors[name]).length

  const id = React.useId()
  const idOf = (name: Name) => `${id}${name}`
  const summary = React.useRef<HTMLDivElement>(null)
  const saveButton = React.useRef<HTMLButtonElement>(null)

  function change(next: Partial<Values>) {
    dispatch({ type: 'change', change: next, booked })
    if (status !== 'saving') setStatus('idle')
  }

  // A field is checked when people leave it. A picker reads what was typed at the
  // same moment, so look at it once it has.
  const [left, setLeft] = React.useState<{ name: Name } | null>(null)
  React.useEffect(() => {
    if (left) dispatch({ type: 'leave', name: left.name, isUnreadable: holdsUnreadable(`${id}${left.name}`), booked })
  }, [left, id, booked])

  const leave = (name: Name) => (event: React.FocusEvent<HTMLElement>) => {
    const next = event.relatedTarget as HTMLElement | null
    if (event.currentTarget.contains(next)) return
    // Save checks everything itself. An error that appears now would move the
    // button away from under the finger.
    if (next === saveButton.current) return
    setLeft({ name })
  }

  function focusField(name: Name) {
    const control = document.getElementById(idOf(name))
    const target = control?.matches('fieldset')
      ? control.querySelector<HTMLElement>('[role=radio][tabindex="0"]')
      : control
    target?.focus()
  }

  async function submit(event: React.FormEvent) {
    event.preventDefault()
    if (status === 'saving') return

    const found = check(values, booked)
    const problemsFound: FormErrors = {}
    for (const name of NAMES) {
      const error = errorOf(name, found, holdsUnreadable(idOf(name)))
      if (error) problemsFound[name] = error
    }
    if (Object.keys(problemsFound).length > 0) {
      setStatus('idle')
      dispatch({ type: 'refuse', errors: problemsFound })
      return
    }

    setStatus('saving')
    try {
      const refused = await onSave(values)
      if (refused && Object.keys(refused).length > 0) {
        setStatus('idle')
        dispatch({ type: 'refuse', errors: refused })
        return
      }
      dispatch({ type: 'save', values })
      setMessage(`${isNew ? 'Workshop created' : 'Changes saved'} at ${clock.format(new Date())}`)
      setStatus('saved')
      // Go to the page of the new workshop here. This sample goes on as its edit page.
      setIsNew(false)
    } catch {
      setStatus('failed')
    }
  }

  // The button was disabled while it worked, so it lost the focus.
  const lastStatus = React.useRef(status)
  React.useEffect(() => {
    const wasSaving = lastStatus.current === 'saving'
    lastStatus.current = status
    if (wasSaving && document.activeElement === document.body) saveButton.current?.focus()
  }, [status])

  React.useEffect(() => {
    if (state.refusals > 0) summary.current?.focus()
  }, [state.refusals])

  // The tab closes, or the address changes: the browser asks with its own words.
  const isDirty = changes > 0
  React.useEffect(() => {
    if (!isDirty) return
    const warn = (event: BeforeUnloadEvent) => event.preventDefault()
    window.addEventListener('beforeunload', warn)
    return () => window.removeEventListener('beforeunload', warn)
  }, [isDirty])

  /** On every link that leaves the form. Use your router's own way to stop a navigation for the rest of the app. */
  function askFirst(event: React.MouseEvent) {
    const link = (event.target as Element).closest('a')
    const opensElsewhere = event.metaKey || event.ctrlKey || event.shiftKey
    if (!link || !isDirty || opensElsewhere) return
    event.preventDefault()
    setLeavingTo(link.getAttribute('href'))
  }

  const destination = React.useRef('')
  function discard() {
    destination.current = leavingTo ?? LIST_HREF
    setLeavingTo(null)
    setStatus('idle')
    dispatch({ type: 'discard' })
  }
  // Once the changes are gone, so that the browser does not ask a second time.
  React.useEffect(() => {
    if (state.discards > 0) window.location.assign(destination.current)
  }, [state.discards])

  /** The error to show under a field. A picker that cannot read its text says so itself. */
  const shownError = (name: Name) => (errors[name] === unreadable(name) ? undefined : errors[name])
  const bind = (name: Name) => ({ id: idOf(name), 'aria-invalid': shownError(name) ? (true as const) : undefined })
  const field = (name: Name, hint?: React.ReactNode) => ({
    label: LABELS[name],
    htmlFor: idOf(name),
    hint,
    error: shownError(name),
    onBlur: leave(name),
  })

  const ends = values.start === null ? undefined : `Ends at ${timeOf(values.start + Number(values.length))}`
  const saveLabel = status === 'failed' ? 'Try again' : isNew ? 'Create workshop' : 'Save changes'

  return (
    <Screen
      isNew={isNew}
      name={saved.name}
      description={isNew ? 'It opens for booking when you create it.' : `${saved.name}. ${booked > 0 ? `${booked} people have booked.` : 'Nobody has booked yet.'}`}
      onClick={askFirst}
    >
      <form className="flex flex-1 flex-col" noValidate aria-label={isNew ? 'New workshop' : 'Edit workshop'} onSubmit={submit}>
        <Columns
          // A picker may hold text it could not read. It goes with the changes.
          key={state.discards}
          className="md:[&_:is(input,select,textarea,button,a)]:scroll-mb-28"
          aside={<Preview values={values} booked={booked} />}
        >
          {listed.length > 0 && (
            <Callout
              ref={summary}
              role="group"
              aria-labelledby={`${id}summary`}
              tabIndex={-1}
              variant={problems > 0 ? 'destructive' : 'success'}
              className="scroll-mt-6 outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              <CalloutContent>
                <CalloutTitle role="heading" aria-level={2} id={`${id}summary`}>
                  {problems > 0 ? `Fix ${count(problems, 'field')} to save` : 'All fixed. Save again.'}
                </CalloutTitle>
                <CalloutDescription>
                  <ul className="mt-1 flex flex-col gap-1">
                    {listed.map((name) => (
                      <li key={name}>
                        {errors[name] ? (
                          <a
                            href={`#${idOf(name)}`}
                            className="inline-block rounded-sm underline underline-offset-4 outline-none focus-visible:ring-2 focus-visible:ring-ring max-md:py-3"
                            onClick={(event) => {
                              event.preventDefault()
                              focusField(name)
                            }}
                          >
                            {errors[name]}
                          </a>
                        ) : (
                          <span className="inline-block text-muted-foreground max-md:py-3">{LABELS[name].replace(' (optional)', '')}: fixed</span>
                        )}
                      </li>
                    ))}
                  </ul>
                </CalloutDescription>
              </CalloutContent>
            </Callout>
          )}

          <Group title="About the workshop">
            <Field {...field('name', 'People see it in the calendar and on their ticket.')}>
              <Input {...bind('name')} value={values.name} onChange={(event) => change({ name: event.target.value })} />
            </Field>
            <Field {...field('description', `${values.description.length} of ${DESCRIPTION_LIMIT} characters`)}>
              <Textarea
                {...bind('description')}
                rows={4}
                maxRows={12}
                value={values.description}
                onChange={(event) => change({ description: event.target.value })}
              />
            </Field>
            <Field {...field('category')}>
              <NativeSelect
                {...bind('category')}
                value={values.category}
                onChange={(event) => change({ category: event.target.value })}
              >
                <option value="" disabled>
                  Choose a category
                </option>
                {CATEGORIES.map((category) => (
                  <option key={category.id} value={category.id}>
                    {category.name}
                  </option>
                ))}
              </NativeSelect>
            </Field>
          </Group>

          <Group
            title="When and where"
            description={booked > 0 ? `The ${booked} people who booked get an email when you change any of these.` : undefined}
          >
            <Field {...field('date')}>
              <DatePicker
                {...bind('date')}
                className="w-52"
                locale={LOCALE}
                value={values.date}
                invalidMessage={UNREADABLE.date}
                onChange={(next) => change({ date: next })}
                onClear={() => change({ date: undefined })}
              />
            </Field>
            <div className="flex flex-wrap gap-x-4 gap-y-6">
              <Field className="w-36" {...field('start')}>
                <TimePicker
                  {...bind('start')}
                  locale={LOCALE}
                  step={30}
                  value={values.start}
                  invalidMessage={UNREADABLE.start}
                  onValueChange={(next) => change({ start: next })}
                />
              </Field>
              <Field className="w-36" {...field('length', ends)}>
                <NativeSelect
                  {...bind('length')}
                  value={values.length}
                  onChange={(event) => change({ length: event.target.value })}
                >
                  {LENGTHS.map((length) => (
                    <option key={length.id} value={length.id}>
                      {length.name}
                    </option>
                  ))}
                </NativeSelect>
              </Field>
            </div>
            <Choice
              id={idOf('room')}
              label={LABELS.room}
              error={errors.room}
              value={values.room}
              options={ROOMS.map((room) => ({ id: room.id, name: room.name, detail: `${room.seats} seats` }))}
              onChoose={(room) => change({ room })}
              onBlur={leave('room')}
            />
          </Group>

          <Group title="Places and price">
            <Field {...field('places', booked > 0 ? `${booked} are booked.` : undefined)}>
              {(control) => (
                <div className="w-24">
                  <Input
                    {...bind('places')}
                    {...control}
                    inputMode="numeric"
                    autoComplete="off"
                    value={values.places}
                    onChange={(event) => change({ places: event.target.value })}
                  />
                </div>
              )}
            </Field>
            <Field {...field('price', 'Enter 0 for a free workshop.')}>
              {(control) => (
                <div className="w-36">
                  <InputGroup>
                    <InputGroupAddon>$</InputGroupAddon>
                    <Input
                      {...bind('price')}
                      {...control}
                      inputMode="decimal"
                      autoComplete="off"
                      value={values.price}
                      onChange={(event) => change({ price: event.target.value })}
                    />
                  </InputGroup>
                </div>
              )}
            </Field>
            <Field
              layout="inline"
              {...field('waitingList', 'When somebody cancels, the first person on it gets an email.')}
            >
              <Checkbox
                id={idOf('waitingList')}
                checked={values.waitingList}
                onCheckedChange={(checked) => change({ waitingList: checked === true })}
              />
            </Field>
            <Choice
              id={idOf('cancellation')}
              label={LABELS.cancellation}
              error={errors.cancellation}
              value={values.cancellation}
              options={CANCELLATIONS}
              onChoose={(cancellation) => change({ cancellation })}
              onBlur={leave('cancellation')}
            />
          </Group>
        </Columns>

        {/* On a phone the bar is the end of the form: over the page it would hide the field above the keyboard. */}
        <div className="z-10 bg-background md:sticky md:bottom-0 md:border-t md:border-border">
          <div className={`${CONTAINER} pb-[max(1rem,env(safe-area-inset-bottom))] md:pt-4`}>
            <div className="flex max-w-xl flex-col gap-4">
              {status === 'failed' && (
                <Callout variant="destructive">
                  <CalloutContent>
                    <CalloutTitle role="heading" aria-level={2}>
                      {isNew ? 'The workshop was not created' : 'The changes were not saved'}
                    </CalloutTitle>
                    <CalloutDescription>
                      Check your connection and try again. Everything you entered is still here.
                    </CalloutDescription>
                  </CalloutContent>
                </Callout>
              )}
              <div className="flex flex-wrap items-center gap-x-3 gap-y-2">
                <Button ref={saveButton} type="submit" touchTarget loading={status === 'saving'}>
                  {saveLabel}
                </Button>
                <Button asChild variant="outline" touchTarget>
                  <a href={isNew ? LIST_HREF : WORKSHOP_HREF} onClick={askFirst}>
                    Cancel
                  </a>
                </Button>
                <p className="text-sm text-muted-foreground max-sm:basis-full">
                  <span role="status">{status === 'saving' ? 'Saving…' : status === 'saved' ? message : ''}</span>
                  {(status === 'idle' || status === 'failed') && (
                    <Standing isNew={isNew} changes={changes} problems={problems} />
                  )}
                </p>
              </div>
            </div>
          </div>
        </div>
      </form>

      <Dialog open={leavingTo !== null} onOpenChange={(open) => !open && setLeavingTo(null)}>
        <DialogOverlay />
        <DialogContent role="alertdialog">
          <DialogHeader>
            <DialogTitle>Leave without saving?</DialogTitle>
            <DialogDescription>
              {isNew
                ? 'The workshop is not created yet. What you entered will be lost.'
                : `You have ${count(changes, 'unsaved change')}. ${changes === 1 ? 'It' : 'They'} will be lost.`}
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button variant="outline" touchTarget onClick={() => setLeavingTo(null)}>
              Keep editing
            </Button>
            <Button variant="destructive" touchTarget onClick={discard}>
              Discard changes
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </Screen>
  )
}

/** How the form stands, beside its buttons. */
function Standing({ isNew, changes, problems }: { isNew: boolean; changes: number; problems: number }) {
  if (problems > 0) return <span className="text-destructive-text">{count(problems, 'field')} to fix</span>
  if (isNew) return changes > 0 ? 'Not created yet' : null
  return changes > 0 ? count(changes, 'unsaved change') : 'No unsaved changes'
}

// ---------------------------------------------------------------------------
// Parts
// ---------------------------------------------------------------------------

const CONTAINER = 'mx-auto w-full max-w-5xl px-4 sm:px-6 lg:px-8'

function Screen({
  isNew = false,
  name,
  description,
  onClick,
  children,
}: {
  isNew?: boolean
  name: string
  description: React.ReactNode
  onClick?: (event: React.MouseEvent) => void
  children: React.ReactNode
}) {
  const list = { label: 'Workshops', href: LIST_HREF }
  const trail = isNew
    ? [list, { label: 'New workshop', href: '#workshops/new' }]
    : [list, { label: name, href: WORKSHOP_HREF }, { label: 'Edit', href: `${WORKSHOP_HREF}/edit` }]
  return (
    <main className="flex min-h-dvh flex-col bg-background text-foreground">
      <div className={`${CONTAINER} flex flex-col gap-4 pt-6`}>
        <Breadcrumbs items={trail} onClick={onClick} />
        <PageHeader title={isNew ? 'New workshop' : 'Edit workshop'} description={description} />
      </div>
      {children}
    </main>
  )
}

/** The fields, and what follows from them: beside the fields from 1024 px, under them before. */
function Columns({ aside, className = '', children }: { aside: React.ReactNode; className?: string; children: React.ReactNode }) {
  return (
    <div className={`${CONTAINER} grid flex-1 content-start gap-10 py-6 lg:grid-cols-[minmax(0,36rem)_20rem] lg:gap-x-12 lg:pb-12 ${className}`}>
      <div className="flex min-w-0 max-w-xl flex-col gap-10">{children}</div>
      <div className="min-w-0 max-w-xl lg:sticky lg:top-6 lg:self-start">{aside}</div>
    </div>
  )
}

function Group({ title, description, children }: { title: string; description?: string; children: React.ReactNode }) {
  const id = React.useId()
  return (
    <section aria-labelledby={id}>
      <h2 id={id} className="text-base font-semibold">
        {title}
      </h2>
      {description && <p className="mt-1 text-sm text-muted-foreground">{description}</p>}
      <div className="mt-4 flex flex-col gap-6">{children}</div>
    </section>
  )
}

function ErrorText({ children }: { children: React.ReactNode }) {
  return <span className="text-destructive-text">{children}</span>
}

/** One choice out of 2 to 5, all in view. */
function Choice({
  id,
  label,
  error,
  value,
  options,
  onChoose,
  onBlur,
}: {
  id: string
  label: string
  error?: string
  value: string
  options: { id: string; name: string; detail?: string }[]
  onChoose: (id: string) => void
  onBlur: (event: React.FocusEvent<HTMLElement>) => void
}) {
  const errorId = `${id}-error`
  return (
    <fieldset id={id} className="min-w-0" aria-describedby={error ? errorId : undefined} onBlur={onBlur}>
      <legend className="text-sm font-medium">{label}</legend>
      <RadioGroup className="mt-2 pointer-coarse:gap-0" value={value} onValueChange={onChoose}>
        {options.map((option) => (
          <RadioItem key={option.id} value={option.id} className="pointer-coarse:py-3">
            {option.name}
            {option.detail && <span className="text-muted-foreground">, {option.detail}</span>}
          </RadioItem>
        ))}
      </RadioGroup>
      {error && (
        <p id={errorId} className="mt-2 text-xs">
          <ErrorText>{error}</ErrorText>
        </p>
      )}
    </fieldset>
  )
}

/** What people who book will see, and what the numbers come to. It holds no field and no button. */
function Preview({ values, booked }: { values: Values; booked: number }) {
  const headingId = React.useId()
  const { date, start } = values
  const category = CATEGORIES.find(({ id }) => id === values.category)?.name
  const room = ROOMS.find(({ id }) => id === values.room)?.name
  const errors = check(values, booked)
  const places = errors.places ? null : Number(values.places)
  const price = errors.price ? null : Number(values.price)
  const time = start === null ? 'no time yet' : `${timeOf(start)} to ${timeOf(start + Number(values.length))}`

  return (
    <Card variant="subtle" padding="default" asChild>
      <aside aria-labelledby={headingId}>
        <h2 id={headingId} className="text-sm font-semibold">
          On the booking page
        </h2>
        <div className="mt-4 flex flex-col items-start gap-2 text-sm">
          {category && <Badge variant="outline">{category}</Badge>}
          <p className="max-w-full break-words text-base font-semibold">{values.name.trim() || 'No name yet'}</p>
          <p>{date ? `${longDate.format(date)}, ${time}` : 'No date yet'}</p>
          <p>{room ?? 'No room yet'}</p>
          <p>{price === null ? 'No price yet' : price === 0 ? 'Free' : `${money(price)} a person`}</p>
          {places !== null && (
            <p className="text-muted-foreground">
              {places > booked ? `${count(places - booked, 'place')} left` : values.waitingList ? 'Full, with a waiting list' : 'Full'}
            </p>
          )}
        </div>
        {places !== null && price !== null && price > 0 && (
          <p className="mt-4 text-sm text-muted-foreground">
            If every place sells: <span className="font-medium text-foreground">{money(places * price)}</span>
          </p>
        )}
      </aside>
    </Card>
  )
}

// ---------------------------------------------------------------------------
// Loading: what is known is real, and each field has its final size.
// ---------------------------------------------------------------------------

const FIELD = '2.5rem'

function LoadingForm() {
  return (
    <Screen name="Workshop" description={<Skeleton width="16rem" height="1.25rem" />}>
      <p role="status" className="sr-only">
        Loading the workshop
      </p>
      <div aria-busy="true" className="flex flex-1 flex-col">
        <Columns
          aside={
            <Card variant="subtle" padding="default">
              <h2 className="text-sm font-semibold">On the booking page</h2>
              <div className="mt-4 flex flex-col gap-3">
                <Skeleton width="60%" height="1.25rem" />
                <Skeleton width="100%" height="1rem" />
                <Skeleton width="40%" height="1rem" />
              </div>
            </Card>
          }
        >
          <Group title="About the workshop">
            <Waiting label={LABELS.name} />
            <Waiting label={LABELS.description} height="6rem" />
            <Waiting label={LABELS.category} />
          </Group>
          <Group title="When and where">
            <Waiting label={LABELS.date} width="13rem" />
            <div className="flex flex-wrap gap-x-4 gap-y-6">
              <Waiting label={LABELS.start} width="9rem" />
              <Waiting label={LABELS.length} width="9rem" />
            </div>
            <Waiting label={LABELS.room} width="9rem" height="5.25rem" />
          </Group>
          <Group title="Places and price">
            <Waiting label={LABELS.places} width="6rem" />
            <Waiting label={LABELS.price} width="9rem" />
          </Group>
        </Columns>
      </div>
    </Screen>
  )
}

function Waiting({ label, width = '100%', height = FIELD }: { label: string; width?: string; height?: string }) {
  return (
    <div className="flex flex-col gap-1.5">
      <span className="text-sm font-medium">{label}</span>
      <Skeleton shape="rounded" width={width} height={height} />
    </div>
  )
}
