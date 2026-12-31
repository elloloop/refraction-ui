import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const configProps = [
  { name: 'app', type: 'string', description: 'Logical app/service name attached to every record. Required.' },
  { name: 'env', type: "'development' | 'production'", description: 'Selects a behavior preset (minimum level, default sampling, console output). Required.' },
  { name: 'endpoint', type: 'string', description: 'A browser receiver\'s collect URL (a Grafana Alloy faro.receiver). With release and environment it attaches the collector sink; without them the logger warns once and sends nothing.' },
  { name: 'release', type: 'string', description: 'The build: version and id (the receiver\'s release label). Required with endpoint.' },
  { name: 'environment', type: 'string', description: 'Where it runs, e.g. prod or preview (the receiver\'s env label). Required with endpoint.' },
  { name: 'sdk', type: '{ name: string; version: string }', default: "{ name: 'refraction-ui-telemetry', version: '1' }", description: 'Who wrote the payload, as the receiver records it.' },
  { name: 'sendSpans', type: 'boolean', default: 'false', description: 'Whether the collector sends finished spans, as span.<name> events.' },
  { name: 'spans', type: '{ serviceName: string }', description: 'Turns on reportCall, measure and the traces of work: calls and work go as OTLP spans of serviceName (release as service.version, environment as deployment.environment), measurements beside the reports. Absent: nothing of them is sent or kept, and work only runs.' },
  { name: 'collector', type: '{ scope?, deliver?, setTimer? }', description: 'The collector\'s seams: the page it listens on, its delivery and its timer. For tests, or an app with its own transport.' },
  { name: 'enabled', type: 'boolean', default: 'true', description: 'Whether telemetry runs at all. When false, every method of the logger does nothing and nothing is sent.' },
  { name: 'minLevel', type: 'LogLevel', default: 'preset', description: 'Records below this level are dropped. Defaults to debug in development, warn in production.' },
  { name: 'sampleRate', type: 'number', default: '1', description: 'Fraction of debug, info and warn records kept, 0..1. error, fatal, exceptions and events are never sampled.' },
  { name: 'sample', type: "Partial<Record<'debug' | 'info' | 'warn', number>>", default: '{}', description: 'Per-level fraction kept; overrides sampleRate for the levels it names.' },
  { name: 'redactKeys', type: 'string[]', default: '[]', description: 'Context keys whose values become [REDACTED] (case-insensitive), applied before the policy.' },
  { name: 'policy', type: 'TelemetryPolicy', default: '{}', description: 'What may leave the app: allowed log names, refused attribute keys, ignored errors, how an error is described, and the scrubber. Every record passes through it, whichever way it was made.' },
  { name: 'context', type: '() => Record<string, string>', description: 'Base context read as each record is made (current screen, client). Wins over a caller\'s keys on logs, events and spans; loses to them on exceptions.' },
  { name: 'captureGlobalErrors', type: 'boolean', default: 'false', description: 'Report every error nothing caught and every promise rejection nobody handled, as exceptions with source window_error or unhandled_rejection. One instance listens per page; a later one replaces an earlier one.' },
  { name: 'captureScope', type: 'CaptureScope | null', default: 'window', description: 'The page global capture listens on.' },
  { name: 'console', type: 'boolean', default: "env === 'development'", description: 'Whether records also go to the console.' },
  { name: 'now / random / warn', type: 'functions', description: 'Injected clock, sampling RNG and the core\'s own warning channel, for deterministic tests.' },
]

