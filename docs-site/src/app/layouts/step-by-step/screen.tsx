'use client'

import * as React from 'react'
import {
  Button,
  Callout,
  CalloutContent,
  CalloutDescription,
  CalloutTitle,
  Checkbox,
  Field,
  Input,
  NativeSelect,
  ProgressBar,
  RadioGroup,
  RadioItem,
  Skeleton,
  Step,
  StepContent,
  StepDescription,
  StepIndicator,
  Steps,
  Textarea,
  cn,
} from '@refraction-ui/react'

// ---------------------------------------------------------------------------
// Sample data. Replace it with the order this person opened.
// ---------------------------------------------------------------------------

const ORDER = {
  number: '40718',
  email: 'sam.okafor@example.com',
  card: 'card ending 4402',
  address: '14 Linden Row, Flat 3',
  returnBy: '8 April',
  items: [
    { id: 'backpack', name: 'Trail backpack, 28 L', detail: 'Moss green', cents: 8400 },
    { id: 'mugs', name: 'Enamel mugs, set of 2', detail: 'White with blue rim', cents: 2200 },
    { id: 'socks', name: 'Wool socks', detail: 'Size M', cents: 1600 },
    { id: 'gift-card', name: 'Gift card', detail: 'Gift cards can’t be returned', cents: 2500, locked: true },
  ],
}

const RETURN_NUMBER = 'R-20418'
const POSTAGE_CENTS = 450
const PICKUP_SLOTS = [
  'Tuesday 17 March, 9:00 to 13:00',
  'Tuesday 17 March, 13:00 to 17:00',
  'Thursday 19 March, 9:00 to 13:00',
]

const REASONS = [
  { id: 'damaged', label: 'It arrived damaged or faulty', short: 'Damaged or faulty' },
  { id: 'wrong', label: 'It is not what I ordered', short: 'Not what I ordered' },
  { id: 'unsuitable', label: 'It does not fit or suit me', short: 'Does not suit me' },
  { id: 'unneeded', label: 'I no longer need it', short: 'No longer needed' },
]

const HANDOVERS = [
  {
    id: 'dropoff',
    label: 'Drop it off at a parcel shop',
    detail: 'Any shop, until 28 March. No appointment.',
    short: 'Drop-off',
  },
  { id: 'pickup', label: 'Have it picked up', detail: `From ${ORDER.address}. Free.`, short: 'Pickup' },
]

const money = (cents: number) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(cents / 100)

/** Stands in for the request that books the return. */
const bookReturn = () => new Promise<void>((resolve) => setTimeout(resolve, 900))

// ---------------------------------------------------------------------------
// The steps, the answers and the rules between them
// ---------------------------------------------------------------------------

const STEPS = [
  { id: 'items', label: 'Items', title: 'What are you sending back?', help: 'Choose everything that goes in the same parcel.' },
  { id: 'reason', label: 'Reason', title: 'What is the reason for the return?', help: 'It decides what we can offer you in the next step.' },
  { id: 'offer', label: 'What you get', title: 'What would you like instead?', help: 'These are the choices for the items and the reason you gave.' },
  { id: 'handover', label: 'Hand-over', title: 'How will you send the parcel?', help: 'We email you the label either way.' },
  { id: 'review', label: 'Review', title: 'Check your return', help: 'Nothing is booked until you press the button below.' },
] as const

const REVIEW = STEPS.length - 1

interface Answers {
  items: string[]
  reason: string
  damage: string
  offer: string
  handover: string
  slot: string
  phone: string
}

type Errors = Partial<Record<keyof Answers, string>>

const NO_ANSWERS: Answers = { items: [], reason: '', damage: '', offer: '', handover: '', slot: '', phone: '' }

const SAMPLE_ANSWERS: Answers = {
  items: ['backpack', 'mugs'],
  reason: 'unsuitable',
  damage: '',
  offer: 'refund',
  handover: 'pickup',
  slot: PICKUP_SLOTS[0],
  phone: '555 010 4477',
}

