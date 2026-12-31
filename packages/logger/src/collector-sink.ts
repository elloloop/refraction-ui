import { scrubPath, scrubText, scrubUrl } from '@refraction-ui/shared'
import { browserSummary } from './browser-summary.js'
import { createCollector, type Collector, type Deliver } from './collector.js'
import {
  COLLECTOR_SDK,
  OTLP_CLIENT_KIND,
  OTLP_INTERNAL_KIND,
  otlpAttribute,
  unixNanos,
  type CollectorLevel,
  type CollectorMeta,
  type CollectorSpan,
  type OtlpAttribute,
} from './collector-wire.js'
import type {
  CallRecord,
  EventRecord,
  ExceptionRecord,
  LogLevel,
  LogRecord,
  MeasurementRecord,
  SpanRecord,
  TelemetrySink,
  WorkRecord,
} from './types.js'

/** The part of a page the sink reads and listens on: the window, or a test's stand-in. */
export interface CollectorScope {
  addEventListener(type: string, listener: () => void): void
  removeEventListener(type: string, listener: () => void): void
  readonly location?: { readonly origin: string; readonly pathname: string }
  readonly navigator?: { readonly userAgent: string }
  readonly document?: {
    readonly visibilityState?: string
    addEventListener(type: string, listener: () => void): void
    removeEventListener(type: string, listener: () => void): void
  }
}

export interface CollectorSinkOptions {
  /** The receiver's collect URL. */
  readonly url: string
  /** The app the build is (the receiver's `app` label, and the domain of events). */
  readonly app: string
  /** The build: its version and id (the receiver's `release` label). */
  readonly release: string
  /** Where it runs: `prod`, `preview` (the receiver's `env` label). */
  readonly environment: string
  /** Who wrote the payload. Default: COLLECTOR_SDK. */
  readonly sdk?: { readonly name: string; readonly version: string }
  /** Whether finished spans are sent, as `span.<name>` events. Default: false. */
  readonly sendSpans?: boolean
  /**
   * Whether reported calls and work are sent, as OTLP spans of `serviceName` (with
   * `release` as `service.version` and `environment` as
   * `deployment.environment`), and measurements beside the reports. Absent:
   * neither is sent or kept.
   */
  readonly spans?: { readonly serviceName: string }
  /** The page to read and listen on. Default: `window`, when there is one. */
  readonly scope?: CollectorScope | null
  readonly deliver?: Deliver
  readonly now?: () => number
  readonly setTimer?: (run: () => void, ms: number) => void
  readonly warn?: (message: string) => void
  /** The policy's scrubber, applied to the page's address too. Default: scrubText. */
  readonly scrub?: (text: string) => string
}

/** The sink's name; a second collector sink under it replaces the first. */
export const COLLECTOR_SINK = 'collector'

/** A level as the receiver reads it: `fatal` is an error. */
const COLLECTOR_LEVEL: Record<LogLevel, CollectorLevel> = {
  debug: 'debug',
  info: 'info',
  warn: 'warn',
  error: 'error',
  fatal: 'error',
}

/** A finished call or piece of work as the receiver reads it. */
function spanOf(record: CallRecord | WorkRecord, kind: CollectorSpan['kind']): CollectorSpan {
  return {
    traceId: record.traceId,
    spanId: record.spanId,
    name: record.name,
    kind,
    startTimeUnixNano: unixNanos(record.startTime),
    endTimeUnixNano: unixNanos(record.endTime),
    status: { code: record.failed ? 2 : 1 },
    attributes: Object.entries(record.attributes).map(([key, value]) => otlpAttribute(key, value)),
  }
}

function defaultScope(): CollectorScope | null {
  const page = globalThis as unknown as Partial<CollectorScope>
  return typeof page.addEventListener === 'function' && page.document !== undefined
    ? (page as CollectorScope)
    : null
}

/**
 * What shares one limit on how many different exceptions go (`MAX_LINES_PER_NAME`): one type from one
 * `source` and top frame, whatever its value says. A value that carries an id is new every time.
 */
function exceptionGroup({ type, context, frames }: ExceptionRecord): string {
  const top = frames[0]
  return ['exception', type, context.source ?? '', top?.filename ?? '', top?.lineno ?? ''].join('|')
}

