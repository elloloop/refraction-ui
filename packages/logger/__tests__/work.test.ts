import { describe, it, expect, vi } from 'vitest'
import {
  BATCH_DELAY_MS,
  DROPPED_EVENT,
  DROPPED_SPANS,
  MAX_EARLY_REQUESTS,
  MAX_SPAN_BATCH,
  MAX_SPAN_QUEUE,
} from '../src/collector.js'
import { createCollectorSink } from '../src/collector-sink.js'
import type { CollectorBody, CollectorSpan } from '../src/collector-wire.js'
import { createMockSink } from '../src/mock-sink.js'
import { createNoopTelemetry } from '../src/noop.js'
import { createTelemetry } from '../src/telemetry-manager.js'
import type { TelemetryConfig, Work, WorkReport } from '../src/types.js'

const NOON = Date.UTC(2026, 11, 4, 12, 0, 0)
const TRACE = '4bf92f3577b34da6a3ce929d0e0e4736'
const SPAN = '00f067aa0ba902b7'

class Cancelled extends Error {}

/** Telemetry with spans on, whose clock and timers the test drives. */
function setup(extra: Partial<TelemetryConfig> = {}) {
  let clock = NOON
  let timers: (() => void)[] = []
  const bodies: CollectorBody[] = []
  const warn = vi.fn()
  const t = createTelemetry({
    app: 'notes',
    env: 'production',
    minLevel: 'info',
    endpoint: 'https://telemetry.example.test/collect',
    release: '1.4.2',
    environment: 'prod',
    spans: { serviceName: 'notes-web' },
    context: () => ({ screen: 'notes', client: 'web' }),
    policy: {
      checkName: (name) => /^[a-z]+(_[a-z]+)+$/.test(name),
      refusedAs: (key) => (key === 'work_trace_id' || key === 'email' ? key : undefined),
      ignore: (error) => error instanceof Cancelled,
    },
    now: () => clock,
    warn,
    collector: {
      scope: null,
      deliver: async (_url, body) => {
        bodies.push(JSON.parse(body) as CollectorBody)
        return { taken: true }
      },
      setTimer: (run) => void timers.push(run),
    },
    ...extra,
  })
  return {
    t,
    bodies,
    warn,
    advance: (ms: number) => {
      clock += ms
    },
    timers: () => timers.length,
    /** Runs every waiting timer and lets deliveries settle. */
    tick: async () => {
      const due = timers
      timers = []
      for (const run of due) run()
      await new Promise<void>((resolve) => setTimeout(resolve, 0))
    },
  }
}

const spansOf = (bodies: readonly CollectorBody[]): readonly CollectorSpan[] =>
  bodies.flatMap((body) => body.traces?.resourceSpans[0]?.scopeSpans[0]?.spans ?? [])

const attributesOf = (span: CollectorSpan | undefined) =>
  Object.fromEntries((span?.attributes ?? []).map(({ key, value }) => [key, value.stringValue]))

const logsOf = (bodies: readonly CollectorBody[]) => bodies.flatMap((body) => body.logs ?? [])

/** Runs `run` as work and gives what came of it, and the one trace sent, if any. */
async function traced(h: ReturnType<typeof setup>, run: (work: Work) => unknown) {
  const outcome = await h.t.work('notes_export', run).then(
    (value) => ({ value }),
    (error: unknown) => ({ error }),
  )
  await h.tick()
  const spans = spansOf(h.bodies)
  expect(spans.length).toBeLessThanOrEqual(1)
  return { outcome, span: spans[0] }
}