const chosenItems = (answers: Answers) => ORDER.items.filter((item) => answers.items.includes(item.id))
const count = (items: unknown[]) => (items.length === 1 ? '1 item' : `${items.length} items`)

/** What can be offered depends on the items and on the reason: this is why it is a step of its own. */
function offersFor(answers: Answers) {
  const value = chosenItems(answers).reduce((sum, item) => sum + item.cents, 0)
  const ourFault = answers.reason === 'damaged' || answers.reason === 'wrong'
  const postage = ourFault ? 0 : POSTAGE_CENTS
  const refund = {
    id: 'refund',
    label: 'Refund to my card',
    short: 'Refund to card',
    detail: postage
      ? `${money(value - postage)} to the ${ORDER.card}, after ${money(postage)} for return postage.`
      : `${money(value)} to the ${ORDER.card}. We pay the return postage.`,
    value,
    postage,
  }
  const credit = {
    id: 'credit',
    label: 'Store credit',
    short: 'Store credit',
    detail: `${money(value)} to spend on your next order. We pay the return postage.`,
    value,
    postage: 0,
  }
  const replacement = {
    id: 'replacement',
    label: 'Send me the same again',
    short: 'Replacement',
    detail: 'It leaves on the day your parcel is scanned. You pay nothing.',
    value: 0,
    postage: 0,
  }
  return ourFault ? [replacement, refund, credit] : [refund, credit]
}

/** What is still missing in one step. The words say what to do. */
function check(step: number, answers: Answers): Errors {
  const errors: Errors = {}
  switch (STEPS[step].id) {
    case 'items':
      if (!answers.items.length) errors.items = 'Choose at least one item.'
      break
    case 'reason':
      if (!answers.reason) errors.reason = 'Choose the reason that fits best.'
      if (answers.reason === 'damaged' && !answers.damage.trim())
        errors.damage = 'Say what is wrong with it. One sentence is enough.'
      break
    case 'offer':
      if (!answers.offer) errors.offer = 'Choose what you would like instead.'
      break
    case 'handover':
      if (!answers.handover) errors.handover = 'Choose how you will send the parcel.'
      if (answers.handover === 'pickup') {
        if (!answers.slot) errors.slot = 'Choose a time for the pickup.'
        if (answers.phone.replace(/\D/g, '').length < 8)
          errors.phone = 'Enter a phone number with at least 8 digits.'
      }
      break
  }
  return errors
}

const isDone = (step: number, answers: Answers) => Object.keys(check(step, answers)).length === 0

/** The first step that still needs an answer, or the review. */
const firstOpen = (answers: Answers) => STEPS.findIndex((_, i) => i === REVIEW || !isDone(i, answers))

/** The answer in a few words, for the list of steps. */
function shortAnswer(step: number, answers: Answers): string | undefined {
  switch (STEPS[step].id) {
    case 'items':
      return count(answers.items)
    case 'reason':
      return REASONS.find((reason) => reason.id === answers.reason)?.short
    case 'offer':
      return offersFor(answers).find((offer) => offer.id === answers.offer)?.short
    case 'handover':
      return HANDOVERS.find((handover) => handover.id === answers.handover)?.short
  }
}

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

export interface StepByStepScreenProps {
  /** `error`: booking has just failed, on the review step. */
  state?: 'ready' | 'loading' | 'empty' | 'error'
}

export default function StepByStepScreen({ state = 'ready' }: StepByStepScreenProps) {
  return <ReturnItems key={state} state={state} />
}