/**
 * createCollectorSink — a TelemetrySink that sends records to a browser
 * receiver (a Grafana Alloy `faro.receiver`) in Faro's payload shape, with no
 * third-party code: batched, repeats counted, losses counted, a receiver that
 * cannot be reached paused, and a closing page's requests kept within the
 * browser's keepalive budget. It sends what the manager hands it, which the
 * manager's policy has already passed.
 */
export function createCollectorSink(options: CollectorSinkOptions): TelemetrySink {
  const scope = options.scope === undefined ? defaultScope() : options.scope
  const sdk = options.sdk ?? COLLECTOR_SDK
  const scrub = options.scrub ?? scrubText

  /**
   * The page as a report names it: its origin and path, never its query or
   * fragment, with every path segment that holds personal data or names one
   * record (an id, a reset code) redacted, and the policy's scrubber applied.
   */
  function pageUrl(location: { readonly origin: string; readonly pathname: string }): string {
    return scrub(scrubUrl(`${location.origin}${scrubPath(location.pathname)}`))
  }

  function meta(): CollectorMeta {
    const location = scope?.location
    const userAgent = scope?.navigator?.userAgent
    return {
      app: { name: options.app, version: options.release, environment: options.environment },
      ...(location === undefined ? {} : { page: { url: pageUrl(location) } }),
      ...(userAgent === undefined ? {} : { browser: browserSummary(userAgent) }),
      sdk,
    }
  }

  const spans = options.spans
  const resource: readonly OtlpAttribute[] | undefined =
    spans === undefined
      ? undefined
      : [
          otlpAttribute('service.name', spans.serviceName),
          otlpAttribute('service.version', options.release),
          otlpAttribute('deployment.environment', options.environment),
        ]

  const collector: Collector = createCollector({
    url: options.url,
    domain: options.app,
    meta,
    resource,
    deliver: options.deliver,
    now: options.now,
    setTimer: options.setTimer,
    warn: options.warn,
  })

  const onPageHide = (): void => collector.flush(true)
  const onVisibility = (): void => {
    if (scope?.document?.visibilityState === 'hidden') collector.flush(true)
  }
  scope?.addEventListener('pagehide', onPageHide)
  scope?.document?.addEventListener('visibilitychange', onVisibility)

  return {
    name: COLLECTOR_SINK,

    log(record: LogRecord): void {
      collector.report(
        { message: record.message, level: COLLECTOR_LEVEL[record.level], context: record.context },
        record.key,
        record.timestamp,
        `log|${record.level}|${record.message}`,
      )
    },

    exception(record: ExceptionRecord): void {
      collector.report(
        {
          type: record.type,
          value: record.value,
          ...(record.frames.length > 0 ? { stacktrace: { frames: record.frames } } : {}),
          context: record.context,
        },
        record.key,
        record.timestamp,
        exceptionGroup(record),
      )
    },

    event(record: EventRecord): void {
      collector.report(
        { name: record.name, domain: options.app, attributes: record.attributes },
        record.key,
        record.timestamp,
      )
    },

    span(record: SpanRecord): void {
      if (options.sendSpans !== true) return
      collector.report(
        {
          name: `span.${record.name}`,
          domain: options.app,
          attributes: {
            ...record.context,
            duration_ms: String(Math.round(record.durationMs)),
            status: record.status,
          },
        },
        // Every span is its own report: spans are not repeats of each other.
        `span|${record.name}|${record.startTime}`,
        record.endTime,
      )
    },

    call(record: CallRecord): void {
      // The collector keeps no span without a resource.
      collector.span(spanOf(record, OTLP_CLIENT_KIND))
    },

    work(record: WorkRecord): void {
      collector.span(spanOf(record, OTLP_INTERNAL_KIND))
    },

    measurement(record: MeasurementRecord): void {
      if (resource === undefined) return
      collector.measurement(
        { type: record.type, values: { duration_ms: record.durationMs }, context: record.context },
        record.timestamp,
      )
    },

    async flush(): Promise<void> {
      // An app's own flush: the page is open, so requests may retry.
      collector.flush(false)
    },

    stop(): void {
      scope?.removeEventListener('pagehide', onPageHide)
      scope?.document?.removeEventListener('visibilitychange', onVisibility)
      collector.stop()
    },
  }
}
