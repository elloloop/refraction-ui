import { describe, it, expect, vi } from 'vitest'
import {
  BATCH_DELAY_MS,
  DROPPED_EVENT,
  DROPPED_SPANS,
  FIRST_PAUSE_MS,
  KEEPALIVE_BUDGET_BYTES,
  LONGEST_PAUSE_MS,
  MAX_BATCH,
  MAX_EARLY_REQUESTS,
  MAX_MEASUREMENT_BATCH,
  MAX_SPAN_BATCH,
  MAX_SPAN_QUEUE,
  createCollector,
  type CollectorOptions,
  type Delivery,
} from '../src/collector.js'
import {
  COLLECTOR_SDK,
  otlpAttribute,
  type CollectorBody,
  type CollectorMeta,
  type CollectorSpan,
} from '../src/collector-wire.js'

const NOON = Date.UTC(2026, 11, 4, 12, 0, 0)
const META: CollectorMeta = {
  app: { name: 'notes', version: '1', environment: 'prod' },
  sdk: COLLECTOR_SDK,
}

interface Sent {
  readonly body: CollectorBody
  readonly bytes: number
  readonly keepalive: boolean
}

/** A request that never comes back, as on a network that has stalled. */
const never = (): Promise<Delivery> => new Promise(() => undefined)

/** A collector of call spans whose clock, timers and receiver the test drives. */
function harness(
  answer: (sent: Sent) => Delivery | Promise<Delivery> = () => ({ taken: true }),
  extra: Partial<CollectorOptions> = {},
) {
  let clock = NOON
  const timers: { run: () => void; ms: number }[] = []
  const sent: Sent[] = []
  const warn = vi.fn()
  const collector = createCollector({
    url: 'https://telemetry.example.test/collect',
    domain: 'notes',
    meta: () => META,
    resource: [otlpAttribute('service.name', 'notes-web')],
    deliver: async (_url, body, init) => {
      const entry = {
        body: JSON.parse(body) as CollectorBody,
        bytes: new TextEncoder().encode(body).byteLength,
        keepalive: init.keepalive,
      }
      sent.push(entry)
      return answer(entry)
    },
    now: () => clock,
    setTimer: (run, ms) => void timers.push({ run, ms }),
    warn,
    ...extra,
  })
  const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 0))
  return {
    collector,
    sent,
    timers,
    warn,
    settle,
    advance: (ms: number) => {
      clock += ms
    },
    /** Runs every waiting timer, as their time passing would, and lets deliveries settle. */
    tick: async () => {
      for (const { run } of timers.splice(0)) run()
      await settle()
    },
  }
}

const span = (n: number, attributes: CollectorSpan['attributes'] = []): CollectorSpan => ({
  traceId: '4bf92f3577b34da6a3ce929d0e0e4736',
  // Never all zeros, which is no span id.
  spanId: (n + 1).toString(16).padStart(16, '0'),
  name: '/notes.v1.NoteService/GetNote',
  kind: 3,
  startTimeUnixNano: '1',
  endTimeUnixNano: '2',
  status: { code: 1 },
  attributes,
})

/** Makes `count` spans at once, numbered from `from`, as a screen making that many calls does. */
function burst(collector: ReturnType<typeof createCollector>, count: number, from = 0): void {
  for (let n = from; n < from + count; n += 1) collector.span(span(n))
}

const spansOf = (sent: Sent): readonly CollectorSpan[] =>
  sent.body.traces?.resourceSpans[0]?.scopeSpans[0]?.spans ?? []

const spanCounts = (sent: readonly Sent[]): number[] => sent.map((entry) => spansOf(entry).length)

const spanTotal = (sent: readonly Sent[]): number =>
  spanCounts(sent).reduce((total, count) => total + count, 0)

/** Every loss the requests said, as its attributes. */
const losses = (sent: readonly Sent[]) =>
  sent
    .flatMap((entry) => entry.body.events ?? [])
    .filter((event) => event.name === DROPPED_EVENT)
    .map((event) => event.attributes)

const saveFailed = (n: number) =>
  [{ message: `save_failed_${n}`, level: 'error', context: {} }, `save_failed_${n}`] as const

