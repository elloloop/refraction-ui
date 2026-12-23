import type { BrowserSummary } from './browser-summary.js'
import type { StackFrame } from './types.js'

/**
 * What the collector sends a browser receiver, in the shape a Grafana Alloy
 * `faro.receiver` reads: Faro's payload, with call spans in OTLP's JSON
 * encoding, written here by hand so that no third-party code runs in the app. Such a receiver typically makes
 * `app.name`, `app.version`, `app.environment`, the item's kind and its level
 * a log line's labels, and writes the rest into the line.
 */
export interface CollectorMeta {
  readonly app: {
    /** The app the build is. */
    readonly name: string
    /** The build: its version and id. */
    readonly version: string
    /** Where it runs (`prod`, `preview`). */
    readonly environment: string
  }
  /** The page: its address without query or fragment. Absent outside a browser. */
  readonly page?: { readonly url: string }
  /** A coarse summary of the browser. Absent outside a browser. */
  readonly browser?: BrowserSummary
  /** Who wrote the payload. */
  readonly sdk: { readonly name: string; readonly version: string }
}

/** A failure the app did not expect. */
export interface CollectorException {
  readonly type: string
  readonly value: string
  readonly timestamp: string
  readonly stacktrace?: { readonly frames: readonly StackFrame[] }
  readonly context: Readonly<Record<string, string>>
}

/** Something the app decided or saw that is not an exception. */
export interface CollectorEvent {
  readonly name: string
  /** The app that saw it. */
  readonly domain: string
  readonly timestamp: string
  readonly attributes: Readonly<Record<string, string>>
}

/** A log line's level as the receiver reads it. */
export type CollectorLevel = 'debug' | 'info' | 'warn' | 'error'

/** A log line. */
export interface CollectorLog {
  readonly message: string
  readonly level: CollectorLevel
  readonly timestamp: string
  readonly context: Readonly<Record<string, string>>
}

/** One OTLP attribute, as OTLP's JSON encoding writes it: text values only. */
export interface OtlpAttribute {
  readonly key: string
  readonly value: { readonly stringValue: string }
}

/** An OTLP span's status: 1 is ok, 2 is error. */
export type OtlpStatusCode = 1 | 2

/** OTLP's span kind for the client side of a call. */
export const OTLP_CLIENT_KIND = 3

/** OTLP's span kind for work inside the app. */
export const OTLP_INTERNAL_KIND = 1

/**
 * One finished call or piece of work, as an OTLP span in OTLP's JSON encoding: ids as hex,
 * times as nanoseconds since the epoch in decimal text.
 */
export interface CollectorSpan {
  readonly traceId: string
  readonly spanId: string
  readonly name: string
  readonly kind: typeof OTLP_CLIENT_KIND | typeof OTLP_INTERNAL_KIND
  readonly startTimeUnixNano: string
  readonly endTimeUnixNano: string
  readonly status: { readonly code: OtlpStatusCode }
  readonly attributes: readonly OtlpAttribute[]
}

/** OTLP's JSON traces payload: the app's resource, one scope, its spans. */
export interface CollectorTraces {
  readonly resourceSpans: readonly {
    readonly resource: { readonly attributes: readonly OtlpAttribute[] }
    readonly scopeSpans: readonly {
      readonly scope: { readonly name: string }
      readonly spans: readonly CollectorSpan[]
    }[]
  }[]
}

/** The scope every span is sent under, a call's or a piece of work's. */
export const CALL_SPAN_SCOPE = 'app-calls'

/** A timing the app measured (how long the app took to start), in milliseconds. */
export interface CollectorMeasurement {
  readonly type: string
  readonly values: { readonly duration_ms: number }
  readonly timestamp: string
  readonly context: Readonly<Record<string, string>>
}

/** One request to the receiver. */
export interface CollectorBody {
  readonly meta: CollectorMeta
  readonly exceptions?: readonly CollectorException[]
  readonly events?: readonly CollectorEvent[]
  readonly logs?: readonly CollectorLog[]
  readonly traces?: CollectorTraces
  readonly measurements?: readonly CollectorMeasurement[]
}

/** Anything the collector sends: a failure, an event or a log line. */
export type CollectorItem = CollectorException | CollectorEvent | CollectorLog

/** The `sdk` a payload names unless the app names its own. */
export const COLLECTOR_SDK = { name: 'refraction-ui-telemetry', version: '1' } as const

/** Call spans and the resource (the app's service, version and environment) they are sent under. */
export interface CollectorSpans {
  readonly resource: readonly OtlpAttribute[]
  readonly spans: readonly CollectorSpan[]
}

/**
 * The body for `meta` and `items`, each kind under its own key, then `calls`'
 * spans under `traces` and `measurements`; a kind with none is left out.
 */
export function collectorBody(
  meta: CollectorMeta,
  items: readonly CollectorItem[],
  calls?: CollectorSpans,
  measurements: readonly CollectorMeasurement[] = [],
): CollectorBody {
  const exceptions = items.filter((item): item is CollectorException => 'type' in item)
  const events = items.filter((item): item is CollectorEvent => 'name' in item)
  const logs = items.filter((item): item is CollectorLog => 'level' in item)
  const traces: CollectorTraces | undefined =
    calls === undefined || calls.spans.length === 0
      ? undefined
      : {
          resourceSpans: [
            {
              resource: { attributes: calls.resource },
              scopeSpans: [{ scope: { name: CALL_SPAN_SCOPE }, spans: calls.spans }],
            },
          ],
        }
  return {
    meta,
    ...(exceptions.length > 0 ? { exceptions } : {}),
    ...(events.length > 0 ? { events } : {}),
    ...(logs.length > 0 ? { logs } : {}),
    ...(traces !== undefined ? { traces } : {}),
    ...(measurements.length > 0 ? { measurements } : {}),
  }
}

/** `key` and `value` as an OTLP text attribute. */
export function otlpAttribute(key: string, value: string): OtlpAttribute {
  return { key, value: { stringValue: value } }
}

/**
 * `ms`, milliseconds since the epoch with any fraction, as OTLP's decimal
 * nanoseconds. Written from its whole and fractional parts, not by multiplying,
 * which would lose precision past 2^53.
 */
export function unixNanos(ms: number): string {
  let whole = Math.floor(ms)
  let nanos = Math.round((ms - whole) * 1_000_000)
  if (nanos === 1_000_000) {
    whole += 1
    nanos = 0
  }
  return whole === 0 ? String(nanos) : `${whole}${String(nanos).padStart(6, '0')}`
}
