import { describe, it, expect, vi } from 'vitest'
import { createTelemetry } from '../src/telemetry-manager.js'
import { createNoopTelemetry } from '../src/noop.js'
import { createMockSink } from '../src/mock-sink.js'
import {
  createCollector,
  BATCH_DELAY_MS,
  DROPPED_EVENT,
  DROPPED_SPANS,
  KEEPALIVE_BUDGET_BYTES,
  MAX_BATCH,
  MAX_EARLY_REQUESTS,
  MAX_MEASUREMENT_BATCH,
  MAX_MEASUREMENT_QUEUE,
  MAX_SPAN_BATCH,
  MAX_SPAN_QUEUE,
  RETRY_DELAY_MS,
  type Deliver,
  type Delivery,
} from '../src/collector.js'
import { createCollectorSink, type CollectorScope } from '../src/collector-sink.js'
import {
  COLLECTOR_SDK,
  otlpAttribute,
  type CollectorBody,
  type CollectorMeta,
  type CollectorSpan,
} from '../src/collector-wire.js'
import type { CallReport, TelemetryConfig } from '../src/types.js'

const RECEIVER = 'https://telemetry.example.test/collect'
const NOON = Date.UTC(2026, 11, 4, 12, 0, 0)
const TRACE = '4bf92f3577b34da6a3ce929d0e0e4736'
const SPAN = '00f067aa0ba902b7'
const RESOURCE = [
  { key: 'service.name', value: { stringValue: 'notes-web' } },
  { key: 'service.version', value: { stringValue: '1.4.2+abcdef123456' } },
  { key: 'deployment.environment', value: { stringValue: 'prod' } },
]
/** Text the scrubber leaves alone, of the most length a value keeps. */
const LONG = 'lorem ipsum '.repeat(25)

/** A page stand-in whose `pagehide` the test fires. */
function page() {
  const listeners = new Map<string, () => void>()
  const scope: CollectorScope = {
    addEventListener: (type, listener) => listeners.set(type, listener),
    removeEventListener: (type) => listeners.delete(type),
    location: { origin: 'https://app.example.test', pathname: '/notes' },
    document: { addEventListener: () => undefined, removeEventListener: () => undefined },
  }
  return { scope, listeners }
}

interface Sent {
  readonly body: CollectorBody
  readonly bytes: number
  readonly keepalive: boolean
}

/** Telemetry with the call spans on, whose clock, timers and receiver the test drives. */
function setup(
  extra: Partial<TelemetryConfig> = {},
  answer: (sent: Sent) => Delivery = () => ({ taken: true }),
) {
  const { scope, listeners } = page()
  const sent: Sent[] = []
  const timers: { run: () => void; ms: number }[] = []
  const warn = vi.fn()
  let clock = NOON
  const deliver: Deliver = vi.fn(async (_url, body, init) => {
    const entry = {
      body: JSON.parse(body) as CollectorBody,
      bytes: new TextEncoder().encode(body).byteLength,
      keepalive: init.keepalive,
    }
    sent.push(entry)
    return answer(entry)
  })
  const t = createTelemetry({
    app: 'notes',
    env: 'production',
    minLevel: 'info',
    endpoint: RECEIVER,
    release: '1.4.2+abcdef123456',
    environment: 'prod',
    spans: { serviceName: 'notes-web' },
    context: () => ({ screen: 'notes', client: 'web' }),
    now: () => clock,
    warn,
    collector: { scope, deliver, setTimer: (run, ms) => void timers.push({ run, ms }) },
    ...extra,
  })
  const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 0))
  return {
    t,
    sent,
    bodies: () => sent.map((entry) => entry.body),
    timers,
    warn,
    listeners,
    advance: (ms: number) => {
      clock += ms
    },
    settle,
    /** Runs every waiting timer, as their time passing would, and lets deliveries settle. */
    tick: async () => {
      for (const { run } of timers.splice(0)) run()
      await settle()
    },
  }
}

/** A call made at noon that took 42.375 ms. */
function call(overrides: Partial<CallReport> = {}): CallReport {
  return {
    traceId: TRACE,
    spanId: SPAN,
    name: '/notes.v1.NoteService/GetNote',
    startTime: NOON + 0.125,
    endTime: NOON + 42.5,
    failed: false,
    attributes: { code: 'ok', request_id: 'req-7' },
    ...overrides,
  }
}