function ReturnItems({ state }: Required<StepByStepScreenProps>) {
  const id = React.useId()
  const failedBefore = state === 'error'

  const [view, setView] = React.useState<'steps' | 'saved' | 'booked'>('steps')
  const [step, setStep] = React.useState(failedBefore ? REVIEW : 0)
  const [reached, setReached] = React.useState(failedBefore ? REVIEW : 0)
  const [answers, setAnswers] = React.useState(failedBefore ? SAMPLE_ANSWERS : NO_ANSWERS)
  const [errors, setErrors] = React.useState<Errors>({})
  const [offerLost, setOfferLost] = React.useState(false)
  const [booking, setBooking] = React.useState(false)
  const [failed, setFailed] = React.useState(failedBefore)

  const form = React.useRef<HTMLFormElement>(null)
  const heading = React.useRef<HTMLHeadingElement>(null)
  const bookButton = React.useRef<HTMLButtonElement>(null)
  const moved = React.useRef(false)

  // A new step is a new page: the keyboard and the screen reader start at its question.
  React.useEffect(() => {
    if (moved.current) heading.current?.focus()
  }, [view, step])

  // The button was disabled while it worked, so it lost the focus.
  const retry = React.useRef(false)
  React.useEffect(() => {
    if (failed && retry.current) bookButton.current?.focus()
  }, [failed])

  /** Put the step in the URL here (`?step=reason`), so that the browser's Back goes one step back. */
  function go(next: number) {
    moved.current = true
    setErrors({})
    setFailed(false)
    setStep(next)
    setReached((furthest) => Math.max(furthest, next))
    setView('steps')
  }

  function show(next: 'saved' | 'booked') {
    moved.current = true
    setView(next)
  }

  /** Send the draft to your server from here too, so that a closed tab loses nothing. */
  function answer(change: Partial<Answers>) {
    const next = { ...answers, ...change }
    if (next.offer && !offersFor(next).some((offer) => offer.id === next.offer)) {
      next.offer = ''
      setOfferLost(true)
    }
    if (change.offer) setOfferLost(false)
    setAnswers(next)
    setErrors((shown) => {
      const left = { ...shown }
      for (const field of Object.keys(change)) delete left[field as keyof Answers]
      return left
    })
  }

  // Someone who changes one answer from the review goes straight back to it,
  // unless the change has opened another question.
  const cameFromReview = reached === REVIEW && step !== REVIEW
  const after = cameFromReview
    ? STEPS.findIndex((_, i) => i === REVIEW || (i !== step && !isDone(i, answers)))
    : step + 1

  async function submit(event: React.FormEvent) {
    event.preventDefault()
    if (booking) return
    const found = check(step, answers)
    const firstWrong = Object.keys(found)[0]
    if (firstWrong) {
      setErrors(found)
      form.current
        ?.querySelector(`[data-field="${firstWrong}"]`)
        ?.querySelector<HTMLElement>('input, select, textarea, button:not(:disabled):not([tabindex="-1"])')
        ?.focus()
      return
    }
    if (step !== REVIEW) return go(after)
    setBooking(true)
    setFailed(false)
    try {
      await bookReturn()
      show('booked')
    } catch {
      retry.current = true
      setFailed(true)
    } finally {
      setBooking(false)
    }
  }

  if (state === 'loading') return <Loading />

  if (state === 'empty')
    return (
      <Frame>
        <Message
          icon="box"
          title="Nothing on this order can be returned"
          text={`The 30 days to return order ${ORDER.number} ended on ${ORDER.returnBy}. A broken item is still covered by the 2-year guarantee.`}
        >
          <Button asChild>
            <a href="#guarantee">Report a broken item</a>
          </Button>
          <Button variant="outline" asChild>
            <a href="#orders">Back to your orders</a>
          </Button>
        </Message>
      </Frame>
    )

  if (view === 'saved')
    return (
      <Frame>
        <Message
          icon="saved"
          headingRef={heading}
          title="Your return is saved"
          text={`You are at step ${step + 1} of ${STEPS.length}, ${STEPS[step].label}. Nothing is booked yet. You can finish it from order ${ORDER.number} until ${ORDER.returnBy}.`}
        >
          <Button onClick={() => go(step)}>Continue your return</Button>
          <Button variant="outline" asChild>
            <a href="#orders">Back to your orders</a>
          </Button>
        </Message>
      </Frame>
    )

  if (view === 'booked')
    return (
      <Frame>
        <Booked answers={answers} headingRef={heading} />
      </Frame>
    )

  const current = STEPS[step]
  const reachable = Math.min(reached, firstOpen(answers))
  const errorId = (field: keyof Answers) => (errors[field] ? `${id}-${field}-error` : undefined)
  const fields: FieldsProps = { answers, answer, errors, errorId, titleId: `${id}-title` }

  return (
    <Frame
      action={
        <Button variant="ghost" size="sm" touchTarget className="-me-3 shrink-0" disabled={booking} onClick={() => show('saved')}>
          Save and exit
        </Button>
      }
    >
      <div className="lg:grid lg:grid-cols-[14rem_minmax(0,36rem)] lg:gap-16 lg:py-12">
        <nav aria-label="Steps" className="hidden lg:block">
          <Steps role="list">
            {STEPS.map((item, i) => {
              const done = i !== step && i < reached && isDone(i, answers)
              const status = i === step ? 'active' : done ? 'completed' : 'upcoming'
              return (
                <Step key={item.id} role="listitem" status={status}>
                  <StepIndicator status={status} aria-hidden="true">
                    {done ? <Icon name="check" className="size-4" /> : i + 1}
                  </StepIndicator>
                  <StepContent className="text-sm leading-5">
                    {i !== step && i <= reachable && !booking ? (
                      <button
                        type="button"
                        onClick={() => go(i)}
                        className="rounded-sm text-start font-semibold after:absolute after:inset-0 hover:underline focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px]"
                      >
                        {item.label}
                        {done && <span className="sr-only">, done</span>}
                      </button>
                    ) : (
                      <span className={i === step ? 'font-semibold' : 'font-medium'}>{item.label}</span>
                    )}
                    {done && <StepDescription>{shortAnswer(i, answers)}</StepDescription>}
                  </StepContent>
                </Step>
              )
            })}
          </Steps>
        </nav>

        <form ref={form} noValidate onSubmit={submit} className="mx-auto w-full min-w-0 max-w-[36rem]">
          <div className="pt-5 sm:pt-8 lg:hidden">
            <p className="text-sm text-muted-foreground">
              Step {step + 1} of {STEPS.length}
              <span className="text-foreground"> · {current.label}</span>
            </p>
            <ProgressBar
              className="mt-2"
              size="sm"
              value={step + 1}
              max={STEPS.length}
              aria-label="Progress of the return"
              aria-valuetext={`Step ${step + 1} of ${STEPS.length}: ${current.label}`}
            />
          </div>

          <div className="pb-8 pt-6 lg:pt-0">
            <h1 id={fields.titleId} ref={heading} tabIndex={-1} className="text-2xl font-semibold tracking-tight outline-none">
              {current.title}
            </h1>
            <p className="mt-2 text-sm text-muted-foreground">{current.help}</p>
            <div className="mt-6">
              {current.id === 'items' && <ItemsStep {...fields} />}
              {current.id === 'reason' && <ReasonStep {...fields} />}
              {current.id === 'offer' && <OfferStep {...fields} offerLost={offerLost} />}
              {current.id === 'handover' && <HandoverStep {...fields} />}
              {current.id === 'review' && <ReviewStep answers={answers} disabled={booking} onChange={go} />}
            </div>
          </div>

          <div className="border-t border-border pb-12 pt-5 lg:pb-0">
            {failed && (
              <Callout variant="destructive" className="mb-5">
                <CalloutContent>
                  <CalloutTitle>We couldn’t book the return</CalloutTitle>
                  <CalloutDescription>
                    Nothing was sent and your answers are saved. Check your connection, then try again.
                  </CalloutDescription>
                </CalloutContent>
              </Callout>
            )}
            <div className="flex items-center gap-3">
              {step > 0 && (
                <Button variant="outline" size="lg" disabled={booking} onClick={() => go(step - 1)}>
                  Back
                </Button>
              )}
              <Button ref={bookButton} type="submit" size="lg" loading={booking} className="ms-auto max-sm:flex-1">
                {step === REVIEW ? (failed ? 'Try again' : 'Book the return') : cameFromReview && after === REVIEW ? 'Save and review' : 'Continue'}
              </Button>
            </div>
          </div>
        </form>
      </div>
    </Frame>
  )
}

