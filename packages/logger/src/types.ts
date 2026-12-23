import type { CollectorSinkOptions } from './collector-sink.js'
import type { CaptureScope } from './global-capture.js'

/** Severity levels, ordered low -> high. */
export type LogLevel = 'debug' | 'info' | 'warn' | 'error' | 'fatal'

/** Numeric ordering used for level threshold comparisons. */
export const LEVEL_ORDER: Record<LogLevel, number> = {
  debug: 10,
  info: 20,
  warn: 30,
  error: 40,
  fatal: 50,
}

/** The levels a record can be sampled at; `error` and `fatal` are always kept. */
export type SampledLevel = 'debug' | 'info' | 'warn'

/** A value a caller may attach to a record. Kept as text; `null`/`undefined` are left out. */
export type AttributeValue = string | number | boolean | null | undefined

/**
 * What a caller attaches to a record or binds to a child logger: codes, ids,
 * counts. Every value is turned into text, passed through the policy and
 * scrubbed before any sink sees it.
 */
export type LogContext = Readonly<Record<string, AttributeValue>>

/** A record's context after the policy: text only, scrubbed and cut short. */
export type RecordContext = Readonly<Record<string, string>>

/** Fields every record carries. */
interface RecordBase {
  /** When the record was made (ms epoch, from the injected clock). */
  timestamp: number
  app: string
  env: TelemetryEnv
}

/** A single structured log record handed to a sink. */
export interface LogRecord extends RecordBase {
  level: LogLevel
  /** The record's name or message, scrubbed; `REFUSED_NAME` when the policy refused it. */
  message: string
  /** Bound + per-call context after the policy, then the base context, then a related error's described context. */
  context: RecordContext
  /**
   * What makes two records "the same" for a sink that suppresses repeats: the
   * level, the message and the details, without the base context and the ids of
   * the trace the line is about.
   */
  key: string
}

/** A span record handed to a sink when a span ends; its times are its start and end. */
export interface SpanRecord {
  app: string
  env: TelemetryEnv
  name: string
  startTime: number
  endTime: number
  durationMs: number
  /** Bound context + span attributes after the policy, then the base context. */
  context: RecordContext
  /** 'ok' unless ended with an error. */
  status: 'ok' | 'error'
  /** The error a span ended with: its name, and its message scrubbed and cut short. */
  error?: { name: string; message: string }
}

/**
 * One finished attempt of a call the app made (a request to its server), as
 * the app reports it with {@link Telemetry.reportCall}. Its ids are the ones
 * the attempt's `traceparent` header carried, so the server's spans join the
 * same trace.
 */
export interface CallReport {
  /** The trace's id: 32 hex digits, not all zero. */
  traceId: string
  /** This attempt's span id, the parent id its `traceparent` carried: 16 hex digits, not all zero. */
  spanId: string
  /** What was called (`/notes.v1.NoteService/GetNote`); never an id. */
  name: string
  /** When the attempt started, in milliseconds since the epoch; fractions are kept. */
  startTime: number
  /** When it ended, in milliseconds since the epoch; not before `startTime`. */
  endTime: number
  /** Whether it failed (the span's status is error); every other outcome is ok. */
  failed: boolean
  /** What the app says of it (`code`, `request_id`), passed through the policy. */
  attributes?: Readonly<Record<string, string>>
}

/** A call handed to a sink: the app's report after the policy, with the base context's screen. */
export interface CallRecord {
  app: string
  env: TelemetryEnv
  traceId: string
  spanId: string
  /** The call's name, scrubbed and cut short. */
  name: string
  startTime: number
  endTime: number
  failed: boolean
  /** The caller's attributes after the policy, then the base context's `screen`. */
  attributes: RecordContext
}

/** The worst a piece of work logged, on its trace. */
export type WorkLogged = 'warn' | 'error'

/** The logger's own calls, for lines written inside {@link Telemetry.work}. */
export type WorkLog = Pick<Logger, 'info' | 'warn' | 'error'>

/** What {@link Telemetry.work} hands the work it runs. */
export interface Work {
  /** The id of the work's trace; undefined when no trace will be sent. */
  readonly traceId: string | undefined
  /** The logger, whose lines also carry the trace's id in `work_trace_id`, when there is one. */
  readonly log: WorkLog
  /** Says the work failed, for work that fails without throwing. */
  fail(): void
}

