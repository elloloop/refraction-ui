'use client'

import { useEffect, useId, useState, type CSSProperties, type ReactNode } from 'react'
import { Button } from '@refraction-ui/react-button'
import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'
import { Wizard, type WizardStep } from '@refraction-ui/react-wizard'

interface WizardExamplesProps {
  section: 'basic' | 'horizontal' | 'controlled' | 'sending' | 'branded'
}

function Frame({ style, children }: { style?: CSSProperties; children: ReactNode }) {
  return (
    <div
      className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 text-card-foreground sm:p-8"
      style={style}
    >
      {children}
    </div>
  )
}

/** One step: what it asks, why, and the fields. As high as the highest, so the buttons stay in place. */
function Step({ title, note, children }: { title: string; note: string; children?: ReactNode }) {
  return (
    <div className="min-h-56 max-w-md">
      <h3 className="text-base font-semibold text-foreground">{title}</h3>
      <p className="mt-1 text-sm text-muted-foreground">{note}</p>
      <div className="mt-5 space-y-4">{children}</div>
    </div>
  )
}

function Done({ title, note, onAgain }: { title: string; note: string; onAgain: () => void }) {
  return (
    <div className="flex min-h-56 flex-col items-center justify-center gap-1 text-center" role="status">
      <p className="text-base font-semibold text-foreground">{title}</p>
      <p className="text-sm text-muted-foreground">{note}</p>
      <Button variant="outline" size="sm" className="mt-4" onClick={onAgain}>
        Start again
      </Button>
    </div>
  )
}

function Choices({
  label,
  value,
  options,
  onChange,
}: {
  label: string
  value: string
  options: Record<string, string>
  onChange: (value: string) => void
}) {
  const name = useId()
  return (
    <RadioGroup aria-label={label} name={name} value={value} onValueChange={onChange}>
      {Object.entries(options).map(([option, text]) => (
        <RadioItem key={option} value={option}>
          {text}
        </RadioItem>
      ))}
    </RadioGroup>
  )
}

function Answers({ rows }: { rows: [question: string, answer: string][] }) {
  return (
    <dl className="grid grid-cols-[auto_1fr] gap-x-6 gap-y-2 text-sm">
      {rows.map(([question, answer]) => (
        <div key={question} className="contents">
          <dt className="text-muted-foreground">{question}</dt>
          <dd className="min-w-0 break-words font-medium text-foreground">{answer}</dd>
        </div>
      ))}
    </dl>
  )
}

const WORKSPACE_STEPS: WizardStep[] = [
  { id: 'workspace', label: 'Workspace' },
  { id: 'team', label: 'Team', optional: true },
  { id: 'plan', label: 'Plan' },
  { id: 'review', label: 'Review' },
]

const PLANS = {
  free: 'Free, up to 3 people',
  team: 'Team, $8 a person each month',
  business: 'Business, $16 a person each month',
}

/** Setting up a workspace; the answers stay when somebody goes back. */
function Workspace({ orientation }: { orientation?: 'vertical' | 'horizontal' }) {
  const [name, setName] = useState('Analytical Engines')
  const [people, setPeople] = useState('')
  const [plan, setPlan] = useState<string>('team')
  const [start, setStart] = useState(1)
  const [done, setDone] = useState(false)

  function startAgain() {
    setStart(0)
    setDone(false)
  }

  if (done)
    return <Done title={`${name || 'Your workspace'} is ready`} note="You can change all of this in the settings." onAgain={startAgain} />

  return (
    <Wizard
      steps={WORKSPACE_STEPS}
      defaultStep={start}
      orientation={orientation}
      completeLabel="Create workspace"
      onComplete={() => setDone(true)}
    >
      {(index) =>
        [
          <Step key="workspace" title="Name your workspace" note="Usually the name of your company or team.">
            <Field label="Workspace name">
              <Input value={name} onChange={(event) => setName(event.target.value)} />
            </Field>
          </Step>,
          <Step key="team" title="Invite your team" note="They get an email with a link. You can also do this later.">
            <Field label="Email addresses" hint="Put a comma between two addresses.">
              <Input
                value={people}
                onChange={(event) => setPeople(event.target.value)}
                placeholder="ada@example.com, alan@example.com"
              />
            </Field>
          </Step>,
          <Step key="plan" title="Choose a plan" note="The first 14 days are free on every plan.">
            <Choices label="Plan" value={plan} options={PLANS} onChange={setPlan} />
          </Step>,
          <Step key="review" title="Check your answers" note="Go back to change one.">
            <Answers
              rows={[
                ['Workspace', name || 'No name yet'],
                ['Invited', people || 'Nobody yet'],
                ['Plan', PLANS[plan as keyof typeof PLANS]],
              ]}
            />
          </Step>,
        ][index]
      }
    </Wizard>
  )
}