describe('work', () => {
  it('sends one internal trace of the work, in the format call traces use', async () => {
    const h = setup()
    let id: string | undefined
    await h.t.work('notes_export', async (work) => {
      id = work.traceId
      h.advance(1_500)
    })
    await h.tick()
    expect(id).toMatch(/^[0-9a-f]{32}$/)
    expect(h.bodies).toHaveLength(1)
    expect(h.bodies[0]?.traces?.resourceSpans[0]?.resource.attributes.map(({ key }) => key)).toEqual([
      'service.name',
      'service.version',
      'deployment.environment',
    ])
    const [span] = spansOf(h.bodies)
    expect(span?.spanId).toMatch(/^[0-9a-f]{16}$/)
    expect(span).toEqual({
      traceId: id,
      spanId: span?.spanId,
      name: 'notes_export',
      kind: 1,
      startTimeUnixNano: `${NOON}000000`,
      endTimeUnixNano: `${NOON + 1_500}000000`,
      status: { code: 1 },
      attributes: [{ key: 'screen', value: { stringValue: 'notes' } }],
    })
  })

  it('gives back exactly what the work returned, whether at once or later', async () => {
    const result = { id: 'a' }
    expect((await traced(setup(), () => result)).outcome).toEqual({ value: result })
    await expect(setup().t.work('notes_export', () => result)).resolves.toBe(result)
    await expect(setup().t.work('notes_export', async () => result)).resolves.toBe(result)
  })

  it('runs the work at once, before anything waits', () => {
    const run = vi.fn()
    void setup().t.work('notes_export', run)
    expect(run).toHaveBeenCalledTimes(1)
  })

  const failure = new Error('disk full')
  it.each<[string, () => unknown, unknown]>([
    ['throws', () => { throw failure }, failure],
    ['rejects', () => Promise.reject(failure), failure],
    ['throws undefined', () => { throw undefined }, undefined],
  ])('passes the error through unchanged and sends a failed trace when the work %s', async (_how, run, error) => {
    const { outcome, span } = await traced(setup(), run)
    expect(outcome).toHaveProperty('error')
    expect((outcome as { error: unknown }).error).toBe(error)
    expect(span?.status).toEqual({ code: 2 })
  })

  it('sends a failed trace, and gives the result, when the work says it failed', async () => {
    const { outcome, span } = await traced(setup(), (work) => {
      work.fail()
      return 'half'
    })
    expect(outcome).toEqual({ value: 'half' })
    expect(span?.status).toEqual({ code: 2 })
  })

  it('sends nothing for work that was cancelled, even after it said it failed', async () => {
    const cancelled = new Cancelled('closed')
    const h = setup()
    const { outcome, span } = await traced(h, (work) => {
      work.fail()
      throw cancelled
    })
    expect(outcome).toEqual({ error: cancelled })
    expect(span).toBeUndefined()
    expect(h.warn).not.toHaveBeenCalled()
  })

  it('sends work inside work as two traces with nothing between them', async () => {
    const h = setup()
    const ids: (string | undefined)[] = []
    await h.t.work('notes_export', async (outer) => {
      ids.push(outer.traceId)
      await h.t.work('notes_zip', (inner) => {
        ids.push(inner.traceId)
        inner.log.warn('notes_zip_slow')
      })
    })
    await h.tick()
    const spans = spansOf(h.bodies)
    expect(spans.map((span) => span.name)).toEqual(['notes_zip', 'notes_export'])
    expect(spans.map((span) => span.traceId)).toEqual([ids[1], ids[0]])
    expect(new Set([...ids, ...spans.map((span) => span.spanId)]).size).toBe(4)
    // What the inner work logged is its own.
    expect(attributesOf(spans[0])).toEqual({ screen: 'notes', logged: 'warn' })
    expect(attributesOf(spans[1])).toEqual({ screen: 'notes' })
    expect(Object.keys(spans[0] ?? {})).not.toContain('parentSpanId')
  })

  it('ends when it starts, at the least, when the clock moved back', async () => {
    const h = setup()
    const { span } = await traced(h, () => h.advance(-60_000))
    expect(span?.startTimeUnixNano).toBe(`${NOON}000000`)
    expect(span?.endTimeUnixNano).toBe(`${NOON}000000`)
  })

  it('sends no screen when the base context has none', async () => {
    const { span } = await traced(setup({ context: () => ({}) }), () => undefined)
    expect(span?.attributes).toEqual([])
  })

  it('makes valid ids whatever the random source gives', async () => {
    const zeros = await traced(setup({ random: () => 0 }), () => undefined)
    expect(zeros.span?.traceId).toBe(`${'0'.repeat(31)}1`)
    expect(zeros.span?.spanId).toBe(`${'0'.repeat(15)}1`)
    const ones = await traced(setup({ random: () => 1 }), () => undefined)
    expect(ones.span?.traceId).toBe('f'.repeat(32))
  })
})

