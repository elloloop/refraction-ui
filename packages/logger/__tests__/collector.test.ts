import { afterEach, describe, it, expect, vi } from 'vitest'
import {
  BATCH_DELAY_MS,
  CLOSING_FRAMES,
  createCollector,
  deliverByFetch,
  DROPPED_EVENT,
  FIRST_PAUSE_MS,
  KEEPALIVE_BUDGET_BYTES,
  LONGEST_PAUSE_MS,
  MAX_BATCH,
  MAX_KEYS,
  MAX_QUEUE,
  RECEIVER_UNREACHABLE,
  REPEAT_WINDOW_MS,
  REQUEST_TIMEOUT_MS,
  RETRY_DELAY_MS,
  type Deliver,
  type Delivery,
} from '../src/collector.js'
import { COLLECTOR_SDK, type CollectorBody, type CollectorMeta } from '../src/collector-wire.js'

const RECEIVER = 'https://telemetry.example.test/collect'
const META: CollectorMeta = {
  app: { name: 'notes', version: '1.2.3+abc', environment: 'prod' },
  page: { url: 'https://app.example.test/chat' },
  browser: { name: 'Chrome', version: '131', os: 'macOS', mobile: false },
  sdk: COLLECTOR_SDK,
}

const failure = (value: string) => ({ type: 'TypeError', value, context: { source: 'window_error' } })
const event = (name: string) => ({ name, domain: 'notes', attributes: { code: 'unavailable' } })

/** A deep exception: CHUNK frames of a long script address, and a long value. */
const deep = (value: string, frames = 30) => ({
  type: 'TypeError',
  value: `${value} ${'x'.repeat(250)}`,
  stacktrace: {
    frames: Array.from({ length: frames }, (_, i) => ({
      filename: 'https://app.example.test/_next/static/chunks/app/(app)/notes/[noteId]/page-3f2a9c1b7e4d5a60.js',
      function: `Object.renderWithHooks${i}`,
      lineno: 1,
      colno: 123_456,
    })),
  },
  context: { source: 'window_error', screen: 'notes', client: 'web' },
})

interface Sent {
  readonly body: CollectorBody
  readonly bytes: number
  readonly keepalive: boolean
}

/** A collector whose clock, timers and deliveries the test drives. */
function harness(answer: (sent: Sent) => Delivery | Promise<Delivery> = () => ({ taken: true })) {
  let clock = Date.UTC(2026, 11, 4, 12, 0, 0)
  const timers: { run: () => void; ms: number }[] = []
  const sent: Sent[] = []
  const warn = vi.fn()
  const deliver: Deliver = vi.fn(async (url: string, body: string, init) => {
    expect(url).toBe(RECEIVER)
    const entry = {
      body: JSON.parse(body) as CollectorBody,
      bytes: new TextEncoder().encode(body).byteLength,
      keepalive: init.keepalive,
    }
    sent.push(entry)
    return answer(entry)
  })
  const collector = createCollector({
    url: RECEIVER,
    domain: 'notes',
    meta: () => META,
    deliver,
    now: () => clock,
    setTimer: (run, ms) => {
      timers.push({ run, ms })
    },
    warn,
  })
  return {
    collector,
    sent,
    bodies: () => sent.map((entry) => entry.body),
    deliver,
    warn,
    timers,
    advance: (ms: number) => {
      clock += ms
    },
    /** Runs every waiting timer, as their time passing would, and lets deliveries settle. */
    tick: async () => {
      for (const { run } of timers.splice(0)) run()
      await new Promise<void>((resolve) => setTimeout(resolve, 0))
    },
    settle: () => new Promise<void>((resolve) => setTimeout(resolve, 0)),
  }
}

