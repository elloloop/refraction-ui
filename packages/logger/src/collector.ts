import {
  collectorBody,
  type CollectorEvent,
  type CollectorException,
  type CollectorItem,
  type CollectorLog,
  type CollectorMeasurement,
  type CollectorMeta,
  type CollectorSpan,
  type OtlpAttribute,
} from './collector-wire.js'

/**
 * How long a report waits for others to go with it. A page sends one request
 * in each such wait at most, so a burst of failures costs the receiver a
 * request every few seconds, not one each.
 */
export const BATCH_DELAY_MS = 5_000
/** The most items one request carries; what is left waits for the next. */
export const MAX_BATCH = 20
/** The most items waiting at once; past it a report is dropped and counted (DROPPED_EVENT). */
export const MAX_QUEUE = 50
/**
 * The most call spans waiting at once, apart from reports: past it the oldest
 * is dropped and counted (DROPPED_EVENT with `kind` DROPPED_SPANS), so a burst
 * of calls never takes a report's place.
 */
export const MAX_SPAN_QUEUE = 100
/**
 * The most call spans one request carries, beside its reports. This many
 * waiting go at once, without waiting for the timer: a screen that makes a
 * hundred calls as it opens would otherwise overrun the queue between two ticks.
 */
export const MAX_SPAN_BATCH = 50
/**
 * The most requests in flight at once that a full batch of call spans sent
 * without waiting for the timer. Past it spans wait in their queue, so a long
 * burst on a stalled network cannot open a request for every batch.
 */
export const MAX_EARLY_REQUESTS = 4
/** The most measurements waiting at once; past it one is dropped and counted as a report. */
export const MAX_MEASUREMENT_QUEUE = 50
/** The most measurements one request carries, beside its reports. */
export const MAX_MEASUREMENT_BATCH = 20
/**
 * How long one failure is reported once: the same failure again within it is
 * counted, not sent, and the count goes with its next report (`repeated`). A
 * failure in a render loop or a poll costs one line a minute, not one a frame.
 */
export const REPEAT_WINDOW_MS = 60_000
/** How many failures' counts are kept at once; past it the oldest are forgotten. */
export const MAX_KEYS = 200
/**
 * How long nothing is sent after a request the receiver did not take: doubled
 * with each one lost in a row, up to the most, and reset by one that gets
 * through. A receiver the page cannot reach (an ad blocker, a captive portal,
 * offline) costs it one request every few minutes at most. What is not sent
 * meanwhile is counted, not kept (DROPPED_EVENT).
 */
export const FIRST_PAUSE_MS = 30_000
export const LONGEST_PAUSE_MS = 5 * 60_000
/**
 * The event that says how many reports never reached the receiver: too many
 * were waiting, the receiver did not take their request, they did not fit in
 * what a closing page may send, or they were made while nothing was being
 * sent. The count goes with the next request the collector makes.
 */
export const DROPPED_EVENT = 'diagnostics_dropped'
/** The `kind` a DROPPED_EVENT carries when what it counts is call spans, not reports. */
export const DROPPED_SPANS = 'spans'
/** The one line a person's console sees about a receiver that takes nothing. */
export const RECEIVER_UNREACHABLE =
  'Telemetry: the receiver could not be reached or did not take a report, so it was dropped.'
/**
 * The most bytes the collector has in flight as `keepalive` requests at once.
 * Browsers refuse a `keepalive` request past 64 KiB in flight for the page;
 * this leaves room for headers.
 */
export const KEEPALIVE_BUDGET_BYTES = 60_000
/** The stack frames an exception keeps when a closing page's request must shrink to fit. */
export const CLOSING_FRAMES = 5
/** How long a failed request waits before its one retry, unless the receiver says otherwise. */
export const RETRY_DELAY_MS = 2_000
/** The longest `Retry-After` honoured with a retry; a longer one pauses sending instead. */
export const LONGEST_RETRY_WAIT_MS = 30_000

/** What came of one request. */
export interface Delivery {
  /** The receiver took it. */
  readonly taken: boolean
  /** It may be taken if sent again: the network failed, or the receiver was busy or failing. */
  readonly retryable?: boolean
  /** How long the receiver asked to be left alone, when it said and the page could read it. */
  readonly retryAfterMs?: number
}