/** The spans one burst sends before the timer; what comes after them waits in the queue. */
const SENT_EARLY = MAX_EARLY_REQUESTS * MAX_SPAN_BATCH

/** The `n`th of many distinct span ids. */
const spanId = (n: number): string => n.toString(16).padStart(16, 'a')

/** Every span a body carries. */
const spansOf = (body: CollectorBody | undefined): readonly CollectorSpan[] =>
  body?.traces?.resourceSpans.flatMap((resource) => resource.scopeSpans.flatMap((scope) => scope.spans)) ?? []

/** A policy like an app's that allows only snake_case keys and keeps `screen` and `client` for itself. */
const SNAKE_CASE_POLICY: TelemetryConfig['policy'] = {
  refusedAs: (key) => {
    if (!/^[a-z][a-z0-9_]*$/.test(key)) return 'not_snake_case'
    if (key === 'screen' || key === 'client' || key === 'email') return key
    return undefined
  },
}

describe('reportCall', () => {
  it('sends an ok call as one OTLP client span under the app’s resource, screen from the base context', async () => {
    const h = setup()
    h.t.reportCall(call())
    await h.tick()
    expect(h.bodies()).toHaveLength(1)
    const body = h.bodies()[0]
    expect(Object.keys(body ?? {})).toEqual(['meta', 'traces'])
    expect(body?.traces).toEqual({
      resourceSpans: [
        {
          resource: { attributes: RESOURCE },
          scopeSpans: [
            {
              scope: { name: 'app-calls' },
              spans: [
                {
                  traceId: TRACE,
                  spanId: SPAN,
                  name: '/notes.v1.NoteService/GetNote',
                  kind: 3,
                  startTimeUnixNano: '1796385600000125000',
                  endTimeUnixNano: '1796385600042500000',
                  status: { code: 1 },
                  attributes: [
                    { key: 'code', value: { stringValue: 'ok' } },
                    { key: 'request_id', value: { stringValue: 'req-7' } },
                    { key: 'screen', value: { stringValue: 'notes' } },
                  ],
                },
              ],
            },
          ],
        },
      ],
    })
    // The span's fields in OTLP's order, so the request reads the same every time.
    expect(Object.keys(spansOf(body)[0] ?? {})).toEqual([
      'traceId',
      'spanId',
      'name',
      'kind',
      'startTimeUnixNano',
      'endTimeUnixNano',
      'status',
      'attributes',
    ])
  })

  it('sends a failed call with status error, its ids unchanged', async () => {
    const h = setup()
    const upper = '4BF92F3577B34DA6A3CE929D0E0E4736'
    h.t.reportCall(call({ traceId: upper, failed: true, attributes: { code: 'unavailable' } }))
    await h.tick()
    expect(spansOf(h.bodies()[0])).toEqual([
      {
        traceId: upper,
        spanId: SPAN,
        name: '/notes.v1.NoteService/GetNote',
        kind: 3,
        startTimeUnixNano: '1796385600000125000',
        endTimeUnixNano: '1796385600042500000',
        status: { code: 2 },
        attributes: [
          { key: 'code', value: { stringValue: 'unavailable' } },
          { key: 'screen', value: { stringValue: 'notes' } },
        ],
      },
    ])
  })

  it('sends nothing, keeps nothing and says spans are off without the spans option', async () => {
    const h = setup({ spans: undefined })
    h.t.reportCall(call())
    h.t.measure('app_start', 1234)
    expect(h.timers).toEqual([])
    expect(h.t.spansOn()).toBe(false)
    h.t.error('notes_save_failed')
    await h.tick()
    expect(h.bodies().map((body) => Object.keys(body))).toEqual([['meta', 'logs']])
  })

  it('passes the caller’s attributes through the policy, the screen still from the base context', async () => {
    const h = setup({ policy: SNAKE_CASE_POLICY })
    h.t.reportCall(call({ spanId: spanId(1), attributes: { code: 'not_found', request_id: 'req-1' } }))
    h.t.reportCall(
      call({ spanId: spanId(2), attributes: { email: 'pat@example.com', 'rpc.code': 'ok', screen: 'forged' } }),
    )
    await h.tick()
    expect(spansOf(h.bodies()[0]).map((span) => span.attributes)).toEqual([
      [
        { key: 'code', value: { stringValue: 'not_found' } },
        { key: 'request_id', value: { stringValue: 'req-1' } },
        { key: 'screen', value: { stringValue: 'notes' } },
      ],
      [{ key: 'screen', value: { stringValue: 'notes' } }],
    ])
  })

  it('scrubs attribute values and cuts them to the longest a value keeps', async () => {
    const h = setup()
    h.t.reportCall(call({ attributes: { code: 'ok', detail: `for pat@example.com ${LONG}` } }))
    await h.tick()
    const detail = spansOf(h.bodies()[0])[0]?.attributes.find((attribute) => attribute.key === 'detail')
    expect(detail?.value.stringValue).not.toContain('pat@example.com')
    expect(detail?.value.stringValue.length).toBe(300)
  })

  it('refuses a call whose ids, times or outcome a receiver could not take, and says why', async () => {
    const h = setup()
    const bad: Partial<CallReport>[] = [
      { traceId: 'not-hex' },
      { traceId: '0'.repeat(32) },
      { spanId: '00f067aa0ba902' },
      { spanId: '0'.repeat(16) },
      { startTime: Number.NaN },
      { endTime: -1 },
      { endTime: NOON - 1 },
      { failed: 'yes' as unknown as boolean },
      { name: '' },
    ]
    for (const overrides of bad) h.t.reportCall(call(overrides))
    await h.tick()
    expect(h.bodies()).toEqual([])
    expect(h.warn.mock.calls.map(([message]) => message)).toEqual([
      'telemetry: a call was not sent as a span: its trace id is not 32 hex digits, not all zero.',
      'telemetry: a call was not sent as a span: its trace id is not 32 hex digits, not all zero.',
      'telemetry: a call was not sent as a span: its span id is not 16 hex digits, not all zero.',
      'telemetry: a call was not sent as a span: its span id is not 16 hex digits, not all zero.',
      'telemetry: a call was not sent as a span: its times are not milliseconds since the epoch.',
      'telemetry: a call was not sent as a span: its times are not milliseconds since the epoch.',
      'telemetry: a call was not sent as a span: it ends before it starts.',
      'telemetry: a call was not sent as a span: its failed is not true or false.',
      'telemetry: a call was not sent as a span: it has no name.',
    ])
  })

  it('never throws into the app for a call that is not an object', () => {
    const h = setup()
    expect(() => h.t.reportCall(null as unknown as CallReport)).not.toThrow()
    expect(h.warn).toHaveBeenCalledTimes(1)
  })

  it('keeps the newest spans past the queue’s room, sends at most a batch a request, and counts the rest', async () => {
    const h = setup()
    const made = SENT_EARLY + 150
    for (let i = 0; i < made; i += 1) h.t.reportCall(call({ spanId: spanId(i) }))
    await h.t.flush()
    await h.settle()
    const early = h.bodies().slice(0, MAX_EARLY_REQUESTS)
    expect(early.flatMap((body) => spansOf(body))).toHaveLength(SENT_EARLY)
    const bodies = h.bodies().slice(MAX_EARLY_REQUESTS)
    expect(bodies.map((body) => spansOf(body).length)).toEqual([MAX_SPAN_BATCH, MAX_SPAN_BATCH])
    expect(bodies.flatMap((body) => spansOf(body).map((span) => span.spanId))).toEqual(
      Array.from({ length: MAX_SPAN_QUEUE }, (_, i) => spanId(made - MAX_SPAN_QUEUE + i)),
    )
    expect(bodies[0]?.events).toEqual([
      {
        name: DROPPED_EVENT,
        domain: 'notes',
        attributes: { count: '50', kind: DROPPED_SPANS },
        timestamp: '2026-12-04T12:00:00.000Z',
      },
    ])
    expect(bodies[1]?.events).toBeUndefined()
  })

  it('never delays or drops an exception, a log or an event for a full span queue', async () => {
    const h = setup()
    for (let i = 0; i < SENT_EARLY + 150; i += 1) h.t.reportCall(call({ spanId: spanId(i) }))
    h.t.exception(new TypeError('cannot read items'), { source: 'window_error' })
    h.t.error('notes_save_failed')
    h.t.event('rpc_failed', { code: 'unavailable' })
    expect(h.timers.map((timer) => timer.ms)).toEqual([BATCH_DELAY_MS])
    await h.tick()
    const first = h.bodies()[MAX_EARLY_REQUESTS]
    expect(first?.exceptions?.map((item) => item.value)).toEqual(['cannot read items'])
    expect(first?.logs?.map((item) => item.message)).toEqual(['notes_save_failed'])
    expect(first?.events?.map((item) => item.name)).toEqual(['rpc_failed', DROPPED_EVENT])
    expect(first?.events?.[1]?.attributes).toEqual({ count: '50', kind: DROPPED_SPANS })
    expect(spansOf(first)).toHaveLength(MAX_SPAN_BATCH)
    // What was left of the spans waits for the next request.
    await h.tick()
    expect(spansOf(h.bodies()[MAX_EARLY_REQUESTS + 1])).toHaveLength(MAX_SPAN_BATCH)
  })

  it('keeps a closing page’s requests within the keepalive budget, reports first, spans in what is left', async () => {
    const h = setup()
    // One short of a full batch, which would have gone already.
    const waiting = MAX_SPAN_BATCH - 1
    for (let i = 0; i < 20; i += 1) {
      h.t.warn(`notes_slow_${i}`, { a: LONG, b: LONG, c: LONG, d: LONG, e: LONG, f: LONG, g: LONG })
    }
    for (let i = 0; i < waiting; i += 1) {
      h.t.reportCall(call({ spanId: spanId(i), attributes: { code: 'ok', request_id: LONG } }))
    }
    h.listeners.get('pagehide')?.()
    await h.settle()
    expect(h.sent.every((entry) => entry.keepalive)).toBe(true)
    expect(h.sent.reduce((total, entry) => total + entry.bytes, 0)).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    const first = h.bodies()[0]
    expect(first?.logs).toHaveLength(20)
    expect(first?.events).toBeUndefined()
    const sentSpans = h.bodies().reduce((total, body) => total + spansOf(body).length, 0)
    expect(sentSpans).toBeGreaterThan(0)
    expect(sentSpans).toBeLessThan(waiting)
    // The page stayed: the spans that did not fit are counted with the next request.
    h.t.error('notes_load_failed')
    await h.tick()
    expect(h.bodies().at(-1)?.events?.[0]?.attributes).toEqual({
      count: String(waiting - sentSpans),
      kind: DROPPED_SPANS,
    })
  })

  it('sends a body with only spans on the batch timer', async () => {
    const h = setup()
    h.t.reportCall(call())
    expect(h.timers.map((timer) => timer.ms)).toEqual([BATCH_DELAY_MS])
    expect(h.bodies()).toEqual([])
    await h.tick()
    expect(h.bodies().map((body) => Object.keys(body))).toEqual([['meta', 'traces']])
  })

  it('retries spans with the reports of their request, once', async () => {
    let answers = 0
    const h = setup({}, () => (answers++ === 0 ? { taken: false, retryable: true } : { taken: true }))
    h.t.reportCall(call())
    h.t.error('notes_save_failed')
    await h.tick()
    expect(h.timers.map((timer) => timer.ms)).toEqual([RETRY_DELAY_MS])
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
    expect(h.bodies()[1]).toEqual(h.bodies()[0])
  })

  it('counts the spans of a request the receiver did not take apart from its reports, and drops spans while paused', async () => {
    let taking = false
    const h = setup({}, () => (taking ? { taken: true } : { taken: false }))
    h.t.reportCall(call({ spanId: spanId(1) }))
    h.t.reportCall(call({ spanId: spanId(2) }))
    h.t.error('notes_save_failed')
    await h.tick()
    // Paused: what comes in meanwhile is counted, not kept.
    h.t.reportCall(call({ spanId: spanId(3) }))
    await h.tick()
    expect(h.bodies()).toHaveLength(1)
    taking = true
    h.advance(60_000)
    h.t.error('notes_load_failed')
    await h.tick()
    expect(h.bodies()[1]?.events).toEqual([
      expect.objectContaining({ name: DROPPED_EVENT, attributes: { count: '1' } }),
      expect.objectContaining({ name: DROPPED_EVENT, attributes: { count: '3', kind: DROPPED_SPANS } }),
    ])
    expect(spansOf(h.bodies()[1])).toEqual([])
  })

  it('hands the call to every sink that takes calls, after the policy', () => {
    const mock = createMockSink()
    const t = createTelemetry({
      app: 'notes',
      env: 'production',
      spans: { serviceName: 'notes-web' },
      policy: SNAKE_CASE_POLICY,
      context: () => ({ screen: 'notes', client: 'web' }),
      now: () => NOON,
    })
    t.addSink(mock)
    t.reportCall(call({ attributes: { code: 'ok', email: 'pat@example.com' } }))
    t.measure('screen_open', 80.5)
    expect(mock.calls).toEqual([
      {
        app: 'notes',
        env: 'production',
        traceId: TRACE,
        spanId: SPAN,
        name: '/notes.v1.NoteService/GetNote',
        startTime: NOON + 0.125,
        endTime: NOON + 42.5,
        failed: false,
        attributes: { code: 'ok', screen: 'notes' },
      },
    ])
    expect(mock.measurements).toEqual([
      {
        app: 'notes',
        env: 'production',
        type: 'screen_open',
        durationMs: 80.5,
        timestamp: NOON,
        context: { screen: 'notes', client: 'web' },
      },
    ])
    // Without a collector sink, reported calls are not sent anywhere a receiver reads.
    expect(t.spansOn()).toBe(false)
  })
})