describe('the log inside work', () => {
  it('carries the work’s trace id beside what the logger adds, though the app may not set it', async () => {
    const h = setup()
    let id: string | undefined
    await h.t.child({ feature: 'export' }).work('notes_export', (work) => {
      id = work.traceId
      work.log.info('notes_export_saved', { note_id: 'a', email: 'x', work_trace_id: 'mine' })
    })
    await h.tick()
    expect(logsOf(h.bodies)).toEqual([
      expect.objectContaining({
        message: 'notes_export_saved',
        level: 'info',
        context: {
          feature: 'export',
          note_id: 'a',
          refused_keys: 'email,work_trace_id',
          screen: 'notes',
          client: 'web',
          work_trace_id: id,
        },
      }),
    ])
  })

  it('puts the failed call’s own trace id beside the work’s', async () => {
    const h = setup({ policy: { describeError: () => ({ context: { trace_id: TRACE } }) } })
    let id: string | undefined
    await h.t.work('notes_export', (work) => {
      id = work.traceId
      work.log.error('notes_export_failed', {}, new Error('no'))
    })
    await h.tick()
    expect(logsOf(h.bodies)[0]?.context).toMatchObject({ trace_id: TRACE, work_trace_id: id })
  })

  it('marks the trace with the worst it logged', async () => {
    const loggedBy = async (run: (work: Work) => void) =>
      attributesOf((await traced(setup(), run)).span).logged
    expect(await loggedBy((work) => work.log.info('notes_export_saved'))).toBeUndefined()
    expect(await loggedBy((work) => work.log.warn('notes_export_slow'))).toBe('warn')
    expect(await loggedBy((work) => work.log.error('notes_export_failed'))).toBe('error')
    expect(
      await loggedBy((work) => {
        work.log.error('notes_export_failed')
        work.log.warn('notes_export_slow')
      }),
    ).toBe('error')
  })

  it('does not fail the work by logging an error', async () => {
    const { span } = await traced(setup(), (work) => work.log.error('notes_zip_failed'))
    expect(span?.status).toEqual({ code: 1 })
  })
})