/** A finished piece of work timed elsewhere, as the app reports it with {@link Telemetry.reportWork}. */
export interface WorkReport {
  /** The work's fixed name (`notes_export`); never an id. */
  name: string
  /** The trace's id: 32 hex digits, not all zero. */
  traceId: string
  /** The work's span id: 16 hex digits, not all zero. */
  spanId: string
  /** When it started, in milliseconds since the epoch; fractions are kept. */
  startTime: number
  /** When it ended, in milliseconds since the epoch; not before `startTime`. */
  endTime: number
  /** Whether it failed. */
  failed: boolean
  /** The worst it logged, when it logged a warning or an error. */
  logged?: WorkLogged
}

/** A finished piece of work handed to a sink. */
export interface WorkRecord {
  app: string
  env: TelemetryEnv
  traceId: string
  spanId: string
  /** The work's name, scrubbed and cut short. */
  name: string
  startTime: number
  endTime: number
  failed: boolean
  /** The base context's `screen`, unless the work was timed elsewhere, then `logged`; those there are. */
  attributes: RecordContext
}

/** A timing handed to a sink, from {@link Telemetry.measure}. */
export interface MeasurementRecord {
  app: string
  env: TelemetryEnv
  /** What was measured (`app_start`), scrubbed and cut short. */
  type: string
  durationMs: number
  /** When it was measured (ms epoch, from the injected clock). */
  timestamp: number
  /** The base context's `screen` and `client`, those it has. */
  context: RecordContext
}

/** One frame of a stack: a script's address (secrets redacted), function, line and column. */
export interface StackFrame {
  readonly filename: string
  readonly function: string
  readonly lineno: number
  readonly colno: number
}

/** An exception handed to a sink: a failure the app did not expect. */
export interface ExceptionRecord extends RecordBase {
  /** The error's kind (`TypeError`), or what `describeError` named it. */
  type: string
  /** What failed, scrubbed and cut short, or what `describeError` said. */
  value: string
  /** The stack's top frames, each script address scrubbed; empty when there is none. */
  frames: readonly StackFrame[]
  /** The base context, then bound context (key-checked) and the call's context (scrubbed), then `describeError`'s. */
  context: RecordContext
  /** What makes two exceptions "the same": type, value, `source` and the top frame. */
  key: string
}

/** A named fact the app reports (`rpc_failed`), with text attributes. */
export interface EventRecord extends RecordBase {
  name: string
  /** The caller's attributes after the policy, then the base context. */
  attributes: RecordContext
  /** What makes two events "the same": `<name>|<caller's key, or the name>`. */
  key: string
}

/**
 * Vendor-neutral telemetry sink. Engines (console, a network collector,
 * custom) implement this — no vendor type ever leaks across this boundary.
 * `exception` and `event` are optional: a sink without them does not receive
 * those records.
 */
export interface TelemetrySink {
  /** Engine name, for diagnostics. */
  name: string
  /** Receive a log record. May buffer; honor flush(). */
  log(record: LogRecord): void
  /** Receive a finished span. May buffer; honor flush(). */
  span(record: SpanRecord): void
  /** Receive an exception. May buffer; honor flush(). */
  exception?(record: ExceptionRecord): void
  /** Receive an event. May buffer; honor flush(). */
  event?(record: EventRecord): void
  /** Receive a finished call, when the config has `spans`. May buffer; honor flush(). */
  call?(record: CallRecord): void
  /** Receive a finished piece of work, when the config has `spans`. May buffer; honor flush(). */
  work?(record: WorkRecord): void
  /** Receive a measurement, when the config has `spans`. May buffer; honor flush(). */
  measurement?(record: MeasurementRecord): void
  /** Force-deliver any buffered records. Resolves once delivery is attempted. */
  flush(): Promise<void>
  /** Release anything the sink holds (timers, listeners); it receives nothing after. */
  stop?(): void
}

/** Telemetry environment — selects a behavior preset. */
export type TelemetryEnv = 'development' | 'production'

/** What `describeError` may say of an error, in place of what the core would derive. */
export interface ErrorDescription {
  /** The exception's type, in place of the error's name. */
  type?: string
  /** The exception's value, in place of its message. Scrubbed all the same. */
  value?: string
  /** Context added last, after the caller's (a failed call's `trace_id`). Scrubbed all the same. */
  context?: Readonly<Record<string, string>>
}

/**
 * What an app allows to leave it. Every record passes through these, whichever
 * way it came in (a logger method, a hook, the error boundary, a global
 * listener), so no path can skip them.
 */
