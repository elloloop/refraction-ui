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
 * How long a report waits for others to go with it. A burst of failures costs
 * the receiver a request every few seconds, not one each. A page has one
 * request on its way at a time: whatever else is ready waits for the
 * receiver's answer, so a page never holds more than one of the receiver's
 * places. When that answer comes and as much as a request carries still
 * waits, the next goes at once. Only a page being hidden or closed sends all
 * it has at once.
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
 * waiting go without waiting for the timer, as soon as no request is on its
 * way: a screen that makes a hundred calls as it opens would otherwise overrun
 * the queue between two ticks.
 */
export const MAX_SPAN_BATCH = 50
/** The most measurements waiting at once; past it one is dropped and counted as a report. */
export const MAX_MEASUREMENT_QUEUE = 50
/** The most measurements one request carries, beside its reports. */
export const MAX_MEASUREMENT_BATCH = 20
/**
 * How long one report is sent once: the same report again within it is counted,
 * not sent. When it ends the last copy goes, saying in `repeated` how many more
 * there were, and it starts again. A failure in a render loop or a poll costs
 * one line a minute, not one a frame, and the reports sent plus what they say
 * in `repeated` are exactly what happened.
 */
export const REPEAT_WINDOW_MS = 60_000
/** How many reports' repeats are counted at once; past it the oldest's last copy goes early. */
export const MAX_KEYS = 200
/**
 * The most different lines one group (a log's name at one level, or one type of
 * exception from one place) sends within REPEAT_WINDOW_MS. Lines past it are
 * counted together, and the last of them goes as soon as the group may send
 * again, saying in `repeated` how many more there were.
 */
export const MAX_LINES_PER_NAME = 10
/**
 * How long nothing is sent after a request the receiver did not take: doubled
 * with each one lost in a row, up to the most, and reset by one that gets
 * through. A receiver the page cannot reach (an ad blocker, a captive portal,
 * offline) costs it one request every few minutes at most. What is made
 * meanwhile waits in its queue, up to the queue's limit, and goes when the
 * pause ends; a page hidden or closed meanwhile sends nothing into the pause.
 */
export const FIRST_PAUSE_MS = 30_000
export const LONGEST_PAUSE_MS = 5 * 60_000
/**
 * The event that says how many reports never reached the receiver: too many
 * were waiting, the receiver did not take their request, or they did not fit
 * in what a closing page may send. The count goes with the next request the
 * collector makes.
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
/**
 * How long `deliverByFetch` waits for the receiver's answer before it gives the
 * request up as one that may be tried again. Nothing else is sent while a
 * request is on its way, so one that never ends would hold everything back.
 */
export const REQUEST_TIMEOUT_MS = 30_000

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
 * finish. It must settle: until it does, an open page sends nothing else and
 * the request's keepalive bytes are held.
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
   * REPEAT_WINDOW_MS or its `group` sent MAX_LINES_PER_NAME in that time: then
   * it is counted, and the last one counted goes later for them all. `at` is
   * when it was made (default: now). Without a `group` only its key limits it.
   */
  report(item: CollectorReport, key: string, at?: number, group?: string): void
  /**
   * Queues a finished call's span in its own queue of MAX_SPAN_QUEUE, the
   * oldest dropped and counted past it. The one that fills a batch
   * (MAX_SPAN_BATCH) sends it at once, unless a request is on its way or
   * waits for its retry, or sending is paused: then it goes as soon as that
   * is over. Nothing without `resource`.
   */
  span(span: CollectorSpan): void
  /** Queues a measurement made at `at` (default: now); never counted as a repeat. */
  measurement(item: CollectorMeasurementReport, at?: number): void
  /**
   * Sends everything waiting, counted copies too. `closing` (the default) says
   * the page is being hidden or closed: every request goes at once, within the
   * keepalive budget, and none is retried. Otherwise the page is open: the
   * batches go one after another, each when the one before is taken, and stop
   * at one that is not. Nothing is sent during a pause; what waits is kept.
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
 * A request the receiver has not answered within REQUEST_TIMEOUT_MS is aborted.
 */
export const deliverByFetch: Deliver = async (url, body, init) => {
  const controller = new AbortController()
  const giveUp = setTimeout(() => controller.abort(), REQUEST_TIMEOUT_MS)
  try {
    const response = await fetch(url, {
      method: 'POST',
      body,
      headers: { 'content-type': 'application/json' },
      keepalive: init.keepalive,
      credentials: 'omit',
      signal: controller.signal,
    })
    if (response.ok) return { taken: true }
    return {
      taken: false,
      retryable: RETRYABLE_STATUSES.has(response.status),
      retryAfterMs: retryAfterOf(response),
    }
  } catch {
    // No report: this is the collector's own delivery (offline, blocked,
    // refused by the browser or given up), and reporting it would loop; the
    // caller retries once or pauses, and says so once.
    return { taken: false, retryable: true }
  } finally {
    clearTimeout(giveUp)
  }
}

