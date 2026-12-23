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
  { name: 'enabled', type: 'boolean', default: 'true', description: 'Master kill switch. When false a tree-shakeable noop logger is returned — zero records, no engine import, zero runtime cost.' },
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

const presetRows = [
  { name: 'min level', type: 'debug', default: 'warn', description: 'development emits everything; production drops below warn.' },
  { name: 'sample rate', type: '1', default: '1', description: 'Both keep every record by default; error, fatal, exceptions and events are never sampled.' },
  { name: 'console output', type: 'pretty', default: 'off', description: 'development prints human-readable lines; production prints nothing unless console: true (then structured JSON).' },
]

const installCode = `# everything ships in the React meta (headless core included)
pnpm add @refraction-ui/react`

const quickStartCode = `import { createTelemetry } from '@refraction-ui/react'

// Create ONCE, outside React render.
export const telemetry = createTelemetry({
  app: 'interview-service',
  env: process.env.NODE_ENV === 'production' ? 'production' : 'development',
  endpoint: process.env.NEXT_PUBLIC_TELEMETRY_ENDPOINT, // optional
  sample: { debug: 0 },                                  // optional
  redactKeys: ['password', 'token', 'authorization'],    // optional
  enabled: true,                                         // optional (default true)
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

const devProdCode = `// Zero-config dev: no endpoint -> console-only, pretty, level=debug, sync.
const dev = createTelemetry({ app: 'studio', env: 'development' })
dev.debug('cache miss', { key: 'user:42' }) // printed immediately, pretty

// Production: level>=warn, no console output. Same call sites,
// different runtime behavior — no code changes needed. Batching and
// delivery on page exit belong to the network sink, not the logger.
const prod = createTelemetry({
  app: 'studio',
  env: 'production',
  endpoint: 'https://collector.example/ingest',
})
prod.debug('cache miss')             // dropped (below warn)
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
  endpoint: 'https://collector.example/collect',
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

const killSwitchCode = `// enabled: false returns a tree-shakeable noop logger. Every method is a
// no-op, no engine is ever imported, and bundlers can drop the call sites.
// Zero runtime cost — the ideal "logging off in this build" switch.
const telemetry = createTelemetry({
  app: 'interview-service',
  env: 'production',
  enabled: process.env.NEXT_PUBLIC_TELEMETRY !== 'off', // flip per build/env
})

// When disabled these compile and run, but emit nothing and cost nothing:
telemetry.info('app booted')
telemetry.child({ sessionId: 's-1' }).warn('slow turn')
telemetry.startSpan('noop-span').end()
await telemetry.flush() // resolves immediately`

const providerCode = `// app/providers.tsx
'use client'

import { TelemetryProvider } from '@refraction-ui/react'
import { createTelemetry } from '@refraction-ui/react'

// Created once at module scope — never re-created on render.
const telemetry = createTelemetry({
  app: 'interview-app',
  env: process.env.NODE_ENV === 'production' ? 'production' : 'development',
  endpoint: process.env.NEXT_PUBLIC_TELEMETRY_ENDPOINT,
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
  TelemetryProvider,
  TelemetryErrorBoundary,
} from '@refraction-ui/react'
import { createTelemetry } from '@refraction-ui/react'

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

const aiInterviewCode = `'use client'

import { useEffect } from 'react'
import { useLogger } from '@refraction-ui/react'