/**
 * Sends one request's body. `keepalive` lets a request made as the page closes
 * finish. It must settle: the keepalive bytes of a request are held until it
 * does.
 */
export type Deliver = (
  url: string,
  body: string,
  init: { readonly keepalive: boolean },
) => Promise<Delivery>

/** A report before it is stamped with the time it was made. */
export type CollectorReport =
  | Omit<CollectorException, 'timestamp'>
  | Omit<CollectorEvent, 'timestamp'>
  | Omit<CollectorLog, 'timestamp'>

/** A measurement before it is stamped with the time it was made. */
export type CollectorMeasurementReport = Omit<CollectorMeasurement, 'timestamp'>

export interface CollectorOptions {
  /** The receiver's collect URL. */
  readonly url: string
  /** The app the collector's own events name as their domain (DROPPED_EVENT). */
  readonly domain: string
  /** What every request says of the app, page and browser, read as each request is sent. */
  readonly meta: () => CollectorMeta
  /**
   * The OTLP resource call spans are sent under (the app's service, version
   * and environment). Without it the collector keeps no spans.
   */
  readonly resource?: readonly OtlpAttribute[]
  readonly deliver?: Deliver
  readonly now?: () => number
  readonly setTimer?: (run: () => void, ms: number) => void
  readonly warn?: (message: string) => void
}

export interface Collector {
  /**
   * Queues `item`, unless a report with the same `key` went within
   * REPEAT_WINDOW_MS, which this counts instead. `at` is when it was made
   * (default: now).
   */
  report(item: CollectorReport, key: string, at?: number): void
  /**
   * Queues a finished call's span in its own queue of MAX_SPAN_QUEUE, the
   * oldest dropped and counted past it. The one that fills a batch
   * (MAX_SPAN_BATCH) sends it at once, unless a request waits for its retry,
   * sending is paused or MAX_EARLY_REQUESTS are in flight. Nothing without
   * `resource`.
   */
  span(span: CollectorSpan): void
  /** Queues a measurement made at `at` (default: now); never counted as a repeat. */
  measurement(item: CollectorMeasurementReport, at?: number): void
  /**
   * Sends everything waiting now. `closing` (the default) says the page is
   * being hidden or closed: requests stay within the keepalive budget and are
   * not retried.
   */
  flush(closing?: boolean): void
  /** Sends nothing more; what is waiting is dropped. */
  stop(): void
}

/** Response codes worth one more try: the receiver was busy, failing or timed out. */
const RETRYABLE_STATUSES: ReadonlySet<number> = new Set([408, 429, 500, 502, 503, 504])

/** `Retry-After` in milliseconds when it is a number of seconds the page can read. */
function retryAfterOf(response: Response): number | undefined {
  const header = response.headers.get('retry-after')
  if (header === null || !/^\d+$/.test(header.trim())) return undefined
  return Number(header.trim()) * 1_000
}

/**
 * The receiver's body, posted as JSON, with no credentials. `keepalive` is
 * the collector's choice: it keeps such requests within the browser's budget.
 */
export const deliverByFetch: Deliver = async (url, body, init) => {
  try {
    const response = await fetch(url, {
      method: 'POST',
      body,
      headers: { 'content-type': 'application/json' },
      keepalive: init.keepalive,
      credentials: 'omit',
    })
    if (response.ok) return { taken: true }
    return {
      taken: false,
      retryable: RETRYABLE_STATUSES.has(response.status),
      retryAfterMs: retryAfterOf(response),
    }
  } catch {
    // No report: this is the collector's own delivery (offline, blocked or
    // refused by the browser), and reporting it would loop; the caller retries
    // once or pauses, and says so once.
    return { taken: false, retryable: true }
  }
}

/** `text`'s size as sent: UTF-8 bytes, not string length. */
function bytesOf(text: string): number {
  return new TextEncoder().encode(text).byteLength
}

interface Seen {
  until: number
  repeats: number
}

