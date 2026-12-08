import type { BrowserSummary } from './browser-summary.js'
import type { StackFrame } from './types.js'

/**
 * What the collector sends a browser receiver, in the shape a Grafana Alloy
 * `faro.receiver` reads: Faro's payload, written here by hand so that no
 * third-party code runs in the app. Such a receiver typically makes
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

/** One request to the receiver. */
export interface CollectorBody {
  readonly meta: CollectorMeta
  readonly exceptions?: readonly CollectorException[]
  readonly events?: readonly CollectorEvent[]
  readonly logs?: readonly CollectorLog[]
}

/** Anything the collector sends: a failure, an event or a log line. */
export type CollectorItem = CollectorException | CollectorEvent | CollectorLog

/** The `sdk` a payload names unless the app names its own. */
export const COLLECTOR_SDK = { name: 'refraction-ui-telemetry', version: '1' } as const

/** The body for `meta` and `items`, each kind under its own key, and a kind with none left out. */
export function collectorBody(meta: CollectorMeta, items: readonly CollectorItem[]): CollectorBody {
  const exceptions = items.filter((item): item is CollectorException => 'type' in item)
  const events = items.filter((item): item is CollectorEvent => 'name' in item)
  const logs = items.filter((item): item is CollectorLog => 'level' in item)
  return {
    meta,
    ...(exceptions.length > 0 ? { exceptions } : {}),
    ...(events.length > 0 ? { events } : {}),
    ...(logs.length > 0 ? { logs } : {}),
  }
}
