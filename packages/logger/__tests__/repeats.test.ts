import { describe, it, expect, vi } from 'vitest'
import {
  BATCH_DELAY_MS,
  DROPPED_EVENT,
  FIRST_PAUSE_MS,
  KEEPALIVE_BUDGET_BYTES,
  MAX_BATCH,
  MAX_KEYS,
  MAX_LINES_PER_NAME,
  MAX_QUEUE,
  REPEAT_WINDOW_MS,
  type Delivery,
} from '../src/collector.js'
import type { CollectorBody } from '../src/collector-wire.js'
import type { CollectorScope } from '../src/collector-sink.js'
import { createTelemetry } from '../src/telemetry-manager.js'
import type { TelemetryConfig } from '../src/types.js'

const NOON = Date.UTC(2026, 11, 4, 12, 0, 0)
/** Long enough for a minute to end and the timer after it to run. */
const MINUTE_AND_A_TICK = REPEAT_WINDOW_MS + BATCH_DELAY_MS

interface Sent {
  readonly body: CollectorBody
  readonly taken: boolean
  readonly at: number
}

/** Telemetry whose clock, timers, page and receiver the test drives. */
function setup(extra: Partial<TelemetryConfig> = {}, answer: () => Delivery = () => ({ taken: true })) {
  let clock = NOON
  let timers: { run: () => void; due: number }[] = []
  const sent: Sent[] = []
  const listeners = new Map<string, () => void>()
  const scope: CollectorScope = {
    addEventListener: (type, listener) => listeners.set(type, listener),
    removeEventListener: (type) => listeners.delete(type),
    document: { addEventListener: () => undefined, removeEventListener: () => undefined },
  }
  const t = createTelemetry({
    app: 'notes',
    env: 'production',
    minLevel: 'info',
    endpoint: 'https://telemetry.example.test/collect',
    release: '1',
    environment: 'prod',
    now: () => clock,
    warn: vi.fn(),
    collector: {
      scope,
      deliver: async (_url, body) => {
        const delivery = answer()
        sent.push({ body: JSON.parse(body) as CollectorBody, taken: delivery.taken, at: clock })
        return delivery
      },
      setTimer: (run, ms) => void timers.push({ run, due: clock + ms }),
    },
    ...extra,
  })
  const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 0))
  return {
    t,
    sent,
    timers: () => timers.length,
    hide: async () => {
      listeners.get('pagehide')?.()
      await settle()
    },
    /** Lets `ms` pass with every timer late, as a busy or sleeping page does. */
    jump: (ms: number) => {
      clock += ms
    },
    /** Lets `ms` pass, running each timer when it comes due. */
    pass: async (ms: number) => {
      const end = clock + ms
      for (;;) {
        const next = timers.filter((timer) => timer.due <= end).sort((a, b) => a.due - b.due)[0]
        if (next === undefined) break
        timers = timers.filter((timer) => timer !== next)
        clock = Math.max(clock, next.due)
        next.run()
        await settle()
      }
      clock = end
    },
  }
}

type Harness = ReturnType<typeof setup>

/** The log lines the receiver took, with `repeated` apart from the other details. */
const lines = (sent: readonly Sent[]) =>
  sent
    .filter((entry) => entry.taken)
    .flatMap((entry) => entry.body.logs ?? [])
    .map(({ message, context: { repeated, ...details } }) => ({ message, details, repeated }))

const repeatedOf = (sent: readonly Sent[]) => lines(sent).map((line) => line.repeated)

/**
 * How many reports the receiver knows of: each it took, how many more each
 * stood for, and what it was told was lost.
 */
function known(sent: readonly Sent[]): number {
  let total = 0
  for (const { body } of sent.filter((entry) => entry.taken)) {
    for (const item of [...(body.logs ?? []), ...(body.exceptions ?? [])]) {
      total += 1 + Number(item.context.repeated ?? 0)
    }
    for (const { name, attributes } of body.events ?? []) {
      total += name === DROPPED_EVENT ? Number(attributes.count) : 1 + Number(attributes.repeated ?? 0)
    }
  }
  return total
}

