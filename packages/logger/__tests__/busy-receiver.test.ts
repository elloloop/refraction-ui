import { describe, it, expect, vi } from 'vitest'
import {
  BATCH_DELAY_MS,
  DROPPED_EVENT,
  DROPPED_SPANS,
  FIRST_PAUSE_MS,
  LONGEST_PAUSE_MS,
  MAX_BATCH,
  MAX_MEASUREMENT_BATCH,
  MAX_MEASUREMENT_QUEUE,
  MAX_QUEUE,
  MAX_SPAN_BATCH,
  MAX_SPAN_QUEUE,
  createCollector,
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
  /** Whether the receiver took it; unset while it has not answered. */
  taken?: boolean
}

/** The receiver was busy: the request may be taken if sent again. */
const BUSY: Delivery = { taken: false, retryable: true }
/** The receiver refused it for good. */
const REFUSED: Delivery = { taken: false }
const TAKEN: Delivery = { taken: true }

/** A collector whose clock, timers and receiver the test drives. */
function harness(answer: (sent: Sent) => Delivery | Promise<Delivery> = () => TAKEN) {
  let clock = NOON
  let open = 0
  let most = 0
  const timers: { run: () => void; ms: number }[] = []
  const sent: Sent[] = []
  const warn = vi.fn()
  const collector = createCollector({
    url: 'https://telemetry.example.test/collect',
    domain: 'notes',
    meta: () => META,
    resource: [otlpAttribute('service.name', 'notes-web')],
    deliver: async (_url, body) => {
      const entry: Sent = { body: JSON.parse(body) as CollectorBody }
      sent.push(entry)
      open += 1
      most = Math.max(most, open)
      const delivery = await answer(entry)
      open -= 1
      entry.taken = delivery.taken
      return delivery
    },
    now: () => clock,
    setTimer: (run, ms) => void timers.push({ run, ms }),
    warn,
  })
  const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 0))
  return {
    collector,
    sent,
    timers,
    settle,
    /** The most requests that were waiting for the receiver's answer at once. */
    most: () => most,
    advance: (ms: number) => {
      clock += ms
    },
    /** Runs every waiting timer, as their time passing would, and lets deliveries settle. */
    tick: async () => {
      for (const { run } of timers.splice(0)) run()
      await settle()
    },
    /** Runs only the timers set for `ms`, leaving the others waiting. */
    run: async (ms: number) => {
      const due = timers.filter((timer) => timer.ms === ms)
      for (const timer of due) timers.splice(timers.indexOf(timer), 1)
      for (const { run } of due) run()
      await settle()
    },
  }
}

/** A receiver that answers only when the test says so, the oldest request first. */
function slow() {
  const waiting: ((delivery: Delivery) => void)[] = []
  return {
    answer: (): Promise<Delivery> => new Promise((resolve) => waiting.push(resolve)),
    reply: (delivery: Delivery = TAKEN): void => waiting.shift()?.(delivery),
  }
}

const span = (n: number): CollectorSpan => ({
  traceId: '4bf92f3577b34da6a3ce929d0e0e4736',
  // Never all zeros, which is no span id.
  spanId: (n + 1).toString(16).padStart(16, '0'),
  name: '/notes.v1.NoteService/GetNote',
  kind: 3,
  startTimeUnixNano: '1',
  endTimeUnixNano: '2',
  status: { code: 1 },
  attributes: [],
})

type Notes = ReturnType<typeof createCollector>

/** Makes `count` spans at once, numbered from `from`, as a screen making that many calls does. */
function burst(collector: Notes, count: number, from = 0): void {
  for (let n = from; n < from + count; n += 1) collector.span(span(n))
}

/** Makes `count` different reports at once, numbered from `from`. */
function reports(collector: Notes, count: number, from = 0): void {
  for (let n = from; n < from + count; n += 1) {
    collector.report({ message: `save_failed_${n}`, level: 'error', context: {} }, `save_failed_${n}`)
  }
}

/** Makes `count` measurements at once, numbered from `from` in their duration. */
function timings(collector: Notes, count: number, from = 0): void {
  for (let n = from; n < from + count; n += 1) {
    collector.measurement({ type: 'screen_open', values: { duration_ms: n }, context: {} })
  }
}