/** Only the name of the task and the way out: no site navigation while a task is open. */
function Frame({ action, children }: { action?: React.ReactNode; children: React.ReactNode }) {
  return (
    <div className="flex min-h-dvh flex-col bg-background text-foreground">
      <header className="border-b border-border">
        <div className="mx-auto flex h-14 w-full max-w-[57rem] items-center justify-between gap-4 px-4 sm:px-6">
          <p className="min-w-0 truncate text-sm">
            <span className="font-semibold">Return items</span>
            <span className="text-muted-foreground"> · Order {ORDER.number}</span>
          </p>
          {action}
        </div>
      </header>
      <main className="mx-auto w-full max-w-[57rem] flex-1 px-4 sm:px-6">{children}</main>
    </div>
  )
}

// ---------------------------------------------------------------------------
// One component for each step
// ---------------------------------------------------------------------------

interface FieldsProps {
  answers: Answers
  answer: (change: Partial<Answers>) => void
  errors: Errors
  /** The id of a field's message, while it has one. */
  errorId: (field: keyof Answers) => string | undefined
  /** The question of the step, which names its group of choices. */
  titleId: string
}

const choice =
  'flex items-start rounded-lg border border-input p-4 text-sm leading-5 transition-colors motion-reduce:transition-none data-[state=checked]:border-primary data-[state=checked]:bg-primary-soft'