describe('createCollector (ported reporter behaviour)', () => {
  it('waits a few seconds and sends what came in together, stamped and under the page’s meta', async () => {
    const h = harness()
    h.collector.report(failure('a'), 'a')
    h.collector.report(event('rpc_failed'), 'b')
    expect(h.deliver).not.toHaveBeenCalled()
    expect(h.timers.map((timer) => timer.ms)).toEqual([BATCH_DELAY_MS])
    await h.tick()
    expect(h.bodies()).toEqual([
      {
        meta: META,
        exceptions: [{ ...failure('a'), timestamp: '2026-12-04T12:00:00.000Z' }],
        events: [{ ...event('rpc_failed'), timestamp: '2026-12-04T12:00:00.000Z' }],
      },
    ])
  })

  it('stamps a report with the time it was made when given one', async () => {
    const h = harness()
    h.collector.report(failure('a'), 'a', Date.UTC(2026, 11, 4, 11, 59, 59))
    await h.tick()
    expect(h.bodies()[0]?.exceptions?.[0]?.timestamp).toBe('2026-12-04T11:59:59.000Z')
  })

  it('writes each item’s fields in a fixed order, with the timestamp after them', async () => {
    const h = harness()
    h.collector.report(failure('a'), 'a')
    h.collector.report(event('rpc_failed'), 'b')
    h.collector.report({ message: 'call_slow', level: 'warn', context: {} }, 'c')
    await h.tick()
    const body = h.bodies()[0]
    expect(Object.keys(body?.exceptions?.[0] ?? {})).toEqual(['type', 'value', 'context', 'timestamp'])
    expect(Object.keys(body?.events?.[0] ?? {})).toEqual(['name', 'domain', 'attributes', 'timestamp'])
    expect(Object.keys(body?.logs?.[0] ?? {})).toEqual(['message', 'level', 'context', 'timestamp'])
  })

  it('sends one batch a wait, and waits again for what is left', async () => {
    const h = harness()
    for (let i = 0; i < MAX_BATCH + 5; i += 1) h.collector.report(failure(`f${i}`), `f${i}`)
    await h.tick()
    expect(h.bodies().map((body) => body.exceptions?.length)).toEqual([MAX_BATCH])
    await h.tick()
    expect(h.bodies().map((body) => body.exceptions?.length)).toEqual([MAX_BATCH, 5])
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
  })

  it('drops what comes in past the queue’s room, and says how many it dropped', async () => {
    const h = harness()
    for (let i = 0; i < MAX_QUEUE + 3; i += 1) h.collector.report(event(`e${i}`), `e${i}`)
    h.collector.flush()
    await h.tick()
    const sent = h.bodies().flatMap((body) => body.events ?? [])
    expect(sent).toHaveLength(MAX_QUEUE + 1)
    expect(sent.at(-1)).toMatchObject({ name: DROPPED_EVENT, domain: 'notes', attributes: { count: '3' } })
  })

  it('counts the same failure within a minute, and sends the count with its next report', async () => {
    const h = harness()
    h.collector.report(failure('loop'), 'loop')
    h.collector.report(failure('loop'), 'loop')
    h.collector.report(failure('loop'), 'loop')
    await h.tick()
    expect(h.bodies()[0]?.exceptions).toHaveLength(1)
    h.advance(REPEAT_WINDOW_MS)
    h.collector.report(failure('loop'), 'loop')
    await h.tick()
    expect(h.bodies()[1]?.exceptions?.[0]?.context).toEqual({ source: 'window_error', repeated: '2' })
    h.collector.report(event('rpc_failed'), 'loop')
    h.advance(REPEAT_WINDOW_MS)
    h.collector.report(event('rpc_failed'), 'loop')
    await h.tick()
    expect(h.bodies()[2]?.events?.[0]?.attributes).toEqual({ code: 'unavailable', repeated: '1' })
  })

  it('sends a log line stamped, and counts the same line within a minute in its context', async () => {
    const h = harness()
    const line = { message: 'call_reconnect_slow', level: 'warn', context: { room: 'r-1' } } as const
    h.collector.report(line, 'log|warn|call_reconnect_slow')
    await h.tick()
    h.collector.report(line, 'log|warn|call_reconnect_slow')
    h.collector.report(line, 'log|warn|call_reconnect_slow')
    h.advance(REPEAT_WINDOW_MS)
    h.collector.report(line, 'log|warn|call_reconnect_slow')
    await h.tick()
    expect(h.bodies().map((body) => body.logs)).toEqual([
      [{ ...line, timestamp: '2026-12-04T12:00:00.000Z' }],
      [{ ...line, timestamp: '2026-12-04T12:01:00.000Z', context: { room: 'r-1', repeated: '2' } }],
    ])
  })

  it('sends the oldest report again once it holds too many, and what it counted with a flush', async () => {
    const h = harness()
    // Flushed as an open page would be, each request taken before the next report: 200 closing
    // flushes in a row would, rightly, overrun the keepalive budget, which is not what this test
    // is about.
    for (let i = 0; i <= MAX_KEYS; i += 1) {
      h.collector.report(event(`e${i}`), `e${i}`)
      h.collector.flush(false)
      await h.settle()
    }
    h.collector.report(event('e0'), 'e0')
    h.collector.report(event(`e${MAX_KEYS}`), `e${MAX_KEYS}`)
    h.collector.flush(false)
    await h.tick()
    const sent = h.bodies().flatMap((body) => body.events ?? []).map((item) => item.name)
    expect(sent).toHaveLength(MAX_KEYS + 3)
    // e0 was pushed out, so it goes as new; the last one's second copy was counted until the flush.
    expect(sent.slice(-2)).toEqual(['e0', `e${MAX_KEYS}`])
  })

  it('pauses after a request the receiver did not take, says so once, and resumes after the pause', async () => {
    let take = false
    const h = harness(() => ({ taken: take }))
    h.collector.report(failure('a'), 'a')
    await h.tick()
    expect(h.warn).toHaveBeenCalledWith(RECEIVER_UNREACHABLE)
    h.collector.report(failure('b'), 'b')
    await h.tick()
    expect(h.bodies()).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS)
    h.collector.report(failure('c'), 'c')
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
    expect(h.warn).toHaveBeenCalledTimes(1)
    take = true
    h.advance(2 * FIRST_PAUSE_MS)
    h.collector.report(failure('d'), 'd')
    await h.tick()
    expect(h.bodies().at(-1)?.exceptions?.[0]?.value).toBe('d')
  })

  it('doubles the pause with each request lost in a row, up to the longest', async () => {
    const h = harness(() => ({ taken: false }))
    const pauses: number[] = []
    let pause = FIRST_PAUSE_MS
    for (let lost = 0; lost < 6; lost += 1) {
      h.collector.report(failure(`f${lost}`), `f${lost}`)
      await h.tick()
      h.advance(pause - 1)
      const before = h.bodies().length
      h.collector.report(failure(`g${lost}`), `g${lost}`)
      await h.tick()
      expect(h.bodies()).toHaveLength(before)
      h.advance(1)
      pauses.push(pause)
      pause = Math.min(pause * 2, LONGEST_PAUSE_MS)
    }
    expect(pauses).toEqual([30_000, 60_000, 120_000, 240_000, 300_000, 300_000])
  })

  it('counts what the receiver never got, and says so with the next request it takes', async () => {
    let take = false
    const h = harness(() => ({ taken: take }))
    h.collector.report(failure('a'), 'a')
    h.collector.report(failure('b'), 'b')
    await h.tick()
    // Made during the pause: it waits, and goes with the next request.
    h.collector.report(failure('c'), 'c')
    await h.tick()
    expect(h.bodies()).toHaveLength(1)
    h.advance(FIRST_PAUSE_MS)
    h.collector.report(failure('d'), 'd')
    await h.tick()
    expect(h.bodies()[1]?.exceptions?.map((item) => item.value)).toEqual(['c', 'd'])
    expect(h.bodies()[1]?.events?.[0]).toMatchObject({ name: DROPPED_EVENT, attributes: { count: '2' } })
    // That request was not taken either: its two reports and the two its count stood for are lost.
    take = true
    h.advance(2 * FIRST_PAUSE_MS)
    h.collector.report(failure('e'), 'e')
    await h.tick()
    expect(h.bodies()[2]?.exceptions?.map((item) => item.value)).toEqual(['e'])
    expect(h.bodies()[2]?.events).toEqual([
      expect.objectContaining({ name: DROPPED_EVENT, domain: 'notes', attributes: { count: '4' } }),
    ])
    h.collector.report(failure('f'), 'f')
    await h.tick()
    expect(h.bodies()[3]?.events).toBeUndefined()
  })

  it('keeps a waiting loss count through a pause, and sends it with what the pause held back', async () => {
    let take = false
    const h = harness(() => ({ taken: take }))
    for (const name of ['a', 'b', 'c']) h.collector.report(failure(name), name)
    await h.tick()
    // 3 lost; the receiver is paused.
    h.advance(FIRST_PAUSE_MS)
    for (let i = 0; i < 25; i += 1) h.collector.report(failure(`n${i}`), `n${i}`)
    await h.tick()
    // The first 20 went and were lost; 5 reports and the count of the first 3 still wait, and stay
    // waiting through the new pause.
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
    take = true
    h.advance(10 * FIRST_PAUSE_MS)
    h.collector.report(failure('z'), 'z')
    await h.tick()
    const last = h.bodies().at(-1)
    expect(last?.exceptions?.map((item) => item.value)).toEqual(['n20', 'n21', 'n22', 'n23', 'n24', 'z'])
    expect(last?.events?.filter((item) => item.name === DROPPED_EVENT).map((item) => item.attributes.count)).toEqual([
      '3',
      '20',
    ])
  })

  it('sends everything waiting when the page is hidden, and nothing when nothing waits', async () => {
    const h = harness()
    for (let i = 0; i < MAX_BATCH + 1; i += 1) h.collector.report(failure(`f${i}`), `f${i}`)
    h.collector.flush()
    await h.tick()
    expect(h.bodies().map((body) => body.exceptions?.length)).toEqual([MAX_BATCH, 1])
    h.collector.flush()
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
  })

  it('sends on the page’s own timer and warns on its console when given neither', async () => {
    vi.useFakeTimers()
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => undefined)
    try {
      const deliver = vi.fn(async () => ({ taken: false }))
      const collector = createCollector({ url: RECEIVER, domain: 'notes', meta: () => META, deliver })
      collector.report(failure('a'), 'a')
      await vi.advanceTimersByTimeAsync(BATCH_DELAY_MS)
      expect(deliver).toHaveBeenCalledTimes(1)
      expect(warn).toHaveBeenCalledWith(RECEIVER_UNREACHABLE)
    } finally {
      warn.mockRestore()
      vi.useRealTimers()
    }
  })
})