/**
 * The most log lines sent within any minute, less the time a line may wait for
 * its request: a minute starts when its line is queued, not when that goes.
 */
function busiestMinute(sent: readonly Sent[]): number {
  const minute = REPEAT_WINDOW_MS - BATCH_DELAY_MS
  const times = sent.flatMap((entry) => (entry.body.logs ?? []).map(() => entry.at))
  return Math.max(...times.map((from) => times.filter((at) => at >= from && at < from + minute).length))
}

/** Makes `copies` of each of `count` names, a batch of names at a time so that the queue has room. */
async function manyNames(h: Harness, count: number, copies: number): Promise<void> {
  for (let i = 0; i < count; i += 1) {
    for (let copy = 0; copy < copies; copy += 1) h.t.warn(`slow_${i}`)
    if (i % MAX_BATCH === MAX_BATCH - 1) await h.pass(BATCH_DELAY_MS)
  }
}

describe('what counts as the same log line', () => {
  it('sends the same name with other details as a line of its own', async () => {
    const h = setup()
    h.t.warn('note_sync_slow', { note_id: 'a' })
    h.t.warn('note_sync_slow', { note_id: 'b' })
    await h.pass(BATCH_DELAY_MS)
    expect(lines(h.sent)).toEqual([
      { message: 'note_sync_slow', details: { note_id: 'a' }, repeated: undefined },
      { message: 'note_sync_slow', details: { note_id: 'b' }, repeated: undefined },
    ])
  })

  it('does not care in which order the details were given', async () => {
    const h = setup()
    h.t.warn('note_sync_slow', { note_id: 'a', reason: 'large' })
    h.t.warn('note_sync_slow', { reason: 'large', note_id: 'a' })
    await h.pass(BATCH_DELAY_MS)
    expect(lines(h.sent)).toHaveLength(1)
  })

  it('leaves out the ids of the trace a line is about, and sends the last copy’s own', async () => {
    let call = 0
    const h = setup({ policy: { describeError: () => ({ context: { trace_id: `trace-${call++}` } }) } })
    for (let i = 0; i < 3; i += 1) {
      h.t.error('note_save_failed', { note_id: 'a', work_trace_id: `work-${i}` }, new Error('no'))
    }
    await h.pass(MINUTE_AND_A_TICK)
    expect(lines(h.sent)).toEqual([
      {
        message: 'note_save_failed',
        details: { note_id: 'a', work_trace_id: 'work-0', trace_id: 'trace-0' },
        repeated: undefined,
      },
      {
        message: 'note_save_failed',
        details: { note_id: 'a', work_trace_id: 'work-2', trace_id: 'trace-2' },
        repeated: '1',
      },
    ])
  })

  it('tells lines apart by what their error says, not by the screen the app adds', async () => {
    let screen = 'notes'
    const h = setup({
      context: () => ({ screen }),
      policy: { describeError: (error) => ({ context: { code: (error as Error).message } }) },
    })
    h.t.error('note_save_failed', {}, new Error('unavailable'))
    h.t.error('note_save_failed', {}, new Error('not_found'))
    screen = 'home'
    h.t.error('note_save_failed', {}, new Error('not_found'))
    await h.pass(BATCH_DELAY_MS)
    expect(lines(h.sent).map((line) => line.details.code)).toEqual(['unavailable', 'not_found'])
  })
})