function ErrorText({ id, children }: { id?: string; children?: string }) {
  if (!children) return null
  return (
    <p id={id} role="alert" className="mt-2 text-sm text-destructive-text">
      {children}
    </p>
  )
}

function ItemsStep({ answers, answer, errors, errorId, titleId }: FieldsProps) {
  return (
    <div data-field="items" role="group" aria-labelledby={titleId} aria-describedby={errorId('items')}>
      <div className="flex flex-col gap-2">
        {ORDER.items.map((item) => {
          const checked = answers.items.includes(item.id)
          return (
            <label
              key={item.id}
              data-state={checked ? 'checked' : 'unchecked'}
              className={cn(choice, 'gap-3', item.locked ? 'cursor-not-allowed text-muted-foreground' : 'cursor-pointer hover:bg-muted/50')}
            >
              <Checkbox
                className="mt-0.5"
                checked={checked}
                disabled={item.locked}
                onCheckedChange={(on) =>
                  answer({ items: on ? [...answers.items, item.id] : answers.items.filter((other) => other !== item.id) })
                }
              />
              <span className="min-w-0 flex-1">
                <span className="block font-medium">{item.name}</span>
                <span className="block text-muted-foreground">{item.detail}</span>
              </span>
              <span className="tabular-nums">{money(item.cents)}</span>
            </label>
          )
        })}
      </div>
      <ErrorText id={errorId('items')}>{errors.items}</ErrorText>
    </div>
  )
}