describe('createCollector: the keepalive budget', () => {
  it('sends a batch past the budget as an ordinary request while the page is open', async () => {
    const h = harness()
    for (let i = 0; i < MAX_BATCH; i += 1) h.collector.report(deep(`f${i}`), `f${i}`)
    await h.tick()
    expect(h.sent[0]?.bytes).toBeGreaterThan(KEEPALIVE_BUDGET_BYTES)
    expect(h.sent[0]?.keepalive).toBe(false)
    expect(h.bodies()[0]?.exceptions).toHaveLength(MAX_BATCH)
  })

  it('shrinks a closing page’s request to fit: stacks cut first', async () => {
    const h = harness()
    for (let i = 0; i < 13; i += 1) h.collector.report(deep(`f${i}`), `f${i}`)
    h.collector.flush()
    await h.settle()
    expect(h.sent).toHaveLength(1)
    expect(h.sent[0]?.keepalive).toBe(true)
    expect(h.sent[0]?.bytes).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    const exceptions = h.bodies()[0]?.exceptions ?? []
    expect(exceptions).toHaveLength(13)
    expect(exceptions.every((item) => item.stacktrace?.frames.length === CLOSING_FRAMES)).toBe(true)
  })

  it('keeps every request in flight within the budget, and counts what does not fit', async () => {
    // The first request never settles: it is still in flight when the page closes.
    const h = harness((sent) => (sent.keepalive && sent.body.exceptions?.length === 8 ? new Promise(() => undefined) : { taken: true }))
    // About 43 KB: kept alive, and most of the budget still in flight at close.
    for (let i = 0; i < 8; i += 1) h.collector.report(deep(`first${i}`), `first${i}`)
    await h.tick()
    expect(h.sent[0]?.keepalive).toBe(true)
    expect(h.sent[0]?.bytes).toBeGreaterThan(KEEPALIVE_BUDGET_BYTES / 2)
    for (let i = 0; i < MAX_BATCH; i += 1) h.collector.report(deep(`closing${i}`), `closing${i}`)
    h.collector.flush()
    await h.settle()
    const closing = h.sent.slice(1)
    expect(closing.every((entry) => entry.keepalive)).toBe(true)
    const inFlight = h.sent.reduce((total, entry) => total + (entry.keepalive ? entry.bytes : 0), 0)
    expect(inFlight).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    const sentItems = closing.flatMap((entry) => entry.body.exceptions ?? []).length
    const counted = closing
      .flatMap((entry) => entry.body.events ?? [])
      .filter((item) => item.name === DROPPED_EVENT)
      .reduce((total, item) => total + Number(item.attributes.count), 0)
    expect(counted).toBeGreaterThan(0)
    expect(sentItems + counted).toBe(MAX_BATCH)
  })
})

