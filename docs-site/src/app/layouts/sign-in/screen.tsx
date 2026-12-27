'use client'

import * as React from 'react'
import {
  AuthShell,
  Button,
  Callout,
  CalloutContent,
  CalloutDescription,
  Field,
  Input,
  OtpInput,
  PasswordInput,
  Separator,
  SocialAuthButton,
} from '@refraction-ui/react'

// ---------------------------------------------------------------------------
// Sample data. Nothing on this screen is sent anywhere: put your own requests
// in `service` and the rest of the file stays as it is.
// ---------------------------------------------------------------------------

const PRODUCT = 'Larkmere'
/** The page the person asked for before they had to sign in. */
const REQUESTED_PAGE = 'Spring launch plan'
const SAMPLE_EMAIL = 'maya@example.com'
/** The sample accepts everything but this password and this code. */
const REFUSED_PASSWORD = 'wrong'
const REFUSED_CODE = '000000'

const CODE_LENGTH = 6
const PASSWORD_LENGTH = 12
/** Seconds before another code can be asked for: the first time, the second, and from then on. */
const RESEND_WAITS = [30, 60, 300]

const answer = (accepted: boolean) =>
  new Promise<boolean>((resolve) => setTimeout(() => resolve(accepted), 600))

/**
 * Each answer is only "yes" or "no". No answer, and no difference in how long
 * it takes, may tell whether an address has an account.
 */
const service = {
  signIn: (_email: string, password: string) => answer(password !== REFUSED_PASSWORD),
  signInWith: (_provider: Provider) => answer(true),
  createAccount: (_email: string, _password: string) => answer(true),
  sendCode: (_email: string) => answer(true),
  checkCode: (_email: string, code: string) => answer(code !== REFUSED_CODE),
  savePassword: (_email: string, _password: string) => answer(true),
}

// ---------------------------------------------------------------------------
// The flow
// ---------------------------------------------------------------------------

type Provider = 'google' | 'microsoft'
type Purpose = 'sign-in' | 'create-account' | 'reset'
type View = 'sign-in' | 'create-account' | 'forgot-password' | 'code' | 'new-password' | 'done'

export interface SignInScreenProps {
  /** `loading`: the form was sent. `error`: the answer was no. */
  state?: 'ready' | 'loading' | 'error'
  /** The view to begin with. In an app each view has its own address. */
  view?: View
}

export default function SignInScreen({ state = 'ready', view = 'sign-in' }: SignInScreenProps) {
  return <SignInFlow key={`${state} ${view}`} state={state} firstView={view} />
}

interface Step {
  view: View
  /** Why a code was sent, and so where the person goes after it. */
  purpose: Purpose
}

function SignInFlow({ state, firstView }: { state: 'ready' | 'loading' | 'error'; firstView: View }) {
  const [step, setStep] = React.useState<Step>({
    view: firstView,
    purpose: firstView === 'new-password' ? 'reset' : 'sign-in',
  })
  // One address for the whole flow, so that nobody types it twice.
  const [email, setEmail] = React.useState(
    state !== 'ready' || ['code', 'new-password', 'done'].includes(firstView) ? SAMPLE_EMAIL : '',
  )
  // The first view leaves the focus alone; each later one takes it.
  const [moved, setMoved] = React.useState(false)

  const go = (view: View, purpose: Purpose = 'sign-in') => {
    setMoved(true)
    setStep({ view, purpose })
  }
  const shared = { email, setEmail, go, takeFocus: moved }

  return (
    <AuthShell className="min-h-dvh max-sm:bg-background dark:bg-background">
      <AuthShell.Card className="self-start max-sm:border-0 max-sm:bg-transparent max-sm:p-0 max-sm:pt-4 max-sm:shadow-none sm:self-center">
        <Brand />
        {step.view === 'sign-in' && <SignInView {...shared} state={moved ? 'ready' : state} />}
        {step.view === 'create-account' && <CreateAccountView {...shared} />}
        {step.view === 'forgot-password' && <ForgotPasswordView {...shared} />}
        {step.view === 'code' && <CodeView {...shared} purpose={step.purpose} />}
        {step.view === 'new-password' && <NewPasswordView {...shared} />}
        {step.view === 'done' && <DoneView {...shared} purpose={step.purpose} />}
      </AuthShell.Card>
    </AuthShell>
  )
}