function Choices({
  field,
  options,
  onChoose,
  answers,
  errors,
  errorId,
  titleId,
}: FieldsProps & {
  field: 'reason' | 'offer' | 'handover'
  options: Array<{ id: string; label: string; detail?: string }>
  onChoose: (id: string) => void
}) {
  return (
    <div data-field={field} role="group" aria-labelledby={titleId} aria-describedby={errorId(field)}>
      <RadioGroup className="gap-2" value={answers[field]} onValueChange={onChoose}>
        {options.map((option) => (
          <RadioItem key={option.id} value={option.id} className={cn(choice, '[--rfr-radio-gap:0.75rem] hover:bg-muted/50')}>
            <span className="block font-medium">{option.label}</span>
            {option.detail && <span className="block text-muted-foreground">{option.detail}</span>}
          </RadioItem>
        ))}
      </RadioGroup>
      <ErrorText id={errorId(field)}>{errors[field]}</ErrorText>
    </div>
  )
}

function ReasonStep(props: FieldsProps) {
  const { answers, answer, errors, errorId } = props
  return (
    <>
      <Choices {...props} field="reason" options={REASONS} onChoose={(reason) => answer({ reason })} />
      {answers.reason === 'damaged' && (
        <div data-field="damage" className="mt-6">
          <Field label="What is wrong with it?" hint="For example: one mug has a chip on the rim.">
            <Textarea
              rows={3}
              value={answers.damage}
              onChange={(event) => answer({ damage: event.target.value })}
              aria-invalid={errors.damage ? true : undefined}
              aria-describedby={errorId('damage')}
            />
          </Field>
          <ErrorText id={errorId('damage')}>{errors.damage}</ErrorText>
        </div>
      )}
    </>
  )
}

function OfferStep({ offerLost, ...props }: FieldsProps & { offerLost: boolean }) {
  const offers = offersFor(props.answers)
  return (
    <>
      {offerLost && offers.every((offer) => offer.id !== 'replacement') && (
        <Callout variant="info" className="mb-4">
          <CalloutContent>
            <CalloutDescription>
              You had chosen a replacement. We only send one for a damaged or wrong item, so please choose again.
            </CalloutDescription>
          </CalloutContent>
        </Callout>
      )}
      <Choices {...props} field="offer" options={offers} onChoose={(offer) => props.answer({ offer })} />
    </>
  )
}

function HandoverStep(props: FieldsProps) {
  const { answers, answer, errors, errorId } = props
  return (
    <>
      <Choices {...props} field="handover" options={HANDOVERS} onChoose={(handover) => answer({ handover })} />
      {answers.handover === 'pickup' && (
        <div className="mt-6 flex flex-col gap-6 sm:max-w-sm">
          <div data-field="slot">
            <Field label="Pickup time">
              <NativeSelect
                containerClassName="w-full"
                value={answers.slot}
                onChange={(event) => answer({ slot: event.target.value })}
                aria-invalid={errors.slot ? true : undefined}
                aria-describedby={errorId('slot')}
              >
                <option value="" disabled>
                  Choose a time
                </option>
                {PICKUP_SLOTS.map((slot) => (
                  <option key={slot}>{slot}</option>
                ))}
              </NativeSelect>
            </Field>
            <ErrorText id={errorId('slot')}>{errors.slot}</ErrorText>
          </div>
          <div data-field="phone">
            <Field label="Phone number" hint="The driver calls 30 minutes before arriving.">
              <Input
                type="tel"
                autoComplete="tel"
                value={answers.phone}
                onChange={(event) => answer({ phone: event.target.value })}
                aria-invalid={errors.phone ? true : undefined}
                aria-describedby={errorId('phone')}
              />
            </Field>
            <ErrorText id={errorId('phone')}>{errors.phone}</ErrorText>
          </div>
        </div>
      )}
    </>
  )
}