const policyProps = [
  { name: 'checkName', type: '(name: string) => boolean', description: 'Whether a log name, or a name of work, may be sent. A refused log name is sent as log_name_refused with no attributes; work under a refused name runs and sends no trace. warn says why.' },
  { name: 'refusedAs', type: '(key: string) => string | undefined', description: 'For a context key that may not leave, on a log, event, span or exception (an error boundary\u2019s context included), the name listed for it in refused_keys. An exception\u2019s source is the logger\u2019s own and always kept.' },
  { name: 'ignore', type: '(error: unknown) => boolean', description: 'Errors never reported, such as a request the app cancelled itself.' },
  { name: 'ignoreMessages', type: 'RegExp[]', description: 'Messages of errors never reported, e.g. /^ResizeObserver loop/.' },
  { name: 'describeError', type: '(error: unknown) => ErrorDescription | undefined', description: 'Names an exception\'s type, value or extra context (a failed call\'s trace_id) in place of what the core derives; for a log line\'s error, only its context is used, after the base context. Scrubbed all the same.' },
  { name: 'scrub', type: '(text: string) => string', default: 'scrubText', description: 'Scrubs every value and message: URL secrets, bearer and basic credentials, JWTs, email addresses, phone numbers.' },
  { name: 'maxValueLength', type: 'number', default: '300', description: 'The longest value or message a record carries.' },
]

const loggerMembers = [
  { name: 'debug / info / warn / error / fatal', type: '(message: string, context?: LogContext, error?: unknown) => void', description: 'Emit a structured record at that level. Dropped if below the min level or filtered by the sample rate (never error or fatal). error, when given, adds what policy.describeError says of it (a failed call\'s trace id) after the base context; its message is not sent.' },
  { name: 'child', type: '(context: LogContext) => Logger', description: 'Derive a logger with merged bound context (e.g. sessionId, interviewId, turnId). The parent is unaffected.' },
  { name: 'startSpan', type: '(name: string, attributes?: LogContext) => Span', description: 'Begin a timed span for an async flow. Call span.end() to record its duration.' },
  { name: 'exception', type: '(error: unknown, context?: LogContext, key?: string) => void', description: 'Report a failure the app did not expect: its type, scrubbed value and parsed stack frames. key overrides what makes two reports the same failure.' },
  { name: 'event', type: '(name: string, attributes?: LogContext, key?: string) => void', description: 'Report a named fact (a call that failed). Never sampled.' },
  { name: 'flush', type: '() => Promise<void>', description: 'Flush every sink (a network sink sends what it has waiting). Resolves once delivery is attempted.' },
]

const spanMembers = [
  { name: 'end', type: '(opts?: { error?: unknown; attributes?: LogContext }) => void', description: 'End the span and emit a SpanRecord. opts.error sets status to "error"; opts.attributes merges in. Idempotent — a second call is a no-op.' },
]

const telemetryMembers = [
  { name: 'sinks', type: 'readonly string[]', description: 'Registered sink names, in insertion order.' },
  { name: 'addSink', type: '(sink: TelemetrySink) => void', description: 'Register an additional sink (e.g. a custom collector). Same name replaces the existing sink.' },
  { name: 'removeSink', type: '(name: string) => void', description: 'Remove a sink by name.' },
  { name: 'stop', type: '() => void', description: 'Stop every sink and turn every method into a no-op. Flush first to deliver what is waiting.' },
  { name: 'reportCall', type: '(call: CallReport) => void', description: 'Report one finished attempt of a call (traceId, spanId, name, startTime, endTime in ms since the epoch, failed, attributes) as an OTLP client span. Nothing without spans; a call with ids or times a receiver would refuse is not sent, and warn says why.' },
  { name: 'work', type: '<T>(name: string, run: (work: Work) => T | PromiseLike<T>) => Promise<T>', description: 'Run a piece of the app\u2019s work and send one trace of it. work gives run its traceId, a log and fail(). What run returns or throws comes back unchanged.' },
  { name: 'reportWork', type: '(work: WorkReport) => void', description: 'Report finished work timed elsewhere (name, traceId, spanId, startTime, endTime, failed, logged), sent as work sends its own, with no screen. Nothing without spans; work a receiver would refuse is not sent, and warn says why.' },
  { name: 'measure', type: '(type: string, durationMs: number) => void', description: 'Report a timing such as app_start, with the base context\u2019s screen and client. Nothing without spans.' },
  { name: 'spansOn', type: '() => boolean', description: 'Whether reported calls are sent: spans is set and the collector sink is running.' },
]