interface ViewProps {
  email: string
  setEmail: (email: string) => void
  go: (view: View, purpose?: Purpose) => void
  takeFocus: boolean
}

// ---------------------------------------------------------------------------
// The views
// ---------------------------------------------------------------------------

function SignInView({
  email,
  setEmail,
  go,
  takeFocus,
  state,
}: ViewProps & { state: 'ready' | 'loading' | 'error' }) {
  const emailRef = useFirstField<HTMLInputElement>(takeFocus)
  const passwordRef = React.useRef<HTMLInputElement>(null)
  const [password, setPassword] = React.useState(state === 'loading' ? 'correct-horse' : '')
  const [errors, setErrors] = React.useState<{ email?: string; password?: string }>({})
  const [refused, setRefused] = React.useState(state === 'error')
  const { pending, send } = useRequest(state === 'loading' ? 'password' : null)

  const submit = async () => {
    const found = {
      email: emailError(email),
      password: password ? undefined : 'Enter your password',
    }
    setErrors(found)
    setRefused(false)
    if (found.email) return emailRef.current?.focus()
    if (found.password) return passwordRef.current?.focus()

    await send('password', () => service.signIn(email, password), (accepted) => {
      if (accepted) return go('done')
      // The address stays; the password is what they type again.
      setPassword('')
      setRefused(true)
      passwordRef.current?.focus()
    })
  }

  const emailCode = async () => {
    const found = emailError(email)
    setErrors({ email: found })
    setRefused(false)
    if (found) return emailRef.current?.focus()
    await send('code', () => service.sendCode(email), () => go('code', 'sign-in'))
  }

  return (
    <ViewForm title={`Sign in to ${PRODUCT}`} lead={`${REQUESTED_PAGE} opens right after.`} onSubmit={submit}>
      <Providers
        lastUsed="google"
        pending={pending}
        onChoose={(provider) => {
          void send(provider, () => service.signInWith(provider), () => {
            setEmail(email || SAMPLE_EMAIL)
            go('done')
          })
        }}
      />

      <EmailField
        ref={emailRef}
        value={email}
        autoComplete="username"
        error={errors.email}
        readOnly={pending !== null}
        onChange={(value) => {
          setEmail(value)
          setErrors((held) => ({ ...held, email: undefined }))
        }}
      />

      {/* After the field, so that Tab goes from the email to the password. */}
      <div className="flex flex-col gap-1.5">
        <PasswordField
          ref={passwordRef}
          label="Password"
          value={password}
          autoComplete="current-password"
          error={errors.password}
          readOnly={pending !== null}
          onChange={(value) => {
            setPassword(value)
            setErrors((held) => ({ ...held, password: undefined }))
          }}
        />
        <ViewLink to="forgot-password" go={go}>Forgot password?</ViewLink>
      </div>

      {refused && (
        <Callout variant="destructive">
          <CalloutContent>
            <CalloutDescription>
              The email or password is not right. Try again, or have a code sent to your email.
            </CalloutDescription>
          </CalloutContent>
        </Callout>
      )}

      <div className="flex flex-col gap-2">
        <Button type="submit" size="lg" loading={pending === 'password'} disabled={pending !== null}>
          {pending === 'password' ? 'Signing in…' : 'Sign in'}
        </Button>
        <Button
          variant="ghost"
          size="lg"
          loading={pending === 'code'}
          disabled={pending !== null}
          onClick={() => void emailCode()}
        >
          Email me a code
        </Button>
      </div>

      <Foot text={`New to ${PRODUCT}?`}>
        <ViewLink to="create-account" go={go}>Create an account</ViewLink>
      </Foot>
    </ViewForm>
  )
}