const spanIds = (sent: readonly Sent[]): string[] =>
  sent.flatMap((entry) => entry.body.traces?.resourceSpans[0]?.scopeSpans[0]?.spans ?? []).map((item) => item.spanId)

const messages = (sent: readonly Sent[]): string[] =>
  sent.flatMap((entry) => entry.body.logs ?? []).map((log) => log.message)

const durations = (sent: readonly Sent[]): number[] =>
  sent.flatMap((entry) => entry.body.measurements ?? []).map((item) => item.values.duration_ms ?? -1)

/** Every loss the requests said, as its attributes. */
const losses = (sent: readonly Sent[]) =>
  sent
    .flatMap((entry) => entry.body.events ?? [])
    .filter((event) => event.name === DROPPED_EVENT)
    .map((event) => event.attributes)

const numbered = (count: number, from = 0): number[] => Array.from({ length: count }, (_, n) => from + n)

describe('one request at a time', () => {
  it('sends a burst of spans to a slow receiver one request at a time, and loses none it has room for', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    const made = MAX_SPAN_BATCH + MAX_SPAN_QUEUE
    burst(h.collector, made)
    await h.tick()
    await h.tick()
    // The first full batch is on its way; the timer starts no second request beside it.
    expect(h.sent).toHaveLength(1)
    receiver.reply()
    await h.settle()
    expect(h.sent).toHaveLength(2)
    await h.tick()
    expect(h.sent).toHaveLength(2)
    receiver.reply()
    await h.settle()
    expect(h.sent).toHaveLength(3)
    receiver.reply()
    await h.tick()
    expect(h.sent).toHaveLength(3)
    expect(h.most()).toBe(1)
    expect(spanIds(h.sent)).toEqual(numbered(made).map((n) => span(n).spanId))
    expect(losses(h.sent)).toEqual([])
  })

  it('drops the oldest waiting spans of a burst past its room, and says how many', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    const past = 30
    burst(h.collector, MAX_SPAN_BATCH + MAX_SPAN_QUEUE + past)
    for (let request = 0; request < 3; request += 1) {
      await h.settle()
      receiver.reply()
    }
    await h.tick()
    expect(h.most()).toBe(1)
    expect(spanIds(h.sent)).toEqual(
      [...numbered(MAX_SPAN_BATCH), ...numbered(MAX_SPAN_QUEUE, MAX_SPAN_BATCH + past)].map((n) => span(n).spanId),
    )
    expect(losses(h.sent)).toEqual([{ count: String(past), kind: DROPPED_SPANS }])
  })

  it('holds a timed send back while a request is on its way', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    reports(h.collector, 1)
    await h.tick()
    expect(h.sent).toHaveLength(1)
    reports(h.collector, 1, 1)
    await h.tick()
    await h.tick()
    expect(h.sent).toHaveLength(1)
    receiver.reply()
    await h.settle()
    // Not a full batch of spans: it goes with the next wait, not at once.
    expect(h.sent).toHaveLength(1)
    await h.tick()
    expect(messages(h.sent)).toEqual(['save_failed_0', 'save_failed_1'])
    expect(h.most()).toBe(1)
  })

  it('sends a backlog of reports or measurements a request after another, and the rest on the timer', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    reports(h.collector, 2 * MAX_BATCH + 5)
    timings(h.collector, MAX_MEASUREMENT_BATCH + 5)
    await h.tick()
    expect(h.sent).toHaveLength(1)
    receiver.reply()
    await h.settle()
    // A full batch of reports still waits: it goes as soon as the first request is taken.
    expect(h.sent.map((entry) => entry.body.logs?.length)).toEqual([MAX_BATCH, MAX_BATCH])
    expect(h.sent.map((entry) => entry.body.measurements?.length)).toEqual([MAX_MEASUREMENT_BATCH, 5])
    receiver.reply()
    await h.settle()
    // Less than a batch is left: it waits for the timer.
    expect(h.sent).toHaveLength(2)
    await h.tick()
    expect(h.sent.map((entry) => entry.body.logs?.length)).toEqual([MAX_BATCH, MAX_BATCH, 5])
    receiver.reply()
    await h.settle()
    timings(h.collector, 2 * MAX_MEASUREMENT_BATCH + 5, 100)
    await h.settle()
    // From rest, reports and measurements wait for the timer however many there are.
    expect(h.sent).toHaveLength(3)
    await h.tick()
    receiver.reply()
    await h.settle()
    // The same for measurements alone: a full batch still waits, so it goes at once.
    expect(h.sent.slice(3).map((entry) => entry.body.measurements?.length)).toEqual([
      MAX_MEASUREMENT_BATCH,
      MAX_MEASUREMENT_BATCH,
    ])
    receiver.reply()
    await h.settle()
    expect(h.sent).toHaveLength(5)
    expect(h.most()).toBe(1)
  })

  it('sends nothing else while a refused batch waits for its retry', async () => {
    const answers: Delivery[] = [{ ...BUSY, retryAfterMs: 10_000 }]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 1)
    await h.tick()
    reports(h.collector, 1, 1)
    burst(h.collector, MAX_SPAN_BATCH)
    await h.run(BATCH_DELAY_MS)
    expect(h.sent).toHaveLength(1)
    await h.run(10_000)
    // The retry carries what was refused, and nothing made since.
    expect(messages(h.sent.slice(1, 2))).toEqual(['save_failed_0'])
    expect(spanIds(h.sent.slice(0, 2))).toEqual([])
    // It was taken, and a full batch of spans waits: that goes at once.
    expect(h.sent).toHaveLength(3)
    expect(messages(h.sent.slice(2))).toEqual(['save_failed_1'])
    expect(spanIds(h.sent.slice(2))).toHaveLength(MAX_SPAN_BATCH)
    expect(h.most()).toBe(1)
    expect(losses(h.sent)).toEqual([])
  })

  it('sends an app’s own flush one batch after another', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    reports(h.collector, 2 * MAX_BATCH + 5)
    h.collector.flush(false)
    await h.settle()
    expect(h.sent.map((entry) => entry.body.logs?.length)).toEqual([MAX_BATCH])
    receiver.reply()
    await h.settle()
    expect(h.sent.map((entry) => entry.body.logs?.length)).toEqual([MAX_BATCH, MAX_BATCH])
    receiver.reply()
    await h.settle()
    receiver.reply()
    await h.settle()
    expect(h.sent.map((entry) => entry.body.logs?.length)).toEqual([MAX_BATCH, MAX_BATCH, 5])
    expect(h.most()).toBe(1)
  })

  it('stops an app’s own flush at a request that is not taken: the rest waits out the pause', async () => {
    const answers: Delivery[] = [REFUSED]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 2 * MAX_BATCH + 5)
    h.collector.flush(false)
    await h.settle()
    expect(h.sent).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS)
    await h.tick()
    // One batch when the pause ends, as the timer sends, not all that waits.
    expect(h.sent).toHaveLength(2)
    await h.tick()
    expect(messages(h.sent.slice(1))).toEqual(numbered(MAX_BATCH + 5, MAX_BATCH).map((n) => `save_failed_${n}`))
    expect(losses(h.sent)).toEqual([{ count: String(MAX_BATCH) }])
  })

  it('waits for a closing page’s requests before sending again, when the page comes back', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    reports(h.collector, 2 * MAX_BATCH + 1)
    h.collector.flush()
    await h.settle()
    // A closing page sends all it has at once: it may not get another chance.
    expect(h.sent).toHaveLength(3)
    reports(h.collector, 1, 100)
    await h.tick()
    receiver.reply()
    receiver.reply()
    await h.tick()
    expect(h.sent).toHaveLength(3)
    receiver.reply()
    await h.settle()
    await h.tick()
    expect(messages(h.sent.slice(3))).toEqual(['save_failed_100'])
  })
})