describe('the count of a repeated report', () => {
  it('goes with the last copy when the minute ends: 5 copies are a line, then one with 3 more', async () => {
    const h = setup()
    for (let i = 0; i < 5; i += 1) h.t.warn('note_sync_slow', { note_id: 'a' })
    await h.pass(REPEAT_WINDOW_MS - 1)
    expect(repeatedOf(h.sent)).toEqual([undefined])
    await h.pass(BATCH_DELAY_MS + 1)
    expect(repeatedOf(h.sent)).toEqual([undefined, '3'])
    expect(known(h.sent)).toBe(5)
  })

  it('is left out when the last copy is the only one: 2 copies are two lines', async () => {
    const h = setup()
    h.t.warn('note_sync_slow', { note_id: 'a' })
    await h.pass(1_000)
    h.t.warn('note_sync_slow', { note_id: 'a' })
    await h.pass(MINUTE_AND_A_TICK)
    expect(repeatedOf(h.sent)).toEqual([undefined, undefined])
    // The line keeps the time it was made, not the time it went.
    expect(h.sent[1]?.body.logs?.[0]?.timestamp).toBe('2026-12-04T12:00:01.000Z')
  })

  it('starts a new minute as it goes, so a steady repeat is one line a minute', async () => {
    const h = setup()
    const made = 10 * 60
    for (let i = 0; i < made; i += 1) {
      h.t.warn('note_sync_slow', { note_id: 'a' })
      await h.pass(1_000)
    }
    expect(busiestMinute(h.sent)).toBe(1)
    // One at the start, and one as each of the ten minutes ends.
    await h.pass(MINUTE_AND_A_TICK)
    expect(lines(h.sent)).toHaveLength(11)
    expect(known(h.sent)).toBe(made)
  })

  it('goes for exceptions and events too, with no limit on how many events differ', async () => {
    const h = setup()
    for (let i = 0; i < 3; i += 1) {
      h.t.exception(new TypeError('cannot read items'), { source: 'render' }, 'same')
      h.t.event('rpc_failed', { code: 'unavailable' })
    }
    for (let i = 0; i <= MAX_LINES_PER_NAME; i += 1) h.t.event('page_changed', {}, `page-${i}`)
    await h.pass(MINUTE_AND_A_TICK)
    const events = h.sent.flatMap((entry) => entry.body.events ?? [])
    const exceptions = h.sent.flatMap((entry) => entry.body.exceptions ?? [])
    expect(events.filter((event) => event.name === 'page_changed')).toHaveLength(MAX_LINES_PER_NAME + 1)
    expect(
      events.filter((event) => event.name === 'rpc_failed').map((event) => event.attributes.repeated),
    ).toEqual([undefined, '1'])
    expect(exceptions.map((item) => item.context.repeated)).toEqual([undefined, '1'])
  })

  it('goes when the page is hidden or closed inside the minute', async () => {
    const h = setup()
    for (let i = 0; i < 4; i += 1) h.t.warn('note_sync_slow', { note_id: 'a' })
    await h.pass(BATCH_DELAY_MS)
    await h.hide()
    expect(repeatedOf(h.sent)).toEqual([undefined, '2'])
    // The page came back, and counts again.
    h.t.warn('note_sync_slow', { note_id: 'a' })
    await h.pass(MINUTE_AND_A_TICK)
    expect(known(h.sent)).toBe(5)
  })

  it('asks for no timer once nothing is counted', async () => {
    const h = setup()
    h.t.warn('note_sync_slow', { note_id: 'a' })
    h.t.warn('note_sync_slow', { note_id: 'a' })
    await h.pass(2 * MINUTE_AND_A_TICK)
    expect(h.timers()).toBe(0)
  })
})