function CreateAccountView({ email, setEmail, go, takeFocus }: ViewProps) {
  const emailRef = useFirstField<HTMLInputElement>(takeFocus)
  const passwordRef = React.useRef<HTMLInputElement>(null)
  const [password, setPassword] = React.useState('')
  const [errors, setErrors] = React.useState<{ email?: string; password?: string }>({})
  const { pending, send } = useRequest()

  const submit = async () => {
    const found = { email: emailError(email), password: newPasswordError(password) }
    setErrors(found)
    if (found.email) return emailRef.current?.focus()
    if (found.password) return passwordRef.current?.focus()
    // An address that has an account gets the same view: the email it receives
    // says so, and its code signs the person in.
    await send('password', () => service.createAccount(email, password), () => go('code', 'create-account'))
  }

  return (
    <ViewForm
      title={`Create your ${PRODUCT} account`}
      lead="Free for up to five people. No card needed."
      onSubmit={submit}
    >
      <Providers
        pending={pending}
        onChoose={(provider) => {
          void send(provider, () => service.signInWith(provider), () => {
            setEmail(email || SAMPLE_EMAIL)
            go('done', 'create-account')
          })
        }}
      />

      <EmailField
        ref={emailRef}
        value={email}
        autoComplete="email"
        error={errors.email}
        readOnly={pending !== null}
        onChange={(value) => {
          setEmail(value)
          setErrors((held) => ({ ...held, email: undefined }))
        }}
      />
      <PasswordField
        ref={passwordRef}
        label="Password"
        hint={`At least ${PASSWORD_LENGTH} characters`}
        value={password}
        autoComplete="new-password"
        error={errors.password}
        readOnly={pending !== null}
        onChange={(value) => {
          setPassword(value)
          setErrors((held) => ({ ...held, password: undefined }))
        }}
      />

      <div className="flex flex-col gap-3">
        <Button type="submit" size="lg" loading={pending === 'password'} disabled={pending !== null}>
          {pending === 'password' ? 'Creating account…' : 'Create account'}
        </Button>
        <p className="text-xs text-muted-foreground">
          By creating an account you agree to the{' '}
          <a href="#terms" className="text-foreground underline underline-offset-4">
            Terms
          </a>{' '}
          and the{' '}
          <a href="#privacy" className="text-foreground underline underline-offset-4">
            Privacy notice
          </a>
          .
        </p>
      </div>

      <Foot text="Already have an account?">
        <ViewLink to="sign-in" go={go}>Sign in</ViewLink>
      </Foot>
    </ViewForm>
  )
}

function ForgotPasswordView({ email, setEmail, go, takeFocus }: ViewProps) {
  const emailRef = useFirstField<HTMLInputElement>(takeFocus)
  const [error, setError] = React.useState<string>()
  const { pending, send } = useRequest()

  const submit = async () => {
    const found = emailError(email)
    setError(found)
    if (found) return emailRef.current?.focus()
    await send('code', () => service.sendCode(email), () => go('code', 'reset'))
  }

  return (
    <ViewForm
      title="Reset your password"
      lead="Get a code by email, then choose a new password."
      onSubmit={submit}
    >
      <EmailField
        ref={emailRef}
        value={email}
        autoComplete="username"
        error={error}
        readOnly={pending !== null}
        onChange={(value) => {
          setEmail(value)
          setError(undefined)
        }}
      />
      <Button type="submit" size="lg" loading={pending !== null}>
        {pending ? 'Sending code…' : 'Send code'}
      </Button>
      <Foot text="Remembered it?">
        <ViewLink to="sign-in" go={go}>Sign in</ViewLink>
      </Foot>
    </ViewForm>
  )
}