describe('a burst of call spans', () => {
  it('goes a full batch at a time, without waiting for the timer, and loses none', async () => {
    const h = harness()
    burst(h.collector, 3 * MAX_SPAN_BATCH)
    await h.settle()
    expect(spanCounts(h.sent)).toEqual([MAX_SPAN_BATCH, MAX_SPAN_BATCH, MAX_SPAN_BATCH])
    expect(h.sent.flatMap((entry) => spansOf(entry).map((sent) => sent.spanId))).toEqual(
      Array.from({ length: 3 * MAX_SPAN_BATCH }, (_, n) => span(n).spanId),
    )
    await h.tick()
    expect(h.sent).toHaveLength(3)
    expect(losses(h.sent)).toEqual([])
  })

  it('short of a full batch waits for the timer, then goes in one request', async () => {
    const h = harness()
    burst(h.collector, MAX_SPAN_BATCH - 1)
    await h.settle()
    expect(h.sent).toEqual([])
    expect(h.timers.map((timer) => timer.ms)).toEqual([BATCH_DELAY_MS])
    await h.tick()
    expect(spanCounts(h.sent)).toEqual([MAX_SPAN_BATCH - 1])
  })

  it('leaves what is past its last full batch to the timer', async () => {
    const h = harness()
    burst(h.collector, MAX_SPAN_BATCH + 7)
    await h.settle()
    expect(spanCounts(h.sent)).toEqual([MAX_SPAN_BATCH])
    await h.tick()
    expect(spanCounts(h.sent)).toEqual([MAX_SPAN_BATCH, 7])
  })

  it('takes the waiting reports and measurements with it, in order and no more than a request carries', async () => {
    const h = harness()
    for (let n = 0; n < MAX_BATCH + 5; n += 1) h.collector.report(...saveFailed(n))
    for (let n = 0; n < MAX_MEASUREMENT_BATCH + 5; n += 1) {
      h.collector.measurement({ type: 'screen_open', values: { duration_ms: n }, context: {} })
    }
    burst(h.collector, MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent).toHaveLength(1)
    expect(h.sent[0]?.body.logs?.map((log) => log.message)).toEqual(
      Array.from({ length: MAX_BATCH }, (_, n) => `save_failed_${n}`),
    )
    expect(h.sent[0]?.body.measurements?.map((item) => item.values.duration_ms)).toEqual(
      Array.from({ length: MAX_MEASUREMENT_BATCH }, (_, n) => n),
    )
    await h.tick()
    expect(h.sent[1]?.body.logs).toHaveLength(5)
    expect(h.sent[1]?.body.measurements).toHaveLength(5)
  })

  it('makes no request while sending is paused, and says once how many spans that lost', async () => {
    let taking = false
    const h = harness(() => (taking ? { taken: true } : { taken: false, retryable: true }))
    h.collector.report(...saveFailed(0))
    await h.tick()
    await h.tick()
    // The request and its one retry failed: sending is paused.
    expect(h.sent).toHaveLength(2)
    burst(h.collector, MAX_SPAN_BATCH + 10)
    await h.settle()
    await h.tick()
    expect(h.sent).toHaveLength(2)
    taking = true
    h.advance(FIRST_PAUSE_MS)
    h.collector.report(...saveFailed(1))
    await h.tick()
    h.collector.report(...saveFailed(2))
    await h.tick()
    expect(h.sent).toHaveLength(4)
    expect(losses(h.sent)).toEqual([
      { count: '1' },
      { count: String(MAX_SPAN_BATCH + 10), kind: DROPPED_SPANS },
    ])
  })

  it('makes no early request while a failed one waits for its retry, and does again once that got through', async () => {
    let busy = true
    const h = harness(() => (busy ? { taken: false, retryable: true, retryAfterMs: 10_000 } : { taken: true }))
    burst(h.collector, MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent).toHaveLength(1)
    // The receiver asked to be left alone: a second burst waits, held to the queue's room.
    burst(h.collector, 3 * MAX_SPAN_BATCH, MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent).toHaveLength(1)
    busy = false
    await h.tick()
    burst(h.collector, 2 * MAX_SPAN_BATCH, 4 * MAX_SPAN_BATCH)
    await h.settle()
    expect(losses(h.sent)).toEqual([{ count: String(MAX_SPAN_BATCH), kind: DROPPED_SPANS }])
    // Everything else arrived: the first batch by its retry.
    const arrived = new Set(h.sent.slice(1).flatMap((entry) => spansOf(entry).map((sent) => sent.spanId)))
    expect(arrived.size).toBe(5 * MAX_SPAN_BATCH)
  })

  it('is not sent as a closing page’s: nothing is cut to fit the keepalive budget', async () => {
    const h = harness()
    const long = [otlpAttribute('request_id', 'x'.repeat(KEEPALIVE_BUDGET_BYTES / MAX_SPAN_BATCH))]
    for (let n = 0; n < MAX_SPAN_BATCH; n += 1) h.collector.span(span(n, long))
    await h.settle()
    expect(spanCounts(h.sent)).toEqual([MAX_SPAN_BATCH])
    expect(h.sent[0]?.bytes).toBeGreaterThan(KEEPALIVE_BUDGET_BYTES)
    expect(h.sent[0]?.keepalive).toBe(false)
    burst(h.collector, MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent[1]?.bytes).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    expect(h.sent[1]?.keepalive).toBe(true)
    expect(losses(h.sent)).toEqual([])
  })

  it('opens no more early requests than its cap on a stalled network, and counts every span not sent', async () => {
    const h = harness(never)
    const made = 1_000
    burst(h.collector, made)
    await h.settle()
    expect(spanCounts(h.sent)).toEqual(Array.from({ length: MAX_EARLY_REQUESTS }, () => MAX_SPAN_BATCH))
    // The timer goes on as before: one request each time, the first with the count.
    await h.tick()
    await h.tick()
    await h.tick()
    expect(h.sent).toHaveLength(MAX_EARLY_REQUESTS + MAX_SPAN_QUEUE / MAX_SPAN_BATCH)
    const lost = losses(h.sent)
    expect(lost).toEqual([{ count: String(made - spanTotal(h.sent)), kind: DROPPED_SPANS }])
    expect(spanTotal(h.sent)).toBe((MAX_EARLY_REQUESTS * MAX_SPAN_BATCH) + MAX_SPAN_QUEUE)
  })

  it('may send early again once an early request is taken', async () => {
    const finish: (() => void)[] = []
    const h = harness(
      () => new Promise<Delivery>((resolve) => finish.push(() => resolve({ taken: true }))),
    )
    burst(h.collector, (MAX_EARLY_REQUESTS + 1) * MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent).toHaveLength(MAX_EARLY_REQUESTS)
    finish[0]?.()
    await h.settle()
    h.collector.span(span(9_999))
    await h.settle()
    expect(h.sent).toHaveLength(MAX_EARLY_REQUESTS + 1)
    expect(spanCounts(h.sent).at(-1)).toBe(MAX_SPAN_BATCH)
  })

  it('may send as many early again once the ones that broke off are given up and the pause is over', async () => {
    let broken = true
    const h = harness(() => (broken ? Promise.reject(new Error('socket closed')) : never()))
    burst(h.collector, MAX_EARLY_REQUESTS * MAX_SPAN_BATCH)
    await h.settle()
    await h.tick()
    // Each request and its one retry broke off.
    expect(h.sent).toHaveLength(2 * MAX_EARLY_REQUESTS)
    broken = false
    h.advance(LONGEST_PAUSE_MS)
    burst(h.collector, (MAX_EARLY_REQUESTS + 1) * MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent).toHaveLength(3 * MAX_EARLY_REQUESTS)
  })

  it('makes no request after stop', async () => {
    const h = harness()
    burst(h.collector, MAX_SPAN_BATCH + 10)
    await h.settle()
    h.collector.stop()
    burst(h.collector, 2 * MAX_SPAN_BATCH)
    await h.tick()
    expect(h.sent).toHaveLength(1)
  })

  it('is not kept or sent without a resource', async () => {
    const h = harness(undefined, { resource: undefined })
    burst(h.collector, 3 * MAX_SPAN_BATCH)
    await h.tick()
    expect(h.sent).toEqual([])
    expect(h.timers).toEqual([])
  })

  it('never throws into the app when a request cannot be written, and sends early again when it can', async () => {
    let broken = true
    const h = harness(never, {
      meta: () => {
        if (broken) throw new Error('no location')
        return META
      },
    })
    expect(() => burst(h.collector, (MAX_EARLY_REQUESTS + 1) * MAX_SPAN_BATCH)).not.toThrow()
    expect(h.warn).toHaveBeenCalledWith(expect.stringContaining('no location'))
    broken = false
    burst(h.collector, MAX_EARLY_REQUESTS * MAX_SPAN_BATCH)
    await h.settle()
    expect(h.sent).toHaveLength(MAX_EARLY_REQUESTS)
  })
})