export interface TelemetryPolicy {
  /**
   * Whether a log record's name, or a name of work, may be sent. A refused
   * log name is sent as `REFUSED_NAME` with no attributes; work under a
   * refused name runs and sends no trace. The injected `warn` says why.
   * Default: every name is allowed.
   */
  checkName?: (name: string) => boolean
  /**
   * For a context key that may not be sent, on a log, event, span or
   * exception (an error boundary's `context` included), the name it is listed
   * under in `refused_keys` (the key itself, or a placeholder when the key's
   * text could carry anything); `undefined` when it may be sent. An
   * exception's `source` (where it was caught) is the logger's own field and
   * always kept. The app's base `context` and what `describeError` adds are the
   * app's own and only scrubbed. Default: every key is allowed.
   */
  refusedAs?: (key: string) => string | undefined
  /** Errors never reported, such as a request the app cancelled itself. */
  ignore?: (error: unknown) => boolean
  /** Messages of errors never reported (`/^ResizeObserver loop/`). */
  ignoreMessages?: readonly RegExp[]
  /**
   * Names an error's type, value or extra context, in place of what the core
   * derives. Used for exceptions, and for the error a log line is about (only
   * its context, added after the base context). Not filtered by key.
   */
  describeError?: (error: unknown) => ErrorDescription | undefined
  /** Scrubs every value and message. Default: `scrubText` from `@refraction-ui/shared`. */
  scrub?: (text: string) => string
  /** The longest value or message a record carries. Default: `MAX_VALUE_LENGTH`. */
  maxValueLength?: number
}

/** Config for {@link createTelemetry} — mirrors `createAI`'s config shape. */
export interface TelemetryConfig {
  /** Logical app/service name attached to every record. */
  app: string
  /** Environment preset selector. */
  env: TelemetryEnv
  /**
   * A browser receiver's collect URL (a Grafana Alloy `faro.receiver`). With
   * `release` and `environment` it attaches the collector sink, which sends
   * records in Faro's payload shape with no third-party code. Without them the
   * manager warns once and sends nothing.
   */
  endpoint?: string
  /** The build: its version and id (the receiver's `release` label). Required with `endpoint`. */
  release?: string
  /** Where it runs: `prod`, `preview` (the receiver's `env` label). Required with `endpoint`. */
  environment?: string
  /** Who wrote the payload. Default: `{ name: 'refraction-ui-telemetry', version: '1' }`. */
  sdk?: { name: string; version: string }
  /** Whether the collector sends finished spans, as `span.<name>` events. Default: false. */
  sendSpans?: boolean
  /**
   * Turns on {@link Telemetry.reportCall}, {@link Telemetry.measure} and the
   * traces of {@link Telemetry.work}: the collector sends each reported call
   * and piece of work as an OTLP span of `serviceName` (with `release` as its
   * version and `environment` as its environment), and each measurement beside
   * the reports. Absent: nothing of them is sent or kept, and work only runs.
   */
  spans?: { serviceName: string }
  /**
   * The collector's seams: its page scope, delivery and timer. For tests, and
   * for an app that delivers through its own transport. The clock and warning
   * channel are `now` and `warn` below.
   */
  collector?: Pick<CollectorSinkOptions, 'scope' | 'deliver' | 'setTimer'>
  /**
   * Master kill switch. When `false`, a tree-shakeable noop logger is
   * returned and zero records are ever produced. Defaults to `true`.
   */
  enabled?: boolean
  /** Records strictly below this level are dropped. Defaults to the preset's. */
  minLevel?: LogLevel
  /**
   * Fraction of `debug`, `info` and `warn` records kept, 0..1, unless `sample`
   * names that level. Defaults to the preset value (1). `error`, `fatal`,
   * exceptions and events are never sampled.
   */
  sampleRate?: number
  /** Per-level fraction kept, 0..1, for `debug`, `info` and `warn`. Overrides `sampleRate`. */
  sample?: Partial<Record<SampledLevel, number>>
  /**
   * Context keys whose values become `[REDACTED]` (case-insensitive) before a
   * record is emitted, e.g. `['password', 'token', 'authorization']`. Applied
   * before the policy.
   */
  redactKeys?: string[]
  /** What may leave the app; see {@link TelemetryPolicy}. */
  policy?: TelemetryPolicy
  /**
   * Context read each time a record is made (the current screen, the client).
   * It is not filtered by key (the app sets it), and it wins over a caller's
   * keys on logs, events and spans, and loses to them on exceptions.
   */
  context?: () => Readonly<Record<string, string>>
  /**
   * Whether to report every error nothing caught and every promise rejection
   * nobody handled, as exceptions with `source` `window_error` or
   * `unhandled_rejection`. Only one instance listens on a page: a later one
   * replaces an earlier one, so nothing is reported twice. Default: false.
   */
  captureGlobalErrors?: boolean
  /** The page global capture listens on. Default: `window`, when there is one. */
  captureScope?: CaptureScope | null
  /** Whether records also go to the console. Defaults to `env === 'development'`. */
  console?: boolean
  /** Clock for record timestamps and span timing (ms epoch). Default: ambient `Date.now()` — inject for deterministic tests. */
  now?: () => number
  /** RNG for sample-rate decisions. Default: ambient `Math.random` — inject for deterministic tests. */
  random?: () => number
  /** Where the core reports its own problems (a refused name). Default: `console.warn`. */
  warn?: (message: string) => void
}