describe('measure', () => {
  it('sends a measurement with the base context’s screen and client', async () => {
    const h = setup({ context: () => ({ screen: 'home', client: 'web', release_channel: 'beta' }) })
    h.t.measure('app_start', 1234)
    await h.tick()
    expect(h.bodies()).toEqual([
      {
        meta: expect.any(Object),
        measurements: [
          {
            type: 'app_start',
            values: { duration_ms: 1234 },
            timestamp: '2026-12-04T12:00:00.000Z',
            context: { screen: 'home', client: 'web' },
          },
        ],
      },
    ])
  })

  it('leaves out what the base context does not have', async () => {
    const h = setup({ context: () => ({ client: 'web' }) })
    h.t.measure('app_start', 1234)
    await h.tick()
    expect(h.bodies()[0]?.measurements?.[0]?.context).toEqual({ client: 'web' })
  })

  it('refuses a measurement with no type or no duration, and says why', async () => {
    const h = setup()
    h.t.measure('', 10)
    h.t.measure('app_start', Number.POSITIVE_INFINITY)
    h.t.measure('app_start', -5)
    await h.tick()
    expect(h.bodies()).toEqual([])
    expect(h.warn.mock.calls.map(([message]) => message)).toEqual([
      'telemetry: a measurement was not sent: it has no type.',
      'telemetry: a measurement was not sent: its duration is not a number of milliseconds.',
      'telemetry: a measurement was not sent: its duration is not a number of milliseconds.',
    ])
  })

  it('counts a measurement past its queue’s room as a dropped report', async () => {
    const h = setup()
    for (let i = 0; i <= MAX_MEASUREMENT_QUEUE; i += 1) h.t.measure('screen_open', i)
    await h.t.flush()
    await h.settle()
    const bodies = h.bodies()
    expect(bodies.reduce((total, body) => total + (body.measurements?.length ?? 0), 0)).toBe(
      MAX_MEASUREMENT_QUEUE,
    )
    expect(bodies[0]?.events?.[0]?.attributes).toEqual({ count: '1' })
  })
})