function ReviewStep({ answers, disabled, onChange }: { answers: Answers; disabled: boolean; onChange: (step: number) => void }) {
  const items = chosenItems(answers)
  const offer = offersFor(answers).find((option) => option.id === answers.offer)
  const reason = REASONS.find((option) => option.id === answers.reason)
  const handover = HANDOVERS.find((option) => option.id === answers.handover)
  const shown: Record<string, React.ReactNode> = {
    items: items.map((item) => (
      <p key={item.id} className="flex justify-between gap-4">
        <span>{item.name}</span>
        <span className="tabular-nums">{money(item.cents)}</span>
      </p>
    )),
    reason: (
      <>
        <p>{reason?.label}</p>
        {answers.reason === 'damaged' && <p className="text-muted-foreground">{answers.damage}</p>}
      </>
    ),
    offer: <p>{offer?.label}</p>,
    handover: (
      <>
        <p>{handover?.label}</p>
        <p className="text-muted-foreground">
          {answers.handover === 'pickup' ? `${answers.slot}, ${ORDER.address}. Phone ${answers.phone}` : handover?.detail}
        </p>
      </>
    ),
  }
  return (
    <>
      <div className="divide-y divide-border border-y border-border">
        {STEPS.slice(0, REVIEW).map((item, i) => (
          <section key={item.id} className="flex items-start gap-4 py-4 text-sm leading-5">
            <div className="min-w-0 flex-1 break-words">
              <h2 className="font-semibold">{item.label}</h2>
              <div className="mt-1 flex flex-col gap-1">{shown[item.id]}</div>
            </div>
            <Button
              variant="link"
              size="sm"
              touchTarget
              className="-me-3 -mt-1.5"
              aria-label={`Change ${item.label.toLowerCase()}`}
              disabled={disabled}
              onClick={() => onChange(i)}
            >
              Change
            </Button>
          </section>
        ))}
      </div>
      {offer && offer.value > 0 ? (
        <dl className="mt-4 flex flex-col gap-1 text-sm tabular-nums">
          <div className="flex justify-between gap-4 text-muted-foreground">
            <dt>{count(items)}</dt>
            <dd>{money(offer.value)}</dd>
          </div>
          <div className="flex justify-between gap-4 text-muted-foreground">
            <dt>Return postage</dt>
            <dd>{offer.postage ? `−${money(offer.postage)}` : 'Free'}</dd>
          </div>
          <div className="mt-1 flex justify-between gap-4 text-base font-semibold">
            <dt>You get back</dt>
            <dd>{money(offer.value - offer.postage)}</dd>
          </div>
        </dl>
      ) : (
        <p className="mt-4 text-sm text-muted-foreground">{offer?.detail}</p>
      )}
    </>
  )
}

// ---------------------------------------------------------------------------
// Before, beside and after the steps
// ---------------------------------------------------------------------------

function Message({
  icon,
  title,
  text,
  headingRef,
  children,
}: {
  icon: 'box' | 'saved' | 'check'
  title: string
  text: React.ReactNode
  headingRef?: React.Ref<HTMLHeadingElement>
  children: React.ReactNode
}) {
  return (
    <div className="mx-auto w-full max-w-[36rem] py-10 sm:py-16">
      <div
        className={cn(
          'flex size-12 items-center justify-center rounded-full',
          icon === 'check' ? 'bg-success/10 text-success-text' : 'bg-muted text-muted-foreground',
        )}
      >
        <Icon name={icon} className="size-6" />
      </div>
      <h1 ref={headingRef} tabIndex={-1} className="mt-5 text-2xl font-semibold tracking-tight outline-none">
        {title}
      </h1>
      <p className="mt-2 break-words text-sm leading-6 text-muted-foreground">{text}</p>
      <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:flex-wrap">{children}</div>
    </div>
  )
}