describe('a pause keeps what waits', () => {
  it('loses only the batch a busy receiver refused twice, and sends what was made meanwhile after the pause', async () => {
    const answers: Delivery[] = [BUSY, BUSY]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 1)
    await h.tick()
    reports(h.collector, 1, 1)
    burst(h.collector, 10)
    timings(h.collector, 1)
    await h.tick()
    // The request and its one retry were refused: sending is paused.
    expect(h.sent).toHaveLength(2)
    expect(messages(h.sent)).toEqual(['save_failed_0', 'save_failed_0'])
    reports(h.collector, 1, 2)
    await h.tick()
    await h.tick()
    expect(h.sent).toHaveLength(2)
    h.advance(FIRST_PAUSE_MS)
    await h.tick()
    expect(h.sent).toHaveLength(3)
    expect(messages(h.sent.slice(2))).toEqual(['save_failed_1', 'save_failed_2'])
    expect(spanIds(h.sent.slice(2))).toEqual(numbered(10).map((n) => span(n).spanId))
    expect(durations(h.sent.slice(2))).toEqual([0])
    expect(losses(h.sent)).toEqual([{ count: '1' }])
  })

  it('fills each queue to its limit and counts only what came in past it', async () => {
    const answers: Delivery[] = [REFUSED]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 1, 1_000)
    await h.tick()
    reports(h.collector, MAX_QUEUE + 3)
    burst(h.collector, MAX_SPAN_QUEUE + 7)
    timings(h.collector, MAX_MEASUREMENT_QUEUE + 2)
    await h.tick()
    await h.tick()
    expect(h.sent).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS)
    await h.tick()
    await h.tick()
    await h.tick()
    const after = h.sent.slice(1)
    // A full queue of reports or measurements turns the newest away; of spans, the oldest.
    expect(messages(after)).toEqual(numbered(MAX_QUEUE).map((n) => `save_failed_${n}`))
    expect(spanIds(after)).toEqual(numbered(MAX_SPAN_QUEUE, 7).map((n) => span(n).spanId))
    expect(durations(after)).toEqual(numbered(MAX_MEASUREMENT_QUEUE))
    // The refused report, three reports and two measurements; and seven spans.
    expect(losses(h.sent)).toEqual([{ count: '6' }, { count: '7', kind: DROPPED_SPANS }])
    expect(after.every((entry) => (entry.body.measurements?.length ?? 0) <= MAX_MEASUREMENT_BATCH)).toBe(true)
    expect(h.most()).toBe(1)
  })

  it('sends nothing and counts nothing when the page is hidden or closed during a pause', async () => {
    const answers: Delivery[] = [REFUSED]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 1)
    await h.tick()
    reports(h.collector, 1, 1)
    burst(h.collector, 10)
    h.collector.flush()
    await h.settle()
    // A page that closes here sends no more; one that was only hidden goes on below.
    expect(h.sent).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS)
    await h.tick()
    expect(messages(h.sent.slice(1))).toEqual(['save_failed_1'])
    expect(spanIds(h.sent.slice(1))).toHaveLength(10)
    expect(losses(h.sent)).toEqual([{ count: '1' }])
  })

  it('keeps what an app’s own flush asked for during a pause, and sends it when the pause ends', async () => {
    const answers: Delivery[] = [REFUSED]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 1)
    await h.tick()
    reports(h.collector, MAX_BATCH + 1, 1)
    h.collector.flush(false)
    await h.settle()
    expect(h.sent).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS)
    await h.tick()
    expect(messages(h.sent.slice(1))).toEqual(numbered(MAX_BATCH + 1, 1).map((n) => `save_failed_${n}`))
    expect(losses(h.sent)).toEqual([{ count: '1' }])
  })

  it('wakes once for the end of the pause, not every few seconds', async () => {
    const answers: Delivery[] = [REFUSED]
    const h = harness(() => answers.shift() ?? TAKEN)
    reports(h.collector, 1)
    await h.tick()
    expect(h.timers).toEqual([])
    reports(h.collector, 1, 1)
    await h.tick()
    expect(h.timers.map((timer) => timer.ms)).toEqual([FIRST_PAUSE_MS])
    h.advance(10_000)
    reports(h.collector, 1, 2)
    await h.tick()
    // A report made meanwhile sets its usual wait, which finds the pause still on.
    expect(h.timers.map((timer) => timer.ms)).toEqual([FIRST_PAUSE_MS - 10_000])
    expect(h.sent).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS - 10_000)
    await h.tick()
    expect(messages(h.sent.slice(1))).toEqual(['save_failed_1', 'save_failed_2'])
  })

  it('keeps a retry that comes due during a pause, and sends it first when the pause ends', async () => {
    const receiver = slow()
    const h = harness(receiver.answer)
    reports(h.collector, 1)
    await h.tick()
    // The page is hidden with the first request on its way: the closing request goes beside it.
    reports(h.collector, 1, 1)
    h.collector.flush()
    await h.settle()
    expect(h.sent).toHaveLength(2)
    // The first is refused as busy and waits for its retry; the closing one is refused for good, which pauses sending.
    receiver.reply(BUSY)
    await h.settle()
    receiver.reply(REFUSED)
    await h.settle()
    expect(h.sent[0]?.taken).toBe(false)
    expect(h.sent[1]?.taken).toBe(false)
    reports(h.collector, 1, 2)
    await h.tick()
    await h.tick()
    expect(h.sent).toHaveLength(2)
    h.advance(FIRST_PAUSE_MS)
    await h.tick()
    expect(messages(h.sent.slice(2))).toEqual(['save_failed_0'])
    receiver.reply()
    await h.settle()
    await h.tick()
    receiver.reply()
    await h.settle()
    expect(messages(h.sent.slice(3))).toEqual(['save_failed_2'])
    expect(losses(h.sent)).toEqual([{ count: '1' }])
    expect(h.most()).toBe(2)
  })
})