/** `text`'s size as sent: UTF-8 bytes, not string length. */
function bytesOf(text: string): number {
  return new TextEncoder().encode(text).byteLength
}

/** A report as it was made, and what may hold it back. */
interface Line {
  readonly item: CollectorReport
  readonly key: string
  readonly at: number
  readonly group: string | undefined
}

/** What is counted under one key, or for one group past its limit. */
interface Counted {
  /** Until when the report sent under this key holds its copies back. */
  readonly until: number
  readonly group: string | undefined
  /** Whether this counts the lines a group could not send, not the copies of one it did. */
  readonly over: boolean
  /** The last one counted, which goes for them all. */
  last?: Line
  count: number
}

/** An item waiting or sent, and how many reports and spans are lost with it. */
interface Queued {
  readonly item: CollectorItem
  readonly reports: number
  readonly spans: number
}

/** `item` stamped at `at`, carrying `repeated` when it stands for others too. */
function stamped(item: CollectorReport, at: number, repeats: number): CollectorItem {
  const timestamp = new Date(at).toISOString()
  const repeated: Record<string, string> = repeats > 0 ? { repeated: String(repeats) } : {}
  if ('context' in item) return { ...item, timestamp, context: { ...item.context, ...repeated } }
  return { ...item, timestamp, attributes: { ...item.attributes, ...repeated } }
}

/** What one request carries: reports, call spans and measurements, each in its own list. */
interface Batch {
  readonly items: Queued[]
  readonly spans: CollectorSpan[]
  readonly measurements: CollectorMeasurement[]
}

/** How many reports and spans `items` stand for. */
function tally(items: readonly Queued[]): { reports: number; spans: number } {
  let reports = 0
  let spans = 0
  for (const queued of items) {
    reports += queued.reports
    spans += queued.spans
  }
  return { reports, spans }
}

/** `queued` with its stack cut to CLOSING_FRAMES, when it is an exception with more. */
function trimmed(queued: Queued): Queued {
  const { item } = queued
  if (!('type' in item) || item.stacktrace === undefined) return queued
  if (item.stacktrace.frames.length <= CLOSING_FRAMES) return queued
  const frames = item.stacktrace.frames.slice(0, CLOSING_FRAMES)
  return { ...queued, item: { ...item, stacktrace: { frames } } }
}