function Booked({ answers, headingRef }: { answers: Answers; headingRef: React.Ref<HTMLHeadingElement> }) {
  const offer = offersFor(answers).find((option) => option.id === answers.offer)
  const amount = offer ? money(offer.value - offer.postage) : ''
  const next = [
    {
      title: `Pack the ${count(answers.items)} in one parcel`,
      text: 'Any strong box will do. Stick the label on the outside.',
    },
    answers.handover === 'pickup'
      ? { title: 'Hand it to the driver', text: `${answers.slot}. They call ${answers.phone} 30 minutes before.` }
      : { title: 'Drop it off by 28 March', text: 'Any parcel shop takes it. Keep the receipt until we write to you.' },
    answers.offer === 'replacement'
      ? { title: 'Get the new parcel', text: 'It leaves on the day yours is scanned, and we email you its tracking link.' }
      : answers.offer === 'credit'
        ? { title: `Spend your ${amount} credit`, text: 'It is in your account within 1 working day of the parcel reaching us.' }
        : { title: `Get ${amount} back`, text: `It reaches the ${ORDER.card} within 5 working days of the parcel reaching us.` },
  ]
  return (
    <>
      <Message
        icon="check"
        headingRef={headingRef}
        title="Your return is booked"
        text={
          <>
            Return number <strong className="font-semibold text-foreground">{RETURN_NUMBER}</strong>. We sent the label to {ORDER.email}.
          </>
        }
      >
        <Button asChild>
          <a href="#label">Open the return label</a>
        </Button>
        <Button variant="outline" asChild>
          <a href="#orders">Back to your orders</a>
        </Button>
      </Message>
      <section className="mx-auto w-full max-w-[36rem] border-t border-border pb-16 pt-6 text-sm">
        <h2 className="text-base font-semibold">What happens next</h2>
        <ol className="mt-4 flex flex-col gap-4">
          {next.map((item, i) => (
            <li key={item.title} className="flex gap-3">
              <span aria-hidden="true" className="flex size-6 shrink-0 items-center justify-center rounded-full bg-muted text-xs font-semibold tabular-nums">
                {i + 1}
              </span>
              <div className="min-w-0 break-words pt-0.5 leading-5">
                <p className="font-medium">{item.title}</p>
                <p className="text-muted-foreground">{item.text}</p>
              </div>
            </li>
          ))}
        </ol>
        <p className="mt-6 text-muted-foreground">You can change or cancel this return from the order until the parcel is scanned.</p>
      </section>
    </>
  )
}

/** The shape of the first step, while the order and any saved draft load. */
function Loading() {
  return (
    <Frame>
      <h1 className="sr-only">Opening your return</h1>
      <div aria-busy="true" className="lg:grid lg:grid-cols-[14rem_minmax(0,36rem)] lg:gap-16 lg:py-12">
        <div className="hidden flex-col gap-8 lg:flex">
          {STEPS.map((step) => (
            <div key={step.id} className="flex items-center gap-3">
              <Skeleton shape="circular" width="2rem" height="2rem" />
              <Skeleton width="6rem" height="0.875rem" />
            </div>
          ))}
        </div>
        <div className="mx-auto w-full max-w-[36rem]">
          <div className="pt-5 sm:pt-8 lg:hidden">
            <Skeleton width="8rem" height="0.875rem" />
            <Skeleton className="mt-3" height="0.25rem" />
          </div>
          <Skeleton className="mt-6 max-w-full lg:mt-0" width="18rem" height="1.75rem" />
          <Skeleton className="mt-3 max-w-full" width="22rem" height="0.875rem" />
          <div className="mt-6 flex flex-col gap-2">
            {ORDER.items.map((item) => (
              <Skeleton key={item.id} shape="rounded" height="4.5rem" />
            ))}
          </div>
        </div>
      </div>
    </Frame>
  )
}

const ICONS = {
  check: 'm5 12.5 4.5 4.5L19 7.5',
  saved: 'M6 4h12a1 1 0 0 1 1 1v15l-7-4-7 4V5a1 1 0 0 1 1-1Z',
  box: 'M4 8l8-4 8 4v8l-8 4-8-4V8Zm0 0 8 4 8-4M12 12v8',
}

function Icon({ name, className }: { name: keyof typeof ICONS; className: string }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d={ICONS[name]} />
    </svg>
  )
}