describe('createCollector: one retry', () => {
  it('retries a request that may be taken once, after a short wait, and says nothing', async () => {
    let attempts = 0
    const h = harness(() => {
      attempts += 1
      return attempts === 1 ? { taken: false, retryable: true } : { taken: true }
    })
    h.collector.report(failure('a'), 'a')
    await h.tick()
    expect(h.timers.map((timer) => timer.ms)).toEqual([RETRY_DELAY_MS])
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
    expect(h.bodies()[1]?.exceptions?.[0]?.value).toBe('a')
    expect(h.warn).not.toHaveBeenCalled()
  })

  it('waits as long as the receiver asks, within the longest it honours', async () => {
    let attempts = 0
    const h = harness(() => {
      attempts += 1
      return attempts === 1 ? { taken: false, retryable: true, retryAfterMs: 10_000 } : { taken: true }
    })
    h.collector.report(failure('a'), 'a')
    await h.tick()
    expect(h.timers.map((timer) => timer.ms)).toEqual([10_000])
  })

  it('pauses instead of retrying when the receiver asks for longer, and counts the batch', async () => {
    const h = harness(() => ({ taken: false, retryable: true, retryAfterMs: 120_000 }))
    h.collector.report(failure('a'), 'a')
    await h.tick()
    expect(h.timers).toEqual([])
    h.advance(FIRST_PAUSE_MS)
    h.collector.report(failure('b'), 'b')
    await h.tick()
    expect(h.bodies()).toHaveLength(1)
    h.advance(120_000)
    h.collector.report(failure('c'), 'c')
    await h.tick()
    expect(h.bodies()[1]?.exceptions?.map((item) => item.value)).toEqual(['b', 'c'])
    expect(h.bodies()[1]?.events?.[0]).toMatchObject({ name: DROPPED_EVENT, attributes: { count: '1' } })
  })

  it('retries only once, then counts the batch and pauses', async () => {
    const h = harness(() => ({ taken: false, retryable: true }))
    h.collector.report(failure('a'), 'a')
    await h.tick()
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
    expect(h.timers).toEqual([])
    expect(h.warn).toHaveBeenCalledWith(RECEIVER_UNREACHABLE)
  })

  it('does not retry what a closing page sent', async () => {
    const h = harness(() => ({ taken: false, retryable: true }))
    h.collector.report(failure('a'), 'a')
    h.collector.flush()
    await h.settle()
    expect(h.timers.filter((timer) => timer.ms === RETRY_DELAY_MS)).toEqual([])
  })

  it('sends a batch waiting for its retry at once when the page closes, and not again', async () => {
    let attempts = 0
    const h = harness(() => {
      attempts += 1
      return attempts === 1 ? { taken: false, retryable: true } : { taken: true }
    })
    h.collector.report(failure('a'), 'a')
    await h.tick()
    h.collector.flush()
    await h.settle()
    expect(h.bodies()).toHaveLength(2)
    expect(h.sent[1]?.keepalive).toBe(true)
    await h.tick()
    expect(h.bodies()).toHaveLength(2)
  })
})