/** A logger bound to a context. Child loggers inherit + extend that context. */
export interface Logger {
  /**
   * Emit a record at a level. `error`, when given, is the failure the line is
   * about: what the policy's `describeError` says of it (a failed call's trace
   * id) is added after the base context. Its message is not sent.
   */
  debug(message: string, context?: LogContext, error?: unknown): void
  info(message: string, context?: LogContext, error?: unknown): void
  warn(message: string, context?: LogContext, error?: unknown): void
  error(message: string, context?: LogContext, error?: unknown): void
  fatal(message: string, context?: LogContext, error?: unknown): void
  /**
   * Report `error`, a failure the app did not expect, with `context` saying
   * where it came from (`source`). `key` overrides what makes two reports the
   * same failure.
   */
  exception(error: unknown, context?: LogContext, key?: string): void
  /**
   * Report `name`, something the app decided or saw (a call that failed), with
   * `attributes` naming it. Reports sharing `key` (default: the name) are the
   * same event to a sink that suppresses repeats.
   */
  event(name: string, attributes?: LogContext, key?: string): void
  /**
   * Derive a logger with additional bound context (e.g.
   * `{ feature: 'notes' }`). Merges over the parent's context.
   */
  child(context: LogContext): Logger
  /** Begin a span. Call {@link Span.end} to record its duration. */
  startSpan(name: string, attributes?: LogContext): Span
  /** Force-deliver buffered records on every sink. */
  flush(): Promise<void>
}

/** An in-flight span returned by {@link Logger.startSpan}. */
export interface Span {
  /** End the span and emit a {@link SpanRecord}. Optionally attach error/attrs. */
  end(opts?: { error?: unknown; attributes?: LogContext }): void
}

/** Return type of {@link createTelemetry}. */
export interface Telemetry extends Logger {
  /** Registered sink names, in insertion order. */
  readonly sinks: string[]
  /** Register an additional sink (e.g. a custom collector). */
  addSink(sink: TelemetrySink): void
  /** Remove a sink by name. */
  removeSink(name: string): void
  /**
   * Report one finished attempt of a call, to be sent as an OTLP client span.
   * Nothing without the config's `spans`. A call whose ids or times are not
   * valid is not sent, and the injected `warn` says why. Its attributes pass
   * the policy; the base context's `screen` is added after them.
   */
  reportCall(call: CallReport): void
  /**
   * Run `run`, a piece of the app's work under a fixed `name`, and send one
   * trace of it: when it started and ended, whether it failed (it threw, or
   * called `fail()`), the base context's `screen` and the worst it logged. An
   * error the policy ignores (a cancellation) sends nothing. What `run` returns
   * or throws always comes back unchanged. Without `spans`, or under a name the
   * policy refuses, the work only runs.
   */
  work<T>(name: string, run: (work: Work) => T | PromiseLike<T>): Promise<T>
  /**
   * Report a finished piece of work timed elsewhere (another process), to be
   * sent as {@link Telemetry.work} sends its own, with no screen. Nothing
   * without `spans`. Work whose name, ids or times are not valid is not sent,
   * and the injected `warn` says why.
   */
  reportWork(work: WorkReport): void
  /**
   * Report how long `type` took (`app_start`, `screen_open`), in milliseconds,
   * with the base context's `screen` and `client`. Nothing without `spans`.
   */
  measure(type: string, durationMs: number): void
  /**
   * Whether reported calls are sent: the config has `spans` and the collector
   * sink is running. An app can use it to say, in a call's headers, that the
   * call's span will be sent.
   */
  spansOn(): boolean
  /**
   * Stop: every sink is stopped and removed, and every method becomes a
   * no-op. Flush first to deliver what is waiting.
   */
  stop(): void
  child(context: LogContext): Telemetry
}