const CHECKOUT_STEPS: WizardStep[] = [
  { id: 'address', label: 'Address' },
  { id: 'delivery', label: 'Delivery' },
  { id: 'payment', label: 'Payment' },
]

const DELIVERIES = {
  standard: 'Standard, 5 to 7 working days',
  express: 'Express, 2 to 3 working days',
  overnight: 'Overnight, the next working day',
}

const PAYMENTS = { card: 'Card ending in 4242', transfer: 'Bank transfer', invoice: 'Invoice, paid within 30 days' }

function Checkout() {
  const [street, setStreet] = useState('12 St James’s Square')
  const [city, setCity] = useState('London')
  const [delivery, setDelivery] = useState<string>('express')
  const [payment, setPayment] = useState<string>('card')
  const [start, setStart] = useState(1)
  const [done, setDone] = useState(false)

  function startAgain() {
    setStart(0)
    setDone(false)
  }

  if (done)
    return <Done title="Thank you for your order" note="We have sent you an email with the details." onAgain={startAgain} />

  return (
    <Wizard
      orientation="horizontal"
      steps={CHECKOUT_STEPS}
      defaultStep={start}
      completeLabel="Place order"
      onComplete={() => setDone(true)}
    >
      {(index) =>
        [
          <Step key="address" title="Where should it go?" note="We deliver to homes and offices.">
            <Field label="Street">
              <Input autoComplete="off" value={street} onChange={(event) => setStreet(event.target.value)} />
            </Field>
            <Field label="City">
              <Input autoComplete="off" value={city} onChange={(event) => setCity(event.target.value)} />
            </Field>
          </Step>,
          <Step key="delivery" title="How fast do you need it?" note="Orders placed before 4 pm leave the same day.">
            <Choices label="Delivery" value={delivery} options={DELIVERIES} onChange={setDelivery} />
          </Step>,
          <Step key="payment" title="How do you want to pay?" note="You pay nothing until you place the order.">
            <Choices label="Payment" value={payment} options={PAYMENTS} onChange={setPayment} />
          </Step>,
        ][index]
      }
    </Wizard>
  )
}

const EMAIL_STEPS: WizardStep[] = [
  { id: 'address', label: 'New address' },
  { id: 'confirm', label: 'Confirm' },
]

const isEmail = (text: string) => /^\S+@\S+\.\S+$/.test(text)