const providerProps = [
  { name: 'telemetry', type: 'Telemetry', description: 'A telemetry instance from createTelemetry(), made once outside render (it may start before React). Or pass the createTelemetry config as props instead, and the provider makes one, once.' },
  { name: 'children', type: 'React.ReactNode', description: 'Subtree that gains access to the logger via useLogger / useSpan.' },
]

const errorBoundaryProps = [
  { name: 'fallback', type: 'React.ReactNode | ((error: Error, reset: () => void) => React.ReactNode)', description: 'What is shown in place of the children after an error. A function also gets `reset`, which shows the children again.' },
  { name: 'context', type: 'LogContext', description: 'Added to the reported exception, after `source`.' },
  { name: 'onError', type: '(error: Error, info: React.ErrorInfo) => void', description: 'Called once the error has been reported.' },
]

const presetRows = [
  { name: 'Lowest level kept', development: 'debug', production: 'warn' },
  { name: 'Share of records kept', development: 'All', production: 'All' },
  { name: 'Console', development: 'Lines to read', production: 'Off; JSON with console: true' },
]

const quickStartCode = `import { createTelemetry } from '@refraction-ui/react'

// Create ONCE, outside React render.
export const telemetry = createTelemetry({
  app: 'interview-service',
  env: process.env.NODE_ENV === 'production' ? 'production' : 'development',
  // Set all three to send records to a receiver.
  endpoint: process.env.NEXT_PUBLIC_TELEMETRY_ENDPOINT,
  release: process.env.NEXT_PUBLIC_RELEASE,
  environment: 'prod',
  redactKeys: ['password', 'token', 'authorization'],
})

telemetry.warn('rate limited', { route: '/v1/answer' })

// Child loggers carry bound context onto every downstream record.
const session = telemetry.child({ sessionId: 's-123' })
const turn = session.child({ turnId: 't-7' })

const span = turn.startSpan('llm-call', { model: 'gpt' })
try {
  // ... async work ...
  span.end()
} catch (err) {
  span.end({ error: err })
}

await telemetry.flush()`

const devProdCode = `// In development every record is printed as a line to read.
const dev = createTelemetry({ app: 'studio', env: 'development' })
dev.debug('cache miss', { key: 'user:42' }) // printed

// In production, warn and above are sent and nothing is printed.
const prod = createTelemetry({
  app: 'studio',
  env: 'production',
  endpoint: 'https://telemetry.example.com/collect',
  release: '1.4.2',
  environment: 'prod',
})
prod.debug('cache miss') // dropped: below warn
prod.error('checkout failed', { orderId: 'o-9' }) // never sampled`

const collectorCode = `const telemetry = createTelemetry({
  app: 'notes',
  env: 'production',
  endpoint: 'https://telemetry.example.com/collect',
  release: '1.4.2+abcdef123456',
  environment: 'prod',
  policy: { /* what may leave the app */ },
})

telemetry.exception(error, { source: 'render' }) // batched, sent within 5 seconds`

const callSpansCode = `const telemetry = createTelemetry({
  app: 'notes',
  env: 'production',
  endpoint: 'https://telemetry.example.com/collect',
  release: '1.4.2+abcdef1',
  environment: 'prod',
  spans: { serviceName: 'notes-web' },
  context: () => ({ screen: currentScreen(), client: 'web' }),
})

// After each attempt of a call, with the ids its traceparent header carried:
telemetry.reportCall({
  traceId,              // 32 hex digits
  spanId,               // 16 hex digits
  name: '/notes.v1.NoteService/GetNote',
  startTime,            // ms since the epoch, fractions kept
  endTime,
  failed: false,        // true: the span's status is error
  attributes: { code: 'ok', request_id: requestId },
})

telemetry.measure('app_start', 1234)`

const workCode = `// One call around a piece of work: one trace of it, however it ends.
const file = await telemetry.work('notes_export', async (work) => {
  const saved = await exportNote(note.id)
  work.log.info('notes_export_saved', { note_id: note.id }) // carries work_trace_id
  if (saved.partial) work.fail() // failed, though nothing was thrown
  return saved.file // comes back unchanged, as does anything thrown
})

// Work timed in another process, with its own ids:
telemetry.reportWork({
  name: 'notes_index_rebuild',
  traceId,              // 32 hex digits
  spanId,               // 16 hex digits
  startTime,            // ms since the epoch, fractions kept
  endTime,
  failed: false,
  logged: 'warn',       // optional: the worst it logged
})`