describe('createCollector: never throws into the app', () => {
  it('treats a deliver that throws at once as a request that did not arrive', async () => {
    const warn = vi.fn()
    const timers: (() => void)[] = []
    const collector = createCollector({
      url: RECEIVER,
      domain: 'notes',
      meta: () => META,
      now: () => 0,
      setTimer: (run) => timers.push(run),
      warn,
      deliver: () => {
        throw new Error('no network stack')
      },
    })
    collector.report(failure('a'), 'a')
    expect(() => {
      for (const run of timers.splice(0)) run()
    }).not.toThrow()
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    // It may be retried: a retry timer is waiting, nothing escaped.
    expect(timers).toHaveLength(1)
  })

  it('treats a deliver that rejects as a request that did not arrive', async () => {
    const h = harness(() => Promise.reject(new Error('socket closed')))
    h.collector.report(failure('a'), 'a')
    await h.tick()
    await h.tick()
    expect(h.warn).toHaveBeenCalledWith(RECEIVER_UNREACHABLE)
  })

  it('reports a failure while building a request through warn, from its timer', () => {
    const warn = vi.fn()
    const timers: (() => void)[] = []
    const collector = createCollector({
      url: RECEIVER,
      domain: 'notes',
      meta: () => {
        throw new Error('no location')
      },
      now: () => 0,
      setTimer: (run) => timers.push(run),
      warn,
      deliver: async () => ({ taken: true }),
    })
    collector.report(failure('a'), 'a')
    expect(() => {
      for (const run of timers.splice(0)) run()
    }).not.toThrow()
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('no location'))
    expect(() => collector.flush()).not.toThrow()
  })
})