describe('the most lines of one name in a minute', () => {
  const slow = (h: Harness, n: number) => h.t.warn('note_sync_slow', { note_id: `n${n}` })

  it('sends 10 different lines, then the 11th alone when the minute ends', async () => {
    const h = setup()
    for (let i = 0; i <= MAX_LINES_PER_NAME; i += 1) slow(h, i)
    await h.pass(BATCH_DELAY_MS)
    expect(lines(h.sent)).toHaveLength(MAX_LINES_PER_NAME)
    await h.pass(REPEAT_WINDOW_MS)
    expect(lines(h.sent).slice(MAX_LINES_PER_NAME)).toEqual([
      { message: 'note_sync_slow', details: { note_id: `n${MAX_LINES_PER_NAME}` }, repeated: undefined },
    ])
  })

  it('counts each level and each name apart', async () => {
    const h = setup()
    for (let i = 0; i < MAX_LINES_PER_NAME; i += 1) slow(h, i)
    h.t.info('note_sync_slow', { note_id: 'x' })
    h.t.warn('note_open_slow', { note_id: 'x' })
    await h.pass(BATCH_DELAY_MS)
    expect(lines(h.sent)).toHaveLength(MAX_LINES_PER_NAME + 2)
  })

  it('sends the last of 1,000 different lines, saying how many more there were', async () => {
    const h = setup()
    for (let i = 0; i < 1_000; i += 1) slow(h, i)
    await h.pass(MINUTE_AND_A_TICK)
    expect(lines(h.sent)).toHaveLength(MAX_LINES_PER_NAME + 1)
    expect(lines(h.sent).at(-1)).toEqual({
      message: 'note_sync_slow',
      details: { note_id: 'n999' },
      repeated: '989',
    })
    expect(known(h.sent)).toBe(1_000)
  })

  it('sends no more in any minute and loses no count, however long repeats and new lines go on', async () => {
    const h = setup()
    let made = 0
    for (let second = 0; second < 5 * 60; second += 1) {
      // Twelve lines that come back, and one that never does.
      for (let i = 0; i < 12; i += 1) slow(h, i)
      slow(h, 1_000 + second)
      made += 13
      await h.pass(1_000)
    }
    expect(busiestMinute(h.sent)).toBe(MAX_LINES_PER_NAME)
    await h.pass(4 * MINUTE_AND_A_TICK)
    expect(known(h.sent)).toBe(made)
    expect(h.timers()).toBe(0)
  })

  it('says every count when the page closes, whatever the limit', async () => {
    const h = setup()
    for (let copy = 0; copy < 3; copy += 1) for (let i = 0; i < 25; i += 1) slow(h, i)
    await h.hide()
    expect(known(h.sent)).toBe(75)
  })

  it('counts the last line past the limit with its own copies when one of them went meanwhile', async () => {
    const h = setup()
    for (let i = 0; i <= MAX_LINES_PER_NAME; i += 1) slow(h, i)
    // The minute ended and no timer has run yet: the line that was past the limit goes by itself.
    h.jump(REPEAT_WINDOW_MS)
    slow(h, MAX_LINES_PER_NAME)
    await h.pass(2 * MINUTE_AND_A_TICK)
    expect(known(h.sent)).toBe(MAX_LINES_PER_NAME + 2)
    expect(h.timers()).toBe(0)
  })
})