const policyCode = `// Every record passes through the policy, however it was made: a logger
// method, useLogger, the error boundary. Nothing can skip it.
const telemetry = createTelemetry({
  app: 'notes',
  env: 'production',
  policy: {
    checkName: (name) => /^[a-z]+(_[a-z0-9]+)+$/.test(name),
    refusedAs: (key) => (['email', 'token'].includes(key) ? key : undefined),
    ignore: (error) => error instanceof DOMException && error.name === 'AbortError',
    ignoreMessages: [/^ResizeObserver loop/],
  },
  context: () => ({ screen: location.pathname.split('/')[1] || 'home' }),
})

telemetry.warn('notes_save_slow', { note_id: 'n1', email: 'pat@example.com' })
// -> context { note_id: 'n1', refused_keys: 'email', screen: 'notes' }

telemetry.exception(new TypeError('cannot read items'), { source: 'render' })
// -> type TypeError, value scrubbed, stack frames parsed with URL secrets redacted

telemetry.event('rpc_failed', { service: 'notes', code: 'unavailable' })`

const killSwitchCode = `const telemetry = createTelemetry({
  app: 'interview-service',
  env: 'production',
  enabled: process.env.NEXT_PUBLIC_TELEMETRY !== 'off', 
})

// When it is off, these run and do nothing:
telemetry.info('app booted')
telemetry.child({ sessionId: 's-1' }).warn('slow turn')
telemetry.startSpan('noop-span').end()
await telemetry.flush() // resolves immediately`

const providerCode = `// app/providers.tsx
'use client'

import { createTelemetry, TelemetryProvider } from '@refraction-ui/react'

// Made once, outside the component.
const telemetry = createTelemetry({
  app: 'interview-app',
  env: process.env.NODE_ENV === 'production' ? 'production' : 'development',
  endpoint: process.env.NEXT_PUBLIC_TELEMETRY_ENDPOINT,
  release: process.env.NEXT_PUBLIC_RELEASE,
  environment: 'prod',
})

export function Providers({ children }: { children: React.ReactNode }) {
  return <TelemetryProvider telemetry={telemetry}>{children}</TelemetryProvider>
}`

const useLoggerCode = `'use client'

import { useLogger } from '@refraction-ui/react'

export function AnswerButton({ questionId }: { questionId: string }) {
  // Scope string -> bound context { scope }. Stable across renders.
  const log = useLogger('answer-button')

  return (
    <button
      onClick={() => {
        log.info('answer submitted', { questionId })
      }}
    >
      Submit answer
    </button>
  )
}`

const useSpanCode = `'use client'

import { useSpan } from '@refraction-ui/react'

export function TranscribeControl({ clipId }: { clipId: string }) {
  // useSpan() returns a stable startSpan bound to the provider's logger.
  const startSpan = useSpan()

  async function transcribe() {
    const span = startSpan('transcribe-clip', { clipId })
    try {
      await fetch('/api/transcribe', { method: 'POST' })
      span.end()
    } catch (err) {
      span.end({ error: err })
    }
  }

  return <button onClick={transcribe}>Transcribe</button>
}`

const errorBoundaryCode = `// app/providers.tsx
'use client'

import {
  createTelemetry,
  TelemetryErrorBoundary,
  TelemetryProvider,
} from '@refraction-ui/react'

const telemetry = createTelemetry({ app: 'interview-app', env: 'production' })

export function Providers({ children }: { children: React.ReactNode }) {
  return (
    <TelemetryProvider telemetry={telemetry}>
      {/* Any thrown render error is reported as an exception (source
          'render', scrubbed, with its stack frames), then the fallback is shown. */}
      <TelemetryErrorBoundary
        fallback={<p>Something went wrong. The team has been notified.</p>}
      >
        {children}
      </TelemetryErrorBoundary>
    </TelemetryProvider>
  )
}`

