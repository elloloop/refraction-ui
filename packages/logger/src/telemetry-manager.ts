import { COLLECTOR_SINK, createCollectorSink } from './collector-sink.js'
import { createConsoleSink } from './console-sink.js'
import { captureGlobalErrors, type CaptureScope } from './global-capture.js'
import { createNoopTelemetry } from './noop.js'
import {
  EXCEPTION_SOURCE,
  REFUSED_KEYS_FIELD,
  REFUSED_NAME,
  allowedAttributes,
  cleanedContext,
  exceptionKey,
  exceptionParts,
  exceptionTypeOf,
  isIgnored,
  logKey,
  messageOf,
  resolvePolicy,
  type ResolvedPolicy,
} from './policy.js'
import { resolvePreset, type TelemetryPreset } from './presets.js'
import { redact } from './redact.js'
import {
  LEVEL_ORDER,
  type CallRecord,
  type CallReport,
  type EventRecord,
  type ExceptionRecord,
  type LogContext,
  type LogLevel,
  type LogRecord,
  type MeasurementRecord,
  type Span,
  type SpanRecord,
  type Telemetry,
  type TelemetryConfig,
  type TelemetrySink,
  type Work,
  type WorkLogged,
  type WorkRecord,
  type WorkReport,
} from './types.js'

/**
 * createTelemetry — creates a telemetry manager that fans records out to
 * registered sinks. Manager/provider pattern, mirroring `createAI`.
 *
 * - `enabled: false` -> tree-shakeable noop (zero emissions, no engines).
 * - Every record, however it is made, passes through the config's `policy`
 *   (ignored errors, name check, refused keys, scrubbing) before any sink sees
 *   it, so no way into the manager can skip what the app allows to leave.
 * - `debug`/`info`/`warn` records may be sampled; `error`, `fatal`, exceptions
 *   and events never are.
 * - The console sink is on in development by default; batching, repeat
 *   suppression and page-exit delivery belong to a network sink.
 * - No method throws into the app: a failure inside telemetry is reported
 *   through the injected `warn`.
 *
 * The returned object IS a logger (root context = `{}`); `child()` derives
 * loggers with bound context.
 */
/** A span's failure that is not an Error, as text; nothing when it cannot be turned into text. */
function textOfFailure(failure: unknown): string {
  try {
    return typeof failure === 'string' ? failure : String(failure)
  } catch {
    return ''
  }
}

const TRACE_ID = /^[0-9a-f]{32}$/i
const SPAN_ID = /^[0-9a-f]{16}$/i
const ALL_ZEROS = /^0+$/

/** Whether `id` is a valid trace or span id for `shape`: hex of its length, not all zero. */
function validId(id: unknown, shape: RegExp): boolean {
  return typeof id === 'string' && shape.test(id) && !ALL_ZEROS.test(id)
}

/** Whether `time` is milliseconds since the epoch. */
function validTime(time: unknown): time is number {
  return typeof time === 'number' && Number.isFinite(time) && time >= 0
}

/** Why `call` (or work) cannot be sent as a span, or undefined when it can. A receiver refuses a bad id. */
function callProblem(
  call: Pick<CallReport, 'traceId' | 'spanId' | 'startTime' | 'endTime' | 'failed'>,
): string | undefined {
  if (!validId(call.traceId, TRACE_ID)) return 'its trace id is not 32 hex digits, not all zero'
  if (!validId(call.spanId, SPAN_ID)) return 'its span id is not 16 hex digits, not all zero'
  if (!validTime(call.startTime) || !validTime(call.endTime)) {
    return 'its times are not milliseconds since the epoch'
  }
  if (call.endTime < call.startTime) return 'it ends before it starts'
  if (typeof call.failed !== 'boolean') return 'its failed is not true or false'
  return undefined
}

/** The field a line written inside work carries: the id of the work's trace. */
const WORK_TRACE_FIELD = 'work_trace_id'
const TRACE_ID_LENGTH = 32
const SPAN_ID_LENGTH = 16

/** A trace or span id of `length` hex digits, never all zero. */
function newId(length: number, random: () => number): string {
  const digits = Array.from({ length }, () => Math.min(15, Math.floor(random() * 16)).toString(16)).join('')
  return ALL_ZEROS.test(digits) ? `${digits.slice(1)}1` : digits
}