/** `item` stamped at `at`, carrying `repeated` when earlier copies of it were counted. */
function stamped(item: CollectorReport, at: number, repeats: number): CollectorItem {
  const timestamp = new Date(at).toISOString()
  const repeated: Record<string, string> = repeats > 0 ? { repeated: String(repeats) } : {}
  if ('context' in item) return { ...item, timestamp, context: { ...item.context, ...repeated } }
  return { ...item, timestamp, attributes: { ...item.attributes, ...repeated } }
}

/** What one request carries: reports, call spans and measurements, each in its own list. */
interface Batch {
  readonly items: CollectorItem[]
  readonly spans: CollectorSpan[]
  readonly measurements: CollectorMeasurement[]
}

/** How many reports and spans `items` stand for: each item, and what an earlier count in it said was lost. */
function tally(items: readonly CollectorItem[]): { reports: number; spans: number } {
  let reports = 0
  let spans = 0
  for (const item of items) {
    const counted = 'name' in item && item.name === DROPPED_EVENT
    if (!counted) reports += 1
    else if (item.attributes.kind === DROPPED_SPANS) spans += Number(item.attributes.count)
    else reports += Number(item.attributes.count)
  }
  return { reports, spans }
}

/** `item` with its stack cut to CLOSING_FRAMES, when it is an exception with more. */
function trimmed(item: CollectorItem): CollectorItem {
  if (!('type' in item) || item.stacktrace === undefined) return item
  if (item.stacktrace.frames.length <= CLOSING_FRAMES) return item
  return { ...item, stacktrace: { frames: item.stacktrace.frames.slice(0, CLOSING_FRAMES) } }
}