describe('work with no trace to send', () => {
  /** Runs work that logs, and gives its result, its trace id and the lines sent. */
  async function plain(h: ReturnType<typeof setup>, name = 'notes_export') {
    let id: string | undefined = 'unset'
    const result = await h.t.work(name, (work) => {
      id = work.traceId
      work.fail()
      work.log.warn('notes_export_slow')
      return 'done'
    })
    await h.tick()
    return { result, id, logs: logsOf(h.bodies), spans: spansOf(h.bodies) }
  }

  it('runs, and logs without a trace id, when spans are off', async () => {
    const { result, id, logs, spans } = await plain(setup({ spans: undefined }))
    expect(result).toBe('done')
    expect(id).toBeUndefined()
    expect(logs.map((log) => log.context)).toEqual([{ screen: 'notes', client: 'web' }])
    expect(spans).toEqual([])
  })

  it('gives no trace id when no sink would send the trace', async () => {
    const h = setup({ endpoint: undefined })
    expect((await plain(h)).id).toBeUndefined()
    h.t.addSink(createMockSink())
    expect((await plain(h)).id).toMatch(/^[0-9a-f]{32}$/)
  })

  it.each([['exported'], [''], [42 as unknown as string]])(
    'runs, warns and logs without a trace id under a name the app does not allow (%s)',
    async (name) => {
      const h = setup()
      const { result, id, logs, spans } = await plain(h, name)
      expect(result).toBe('done')
      expect(id).toBeUndefined()
      expect(logs[0]?.context).not.toHaveProperty('work_trace_id')
      expect(spans).toEqual([])
      expect(h.warn).toHaveBeenCalledTimes(1)
      expect(h.warn).toHaveBeenCalledWith(expect.stringContaining('is not a name of work this app allows'))
    },
  )

  it('only runs, and logs nothing, on the no-op logger', async () => {
    const run = vi.fn((work: Work) => {
      work.fail()
      work.log.info('notes_export_saved')
      work.log.warn('notes_export_slow')
      work.log.error('notes_export_failed')
      return work.traceId
    })
    await expect(createNoopTelemetry().work('notes_export', run)).resolves.toBeUndefined()
    expect(run).toHaveBeenCalledTimes(1)
    const failure = new Error('no')
    await expect(
      createNoopTelemetry().work('notes_export', () => {
        throw failure
      }),
    ).rejects.toBe(failure)
    expect(() => createNoopTelemetry().reportWork(report())).not.toThrow()
  })

  it('gives the result, and sends nothing, when telemetry is stopped halfway or before', async () => {
    const h = setup()
    await expect(
      h.t.work('notes_export', (work) => {
        h.t.stop()
        work.log.warn('notes_export_slow')
        return 'done'
      }),
    ).resolves.toBe('done')
    await expect(h.t.work('notes_export', (work) => work.traceId)).resolves.toBeUndefined()
    await h.tick()
    expect(h.bodies).toEqual([])
  })
})

describe('a failure inside telemetry', () => {
  const broken = () => {
    throw new Error('broken')
  }

  it.each<[string, Partial<TelemetryConfig>]>([
    ['the name check', { policy: { checkName: broken } }],
    ['the scrubber', { policy: { scrub: broken } }],
    ['the check for cancelled work', { policy: { ignore: broken } }],
    ['the base context', { context: broken }],
    ['the clock', { now: broken }],
    ['the random source', { random: broken }],
    ['the warning channel', { policy: { checkName: () => false }, warn: broken }],
  ])('in %s never changes what the app gets', async (_what, extra) => {
    const h = setup(extra)
    const failure = new Error('disk full')
    await expect(
      h.t.work('notes_export', (work) => {
        work.log.warn('notes_export_slow')
        return 'done'
      }),
    ).resolves.toBe('done')
    await expect(h.t.work('notes_export', () => Promise.reject(failure))).rejects.toBe(failure)
  })

  it('in one sink keeps the trace from no other', async () => {
    const h = setup()
    h.t.addSink({ ...createMockSink('broken'), log: broken, work: broken })
    const { outcome, span } = await traced(h, (work) => {
      work.log.warn('notes_export_slow')
      return 'done'
    })
    expect(outcome).toEqual({ value: 'done' })
    expect(span?.name).toBe('notes_export')
    expect(h.warn).toHaveBeenCalledWith(expect.stringContaining('sink broken'))
  })
})

/** Work timed elsewhere that took 40 ms. */
function report(overrides: Partial<WorkReport> = {}): WorkReport {
  return {
    name: 'notes_index_rebuild',
    traceId: TRACE,
    spanId: SPAN,
    startTime: NOON + 0.125,
    endTime: NOON + 40.5,
    failed: false,
    ...overrides,
  }
}