describe('no count is lost to the sender’s own limits', () => {
  it('sends every count of 200 names repeated in one minute, over several requests', async () => {
    const h = setup()
    await manyNames(h, MAX_KEYS, 3)
    const before = h.sent.length
    await h.pass(REPEAT_WINDOW_MS + (MAX_KEYS / MAX_BATCH) * BATCH_DELAY_MS)
    expect(h.sent.length - before).toBeGreaterThan(1)
    expect(Math.max(...h.sent.map((entry) => entry.body.logs?.length ?? 0))).toBe(MAX_BATCH)
    expect(h.sent.flatMap((entry) => entry.body.events ?? [])).toEqual([])
    expect(known(h.sent)).toBe(3 * MAX_KEYS)
  })

  it('leaves the queue’s room to new reports: counts only fill what a request has left', async () => {
    const h = setup()
    await manyNames(h, 5 * MAX_BATCH, 2)
    await h.pass(REPEAT_WINDOW_MS - 5 * BATCH_DELAY_MS)
    for (let i = 0; i < MAX_QUEUE; i += 1) h.t.error(`new_${i}_failed`)
    await h.pass(REPEAT_WINDOW_MS)
    expect(h.sent.flatMap((entry) => entry.body.events ?? [])).toEqual([])
    expect(known(h.sent)).toBe(10 * MAX_BATCH + MAX_QUEUE)
  })

  it('sends the count of a name pushed out of the full table', async () => {
    const h = setup()
    for (let i = 0; i < 3; i += 1) h.t.warn('first_slow')
    for (let i = 0; i < MAX_KEYS; i += 1) {
      h.t.event('page_changed', {}, `page-${i}`)
      if (i % MAX_BATCH === MAX_BATCH - 1) await h.pass(BATCH_DELAY_MS)
    }
    // The full table pushed it out behind a full request.
    await h.pass(BATCH_DELAY_MS)
    const first = lines(h.sent).filter((line) => line.message === 'first_slow')
    expect(first.map((line) => line.repeated)).toEqual([undefined, '1'])
    // It went as the table filled, before its minute was over.
    expect(h.sent.at(-1)?.at).toBeLessThan(NOON + REPEAT_WINDOW_MS)
    expect(known(h.sent)).toBe(3 + MAX_KEYS)
  })

  it('keeps counts while sending is paused, and says exactly how many were lost', async () => {
    let taking = false
    const h = setup({}, () => ({ taken: taking }))
    let made = 0
    const make = (name: string, copies: number) => {
      for (let i = 0; i < copies; i += 1) h.t.warn(name)
      made += copies
    }
    make('note_sync_slow', 5)
    await h.pass(BATCH_DELAY_MS)
    make('note_open_slow', 4)
    await h.pass(REPEAT_WINDOW_MS)
    make('note_open_slow', 2)
    taking = true
    await h.pass(4 * FIRST_PAUSE_MS + 2 * MINUTE_AND_A_TICK)
    make('note_close_slow', 1)
    await h.pass(BATCH_DELAY_MS)
    expect(known(h.sent)).toBe(made)
  })

  it('counts a lost line as itself and every copy it stood for', async () => {
    let taking = true
    const h = setup({}, () => ({ taken: taking }))
    for (let i = 0; i < 8; i += 1) h.t.warn('note_sync_slow')
    await h.pass(BATCH_DELAY_MS)
    taking = false
    await h.pass(REPEAT_WINDOW_MS)
    // The line that stood for 7 was refused.
    expect(h.sent).toHaveLength(2)
    taking = true
    await h.pass(FIRST_PAUSE_MS)
    h.t.warn('note_open_slow')
    await h.pass(BATCH_DELAY_MS)
    expect(h.sent.at(-1)?.body.events?.[0]?.attributes).toEqual({ count: '7' })
    expect(known(h.sent)).toBe(9)
  })

  it('counts what a closing page cannot fit by what each line stood for', async () => {
    const h = setup()
    const long = 'lorem ipsum '.repeat(25)
    const details = Object.fromEntries(Array.from({ length: 30 }, (_, i) => [`k${i}`, long]))
    for (let copy = 0; copy < 3; copy += 1) for (let i = 0; i < 9; i += 1) h.t.warn(`slow_${i}`, details)
    await h.hide()
    const bytes = h.sent.map((entry) => new TextEncoder().encode(JSON.stringify(entry.body)).byteLength)
    expect(bytes.reduce((sum, size) => sum + size, 0)).toBeLessThanOrEqual(KEEPALIVE_BUDGET_BYTES)
    // The page stayed: what no closing request could say goes with the next one.
    h.t.warn('note_open_slow')
    await h.pass(BATCH_DELAY_MS)
    expect(known(h.sent)).toBe(28)
  })

  it('does not take an app’s own `repeated` detail for a count', async () => {
    let taking = false
    const h = setup({}, () => ({ taken: taking }))
    h.t.warn('note_sync_slow', { repeated: 'often' })
    await h.pass(BATCH_DELAY_MS)
    taking = true
    await h.pass(FIRST_PAUSE_MS)
    h.t.warn('note_open_slow')
    await h.pass(BATCH_DELAY_MS)
    expect(h.sent.at(-1)?.body.events?.[0]?.attributes).toEqual({ count: '1' })
  })

  it.each(Array.from({ length: 25 }, (_, seed) => seed + 1))(
    'adds up to exactly what happened, whatever happens in between (seed %i)',
    async (seed) => {
      let state = seed
      /** A whole number below `below`, the same ones for the same seed. */
      const pick = (below: number): number => {
        state = (state * 48_271) % 2_147_483_647
        return state % below
      }
      let receiver: Delivery = { taken: true }
      const h = setup({}, () => receiver)
      let made = 0
      for (let step = 0; step < 300; step += 1) {
        const copies = 1 + pick(6)
        for (let copy = 0; copy < copies; copy += 1) {
          const kind = pick(10)
          if (kind === 0) h.t.exception(new Error(`e${pick(4)}`), { source: 'render' }, `e${pick(4)}`)
          else if (kind === 1) h.t.event('rpc_failed', { code: 'unavailable' }, `rpc-${pick(4)}`)
          else if (kind < 5) h.t.warn(`slow_${pick(260)}`)
          else h.t.warn('note_sync_slow', { note_id: `n${pick(40)}` })
          made += 1
        }
        const next = pick(40)
        if (next === 0) receiver = { taken: false }
        else if (next === 1) receiver = { taken: false, retryable: true }
        else if (next < 8) receiver = { taken: true }
        else if (next === 8) await h.hide()
        else if (next === 9) await h.t.flush()
        await h.pass(pick(4_000))
      }
      receiver = { taken: true }
      await h.pass(10 * REPEAT_WINDOW_MS)
      // One more request says what was lost before the receiver came back.
      h.t.error('last_failed')
      await h.pass(MINUTE_AND_A_TICK)
      expect(known(h.sent)).toBe(made + 1)
      expect(h.timers()).toBe(0)
    },
  )

  it('sends nothing more once stopped', async () => {
    const h = setup()
    h.t.warn('note_sync_slow')
    h.t.warn('note_sync_slow')
    h.t.stop()
    await h.pass(2 * MINUTE_AND_A_TICK)
    expect(h.sent).toEqual([])
    expect(h.timers()).toBe(0)
  })
})