describe('spansOn', () => {
  it('is true with the spans option and a running collector sink, and false once stopped', () => {
    const h = setup()
    expect(h.t.spansOn()).toBe(true)
    expect(h.t.child({ feature: 'notes' }).spansOn()).toBe(true)
    h.t.stop()
    expect(h.t.spansOn()).toBe(false)
  })

  it('is false without a receiver', () => {
    const h = setup({ endpoint: undefined })
    expect(h.t.spansOn()).toBe(false)
  })

  it('is false, and the app is told, when the spans option names no service', async () => {
    const h = setup({ spans: { serviceName: '' } })
    expect(h.t.spansOn()).toBe(false)
    expect(h.warn).toHaveBeenCalledWith(
      'telemetry: `spans` names no `serviceName`, so no call or measurement is sent.',
    )
    h.t.reportCall(call())
    await h.tick()
    expect(h.bodies()).toEqual([])
  })

  it('is false on the no-op logger, whose calls do nothing', () => {
    const t = createNoopTelemetry()
    expect(() => {
      t.reportCall(call())
      t.measure('app_start', 1)
    }).not.toThrow()
    expect(t.spansOn()).toBe(false)
  })
})

/** The collector alone, with a resource, a meta and a receiver the test drives. */
function collectorHarness(meta: CollectorMeta = { app: { name: 'notes', version: '1', environment: 'prod' }, sdk: COLLECTOR_SDK }) {
  const sent: Sent[] = []
  const collector = createCollector({
    url: RECEIVER,
    domain: 'notes',
    meta: () => meta,
    resource: [otlpAttribute('service.name', 'notes-web')],
    deliver: async (_url, body, init) => {
      sent.push({
        body: JSON.parse(body) as CollectorBody,
        bytes: new TextEncoder().encode(body).byteLength,
        keepalive: init.keepalive,
      })
      return { taken: true }
    },
    now: () => NOON,
    setTimer: () => undefined,
    warn: () => undefined,
  })
  return { collector, sent, settle: () => new Promise<void>((resolve) => setTimeout(resolve, 0)) }
}