const astroCode = `// src/middleware.ts
import { defineMiddleware } from 'astro:middleware'
import { createTelemetryMiddleware } from '@refraction-ui/astro'

export const onRequest = defineMiddleware(
  createTelemetryMiddleware({
    app: 'web',
    env: 'production',
    endpoint: 'https://telemetry.example.com/collect',
    release: import.meta.env.PUBLIC_RELEASE,
    environment: 'prod',
  }),
)`

const aiInterviewCode = `'use client'

import { useEffect } from 'react'
import { useLogger } from '@refraction-ui/react'

/**
 * One interview: many steps inside each other. Child loggers put interviewId
 * and turnId on every record and span, so one query finds all of it.
 */
export function useInterviewTelemetry(interviewId: string) {
  const log = useLogger('ai-interview')

  useEffect(() => {
    // One logger per interview; turn loggers branch off it.
    const interview = log.child({ interviewId })
    const sessionSpan = interview.startSpan('interview-session')
    interview.info('interview started')

    let cancelled = false

    async function runTurn(turnId: string, prompt: string) {
      const turn = interview.child({ turnId })

      // Outer span covers the whole turn; inner spans cover each phase.
      const turnSpan = turn.startSpan('turn')
      try {
        const sttSpan = turn.startSpan('speech-to-text')
        const transcript = await transcribe(prompt)
        sttSpan.end({ attributes: { chars: transcript.length } })

        const llmSpan = turn.startSpan('llm-answer', { model: 'gpt' })
        const answer = await askModel(transcript)
        llmSpan.end()

        const ttsSpan = turn.startSpan('text-to-speech')
        await speak(answer)
        ttsSpan.end()

        turn.info('turn complete')
        turnSpan.end()
      } catch (err) {
        turn.error('turn failed', { phase: 'unknown' })
        turnSpan.end({ error: err })
      }
    }

    void (async () => {
      await runTurn('t-1', 'Tell me about yourself.')
      if (!cancelled) await runTurn('t-2', 'Why this role?')
      sessionSpan.end()
      interview.info('interview finished')
      // Force-deliver everything (matters under the production preset).
      await interview.flush()
    })()

    return () => {
      cancelled = true
      // Page/route exit while a turn is mid-flight: close the session span
      // with the reason and flush before unmount.
      sessionSpan.end({ attributes: { endedBy: 'unmount' } })
      void interview.flush()
    }
  }, [interviewId, log])
}

// --- stand-ins for your real async pipeline ---
declare function transcribe(input: string): Promise<string>
declare function askModel(transcript: string): Promise<string>
declare function speak(text: string): Promise<void>`