/** A collector that batches, limits and sends reports to the receiver at `options.url`. */
export function createCollector(options: CollectorOptions): Collector {
  // Injection boundary: ambient fetch/time/timers/console default here; inject them for determinism.
  const deliver = options.deliver ?? deliverByFetch
  const now = options.now ?? (() => Date.now())
  const setTimer = options.setTimer ?? ((run, ms) => void setTimeout(run, ms))
  const warn = options.warn ?? ((message: string) => console.warn(message))
  const seen = new Map<string, Seen>()
  /** Batches waiting for their one retry; a closing page sends them at once. */
  const retrying = new Set<Batch>()
  let queue: CollectorItem[] = []
  let spanQueue: CollectorSpan[] = []
  let measurementQueue: CollectorMeasurement[] = []
  /** Reports and measurements that never reached the receiver, not yet said. */
  let dropped = 0
  /** Call spans that never reached the receiver, not yet said. */
  let droppedSpans = 0
  let timerSet = false
  let pausedUntil = 0
  let nextPause = FIRST_PAUSE_MS
  let warned = false
  let keepaliveBytes = 0
  /** Requests in flight that a full batch of spans sent before the timer. */
  let earlyRequests = 0
  let stopped = false

  /**
   * Runs work the app did not call (a timer, a settled request): a failure
   * inside it is reported through `warn`, never thrown into the app, where it
   * could reach the app's own error capture and loop back here.
   */
  function contained(what: string, work: () => void): void {
    try {
      work()
    } catch (error) {
      try {
        warn(`Telemetry: the collector's ${what} failed (${error instanceof Error ? error.message : String(error)}).`)
      } catch {
        // The warning channel itself failed; there is nowhere safer left to say so.
      }
    }
  }

  function remember(key: string, at: number): number {
    const before = seen.get(key)
    seen.delete(key)
    if (seen.size >= MAX_KEYS) seen.delete(seen.keys().next().value as string)
    seen.set(key, { until: at + REPEAT_WINDOW_MS, repeats: 0 })
    return before?.repeats ?? 0
  }

  /** A request was not taken: pause (at least `atLeast`), doubling the next pause, and say so once. */
  function lost(atLeast = 0): void {
    pausedUntil = now() + Math.max(nextPause, atLeast)
    nextPause = Math.min(nextPause * 2, LONGEST_PAUSE_MS)
    if (warned) return
    warned = true
    warn(RECEIVER_UNREACHABLE)
  }

  function droppedItem(count: number, kind?: typeof DROPPED_SPANS): CollectorItem {
    const attributes: Record<string, string> =
      kind === undefined ? { count: String(count) } : { count: String(count), kind }
    return stamped({ name: DROPPED_EVENT, domain: options.domain, attributes }, now(), 0)
  }

  /** Counts what `batch` stood for as lost: its reports and measurements, and its spans apart. */
  function lose(batch: Batch): void {
    const counts = tally(batch.items)
    dropped += counts.reports + batch.measurements.length
    droppedSpans += counts.spans + batch.spans.length
  }

  function bodyOf(batch: Batch): string {
    const resource = options.resource
    const calls = resource === undefined ? undefined : { resource, spans: batch.spans }
    return JSON.stringify(collectorBody(options.meta(), batch.items, calls, batch.measurements))
  }

  /**
   * `batch` as it may leave a closing page within what is left of the
   * keepalive budget. Reports go first: stacks cut, then measurements and then
   * whole items dropped from the end and counted in a DROPPED_EVENT that goes
   * with them. Spans fill what is left; those that do not fit are counted in
   * `droppedSpans`. Undefined when not even the reports' count fits; what the
   * batch stood for is then counted as lost.
   */
  function fitClosing(batch: Batch): Batch | undefined {
    const room = KEEPALIVE_BUDGET_BYTES - keepaliveBytes
    let items = batch.items.map(trimmed)
    let measurements = batch.measurements
    let lostHere = 0
    let lostSpansHere = 0
    const compose = (spans: CollectorSpan[]): Batch => {
      const counts: CollectorItem[] = [
        ...(lostHere > 0 ? [droppedItem(lostHere)] : []),
        ...(lostSpansHere > 0 ? [droppedItem(lostSpansHere, DROPPED_SPANS)] : []),
      ]
      return { items: [...items, ...counts], spans, measurements }
    }
    const fits = (spans: CollectorSpan[]): boolean => bytesOf(bodyOf(compose(spans))) <= room
    while ((items.length > 0 || measurements.length > 0) && !fits([])) {
      if (measurements.length > 0) {
        measurements = measurements.slice(0, -1)
        lostHere += 1
        continue
      }
      const counts = tally(items.slice(-1))
      lostHere += counts.reports
      lostSpansHere += counts.spans
      items = items.slice(0, -1)
    }
    if (!fits([])) {
      lose(batch)
      return undefined
    }
    // The most spans that still fit, found by halving: each try writes the whole body once.
    let low = 0
    let high = batch.spans.length
    while (low < high) {
      const mid = Math.ceil((low + high) / 2)
      if (fits(batch.spans.slice(0, mid))) low = mid
      else high = mid - 1
    }
    droppedSpans += batch.spans.length - low
    return compose(batch.spans.slice(0, low))
  }

  function send(batch: Batch, closing: boolean, attempt: number, early = false): void {
    if (stopped) return
    let items = batch
    let body = bodyOf(items)
    let size = bytesOf(body)
    let keepalive = keepaliveBytes + size <= KEEPALIVE_BUDGET_BYTES
    if (!keepalive && closing) {
      // A closing page cannot send an ordinary request (the browser cancels it),
      // so the request shrinks to fit the keepalive budget instead.
      const fitted = fitClosing(batch)
      if (fitted === undefined) return
      items = fitted
      body = bodyOf(items)
      size = bytesOf(body)
      keepalive = true
    }
    if (keepalive) keepaliveBytes += size
    if (early) earlyRequests += 1
    // A deliver that throws or rejects is a request that did not arrive, never
    // an unhandled rejection in the app.
    void Promise.resolve()
      .then(() => deliver(options.url, body, { keepalive }))
      .catch((): Delivery => ({ taken: false, retryable: true }))
      .then((delivery) => {
        if (keepalive) keepaliveBytes -= size
        if (early) earlyRequests -= 1
        contained('delivery', () => settle(items, delivery, closing, attempt))
      })
  }

  function settle(batch: Batch, delivery: Delivery, closing: boolean, attempt: number): void {
    if (delivery.taken) {
      nextPause = FIRST_PAUSE_MS
      return
    }
    const wait = delivery.retryAfterMs ?? RETRY_DELAY_MS
    if (delivery.retryable === true && attempt === 0 && !closing && !stopped) {
      if (wait <= LONGEST_RETRY_WAIT_MS) {
        retrying.add(batch)
        setTimer(
          () =>
            contained('retry', () => {
              // A closing page may already have sent it.
              if (!retrying.delete(batch)) return
              // Sending paused meanwhile: the batch is counted, not sent into the pause.
              if (now() < pausedUntil) {
                lose(batch)
                return
              }
              send(batch, false, 1)
            }),
          wait,
        )
        return
      }
    }
    lose(batch)
    lost(delivery.retryAfterMs ?? 0)
  }

  function wait(): void {
    if (timerSet) return
    timerSet = true
    setTimer(tick, BATCH_DELAY_MS)
  }

  /**
   * Sends one batch, or every one when `all`, and waits again for what is left.
   * `early` says a full batch of spans asked for it, not the timer or a flush.
   */
  function sendWaiting(all: boolean, closing: boolean, early = false): void {
    if (stopped) return
    if (closing) {
      // Batches waiting for a retry would be lost with the page: they go now.
      for (const batch of [...retrying]) {
        retrying.delete(batch)
        send(batch, true, 1)
      }
    }
    if (now() < pausedUntil) {
      // An earlier loss count waiting in the queue stands for many reports, not one.
      lose({ items: queue, spans: spanQueue, measurements: measurementQueue })
      queue = []
      spanQueue = []
      measurementQueue = []
      return
    }
    if (dropped > 0) {
      const count = dropped
      dropped = 0
      queue.push(droppedItem(count))
    }
    if (droppedSpans > 0) {
      const count = droppedSpans
      droppedSpans = 0
      queue.push(droppedItem(count, DROPPED_SPANS))
    }
    const waiting = (): boolean =>
      queue.length > 0 || spanQueue.length > 0 || measurementQueue.length > 0
    if (!waiting()) return
    do {
      // A closing page shares one keepalive budget across its requests: while
      // more reports wait behind this batch, spans and measurements stay back,
      // so they cannot spend the room a later report needs.
      const reportsBehind = closing && queue.length > MAX_BATCH
      send(
        {
          items: queue.splice(0, MAX_BATCH),
          spans: reportsBehind ? [] : spanQueue.splice(0, MAX_SPAN_BATCH),
          measurements: reportsBehind ? [] : measurementQueue.splice(0, MAX_MEASUREMENT_BATCH),
        },
        closing,
        0,
        early,
      )
    } while (all && waiting())
    if (waiting()) wait()
  }

  /**
   * Whether the spans waiting go now rather than on the timer. Not while a
   * request the receiver did not take waits for its retry: it may have asked
   * to be left alone. Not while sending is paused either: what is waiting
   * would be counted as lost at once, a batch at a time.
   */
  function sendsEarly(): boolean {
    return (
      spanQueue.length >= MAX_SPAN_BATCH &&
      earlyRequests < MAX_EARLY_REQUESTS &&
      retrying.size === 0 &&
      now() >= pausedUntil
    )
  }

  function tick(): void {
    timerSet = false
    contained('batch timer', () => sendWaiting(false, false))
  }

  return {
    report(item, key, at = now()) {
      if (stopped) return
      const known = seen.get(key)
      if (known !== undefined && now() < known.until) {
        known.repeats += 1
        return
      }
      if (queue.length >= MAX_QUEUE) {
        dropped += 1
        return
      }
      queue.push(stamped(item, at, remember(key, at)))
      wait()
    },
    span(span) {
      if (stopped || options.resource === undefined) return
      if (spanQueue.length >= MAX_SPAN_QUEUE) {
        spanQueue.shift()
        droppedSpans += 1
      }
      spanQueue.push(span)
      if (sendsEarly()) contained('span batch', () => sendWaiting(false, false, true))
      else wait()
    },
    measurement(item, at = now()) {
      if (stopped) return
      if (measurementQueue.length >= MAX_MEASUREMENT_QUEUE) {
        dropped += 1
        return
      }
      measurementQueue.push({ ...item, timestamp: new Date(at).toISOString() })
      wait()
    },
    flush: (closing = true) => contained('flush', () => sendWaiting(true, closing)),
    stop() {
      stopped = true
      queue = []
      spanQueue = []
      measurementQueue = []
      retrying.clear()
    },
  }
}