/** Goes to the second step only with an address to write to. */
function ChangeEmail() {
  const [step, setStep] = useState(0)
  const [email, setEmail] = useState('')
  const [refused, setRefused] = useState(false)
  const [done, setDone] = useState(false)
  const errorId = useId()

  function goTo(next: number) {
    const missing = next > step && !isEmail(email)
    setRefused(missing)
    if (!missing) setStep(next)
  }

  function startAgain() {
    setStep(0)
    setEmail('')
    setDone(false)
  }

  if (done) return <Done title="Your address is changed" note={`We now write to ${email}.`} onAgain={startAgain} />

  return (
    <Wizard
      steps={EMAIL_STEPS}
      step={step}
      onStepChange={goTo}
      onComplete={() => setDone(true)}
      nextLabel="Continue"
      backLabel="Go back"
      completeLabel="Change address"
    >
      {step === 0 ? (
        <Step title="What is your new address?" note="Press Continue without one to see what happens.">
          <div>
            <Field label="Email address">
              <Input
                type="email"
                autoComplete="off"
                placeholder="ada@example.com"
                value={email}
                aria-invalid={refused || undefined}
                aria-describedby={refused ? errorId : undefined}
                onChange={(event) => {
                  setEmail(event.target.value)
                  setRefused(false)
                }}
              />
            </Field>
            <p id={errorId} role="status" className="mt-1.5 min-h-4 text-xs text-destructive-text">
              {refused && 'Enter an address such as ada@example.com.'}
            </p>
          </div>
        </Step>
      ) : (
        <Step title="Is this right?" note="From now on your messages go here.">
          <p className="break-words text-sm font-medium text-foreground">{email}</p>
        </Step>
      )}
    </Wizard>
  )
}

/** Its finished steps open on a press, and the order takes a moment to be placed. */
function Order() {
  const [state, setState] = useState<'open' | 'sending' | 'done'>('open')

  useEffect(() => {
    if (state !== 'sending') return
    const timer = setTimeout(() => setState('done'), 2000)
    return () => clearTimeout(timer)
  }, [state])

  if (state === 'done')
    return <Done title="Thank you for your order" note="We have sent you an email with the details." onAgain={() => setState('open')} />

  return (
    <Wizard
      steps={CHECKOUT_STEPS}
      defaultStep={2}
      openFinishedSteps
      loading={state === 'sending'}
      loadingLabel="Placing your order…"
      completeLabel="Place order"
      onComplete={() => setState('sending')}
    >
      {(index) =>
        [
          <Step key="address" title="Where should it go?" note="12 St James’s Square, London." />,
          <Step key="delivery" title="How fast do you need it?" note="Express, in 2 to 3 working days." />,
          <Step key="payment" title="How do you want to pay?" note="With the card ending in 4242." />,
        ][index]
      }
    </Wizard>
  )
}

/** The properties of "Make it yours" on the page, on an element around the wizard. */
const BRAND = {
  '--rfr-wizard-indicator-size': '1.75rem',
  '--rfr-wizard-indicator-radius': '6px',
  '--rfr-wizard-indicator-border-width': '0px',
  '--rfr-wizard-indicator-font-size': '0.75rem',
  '--rfr-wizard-indicator-bg': 'hsl(var(--muted))',
  '--rfr-wizard-indicator-bg-current': 'hsl(var(--foreground))',
  '--rfr-wizard-indicator-fg-current': 'hsl(var(--background))',
  '--rfr-wizard-indicator-bg-complete': 'hsl(var(--muted))',
  '--rfr-wizard-indicator-fg-complete': 'hsl(var(--success-text))',
  '--rfr-wizard-connector-width': '1px',
  '--rfr-wizard-connector-bg-complete': 'hsl(var(--success-text))',
  '--rfr-button-bg': 'hsl(var(--foreground))',
  '--rfr-button-fg': 'hsl(var(--background))',
  '--rfr-button-bg-hover': 'hsl(var(--foreground)/0.85)',
} as CSSProperties

export function WizardExamples({ section }: WizardExamplesProps) {
  switch (section) {
    case 'basic':
      return (
        <Frame>
          <Workspace />
        </Frame>
      )
    case 'horizontal':
      return (
        <Frame>
          <Checkout />
        </Frame>
      )
    case 'controlled':
      return (
        <Frame>
          <ChangeEmail />
        </Frame>
      )
    case 'sending':
      return (
        <Frame>
          <Order />
        </Frame>
      )
    case 'branded':
      return (
        <Frame style={BRAND}>
          <Workspace orientation="horizontal" />
        </Frame>
      )
    default:
      return null
  }
}