describe('what was made is delivered or counted', () => {
  it('adds up, whatever the receiver answers and whenever the page is hidden or flushed', async () => {
    // A fixed sequence, so a failure can be run again.
    let seed = 20_261_204
    const random = (): number => {
      seed = (seed * 48_271) % 2_147_483_647
      return seed / 2_147_483_647
    }
    const upTo = (most: number): number => Math.floor(random() * (most + 1))
    let healthy = false
    const h = harness(() => {
      if (healthy) return TAKEN
      const roll = random()
      if (roll < 0.35) return BUSY
      if (roll < 0.45) return REFUSED
      return TAKEN
    })
    const made = { reports: 0, spans: 0, measurements: 0 }
    for (let round = 0; round < 300; round += 1) {
      const some = { reports: upTo(30), spans: upTo(130), measurements: upTo(30) }
      reports(h.collector, some.reports, made.reports)
      burst(h.collector, some.spans, made.spans)
      timings(h.collector, some.measurements, made.measurements)
      made.reports += some.reports
      made.spans += some.spans
      made.measurements += some.measurements
      const roll = random()
      if (roll < 0.1) h.collector.flush(false)
      else if (roll < 0.2) h.collector.flush()
      h.advance(upTo(40_000))
      await h.tick()
    }
    healthy = true
    h.advance(LONGEST_PAUSE_MS)
    for (let round = 0; round < 20; round += 1) {
      h.collector.flush(false)
      await h.tick()
    }
    expect(h.timers).toEqual([])
    const taken = h.sent.filter((entry) => entry.taken === true)
    const lost = losses(taken)
    const count = (kind: string | undefined): number =>
      lost.filter((loss) => loss.kind === kind).reduce((total, loss) => total + Number(loss.count), 0)
    expect(h.most()).toBeGreaterThan(0)
    expect(new Set(messages(taken)).size).toBe(messages(taken).length)
    expect(new Set(spanIds(taken)).size).toBe(spanIds(taken).length)
    expect(messages(taken).length + durations(taken).length + count(undefined)).toBe(made.reports + made.measurements)
    expect(spanIds(taken).length + count(DROPPED_SPANS)).toBe(made.spans)
    // The run did lose and did deliver, so the sums above are not trivially true.
    expect(count(undefined)).toBeGreaterThan(0)
    expect(count(DROPPED_SPANS)).toBeGreaterThan(0)
    expect(spanIds(taken).length).toBeGreaterThan(0)
  })
})