/**
 * AI interview / live meeting: a long-lived session with many nested,
 * overlapping async spans. Child loggers thread sessionId / interviewId /
 * turnId onto every record and span so a whole interview is one query.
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
          <span className="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-xs font-medium text-primary">Library</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">Headless</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">React</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Logger / Telemetry</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A headless, vendor-neutral telemetry core that makes logging trivial for complex async
          flows — AI interviews, live meetings, streaming pipelines. No third-party SDK: every record
          passes through your policy before any sink sees it. Mirrors the
          {' '}<code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">@refraction-ui/ai</code> provider pattern.
        </p>
      </div>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
        <p className="text-sm text-muted-foreground">
          The headless logger core is re-exported from <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">@refraction-ui/react</code> — no separate install needed,
          and no third-party package is involved.
        </p>
        <CodeBlock code={installCode} language="bash" />
      </section>

      <div className="h-px bg-border" />

      {/* createTelemetry */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">createTelemetry</h2>
        <p className="text-sm text-muted-foreground">
          The entire core public surface is a single factory. It returns a <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">Telemetry</code> —
          which <em>is</em> a logger bound to an empty root context, plus sink management.
        </p>
        <CodeBlock code={quickStartCode} />
        <h3 className="text-base font-semibold tracking-tight text-foreground pt-2">Config</h3>
        <PropsTable props={configProps} />
      </section>

      <div className="h-px bg-border" />

      {/* Dev vs prod */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Development vs Production</h2>
        <p className="text-sm text-muted-foreground">
          The <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">env</code> field selects a
          behavior preset. Call sites never change — only the runtime behavior does.
        </p>
        <PropsTable props={presetRows.map((r) => ({ name: r.name, type: `dev: ${r.type}`, default: `prod: ${r.default}`, description: r.description }))} />
        <CodeBlock code={devProdCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Collector */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sending to a receiver</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">endpoint</code>,{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">release</code> and{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">environment</code>, the
          collector sink sends records to a browser receiver in Faro&apos;s payload shape, with no third-party
          code. Reports wait up to 5 seconds and go 20 to a request. The same report, for a log line the same
          level, name and details, goes once a minute: its copies are counted, and when the minute ends the
          last one goes, with <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">repeated</code>{' '}
          saying how many more there were. One log name sends at most 10 different lines a minute at each
          level; those past it are counted together in the same way. A receiver that cannot be reached is paused (30 seconds, doubling to 5 minutes)
          and what it missed is counted in a <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">diagnostics_dropped</code> event.
          A failed request is retried once while the page is open. When the page is hidden or closed,
          what is waiting or counted goes at once, kept alive and within the browser&apos;s keepalive budget: stacks are
          cut, then reports are dropped and counted in the same request, rather than sent as requests the
          browser would cancel.
        </p>
        <CodeBlock code={collectorCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Call spans */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Call spans and timings</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">spans</code>, the
          collector also sends the calls an app reports as OTLP client spans, in OTLP&apos;s JSON encoding under
          the body&apos;s <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">traces</code> key,
          and its timings under <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">measurements</code>,
          written by hand with no tracing library. A span&apos;s attributes pass the policy, then the base
          context&apos;s screen is added. Spans wait in a queue of their own, 100 long, so they never take a
          report&apos;s place; past it the oldest is dropped and counted. A request carries up to 20 reports,
          50 spans and 20 measurements. It goes on the 5 second timer, or as soon as 50 spans wait, so a
          screen that makes many calls at once does not overrun the queue: at most 4 such early requests are
          in flight, and none is made while a failed request waits for its retry or sending is paused. A
          closing page sends reports first, then the spans that still fit.
        </p>
        <CodeBlock code={callSpansCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Work */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Work</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">work</code> wraps a piece of the app&apos;s work once
          and sends one trace of it, an OTLP internal span beside the call spans: how long it took, whether it
          failed (it threw, or called <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">fail()</code>),
          the screen, and the worst it logged. A cancellation the policy ignores sends nothing. Lines written
          with <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">work.log</code> also carry the
          trace&apos;s id in <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">work_trace_id</code>.
        </p>
        <p className="text-sm text-muted-foreground">
          The result or error always comes back unchanged, and no failure inside telemetry reaches the app.
          Without <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">spans</code>, or under a
          name the policy refuses, the work runs, its log still logs, and <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">work.traceId</code>{' '}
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
          The <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">policy</code> decides
          what a record may carry. It runs inside the telemetry instance, before any sink, so every way a
          record is made obeys it. Every value and message is scrubbed of URL secrets, credentials, JWTs,
          email addresses and phone numbers, and cut short; a refused key is left out and listed in{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">refused_keys</code>.
        </p>
        <PropsTable props={policyProps} />
        <CodeBlock code={policyCode} />
      </section>

      <div className="h-px bg-border" />

      {/* Kill switch */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Kill Switch</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">enabled: false</code> returns a
          tree-shakeable noop logger: zero emissions, no engine import, zero runtime cost. Wire it to a
          build-time flag or environment variable to turn telemetry fully off without touching call sites.
        </p>
        <CodeBlock code={killSwitchCode} />
      </section>

      <div className="h-px bg-border" />

      {/* React API */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: TelemetryProvider</h2>
        <p className="text-sm text-muted-foreground">
          Create the telemetry instance once at module scope and pass it to{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">TelemetryProvider</code>.
          Everything below gets the logger through hooks — no prop drilling.
        </p>
        <CodeBlock code={providerCode} />
        <h3 className="text-base font-semibold tracking-tight text-foreground pt-2">TelemetryProvider Props</h3>
        <PropsTable props={providerProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: useLogger(scope)</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">useLogger(scope)</code> returns a
          child logger bound to <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">{'{ scope }'}</code>,
          stable across renders. Use one scope per component or feature.
        </p>
        <CodeBlock code={useLoggerCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: useSpan()</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">useSpan()</code> returns a stable
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">startSpan</code> bound to the
          provider&apos;s logger — ideal for timing one-off async actions inside event handlers.
        </p>
        <CodeBlock code={useSpanCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">React: TelemetryErrorBoundary</h2>
        <p className="text-sm text-muted-foreground">
          A React error boundary that reports any thrown render error as an exception
          (<code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">source: &apos;render&apos;</code> plus its
          {' '}<code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">context</code> prop, through the policy)
          via the nearest provider, then renders a fallback.
        </p>
        <CodeBlock code={errorBoundaryCode} />
      </section>

      <div className="h-px bg-border" />

      {/* AI interview / live meeting async spans */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">AI Interview / Live Meeting (async spans)</h2>
        <p className="text-sm text-muted-foreground">
          The reason this library exists: long-lived sessions with many nested, overlapping async
          spans. Child loggers thread <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">sessionId</code> /{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">interviewId</code> /{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">turnId</code> onto every record
          and span, so an entire interview — speech-to-text, the LLM answer, text-to-speech — is one
          query in your collector. Unmount mid-turn closes the session span and flushes.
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