export default function LoggerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Library</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">Headless</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">React</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">Astro</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Logger / Telemetry</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Logs, timings and errors from your app, with the context of the flow they belong to. Records go to
          a receiver that speaks Grafana Faro, or anywhere through a sink of your own, and none leaves before your
          policy has seen it. No third-party SDK is needed.
        </p>
      </div>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <div className="h-px bg-border" />

      {/* createTelemetry */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">createTelemetry</h2>
        <p className="text-sm text-muted-foreground">
          One function makes everything. What it returns is a logger that can also add and remove the places
          records go to.
        </p>
        <CodeBlock code={quickStartCode} />
        <h3 className="text-base font-semibold tracking-tight text-foreground pt-2">Config</h3>
        <PropsTable props={configProps} />
      </section>

      <div className="h-px bg-border" />

      {/* Dev vs prod */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Development and production</h2>
        <p className="text-sm text-muted-foreground">
          The <code className="text-xs bg-muted px-1 rounded-sm">env</code> setting picks
          the defaults. The calls in your code stay the same.
        </p>
        <div className="overflow-x-auto rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
          <table className="w-full text-sm">
            <caption className="sr-only">Defaults in development and in production</caption>
            <thead className="border-b border-border">
              <tr>
                {['Default', 'Development', 'Production'].map((title) => (
                  <th key={title} scope="col" className="px-4 py-2.5 text-left text-xs font-medium text-muted-foreground">
                    {title}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {presetRows.map((row) => (
                <tr key={row.name} className="align-top">
                  <th scope="row" className="px-4 py-3 text-left font-medium text-foreground">{row.name}</th>
                  <td className="px-4 py-3 text-muted-foreground">{row.development}</td>
                  <td className="px-4 py-3 text-muted-foreground">{row.production}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <p className="text-sm text-muted-foreground">
          If you lower the share kept, errors, fatal records, exceptions and events are still all kept.
        </p>
        <CodeBlock code={devProdCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Collector */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sending to a receiver</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">endpoint</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">release</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">environment</code>, the
          logger sends records to a browser receiver, in the payload shape of Grafana Faro.
        </p>
        <CodeBlock code={collectorCode} />
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>Reports wait up to 5 seconds and go 20 to a request.</li>
          <li>
            The same report goes once a minute. Its copies are counted, and when the minute ends the last one goes,
            with <code className="text-xs bg-muted px-1 rounded-sm">repeated</code> saying how many more there were. For a log line,
            the same means the same level, name and details.
          </li>
          <li>
            One log name sends at most 10 different lines a minute at each level, and one type of error from one
            place in the code at most 10 with different messages, so a message with an id in it cannot flood the
            receiver. Those past it are counted together in the same way.
          </li>
          <li>
            A page has one request on its way at a time. The next goes when the receiver has answered, at once if as
            much as a request carries still waits, so a page never holds more than one of a busy receiver&apos;s places.
            A request with no answer in 30 seconds is given up.
          </li>
          <li>
            A failed request is retried once while the page is open. A receiver that cannot be reached is paused, for
            30 seconds at first and up to 5 minutes. Nothing is sent during a pause and nothing is thrown away: what is
            made meanwhile waits, up to each queue&apos;s limit, and goes when the pause ends. What a request that was
            not taken carried, and what came in past a full queue, is counted in a{' '}
            <code className="text-xs bg-muted px-1 rounded-sm">diagnostics_dropped</code> event.
          </li>
          <li>
            When the page is hidden or closed, what is waiting or counted goes at once, within what the browser lets a
            closing page send: stacks are cut first, then reports are dropped and counted in the same request. During
            a pause it sends nothing and keeps what waits.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      {/* Call spans */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Call spans and timings</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">spans</code>, the
          logger also sends the calls your app reports, as OTLP client spans, and its timings. No tracing library
          is needed.
        </p>
        <CodeBlock code={callSpansCode} />
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Spans go as OTLP JSON under the body&apos;s <code className="text-xs bg-muted px-1 rounded-sm">traces</code> key, and
            timings under <code className="text-xs bg-muted px-1 rounded-sm">measurements</code>.
          </li>
          <li>A span&apos;s attributes pass the policy, then the base context&apos;s screen is added.</li>
          <li>
            Spans wait in a queue of their own, 100 long, so they never take a report&apos;s place. Past that the
            oldest is dropped and counted.
          </li>
          <li>
            A request carries up to 20 reports, 50 spans and 20 measurements. It goes every 5 seconds, or as soon as
            50 spans wait and no request is on its way. None is made while a failed request waits for its retry or
            sending is paused: the spans wait in their queue meanwhile.
          </li>
          <li>A closing page sends reports first, then the spans that still fit.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      {/* Work */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Work</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">work</code> wraps a piece of the app&apos;s work once
          and sends one trace of it, an OTLP internal span beside the call spans: how long it took, whether it
          failed (it threw, or called <code className="text-xs bg-muted px-1 rounded-sm">fail()</code>),
          the screen, and the worst it logged. A cancellation the policy ignores sends nothing. Lines written
          with <code className="text-xs bg-muted px-1 rounded-sm">work.log</code> also carry the
          trace&apos;s id in <code className="text-xs bg-muted px-1 rounded-sm">work_trace_id</code>.
        </p>
        <p className="text-sm text-muted-foreground">
          The result or error always comes back unchanged, and no failure inside telemetry reaches the app.
          Without <code className="text-xs bg-muted px-1 rounded-sm">spans</code>, or under a
          name the policy refuses, the work runs, its log still logs, and <code className="text-xs bg-muted px-1 rounded-sm">work.traceId</code>{' '}
          is undefined. On the no-op logger, which the hooks give outside a provider, the work runs and its log
          logs nothing.
        </p>
        <CodeBlock code={workCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Policy */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">What may leave the app</h2>
        <p className="text-sm text-muted-foreground">
          The <code className="text-xs bg-muted px-1 rounded-sm">policy</code> decides
          what a record may carry. It runs inside the telemetry instance, before any sink, so every way a
          record is made obeys it. Every value and message is scrubbed of URL secrets, credentials, JWTs,
          email addresses and phone numbers, and cut short; a refused key is left out and listed in{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">refused_keys</code>.
        </p>
        <PropsTable props={policyProps} />
        <CodeBlock code={policyCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Kill switch */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Turning it off</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">enabled: false</code> gives a
          logger whose methods do nothing. Set it from an environment variable to turn telemetry off for a build,
          without touching the calls in your code.
        </p>
        <CodeBlock code={killSwitchCode} />
      </section>

      <div className="h-px bg-border" />

      {/* React API */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: TelemetryProvider</h2>
        <p className="text-sm text-muted-foreground">
          Create the telemetry instance once at module scope and pass it to{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">TelemetryProvider</code>.
          Everything inside it gets the logger from hooks.
        </p>
        <CodeBlock code={providerCode} />
        <h3 className="text-base font-semibold tracking-tight text-foreground pt-2">TelemetryProvider Props</h3>
        <PropsTable props={providerProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: useLogger(scope)</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">useLogger(scope)</code> returns a
          child logger bound to <code className="text-xs bg-muted px-1 rounded-sm">{'{ scope }'}</code>,
          stable across renders. Use one scope per component or feature.
        </p>
        <CodeBlock code={useLoggerCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: useSpan()</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">useSpan()</code> returns a stable{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">startSpan</code> bound to the
          provider&apos;s logger, for timing something an event handler starts.
        </p>
        <CodeBlock code={useSpanCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: TelemetryErrorBoundary</h2>
        <p className="text-sm text-muted-foreground">
          A React error boundary that reports any thrown render error as an exception
          (<code className="text-xs bg-muted px-1 rounded-sm">source: &apos;render&apos;</code> plus its
          {' '}<code className="text-xs bg-muted px-1 rounded-sm">context</code> prop, through the policy)
          via the nearest provider, then renders a fallback.
        </p>
        <CodeBlock code={errorBoundaryCode} />
        <h3 className="text-base font-semibold tracking-tight text-foreground pt-2">TelemetryErrorBoundary Props</h3>
        <PropsTable props={errorBoundaryProps} />
      </section>

      <div className="h-px bg-border" />

      {/* Astro */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Astro: createTelemetryMiddleware</h2>
        <p className="text-sm text-muted-foreground">
          Times every request on the server and records its status and any error. Pages and endpoints find a logger for
          the request in <code className="text-xs bg-muted px-1 rounded-sm">Astro.locals.telemetry</code>.
        </p>
        <CodeBlock code={astroCode} />
      </section>

      <div className="h-px bg-border" />

      {/* AI interview / live meeting async spans */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Long sessions with many steps</h2>
        <p className="text-sm text-muted-foreground">
          An interview or a live meeting runs for a long time, with many steps inside each other. Child
          loggers put <code className="text-xs bg-muted px-1 rounded-sm">sessionId</code> /{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">interviewId</code> /{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">turnId</code> on every record
          and span, so one query in your receiver finds a whole interview: the speech that was recognised, the
          model&apos;s answer and the voice that read it. Leaving in the middle of a turn ends the session&apos;s span
          and sends what is waiting.
        </p>
        <CodeBlock code={aiInterviewCode} />
      </section>

      <div className="h-px bg-border" />

      {/* API reference */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Logger</h2>
        <PropsTable props={loggerMembers} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Span</h2>
        <PropsTable props={spanMembers} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Telemetry (extends Logger)</h2>
        <PropsTable props={telemetryMembers} />
      </section>
    </div>
  )
}