function CodeView({ email, go, takeFocus, purpose }: ViewProps & { purpose: Purpose }) {
  const codeRef = React.useRef<HTMLDivElement>(null)
  const labelId = React.useId()
  const errorId = React.useId()
  const [code, setCode] = React.useState('')
  const [error, setError] = React.useState<string>()
  const [sent, setSent] = React.useState(0)
  const { pending, send } = useRequest()
  const secondsLeft = useWait(RESEND_WAITS[Math.min(sent, RESEND_WAITS.length - 1)], sent)

  // The boxes are disabled while a code is checked, so the focus goes back to
  // the first one after an answer has been drawn.
  const [focusRequests, setFocusRequests] = React.useState(takeFocus ? 1 : 0)
  React.useEffect(() => {
    if (focusRequests > 0) codeRef.current?.querySelector('input')?.focus()
  }, [focusRequests])

  const check = async (value: string) => {
    if (value.length < CODE_LENGTH) {
      setError(`Enter all ${CODE_LENGTH} digits`)
      setFocusRequests((count) => count + 1)
      return
    }
    setError(undefined)
    await send('check', () => service.checkCode(email, value), (accepted) => {
      if (accepted) return purpose === 'reset' ? go('new-password', purpose) : go('done', purpose)
      setCode('')
      setError('That code is not right. Use the newest email, or send a new code.')
      setFocusRequests((count) => count + 1)
    })
  }

  const resend = async () => {
    setError(undefined)
    await send('resend', () => service.sendCode(email), () => {
      setCode('')
      setSent((count) => count + 1)
      setFocusRequests((count) => count + 1)
    })
  }

  return (
    <ViewForm
      title="Check your email"
      lead={
        purpose === 'create-account' ? (
          <>
            A {CODE_LENGTH}-digit code is on its way to <Address>{email}</Address>. It works for 10 minutes.
          </>
        ) : (
          <>
            If <Address>{email}</Address> has an account, a {CODE_LENGTH}-digit code is on its way. It works for
            10 minutes.
          </>
        )
      }
      onSubmit={() => check(code)}
    >
      <div className="flex flex-col gap-1.5">
        <p id={labelId} className="text-sm font-medium text-foreground">
          {CODE_LENGTH}-digit code
        </p>
        <OtpInput
          ref={codeRef}
          size="lg"
          length={CODE_LENGTH}
          value={code}
          disabled={pending === 'check'}
          aria-labelledby={labelId}
          aria-describedby={error ? errorId : undefined}
          aria-invalid={error ? true : undefined}
          onChange={(value) => {
            setCode(value)
            setError(undefined)
            // The last digit sends the code: there is nothing left to decide.
            if (value.length === CODE_LENGTH && pending === null) void check(value)
          }}
        />
        {/* Said aloud too: the focus lands on a box, not on this text. */}
        <p id={errorId} role="alert" className="text-xs text-destructive-text empty:hidden">
          {error}
        </p>
      </div>

      <Button type="submit" size="lg" loading={pending === 'check'}>
        {pending === 'check' ? 'Checking…' : 'Continue'}
      </Button>

      <div className="flex flex-col gap-2 border-t border-border pt-4">
        <p role="status" className="text-sm text-muted-foreground">
          {sent > 0
            ? 'New code sent. The earlier one no longer works.'
            : 'Nothing after a minute? Look in your spam folder.'}
        </p>
        <div className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1">
          <Button
            variant="link"
            size="sm"
            className={`${inlineActionClass} tabular-nums`}
            disabled={secondsLeft > 0 || pending !== null}
            onClick={() => void resend()}
          >
            {secondsLeft > 0 ? `Send a new code in ${clock(secondsLeft)}` : 'Send a new code'}
          </Button>
          <ViewLink to={purpose === 'reset' ? 'forgot-password' : purpose} go={go}>
            Change email
          </ViewLink>
        </div>
      </div>
    </ViewForm>
  )
}

function NewPasswordView({ email, go, takeFocus }: ViewProps) {
  const passwordRef = useFirstField<HTMLInputElement>(takeFocus)
  const [password, setPassword] = React.useState('')
  const [error, setError] = React.useState<string>()
  const { pending, send } = useRequest()

  const submit = async () => {
    const found = newPasswordError(password)
    setError(found)
    if (found) return passwordRef.current?.focus()
    await send('password', () => service.savePassword(email, password), () => go('done', 'reset'))
  }

  return (
    <ViewForm
      title="Choose a new password"
      lead={
        <>
          For <Address>{email}</Address>. Saving it signs you out on every other device.
        </>
      }
      onSubmit={submit}
    >
      {/* Tells a password manager which entry the new password belongs to. */}
      <input type="email" name="email" autoComplete="username" value={email} readOnly hidden />
      <PasswordField
        ref={passwordRef}
        label="New password"
        hint={`At least ${PASSWORD_LENGTH} characters`}
        value={password}
        autoComplete="new-password"
        error={error}
        readOnly={pending !== null}
        onChange={(value) => {
          setPassword(value)
          setError(undefined)
        }}
      />
      <Button type="submit" size="lg" loading={pending !== null}>
        {pending ? 'Saving…' : 'Save and sign in'}
      </Button>
    </ViewForm>
  )
}