describe('createCollector: stop', () => {
  it('sends nothing after stop', async () => {
    const h = harness()
    h.collector.report(failure('a'), 'a')
    h.collector.stop()
    h.collector.report(failure('b'), 'b')
    h.collector.flush()
    await h.tick()
    expect(h.sent).toEqual([])
  })
})

describe('deliverByFetch', () => {
  afterEach(() => {
    vi.unstubAllGlobals()
  })

  it('posts the body as JSON, with no credentials, keeping it alive when asked', async () => {
    const fetch = vi.fn(async () => new Response('ok', { status: 202 }))
    vi.stubGlobal('fetch', fetch)
    await expect(deliverByFetch(RECEIVER, '{"meta":{}}', { keepalive: true })).resolves.toEqual({ taken: true })
    expect(fetch).toHaveBeenCalledWith(RECEIVER, {
      method: 'POST',
      body: '{"meta":{}}',
      headers: { 'content-type': 'application/json' },
      keepalive: true,
      credentials: 'omit',
      signal: expect.any(AbortSignal),
    })
  })

  it('says a busy or failing receiver may take it again, with the wait it asked for', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => new Response('slow down', { status: 429, headers: { 'retry-after': '7' } })))
    await expect(deliverByFetch(RECEIVER, '{}', { keepalive: false })).resolves.toEqual({
      taken: false,
      retryable: true,
      retryAfterMs: 7_000,
    })
    vi.stubGlobal('fetch', vi.fn(async () => new Response('no', { status: 400 })))
    await expect(deliverByFetch(RECEIVER, '{}', { keepalive: false })).resolves.toEqual({
      taken: false,
      retryable: false,
      retryAfterMs: undefined,
    })
  })

  it('says a request that never reached the receiver may be tried again', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => Promise.reject(new TypeError('Failed to fetch'))))
    await expect(deliverByFetch(RECEIVER, '{}', { keepalive: true })).resolves.toEqual({
      taken: false,
      retryable: true,
    })
  })

  it('gives up a request the receiver does not answer, and says it may be tried again', async () => {
    vi.useFakeTimers()
    try {
      // A request that ends only when it is aborted, as one on a stalled network does.
      const fetch = vi.fn(
        (_url: string, init: RequestInit) =>
          new Promise<Response>((_resolve, reject) => {
            init.signal?.addEventListener('abort', () => reject(new DOMException('aborted', 'AbortError')))
          }),
      )
      vi.stubGlobal('fetch', fetch)
      const delivery = deliverByFetch(RECEIVER, '{}', { keepalive: false })
      await vi.advanceTimersByTimeAsync(REQUEST_TIMEOUT_MS - 1)
      expect(fetch.mock.calls[0]?.[1].signal?.aborted).toBe(false)
      await vi.advanceTimersByTimeAsync(1)
      await expect(delivery).resolves.toEqual({ taken: false, retryable: true })
    } finally {
      vi.useRealTimers()
    }
  })

  it('stops waiting to give up once the receiver answered', async () => {
    vi.useFakeTimers()
    try {
      vi.stubGlobal('fetch', vi.fn(async () => new Response('ok', { status: 202 })))
      await deliverByFetch(RECEIVER, '{}', { keepalive: false })
      expect(vi.getTimerCount()).toBe(0)
    } finally {
      vi.useRealTimers()
    }
  })
})