describe('reportWork', () => {
  it('sends work timed elsewhere as it was reported, with no screen', async () => {
    const h = setup()
    h.t.reportWork(report())
    h.t.reportWork(report({ failed: true, logged: 'error' }))
    await h.tick()
    expect(spansOf(h.bodies)).toEqual([
      {
        traceId: TRACE,
        spanId: SPAN,
        name: 'notes_index_rebuild',
        kind: 1,
        startTimeUnixNano: `${NOON}125000`,
        endTimeUnixNano: `${NOON + 40}500000`,
        status: { code: 1 },
        attributes: [],
      },
      expect.objectContaining({
        status: { code: 2 },
        attributes: [{ key: 'logged', value: { stringValue: 'error' } }],
      }),
    ])
  })

  it('refuses work a receiver could not take or the app does not allow, and says why', async () => {
    const h = setup()
    h.t.reportWork(report({ traceId: 'nope' }))
    h.t.reportWork(report({ spanId: '0'.repeat(16) }))
    h.t.reportWork(report({ endTime: NOON - 1 }))
    h.t.reportWork(report({ failed: 'no' as unknown as boolean }))
    h.t.reportWork(report({ logged: 'info' as unknown as 'warn' }))
    h.t.reportWork(report({ name: 'Check' }))
    h.t.reportWork(report({ name: undefined as unknown as string }))
    h.t.reportWork(undefined as unknown as WorkReport)
    await h.tick()
    expect(h.bodies).toEqual([])
    expect(h.warn.mock.calls.map(([message]) => String(message))).toEqual([
      'telemetry: work was not sent: its trace id is not 32 hex digits, not all zero.',
      'telemetry: work was not sent: its span id is not 16 hex digits, not all zero.',
      'telemetry: work was not sent: it ends before it starts.',
      'telemetry: work was not sent: its failed is not true or false.',
      'telemetry: work was not sent: its logged is not warn or error.',
      'telemetry: "Check" is not a name of work this app allows, so its trace is not sent.',
      'telemetry: "" is not a name of work this app allows, so its trace is not sent.',
      expect.stringContaining('telemetry: a work report failed'),
    ])
  })

  it('sends nothing without spans', async () => {
    const h = setup({ spans: undefined })
    h.t.reportWork(report())
    await h.tick()
    expect(h.bodies).toEqual([])
    expect(h.timers()).toBe(0)
  })
})

describe('sending work', () => {
  it('shares the call spans’ queue, batches and loss count', async () => {
    const h = setup()
    const call = { ...report(), name: '/notes.v1.NoteService/GetNote' }
    const made = MAX_EARLY_REQUESTS * MAX_SPAN_BATCH + MAX_SPAN_QUEUE + 10
    for (let i = 0; i < made; i += 1) {
      if (i % 2 === 0) h.t.reportCall(call)
      else h.t.reportWork(report())
    }
    await h.tick()
    await h.tick()
    const spans = spansOf(h.bodies)
    expect(spans).toHaveLength(made - 10)
    expect(new Set(spans.map((span) => span.kind))).toEqual(new Set([1, 3]))
    const losses = h.bodies.flatMap((body) => body.events ?? []).filter((event) => event.name === DROPPED_EVENT)
    expect(losses.map((event) => event.attributes)).toEqual([{ count: '10', kind: DROPPED_SPANS }])
  })

  it('hands a sink the record, after the policy', async () => {
    const h = setup()
    const sink = createMockSink()
    h.t.addSink(sink)
    await h.t.work('notes_export', (work) => work.log.warn('notes_export_slow'))
    expect(sink.works).toEqual([
      {
        app: 'notes',
        env: 'production',
        traceId: expect.stringMatching(/^[0-9a-f]{32}$/),
        spanId: expect.stringMatching(/^[0-9a-f]{16}$/),
        name: 'notes_export',
        startTime: NOON,
        endTime: NOON,
        failed: false,
        attributes: { screen: 'notes', logged: 'warn' },
      },
    ])
  })

  it('a collector sink without the spans option sends no work handed to it', async () => {
    const sent: string[] = []
    const timers: number[] = []
    const sink = createCollectorSink({
      url: 'https://telemetry.example.test/collect',
      app: 'notes',
      release: '1',
      environment: 'prod',
      scope: null,
      deliver: async (_url, body) => {
        sent.push(body)
        return { taken: true }
      },
      setTimer: (_run, ms) => void timers.push(ms),
    })
    sink.work?.({ ...report(), app: 'notes', env: 'production', attributes: {} })
    expect(timers).not.toContain(BATCH_DELAY_MS)
    await sink.flush()
    expect(sent).toEqual([])
  })
})