/** A collector span with the `n`th span id. */
const otlpSpan = (n: number): CollectorSpan => ({
  traceId: TRACE,
  spanId: spanId(n),
  name: '/notes.v1.NoteService/GetNote',
  kind: 3,
  startTimeUnixNano: '1',
  endTimeUnixNano: '2',
  status: { code: 1 },
  attributes: [],
})

/** A log line of about `kilobytes` KB. */
const bigLog = (message: string, kilobytes: number) => ({
  message,
  level: 'warn' as const,
  context: Object.fromEntries(Array.from({ length: kilobytes * 3 }, (_, i) => [`k${i}`, LONG])),
})

describe('the collector on a closing page', () => {
  it('drops measurements before reports, and counts them as reports', async () => {
    const h = collectorHarness()
    for (let i = 0; i < 8; i += 1) h.collector.report(bigLog(`slow_${i}`, 10), `slow_${i}`)
    for (let i = 0; i < 3; i += 1) h.collector.measurement({ type: 'screen_open', values: { duration_ms: i }, context: {} })
    h.collector.flush(true)
    await h.settle()
    const body = h.sent[0]?.body
    expect(h.sent[0]?.bytes).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    expect(body?.measurements).toBeUndefined()
    const kept = body?.logs?.length ?? 0
    expect(body?.events?.[0]?.attributes).toEqual({ count: String(3 + 8 - kept) })
  })

  it('sends every waiting report before any span or measurement spends the budget', async () => {
    const h = collectorHarness()
    const reports = 2 * MAX_BATCH
    // One short of a full batch, which would have gone already.
    const waiting = MAX_SPAN_BATCH - 1
    for (let i = 0; i < reports; i += 1) h.collector.report({ message: `save_failed_${i}`, level: 'error' }, `save_failed_${i}`)
    for (let i = 0; i < waiting; i += 1) {
      h.collector.span({ ...otlpSpan(i), attributes: [otlpAttribute('request_id', LONG.repeat(4))] })
    }
    for (let i = 0; i < MAX_MEASUREMENT_BATCH; i += 1) {
      h.collector.measurement({ type: 'screen_open', values: { duration_ms: i }, context: { screen: LONG } })
    }
    h.collector.flush(true)
    await h.settle()
    expect(h.sent.every((entry) => entry.keepalive)).toBe(true)
    expect(h.sent.reduce((total, entry) => total + entry.bytes, 0)).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    const logs = h.sent.flatMap((entry) => entry.body.logs ?? [])
    expect(logs.map((log) => log.message)).toEqual(Array.from({ length: reports }, (_, i) => `save_failed_${i}`))
    // The first request carries reports alone, since more reports wait behind it.
    expect(h.sent[0]?.body.traces).toBeUndefined()
    expect(h.sent[0]?.body.measurements).toBeUndefined()
    // The spans had to give way, so some were sent and the rest not.
    const sentSpans = h.sent.reduce((total, entry) => total + (entry.body.traces?.resourceSpans[0]?.scopeSpans[0]?.spans.length ?? 0), 0)
    expect(sentSpans).toBeGreaterThan(0)
    expect(sentSpans).toBeLessThan(waiting)
  })

  it('carries a waiting span loss count it cannot fit as spans, not reports', async () => {
    const h = collectorHarness()
    for (let i = 0; i <= SENT_EARLY + MAX_SPAN_QUEUE; i += 1) h.collector.span(otlpSpan(i))
    // The early requests arrive, so the closing page has its whole keepalive budget.
    await h.settle()
    expect(h.sent).toHaveLength(MAX_EARLY_REQUESTS)
    for (let i = 0; i < 7; i += 1) h.collector.report(bigLog(`slow_${i}`, 10), `slow_${i}`)
    h.collector.flush(true)
    await h.settle()
    const closing = h.sent[MAX_EARLY_REQUESTS]?.body
    const events = closing?.events ?? []
    const spanCount = events.find((event) => event.attributes.kind === DROPPED_SPANS)
    // The queue's own loss went into the request's report list last, so it is cut first, and the
    // count that replaces it still says one span.
    expect(spanCount?.attributes.count).toBe('1')
    const reportCount = events.find((event) => event.name === DROPPED_EVENT && event.attributes.kind === undefined)
    expect(Number(reportCount?.attributes.count)).toBe(7 - (closing?.logs?.length ?? 0))
  })

  it('sends nothing it cannot fit even a count in, and says reports and spans apart later', async () => {
    const meta: CollectorMeta = {
      app: { name: 'notes', version: '1', environment: 'prod' },
      page: { url: `https://app.example.test/${'a'.repeat(KEEPALIVE_BUDGET_BYTES)}` },
      sdk: COLLECTOR_SDK,
    }
    const h = collectorHarness(meta)
    h.collector.report(bigLog('slow', 1), 'slow')
    h.collector.span(otlpSpan(1))
    h.collector.span(otlpSpan(2))
    h.collector.flush(true)
    await h.settle()
    expect(h.sent).toEqual([])
    // The page stayed open: an ordinary request says what was lost.
    h.collector.flush(false)
    await h.settle()
    expect(h.sent[0]?.keepalive).toBe(false)
    expect(h.sent[0]?.body.events?.map((event) => event.attributes)).toEqual([
      { count: '1' },
      { count: '2', kind: DROPPED_SPANS },
    ])
  })
})