/**
 * Where the person lands. An app shows no such view: it replaces the address
 * with the page they asked for, so that Back does not lead here again, and it
 * follows only an address on its own site.
 */
function DoneView({ email, go, purpose }: ViewProps & { purpose: Purpose }) {
  const headingRef = React.useRef<HTMLHeadingElement>(null)
  React.useEffect(() => headingRef.current?.focus(), [])

  return (
    <div className="mt-6 flex flex-col gap-6">
      <div className="flex flex-col gap-1.5">
        <h1 ref={headingRef} tabIndex={-1} className={`${headingClass} outline-none`}>
          {purpose === 'create-account' ? 'Your account is ready' : 'You are signed in'}
        </h1>
        <p className="text-sm text-muted-foreground">
          {purpose === 'create-account'
            ? 'Next you name your workspace and invite your team.'
            : `Next you see ${REQUESTED_PAGE}, the page you asked for.`}
        </p>
      </div>
      <Foot text={email}>
        <Button variant="link" size="sm" className={inlineActionClass} onClick={() => go('sign-in')}>
          Sign out
        </Button>
      </Foot>
    </div>
  )
}

// ---------------------------------------------------------------------------
// The parts the views share
// ---------------------------------------------------------------------------

const headingClass = 'text-2xl font-semibold tracking-tight text-balance text-foreground'

function Brand() {
  return (
    <div className="flex items-center gap-2 text-sm font-semibold text-foreground">
      <svg viewBox="0 0 28 28" className="size-7" aria-hidden="true">
        <rect width="28" height="28" rx="7" className="fill-primary" />
        <path
          d="M7 17.5c3.5 0 3.5-3 7-3s3.5 3 7 3M7 12.5c3.5 0 3.5-3 7-3s3.5 3 7 3"
          fill="none"
          strokeWidth="2"
          strokeLinecap="round"
          className="stroke-primary-foreground"
        />
      </svg>
      {PRODUCT}
    </div>
  )
}

/** One view: its heading, one sentence, and a form the heading names. */
function ViewForm({
  title,
  lead,
  onSubmit,
  children,
}: {
  title: string
  lead: React.ReactNode
  onSubmit: () => unknown
  children: React.ReactNode
}) {
  const titleId = React.useId()
  return (
    <form
      noValidate
      aria-labelledby={titleId}
      className="mt-6 flex flex-col gap-5"
      onSubmit={(event) => {
        event.preventDefault()
        void onSubmit()
      }}
    >
      <div className="flex flex-col gap-1.5">
        <h1 id={titleId} className={headingClass}>
          {title}
        </h1>
        <p className="text-sm text-muted-foreground">{lead}</p>
      </div>
      {children}
    </form>
  )
}

const providers: Provider[] = ['google', 'microsoft']

function Providers({
  lastUsed,
  pending,
  onChoose,
}: {
  lastUsed?: Provider
  pending: string | null
  onChoose: (provider: Provider) => void
}) {
  return (
    <>
      <div className="flex flex-col gap-3">
        {providers.map((provider) => (
          <SocialAuthButton
            key={provider}
            provider={provider}
            size="lg"
            lastUsed={provider === lastUsed}
            loading={pending === provider}
            disabled={pending !== null}
            onClick={() => onChoose(provider)}
          />
        ))}
      </div>
      <Separator label="or" />
    </>
  )
}

interface TextFieldProps {
  value: string
  onChange: (value: string) => void
  autoComplete: string
  error?: string
  readOnly?: boolean
}

const EmailField = React.forwardRef<HTMLInputElement, TextFieldProps>(function EmailField(
  { onChange, error, ...props },
  ref,
) {
  return (
    <FieldWithError label="Email" error={error}>
      {(control) => (
        <Input
          {...control}
          {...props}
          ref={ref}
          size="lg"
          type="email"
          name="email"
          inputMode="email"
          autoCapitalize="none"
          spellCheck={false}
          onChange={(event) => onChange(event.target.value)}
        />
      )}
    </FieldWithError>
  )
})