export function createTelemetry(config: TelemetryConfig): Telemetry {
  if (config.enabled === false) {
    return createNoopTelemetry()
  }

  const preset = resolvePreset(config.env)
  const minLevel = config.minLevel ?? preset.minLevel
  const baseRate = config.sampleRate ?? preset.sampleRate
  const levelRates = config.sample ?? {}
  const redactKeys = config.redactKeys ?? []
  const policy = resolvePolicy(config.policy)
  const baseContext = config.context ?? (() => ({}))
  // Injection boundary: ambient time/randomness/console default here; inject them for determinism.
  const now = config.now ?? (() => Date.now())
  const random = config.random ?? (() => Math.random())
  const warnChannel = config.warn ?? ((message: string) => console.warn(message))

  /** Reports a problem inside telemetry; the channel itself failing must not reach the app either. */
  function warn(message: string): void {
    try {
      warnChannel(message)
    } catch {
      // The warning channel is the last place telemetry can report to; when it
      // fails there is nowhere safer left, and throwing would reach the app.
    }
  }

  /** The `spans` option when it names a service; reported calls and measurements are sent only with it. */
  const spans =
    config.spans === undefined
      ? undefined
      : typeof config.spans.serviceName === 'string' && config.spans.serviceName !== ''
        ? { serviceName: config.spans.serviceName }
        : undefined
  if (config.spans !== undefined && spans === undefined) {
    warn('telemetry: `spans` names no `serviceName`, so no call or measurement is sent.')
  }

  const sinks = new Map<string, TelemetrySink>()
  /** Insertion-ordered sink names. */
  const sinkOrder: string[] = []
  let stopped = false
  /** Stops listening for the page's uncaught failures, when this instance listens. */
  let stopCapture: (() => void) | undefined

  function addSinkInternal(sink: TelemetrySink): void {
    if (stopped) return
    const replaced = sinks.get(sink.name)
    if (replaced === undefined) sinkOrder.push(sink.name)
    else if (replaced !== sink) {
      // A sink replaced under its name is stopped, so it does not go on sending
      // (a collector's page listeners and timers) beside the new one.
      try {
        replaced.stop?.()
      } catch (error) {
        warn(`telemetry: sink ${sink.name} stop failed (${messageOf(error) || exceptionTypeOf(error)})`)
      }
    }
    sinks.set(sink.name, sink)
  }

  if (config.console ?? preset.console) {
    addSinkInternal(createConsoleSink({ pretty: preset.pretty }))
  }

  if (config.endpoint) {
    if (config.release && config.environment) {
      addSinkInternal(
        createCollectorSink({
          url: config.endpoint,
          app: config.app,
          release: config.release,
          environment: config.environment,
          sdk: config.sdk,
          sendSpans: config.sendSpans,
          spans,
          ...config.collector,
          scrub: policy.scrub,
          now,
          warn,
        }),
      )
    } else {
      // A report without its release and environment cannot be found or kept
      // apart in the receiver: say so once, rather than send it unlabelled.
      warn('telemetry: `endpoint` is set without `release` and `environment`, so nothing is sent.')
    }
  }

  /** Whether a record at `level` is kept: at or above the minimum, and inside its sample. */
  function keeps(level: LogLevel): boolean {
    if (LEVEL_ORDER[level] < LEVEL_ORDER[minLevel]) return false
    if (level === 'error' || level === 'fatal') return true
    const rate = levelRates[level] ?? baseRate
    if (rate >= 1) return true
    if (rate <= 0) return false
    return random() < rate
  }

  /** Runs `make` unless stopped; a failure inside it is reported, never thrown into the app. */
  function guarded(what: string, make: () => void): void {
    if (stopped) return
    try {
      make()
    } catch (error) {
      warn(`telemetry: ${what} failed (${messageOf(error) || exceptionTypeOf(error)})`)
    }
  }

  /** Hands a record to every sink; one sink's failure does not keep it from the others. */
  function deliver(handOver: (sink: TelemetrySink) => void): void {
    for (const name of sinkOrder) {
      const sink = sinks.get(name)
      if (!sink) continue
      guarded(`sink ${name}`, () => handOver(sink))
    }
  }

  /** The base context as text, scrubbed and cut short. It is the app's own, so no key is refused. */
  function base(): Record<string, string> {
    return cleanedContext(baseContext(), policy)
  }

  /** The caller's attributes as the policy lets them leave (logs, events, spans). */
  function attributesOf(bound: LogContext, context: LogContext): Record<string, string> {
    return allowedAttributes(redact({ ...bound, ...context }, redactKeys), policy)
  }

  async function flushSinks(): Promise<void> {
    await Promise.all(
      sinkOrder.map(async (name) => {
        try {
          await sinks.get(name)?.flush()
        } catch (error) {
          warn(`telemetry: sink ${name} flush failed (${messageOf(error) || exceptionTypeOf(error)})`)
        }
      }),
    )
  }

  function stop(): void {
    if (stopped) return
    stopCapture?.()
    for (const name of sinkOrder) {
      const sink = sinks.get(name)
      try {
        sink?.stop?.()
      } catch (error) {
        warn(`telemetry: sink ${name} stop failed (${messageOf(error) || exceptionTypeOf(error)})`)
      }
    }
    stopped = true
    sinks.clear()
    sinkOrder.length = 0
  }

  /** Whether work under `name` may be traced; the app is told when its own rule refuses the name. */
  function allowsWork(name: unknown): name is string {
    if (typeof name === 'string' && name !== '' && policy.checkName(name)) return true
    const shown = typeof name === 'string' ? policy.clean(name) : ''
    warn(`telemetry: ${JSON.stringify(shown)} is not a name of work this app allows, so its trace is not sent.`)
    return false
  }

  /** The start of a piece of work whose trace will be sent; undefined when none will be. */
  function startWork(name: string): Pick<WorkRecord, 'traceId' | 'spanId' | 'startTime'> | undefined {
    let started: Pick<WorkRecord, 'traceId' | 'spanId' | 'startTime'> | undefined
    guarded('the start of work', () => {
      if (!allowsWork(name) || spans === undefined) return
      if (![...sinks.values()].some((sink) => sink.work !== undefined)) return
      started = {
        traceId: newId(TRACE_ID_LENGTH, random),
        spanId: newId(SPAN_ID_LENGTH, random),
        startTime: now(),
      }
    })
    return started
  }

  /** Hands finished work to the sinks, its name as the policy lets it leave. */
  function deliverWork(
    { name, traceId, spanId, startTime, endTime, failed, logged }: WorkReport,
    screen: string | undefined,
  ): void {
    const record: WorkRecord = {
      app: config.app,
      env: config.env,
      traceId,
      spanId,
      name: policy.clean(name),
      startTime,
      endTime,
      failed,
      attributes: {
        ...(screen === undefined ? {} : { screen }),
        ...(logged === undefined ? {} : { logged }),
      },
    }
    deliver((sink) => sink.work?.(record))
  }

  function makeLogger(bound: LogContext): Telemetry {
    /** Makes one log record; `own` is what the logger itself adds to it, past the policy. */
    function emit(
      level: LogLevel,
      message: string,
      context: LogContext = {},
      error?: unknown,
      own: Readonly<Record<string, string>> = {},
    ): void {
      guarded('a log record', () => {
        if (!keeps(level)) return
        const named = policy.checkName(message)
        if (!named) {
          warn(
            `telemetry: ${JSON.stringify(policy.clean(message))} is not a log name this app allows; it was sent as ${REFUSED_NAME}.`,
          )
        }
        const text = named ? policy.clean(message) : REFUSED_NAME
        const attributes = named ? attributesOf(bound, context) : {}
        // What describeError says of a related error (a failed call's trace id) goes last.
        const described =
          named && error !== undefined
            ? cleanedContext(policy.describeError(error)?.context ?? {}, policy)
            : {}
        const record: LogRecord = {
          level,
          message: text,
          timestamp: now(),
          app: config.app,
          env: config.env,
          // The app's base context wins over a caller's keys; a related error's context comes
          // after it, and the logger's own last.
          context: { ...attributes, ...base(), ...described, ...own },
          key: logKey(level, text, { ...attributes, ...described }),
        }
        deliver((sink) => sink.log(record))
      })
    }

    const logger: Telemetry = {
      debug(message, context?, error?) {
        emit('debug', message, context, error)
      },
      info(message, context?, error?) {
        emit('info', message, context, error)
      },
      warn(message, context?, error?) {
        emit('warn', message, context, error)
      },
      error(message, context?, error?) {
        emit('error', message, context, error)
      },
      fatal(message, context?, error?) {
        emit('fatal', message, context, error)
      },

      exception(error: unknown, context: LogContext = {}, key?: string): void {
        guarded('an exception record', () => {
          if (isIgnored(error, policy)) return
          const parts = exceptionParts(error, policy)
          // Bound and per-call context pass the key check, as on every other record. A caller's
          // `source` (where the exception was caught: render, window_error, …) is the logger's own
          // field on an exception, so a policy that keeps callers from setting it elsewhere still
          // lets it through here; it is scrubbed like every value, and keys keep the caller's order.
          const ownsSource = context[EXCEPTION_SOURCE] !== undefined
          const checking: ResolvedPolicy = {
            ...policy,
            refusedAs: (name) =>
              ownsSource && name === EXCEPTION_SOURCE ? undefined : policy.refusedAs(name),
          }
          const caller = allowedAttributes(redact({ ...bound, ...context }, redactKeys), checking)
          const record: ExceptionRecord = {
            type: parts.type,
            value: parts.value,
            frames: parts.frames,
            timestamp: now(),
            app: config.app,
            env: config.env,
            // A caller's context wins over the base; what describeError adds wins over both.
            context: { ...base(), ...caller, ...parts.described },
            // A built key's parts are already clean; only a caller's key is scrubbed (not cut).
            key: key === undefined ? exceptionKey(parts, caller.source) : policy.scrub(key),
          }
          deliver((sink) => sink.exception?.(record))
        })
      },

      event(name: string, attributes: LogContext = {}, key?: string): void {
        guarded('an event record', () => {
          const record: EventRecord = {
            name: policy.clean(name),
            timestamp: now(),
            app: config.app,
            env: config.env,
            // The app's base context wins over a caller's keys.
            attributes: { ...attributesOf(bound, attributes), ...base() },
            // Each part is scrubbed on its own, so a URL in one cannot swallow the separator.
            key: `${policy.scrub(name)}|${policy.scrub(key ?? name)}`,
          }
          deliver((sink) => sink.event?.(record))
        })
      },

      child(context: LogContext): Telemetry {
        return makeLogger({ ...bound, ...context })
      },

      startSpan(name: string, attributes: LogContext = {}): Span {
        let startTime: number | undefined
        guarded('a span', () => {
          startTime = now()
        })
        let ended = false
        return {
          end(opts?: { error?: unknown; attributes?: LogContext }): void {
            if (ended) return
            ended = true
            // A span whose start could not be read has no duration to report.
            if (startTime === undefined) return
            const started = startTime
            guarded('a span record', () => {
              const endTime = now()
              const failure = opts?.error
              const record: SpanRecord = {
                name: policy.clean(name),
                startTime: started,
                endTime,
                durationMs: endTime - started,
                app: config.app,
                env: config.env,
                context: {
                  ...attributesOf(bound, { ...attributes, ...opts?.attributes }),
                  ...base(),
                },
                status: failure ? 'error' : 'ok',
                ...(failure
                  ? {
                      error: {
                        name: policy.clean(failure instanceof Error ? exceptionTypeOf(failure) : 'Error'),
                        message: policy.clean(messageOf(failure) || textOfFailure(failure)),
                      },
                    }
                  : {}),
              }
              deliver((sink) => sink.span(record))
            })
          },
        }
      },

      flush(): Promise<void> {
        return flushSinks()
      },

      get sinks(): string[] {
        return [...sinkOrder]
      },

      addSink(sink: TelemetrySink): void {
        addSinkInternal(sink)
      },

      reportCall(call: CallReport): void {
        guarded('a call span', () => {
          if (spans === undefined) return
          const name = typeof call.name === 'string' ? policy.clean(call.name) : ''
          const problem = callProblem(call) ?? (name === '' ? 'it has no name' : undefined)
          if (problem !== undefined) {
            warn(`telemetry: a call was not sent as a span: ${problem}.`)
            return
          }
          // The caller's attributes pass the policy; refused keys are dropped, not listed, since a
          // span carries only its own attributes. The base context's screen comes after them.
          const attributes = allowedAttributes(redact(call.attributes ?? {}, redactKeys), policy)
          delete attributes[REFUSED_KEYS_FIELD]
          const screen = base().screen
          const record: CallRecord = {
            app: config.app,
            env: config.env,
            traceId: call.traceId,
            spanId: call.spanId,
            name,
            startTime: call.startTime,
            endTime: call.endTime,
            failed: call.failed,
            attributes: screen === undefined ? attributes : { ...attributes, screen },
          }
          deliver((sink) => sink.call?.(record))
        })
      },

      async work<T>(name: string, run: (work: Work) => T | PromiseLike<T>): Promise<T> {
        const started = startWork(name)
        const own: Readonly<Record<string, string>> =
          started === undefined ? {} : { [WORK_TRACE_FIELD]: started.traceId }
        let failed = false
        let logged: WorkLogged | undefined
        const work: Work = {
          traceId: started?.traceId,
          log: {
            info(message, context?, error?) {
              emit('info', message, context, error, own)
            },
            warn(message, context?, error?) {
              logged ??= 'warn'
              emit('warn', message, context, error, own)
            },
            error(message, context?, error?) {
              logged = 'error'
              emit('error', message, context, error, own)
            },
          },
          fail() {
            failed = true
          },
        }
        /** Sends the trace, unless `cancelled` says the work was; a failure here never reaches the app. */
        const finish = (cancelled: () => boolean): void => {
          if (started === undefined) return
          guarded('the end of work', () => {
            if (cancelled()) return
            // A clock that moved back would end the work before it started.
            const endTime = Math.max(started.startTime, now())
            deliverWork({ ...started, name, endTime, failed, logged }, base().screen)
          })
        }
        try {
          const result = await run(work)
          finish(() => false)
          return result
        } catch (error) {
          failed = true
          finish(() => isIgnored(error, policy))
          throw error
        }
      },

      reportWork(work: WorkReport): void {
        guarded('a work report', () => {
          if (spans === undefined) return
          const { logged } = work
          const problem =
            callProblem(work) ??
            (logged === undefined || logged === 'warn' || logged === 'error'
              ? undefined
              : 'its logged is not warn or error')
          if (problem !== undefined) {
            warn(`telemetry: work was not sent: ${problem}.`)
            return
          }
          // Timed elsewhere, so the screen now showing says nothing of it.
          if (allowsWork(work.name)) deliverWork(work, undefined)
        })
      },

      measure(type: string, durationMs: number): void {
        guarded('a measurement', () => {
          if (spans === undefined) return
          const name = typeof type === 'string' ? policy.clean(type) : ''
          if (name === '') {
            warn('telemetry: a measurement was not sent: it has no type.')
            return
          }
          if (!validTime(durationMs)) {
            warn('telemetry: a measurement was not sent: its duration is not a number of milliseconds.')
            return
          }
          const { screen, client } = base()
          const record: MeasurementRecord = {
            app: config.app,
            env: config.env,
            type: name,
            durationMs,
            timestamp: now(),
            context: {
              ...(screen === undefined ? {} : { screen }),
              ...(client === undefined ? {} : { client }),
            },
          }
          deliver((sink) => sink.measurement?.(record))
        })
      },

      spansOn(): boolean {
        return !stopped && spans !== undefined && sinks.has(COLLECTOR_SINK)
      },

      removeSink(name: string): void {
        if (!sinks.has(name)) return
        sinks.delete(name)
        const index = sinkOrder.indexOf(name)
        if (index !== -1) sinkOrder.splice(index, 1)
      },

      stop,
    }

    return logger
  }

  const root = makeLogger({})
  const captureScope = config.captureScope === undefined ? defaultCaptureScope() : config.captureScope
  if (config.captureGlobalErrors === true && captureScope !== null) {
    stopCapture = captureGlobalErrors(
      captureScope,
      (error, source) => root.exception(error, { source }),
      policy.ignoreMessages,
    )
  }
  return root
}

/** The page's window, when there is one to listen on. */
function defaultCaptureScope(): CaptureScope | null {
  const page = globalThis as unknown as Partial<CaptureScope>
  return typeof page.addEventListener === 'function' && typeof page.removeEventListener === 'function'
    ? (page as CaptureScope)
    : null
}

export type { TelemetryPreset }