describe('the collector without a resource, or stopped', () => {
  it('keeps no span without a resource', async () => {
    const sent: string[] = []
    const collector = createCollector({
      url: RECEIVER,
      domain: 'notes',
      meta: () => ({ app: { name: 'notes', version: '1', environment: 'prod' }, sdk: COLLECTOR_SDK }),
      deliver: async (_url, body) => {
        sent.push(body)
        return { taken: true }
      },
      setTimer: () => undefined,
    })
    collector.span(otlpSpan(1))
    collector.flush(false)
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    expect(sent).toEqual([])
  })

  it('keeps no span or measurement once stopped', async () => {
    const h = collectorHarness()
    h.collector.stop()
    h.collector.span(otlpSpan(1))
    h.collector.measurement({ type: 'app_start', values: { duration_ms: 1 }, context: {} })
    h.collector.flush(false)
    await h.settle()
    expect(h.sent).toEqual([])
  })

  it('a collector sink without the spans option sends no call or measurement handed to it', async () => {
    const sent: string[] = []
    const sink = createCollectorSink({
      url: RECEIVER,
      app: 'notes',
      release: '1',
      environment: 'prod',
      scope: null,
      deliver: async (_url, body) => {
        sent.push(body)
        return { taken: true }
      },
      setTimer: () => undefined,
    })
    sink.call?.({
      app: 'notes',
      env: 'production',
      traceId: TRACE,
      spanId: SPAN,
      name: '/notes.v1.NoteService/GetNote',
      startTime: NOON,
      endTime: NOON,
      failed: false,
      attributes: {},
    })
    sink.measurement?.({ app: 'notes', env: 'production', type: 'app_start', durationMs: 1, timestamp: NOON, context: {} })
    await sink.flush()
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    expect(sent).toEqual([])
  })
})

describe('reportCall and measure with little to go on', () => {
  it('sends a call with no attributes and no screen with no attributes', async () => {
    const h = setup({ context: () => ({}) })
    h.t.reportCall(call({ attributes: undefined }))
    await h.tick()
    expect(spansOf(h.bodies()[0])[0]?.attributes).toEqual([])
  })

  it('refuses a call or measurement whose name is not text', async () => {
    const h = setup()
    h.t.reportCall(call({ name: 42 as unknown as string }))
    h.t.measure(undefined as unknown as string, 10)
    await h.tick()
    expect(h.bodies()).toEqual([])
    expect(h.warn.mock.calls.map(([message]) => message)).toEqual([
      'telemetry: a call was not sent as a span: it has no name.',
      'telemetry: a measurement was not sent: it has no type.',
    ])
  })

  it('sends a measurement with only the screen when the base context has no client', async () => {
    const h = setup({ context: () => ({ screen: 'home' }) })
    h.t.measure('screen_open', 5)
    await h.tick()
    expect(h.bodies()[0]?.measurements?.[0]?.context).toEqual({ screen: 'home' })
  })
})