const PasswordField = React.forwardRef<HTMLInputElement, TextFieldProps & { label: string; hint?: string }>(
  function PasswordField({ label, hint, onChange, error, ...props }, ref) {
    return (
      <FieldWithError label={label} hint={hint} error={error}>
        {(control) => (
          <PasswordInput
            {...control}
            {...props}
            ref={ref}
            size="lg"
            name="password"
            onChange={(event) => onChange(event.target.value)}
          />
        )}
      </FieldWithError>
    )
  },
)

/** A field whose error takes the place of its hint, and is read out with the control. */
function FieldWithError({
  label,
  hint,
  error,
  children,
}: {
  label: string
  hint?: string
  error?: string
  children: (control: { id: string; 'aria-describedby'?: string; 'aria-invalid'?: true }) => React.ReactNode
}) {
  return (
    <Field label={label} hint={error ? undefined : hint}>
      {(control) => {
        const errorId = `${control.id}-error`
        return (
          <>
            {children(error ? { id: control.id, 'aria-describedby': errorId, 'aria-invalid': true } : control)}
            {error && (
              <p id={errorId} className="text-xs text-destructive-text">
                {error}
              </p>
            )}
          </>
        )
      }}
    </Field>
  )
}

/** A quiet action in a line of text: as high as the line, and 44 px where a finger presses it. */
const inlineActionClass = 'h-6 self-start p-0 text-sm max-sm:h-11'

/** Goes to another view. In an app this is a plain link to the address of that view. */
function ViewLink({ to, go, children }: { to: View; go: ViewProps['go']; children: React.ReactNode }) {
  return (
    <Button asChild variant="link" size="sm" className={inlineActionClass}>
      <a
        href={`#${to}`}
        onClick={(event) => {
          event.preventDefault()
          go(to)
        }}
      >
        {children}
      </a>
    </Button>
  )
}

function Foot({ text, children }: { text: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-wrap items-center gap-x-1.5 text-sm text-muted-foreground">
      <span>{text}</span>
      {children}
    </div>
  )
}

function Address({ children }: { children: React.ReactNode }) {
  return <strong className="font-medium text-foreground [overflow-wrap:anywhere]">{children}</strong>
}

// ---------------------------------------------------------------------------
// Behaviour
// ---------------------------------------------------------------------------

function emailError(email: string): string | undefined {
  if (!email) return 'Enter your email address'
  if (!/^\S+@\S+\.\S+$/.test(email)) return 'Enter an email address, like name@example.com'
}

function newPasswordError(password: string): string | undefined {
  if (password.length < PASSWORD_LENGTH) return `Use at least ${PASSWORD_LENGTH} characters`
}

/** 90 is "1:30". */
function clock(seconds: number): string {
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`
}

/** The first field of a view, which takes the focus when the view replaced another one. */
function useFirstField<T extends HTMLElement>(takeFocus: boolean) {
  const ref = React.useRef<T>(null)
  React.useEffect(() => {
    if (takeFocus) ref.current?.focus()
  }, [takeFocus])
  return ref
}

/** One request at a time. An answer that comes after its view has gone is dropped. */
function useRequest(first: string | null = null) {
  const [pending, setPending] = React.useState(first)
  const shown = React.useRef(true)
  React.useEffect(() => {
    shown.current = true
    return () => {
      shown.current = false
    }
  }, [])

  const send = async (name: string, request: () => Promise<boolean>, then: (accepted: boolean) => void) => {
    if (pending !== null) return
    setPending(name)
    const accepted = await request()
    if (!shown.current) return
    setPending(null)
    then(accepted)
  }
  return { pending, send }
}

/**
 * Seconds left of a wait that begins again with each `round`. It is measured on
 * the clock, so a tab in the background does not make it longer.
 */
function useWait(seconds: number, round: number) {
  const [left, setLeft] = React.useState(seconds)
  React.useEffect(() => {
    const end = Date.now() + seconds * 1000
    setLeft(seconds)
    const timer = setInterval(() => {
      const rest = Math.max(0, Math.ceil((end - Date.now()) / 1000))
      setLeft(rest)
      if (rest === 0) clearInterval(timer)
    }, 1000)
    return () => clearInterval(timer)
  }, [seconds, round])
  return left
}