describe('exceptions whose words change every time', () => {
  type Thrown = { value: string; repeated: string | undefined }
  const thrown = (sent: readonly Sent[]): Thrown[] =>
    sent
      .flatMap((entry) => entry.body.exceptions ?? [])
      .map((item) => ({ value: item.value, repeated: item.context.repeated }))
  /** An error of `name` thrown at `line` of one script, with `value` for its message. */
  const failure = (value: string, name = 'TypeError', line = 12): Error => {
    const error = new Error(value)
    error.name = name
    error.stack = `${name}: ${value}\n    at save (https://notes.example.test/app.js:${line}:5)`
    return error
  }

  it('sends 10, then the last of the others as the minute ends, saying how many more there were', async () => {
    const h = setup()
    for (let i = 0; i < 15; i += 1) h.t.exception(failure(`no note n-${i}`), { source: 'render' })
    await h.pass(BATCH_DELAY_MS)
    expect(thrown(h.sent)).toHaveLength(MAX_LINES_PER_NAME)
    await h.pass(MINUTE_AND_A_TICK)
    expect(thrown(h.sent).slice(MAX_LINES_PER_NAME)).toEqual([{ value: 'no note n-14', repeated: '4' }])
  })

  it('cannot flood the receiver, and what is sent adds up to what happened', async () => {
    const h = setup()
    const made = 6_000
    for (let i = 0; i < made; i += 1) {
      h.t.exception(failure(`no note n-${i}`))
      await h.pass(100)
    }
    await h.pass(MINUTE_AND_A_TICK)
    const reports = thrown(h.sent)
    expect(reports.length).toBeLessThanOrEqual(110)
    expect(reports.reduce((sum, { repeated }) => sum + 1 + Number(repeated ?? 0), 0)).toBe(made)
  })

  it('hold back no other: another type, source or place each has 10 of its own', async () => {
    const h = setup()
    for (let i = 0; i < 50; i += 1) h.t.exception(failure(`no note n-${i}`), { source: 'render' })
    h.t.exception(failure('no note n-1', 'RangeError'), { source: 'render' })
    h.t.exception(failure('no note n-1', 'TypeError', 40), { source: 'render' })
    h.t.exception(failure('no note n-1'), { source: 'window_error' })
    h.t.exception('a thrown text has no place')
    await h.pass(BATCH_DELAY_MS)
    expect(thrown(h.sent)).toHaveLength(MAX_LINES_PER_NAME + 4)
  })
})