/** A collector that batches, limits and sends reports to the receiver at `options.url`. */
export function createCollector(options: CollectorOptions): Collector {
  // Injection boundary: ambient fetch/time/timers/console default here; inject them for determinism.
  const deliver = options.deliver ?? deliverByFetch
  const now = options.now ?? (() => Date.now())
  const setTimer = options.setTimer ?? ((run, ms) => void setTimeout(run, ms))
  const warn = options.warn ?? ((message: string) => console.warn(message))
  /** What was sent lately or is counted, by key, the oldest first. */
  const counted = new Map<string, Counted>()
  /** The batch waiting for its one retry, and whether its wait is over; a closing page sends it at once. */
  let retry: { readonly batch: Batch; due: boolean } | undefined
  let queue: Queued[] = []
  let spanQueue: CollectorSpan[] = []
  let measurementQueue: CollectorMeasurement[] = []
  /** Reports and measurements that never reached the receiver, not yet said. */
  let dropped = 0
  /** Call spans that never reached the receiver, not yet said. */
  let droppedSpans = 0
  let timerSet = false
  let pauseTimerSet = false
  let pausedUntil = 0
  let nextPause = FIRST_PAUSE_MS
  let warned = false
  let keepaliveBytes = 0
  /** Requests the receiver has not answered yet. */
  let inFlight = 0
  /** Whether an app's own flush is still going out, a batch after another. */
  let draining = false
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

  /** Queues `line`, standing for `count` reports. */
  function enqueue(line: Line, count: number): void {
    queue.push({ item: stamped(line.item, line.at, count - 1), reports: count, spans: 0 })
  }

  /** Starts counting under `key`. A full table lets its oldest go: what that counted is sent, not lost. */
  function startCounting(key: string, group: string | undefined, over: boolean): Counted {
    if (counted.size >= MAX_KEYS) {
      const [oldest, entry] = counted.entries().next().value as [string, Counted]
      counted.delete(oldest)
      if (entry.last !== undefined) enqueue(entry.last, entry.count)
    }
    const entry: Counted = { until: now() + REPEAT_WINDOW_MS, group, over, count: 0 }
    counted.set(key, entry)
    return entry
  }

  function countIn(entry: Counted, line: Line, count: number): void {
    entry.last = line
    entry.count += count
    wait()
  }

  /** Whether `group` has sent all it may for now. */
  function atLimit(group: string | undefined): boolean {
    if (group === undefined) return false
    let sent = 0
    for (const entry of counted.values()) {
      if (!entry.over && entry.group === group && now() < entry.until) sent += 1
    }
    return sent >= MAX_LINES_PER_NAME
  }

  /**
   * Queues `line`, standing for `count` reports, or counts it: with its own
   * copies when one went lately, or, unless `always`, with its group's other
   * lines past the limit.
   */
  function place(line: Line, count: number, always = false): void {
    const same = counted.get(line.key)
    if (same !== undefined && (same.last !== undefined || now() < same.until)) {
      countIn(same, line, count)
      return
    }
    if (!always && atLimit(line.group)) {
      const key = `over|${line.group}`
      countIn(counted.get(key) ?? startCounting(key, line.group, true), line, count)
      return
    }
    if (queue.length >= MAX_QUEUE) {
      dropped += count
      return
    }
    // Taken out and put back at the end: the table's order is its age.
    counted.delete(line.key)
    startCounting(line.key, line.group, false)
    enqueue(line, count)
    wait()
  }

  /**
   * The next counted line that may go, or any when `everything`. A group's
   * lines past its limit come before its repeats, which would otherwise take
   * every place again.
   */
  function nextCounted(everything: boolean): { key: string; last: Line; count: number } | undefined {
    let repeat: { key: string; last: Line; count: number } | undefined
    for (const [key, { last, count, over, group, until }] of counted) {
      if (last === undefined) continue
      if (over && (everything || !atLimit(group))) return { key, last, count }
      if (!over && (everything || now() >= until)) repeat ??= { key, last, count }
    }
    return repeat
  }

  /** Queues counted lines while the next request has room beside new reports; the rest stay counted. */
  function releaseCounted(everything: boolean): void {
    while (queue.length < MAX_BATCH) {
      const next = nextCounted(everything)
      if (next === undefined) return
      counted.delete(next.key)
      place(next.last, next.count, everything)
    }
  }

  function isCounting(): boolean {
    for (const entry of counted.values()) if (entry.last !== undefined) return true
    return false
  }

  /** A request was not taken: pause (at least `atLeast`), doubling the next pause, and say so once. */
  function lost(atLeast = 0): void {
    pausedUntil = now() + Math.max(nextPause, atLeast)
    nextPause = Math.min(nextPause * 2, LONGEST_PAUSE_MS)
    if (warned) return
    warned = true
    warn(RECEIVER_UNREACHABLE)
  }

  function droppedItem(count: number, kind?: typeof DROPPED_SPANS): Queued {
    const attributes: Record<string, string> =
      kind === undefined ? { count: String(count) } : { count: String(count), kind }
    return {
      item: stamped({ name: DROPPED_EVENT, domain: options.domain, attributes }, now(), 0),
      reports: kind === undefined ? count : 0,
      spans: kind === undefined ? 0 : count,
    }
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
    const items = batch.items.map((queued) => queued.item)
    return JSON.stringify(collectorBody(options.meta(), items, calls, batch.measurements))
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
      const counts: Queued[] = [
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

  function send(batch: Batch, closing: boolean, attempt: number): void {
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
    inFlight += 1
    // A deliver that throws or rejects is a request that did not arrive, never
    // an unhandled rejection in the app.
    void Promise.resolve()
      .then(() => deliver(options.url, body, { keepalive }))
      .catch((): Delivery => ({ taken: false, retryable: true }))
      .then((delivery) => {
        if (keepalive) keepaliveBytes -= size
        inFlight -= 1
        contained('delivery', () => settle(items, delivery, closing, attempt))
      })
  }

  function settle(batch: Batch, delivery: Delivery, closing: boolean, attempt: number): void {
    if (delivery.taken) {
      nextPause = FIRST_PAUSE_MS
      next(false)
      return
    }
    const wait = delivery.retryAfterMs ?? RETRY_DELAY_MS
    if (delivery.retryable === true && attempt === 0 && !closing && !stopped && wait <= LONGEST_RETRY_WAIT_MS) {
      const held = { batch, due: false }
      retry = held
      setTimer(
        () =>
          contained('retry', () => {
            // A closing page may already have sent it.
            if (retry !== held) return
            held.due = true
            next(false)
          }),
        wait,
      )
      return
    }
    lose(batch)
    draining = false
    lost(delivery.retryAfterMs ?? 0)
    next(false)
  }

  function wait(): void {
    if (timerSet) return
    timerSet = true
    setTimer(tick, BATCH_DELAY_MS)
  }

  function waiting(): boolean {
    return queue.length > 0 || spanQueue.length > 0 || measurementQueue.length > 0
  }

  /** Puts the counts of what was lost in the queue, to go with the next request. */
  function queueLosses(): void {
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
  }

  /**
   * Sends an open page's next request, if one may go now. None goes while
   * another is on its way: when the receiver answers, this runs again. None
   * goes during a pause: what waits is kept, and this runs again when the pause
   * ends. A batch waiting for its retry goes before anything newer, once its
   * wait is over. Otherwise a batch of what waits goes when `due` (the timer
   * came due, or a pause ended), when an app's own flush is still going out,
   * or when a full batch waits.
   */
  function next(due: boolean): void {
    if (stopped || inFlight > 0) return
    const paused = pausedUntil - now()
    if (paused > 0) {
      if (pauseTimerSet || !(retry !== undefined || waiting() || isCounting())) return
      pauseTimerSet = true
      setTimer(() => {
        pauseTimerSet = false
        contained('pause timer', () => next(true))
      }, paused)
      return
    }
    if (retry !== undefined) {
      if (!retry.due) return
      const { batch } = retry
      retry = undefined
      send(batch, false, 1)
      return
    }
    if (due || draining || fullBatchWaits()) sendBatch(draining)
    else if (waiting() || isCounting()) wait()
  }

  /**
   * Whether as much as one request carries waits, of any kind. With one
   * request at a time a slow receiver lets the queues fill, and a pause leaves
   * them full: what waits then goes a request after another, not one each
   * timer, so less comes in past a full queue meanwhile.
   */
  function fullBatchWaits(): boolean {
    return (
      queue.length >= MAX_BATCH ||
      spanQueue.length >= MAX_SPAN_BATCH ||
      measurementQueue.length >= MAX_MEASUREMENT_BATCH
    )
  }

  /** Sends one batch of what waits, counted copies too when `all`, and waits again for what is left. */
  function sendBatch(all: boolean): void {
    queueLosses()
    releaseCounted(all)
    if (waiting()) {
      send(
        {
          items: queue.splice(0, MAX_BATCH),
          spans: spanQueue.splice(0, MAX_SPAN_BATCH),
          measurements: measurementQueue.splice(0, MAX_MEASUREMENT_BATCH),
        },
        false,
        0,
      )
    } else {
      draining = false
    }
    if (waiting() || isCounting()) wait()
  }

  /**
   * A page being hidden or closed sends all it has at once, beside any request
   * on its way: it may get no other chance. Not during a pause: the receiver
   * just took nothing, so what waits is kept for when the pause ends, which a
   * page that was only hidden lives to see.
   */
  function sendClosing(): void {
    if (stopped) return
    if (now() < pausedUntil) {
      next(false)
      return
    }
    draining = false
    // A batch waiting for its retry would be lost with the page: it goes now.
    if (retry !== undefined) {
      const { batch } = retry
      retry = undefined
      send(batch, true, 1)
    }
    queueLosses()
    do {
      releaseCounted(true)
      if (!waiting()) break
      // A closing page shares one keepalive budget across its requests: while
      // more reports wait behind this batch, spans and measurements stay back,
      // so they cannot spend the room a later report needs.
      const reportsBehind = queue.length > MAX_BATCH || isCounting()
      send(
        {
          items: queue.splice(0, MAX_BATCH),
          spans: reportsBehind ? [] : spanQueue.splice(0, MAX_SPAN_BATCH),
          measurements: reportsBehind ? [] : measurementQueue.splice(0, MAX_MEASUREMENT_BATCH),
        },
        true,
        0,
      )
    } while (waiting() || isCounting())
  }

  /** An app's own flush: everything waiting goes, a batch after another. */
  function sendAll(): void {
    draining = true
    next(true)
  }

  function tick(): void {
    timerSet = false
    contained('batch timer', () => next(true))
  }

  return {
    report(item, key, at = now(), group) {
      if (!stopped) place({ item, key, at, group }, 1)
    },
    span(span) {
      if (stopped || options.resource === undefined) return
      if (spanQueue.length >= MAX_SPAN_QUEUE) {
        spanQueue.shift()
        droppedSpans += 1
      }
      spanQueue.push(span)
      if (spanQueue.length >= MAX_SPAN_BATCH) contained('span batch', () => next(false))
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
    flush: (closing = true) => contained('flush', closing ? sendClosing : sendAll),
    stop() {
      stopped = true
      queue = []
      spanQueue = []
      measurementQueue = []
      counted.clear()
      retry = undefined
      draining = false
    },
  }
}
