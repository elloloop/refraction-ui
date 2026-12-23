import { describe, it, expect, vi } from 'vitest'
import { createTelemetry } from '../src/telemetry-manager.js'
import { createMockSink } from '../src/mock-sink.js'
import { REFUSED_KEYS_FIELD, REFUSED_NAME } from '../src/policy.js'
import type { TelemetryConfig, TelemetryPolicy, TelemetrySink } from '../src/types.js'

/** A policy shaped like an app's: names are snake_case, these keys may not leave. */
const FORBIDDEN = new Set(['email', 'token', 'source'])
const appPolicy: TelemetryPolicy = {
  checkName: (name) => /^[a-z][a-z0-9_]*$/.test(name),
  refusedAs: (key) =>
    /^[a-z][a-z0-9_]*$/.test(key) ? (FORBIDDEN.has(key) ? key : undefined) : 'malformed_key',
  ignore: (error) => error instanceof Error && error.name === 'AbortError',
  ignoreMessages: [/^ResizeObserver loop/],
}

function setup(extra: Partial<TelemetryConfig> = {}) {
  const warn = vi.fn()
  const t = createTelemetry({
    app: 'test-app',
    env: 'production',
    minLevel: 'debug',
    policy: appPolicy,
    context: () => ({ screen: 'notes', client: 'web' }),
    now: () => 1_000,
    warn,
    ...extra,
  })
  const sink = createMockSink()
  t.addSink(sink)
  return { t, sink, warn }
}

describe('policy: attributes', () => {
  it('leaves refused keys out and lists them, sorted, last', () => {
    const { t, sink } = setup()
    t.info('notes_saved', { token: 't', note_id: 'n1', email: 'a@b.co', 'Bad Key': 'x' })
    expect(sink.logs[0].context).toEqual({
      note_id: 'n1',
      [REFUSED_KEYS_FIELD]: 'email,malformed_key,token',
      screen: 'notes',
      client: 'web',
    })
    expect(Object.keys(sink.logs[0].context)).toEqual([
      'note_id',
      REFUSED_KEYS_FIELD,
      'screen',
      'client',
    ])
  })

  it('turns values into text and leaves out null and undefined', () => {
    const { t, sink } = setup()
    t.info('call_slow', { attempt: 3, retried: true, room_id: null, extra: undefined })
    expect(sink.logs[0].context).toEqual({
      attempt: '3',
      retried: 'true',
      screen: 'notes',
      client: 'web',
    })
  })

  it('scrubs every value and cuts it to the longest a record carries', () => {
    const { t, sink } = setup({ policy: { ...appPolicy, maxValueLength: 20 } })
    t.info('call_failed', { detail: 'mail pat@example.com now', long: 'x'.repeat(50) })
    expect(sink.logs[0].context.detail).toBe('mail redacted now')
    expect(sink.logs[0].context.long).toHaveLength(20)
  })

  it('applies to a child logger’s bound context: no path skips the policy', () => {
    const { t, sink } = setup()
    t.child({ email: 'pat@example.com', feature: 'notes' }).warn('notes_sync_slow')
    expect(sink.logs[0].context).toEqual({
      feature: 'notes',
      [REFUSED_KEYS_FIELD]: 'email',
      screen: 'notes',
      client: 'web',
    })
  })

  it('lists a refused key even when its value is empty', () => {
    const { t, sink } = setup()
    t.info('notes_saved', { email: undefined, note_id: 'n1' })
    expect(sink.logs[0].context[REFUSED_KEYS_FIELD]).toBe('email')
  })

  it('applies the key check to a child logger’s bound context on exceptions too', () => {
    const { t, sink } = setup()
    t.child({ email: 'pat@example.com', feature: 'notes' }).exception(new Error('x'), { source: 'render' })
    expect(sink.exceptions[0].context).toEqual({
      screen: 'notes',
      client: 'web',
      feature: 'notes',
      [REFUSED_KEYS_FIELD]: 'email',
      source: 'render',
    })
  })

  it('applies to events and spans', () => {
    const { t, sink } = setup()
    t.event('rpc_failed', { email: 'x', code: 'unavailable' })
    t.startSpan('load', { token: 'abc' }).end()
    expect(sink.events[0].attributes).toEqual({
      code: 'unavailable',
      [REFUSED_KEYS_FIELD]: 'email',
      screen: 'notes',
      client: 'web',
    })
    expect(sink.spans[0].context).toEqual({
      [REFUSED_KEYS_FIELD]: 'token',
      screen: 'notes',
      client: 'web',
    })
  })
})

describe('policy: names and messages', () => {
  it('sends a refused log name as REFUSED_NAME with only the base context, and warns', () => {
    const { t, sink, warn } = setup()
    t.warn('Saving failed for pat@example.com', { note_id: 'n1' })
    expect(sink.logs[0].message).toBe(REFUSED_NAME)
    expect(sink.logs[0].context).toEqual({ screen: 'notes', client: 'web' })
    expect(sink.logs[0].key).toBe(`log|warn|${REFUSED_NAME}|[]`)
    expect(warn).toHaveBeenCalledTimes(1)
  })

  it('scrubs a message the policy allows', () => {
    const { t, sink } = setup({ policy: {} })
    t.error('failed for pat@example.com')
    expect(sink.logs[0].message).toBe('failed for redacted')
  })

  it('scrubs the message of the error a span ended with', () => {
    const { t, sink } = setup()
    t.startSpan('load').end({ error: new TypeError('no row for pat@example.com') })
    expect(sink.spans[0].error).toEqual({ name: 'TypeError', message: 'no row for redacted' })
  })
})

describe('policy: a log line about an error', () => {
  const traced: TelemetryPolicy = {
    ...appPolicy,
    describeError: (error) =>
      error instanceof Error && error.message === 'call failed' ? { context: { trace_id: 'abc123' } } : undefined,
  }

  it('adds what describeError says of the error after the base context, and not its message', () => {
    const { t, sink } = setup({ policy: traced })
    t.error('notes_save_failed', { note_id: 'n1' }, new Error('call failed'))
    expect(Object.entries(sink.logs[0].context)).toEqual([
      ['note_id', 'n1'],
      ['screen', 'notes'],
      ['client', 'web'],
      ['trace_id', 'abc123'],
    ])
  })

  it('drops the error with a refused name', () => {
    const { t, sink } = setup({ policy: traced })
    t.error('Save failed!', { note_id: 'n1' }, new Error('call failed'))
    expect(sink.logs[0].context).toEqual({ screen: 'notes', client: 'web' })
  })
})

describe('policy: merge orders', () => {
  it('logs and events: the base context wins over a caller’s keys', () => {
    const { t, sink } = setup()
    t.info('notes_saved', { screen: 'forged' })
    t.event('rpc_failed', { client: 'forged' })
    expect(sink.logs[0].context.screen).toBe('notes')
    expect(sink.events[0].attributes.client).toBe('web')
  })

  it('exceptions: base, then the caller’s context, then what describeError adds', () => {
    const { t, sink } = setup({
      policy: {
        ...appPolicy,
        describeError: () => ({ context: { trace_id: 'from-describe', source: 'described' } }),
      },
    })
    t.exception(new Error('x'), { screen: 'caller', source: 'render' })
    expect(sink.exceptions[0].context).toEqual({
      screen: 'caller',
      client: 'web',
      source: 'described',
      trace_id: 'from-describe',
    })
    expect(Object.keys(sink.exceptions[0].context)).toEqual(['screen', 'client', 'source', 'trace_id'])
  })
})

describe('policy: exceptions', () => {
  it('names the type, scrubs the value, parses frames and keys the failure', () => {
    const { t, sink } = setup()
    const error = new TypeError('cannot read items of pat@example.com')
    error.stack = [
      'TypeError: cannot read items',
      '    at renderRow (https://app.example.test/chunk.js?token=abc:10:20)',
    ].join('\n')
    t.exception(error, { source: 'window_error' })
    const record = sink.exceptions[0]
    expect(record.type).toBe('TypeError')
    expect(record.value).toBe('cannot read items of redacted')
    expect(record.frames).toEqual([
      {
        filename: 'https://app.example.test/chunk.js?token=redacted',
        function: 'renderRow',
        lineno: 10,
        colno: 20,
      },
    ])
    expect(record.key).toBe(
      'TypeError|cannot read items of redacted|window_error|https://app.example.test/chunk.js?token=redacted|10',
    )
  })

  it('scrubs a described type and the base context', () => {
    const { t, sink } = setup({
      policy: { ...appPolicy, describeError: () => ({ type: 'Failed for pat@example.com' }) },
      context: () => ({ screen: 'mail pat@example.com' }),
    })
    t.exception(new Error('x'))
    expect(sink.exceptions[0].type).toBe('Failed for redacted')
    expect(sink.exceptions[0].context.screen).toBe('mail redacted')
  })

  it('takes the caller’s key when given, scrubbed', () => {
    const { t, sink } = setup()
    t.exception(new Error('x'), {}, 'my-key pat@example.com')
    t.event('rpc_failed', {}, 'svc pat@example.com')
    expect(sink.exceptions[0].key).toBe('my-key redacted')
    expect(sink.events[0].key).toBe('rpc_failed|svc redacted')
  })

  it('names a string and an unknown value', () => {
    const { t, sink } = setup()
    t.exception('plain words')
    t.exception({ odd: true })
    expect(sink.exceptions.map((e) => [e.type, e.value])).toEqual([
      ['string', 'plain words'],
      ['unknown', ''],
    ])
  })

  it('keeps an exception’s source although the policy refuses it elsewhere, and scrubs the context', () => {
    const { t, sink } = setup()
    t.exception(new Error('x'), { source: 'render', digest: 'mail pat@example.com' })
    expect(sink.exceptions[0].context.source).toBe('render')
    expect(sink.exceptions[0].context.digest).toBe('mail redacted')
    expect(sink.exceptions[0].context[REFUSED_KEYS_FIELD]).toBeUndefined()
  })

  it('applies refused keys to an exception’s own context too, as an error boundary passes it', () => {
    const { t, sink } = setup()
    t.exception(new Error('x'), { source: 'render', email: 'ada@example.com', note_id: 'n1' })
    expect(sink.exceptions[0].context).toMatchObject({ source: 'render', note_id: 'n1', [REFUSED_KEYS_FIELD]: 'email' })
    expect(JSON.stringify(sink.exceptions[0])).not.toContain('ada')
  })

  it('reports nothing for an ignored error or message', () => {
    const { t, sink } = setup()
    const abort = new Error('aborted')
    abort.name = 'AbortError'
    t.exception(abort)
    t.exception(new Error('ResizeObserver loop completed with undelivered notifications.'))
    expect(sink.exceptions).toEqual([])
  })

  it('uses describeError’s type and value, scrubbed all the same', () => {
    const { t, sink } = setup({
      policy: {
        ...appPolicy,
        describeError: () => ({ type: 'ServiceError', value: 'transient (unavailable) pat@example.com' }),
      },
    })
    t.exception(new Error('the server said: hello pat'))
    expect(sink.exceptions[0].type).toBe('ServiceError')
    expect(sink.exceptions[0].value).toBe('transient (unavailable) redacted')
  })
})

describe('sampling and keys', () => {
  it('never samples exceptions or events', () => {
    const { t, sink } = setup({ sampleRate: 0 })
    t.info('notes_saved')
    t.exception(new Error('x'))
    t.event('rpc_failed')
    expect(sink.logs).toEqual([])
    expect(sink.exceptions).toHaveLength(1)
    expect(sink.events).toHaveLength(1)
  })

  it('samples per level when `sample` names it', () => {
    const { t, sink } = setup({ sample: { debug: 0, info: 1 }, sampleRate: 0 })
    t.debug('dropped_line')
    t.info('kept_line')
    t.warn('dropped_by_rate')
    expect(sink.logs.map((l) => l.message)).toEqual(['kept_line'])
  })

  it('keys an event by its name and the caller’s key', () => {
    const { t, sink } = setup()
    t.event('rpc_failed', {}, 'svc/method/unavailable')
    t.event('session_ended')
    expect(sink.events.map((e) => e.key)).toEqual([
      'rpc_failed|svc/method/unavailable',
      'session_ended|session_ended',
    ])
  })
})

describe('review follow-ups', () => {
  it('drops a span whose start time could not be read', () => {
    let calls = 0
    const { t, sink } = setup({
      now: () => {
        calls += 1
        if (calls === 1) throw new Error('clock unavailable')
        return 5_000
      },
    })
    t.startSpan('load').end()
    expect(sink.spans).toEqual([])
  })

  it('keeps refused_keys for the policy alone on exceptions', () => {
    const { t, sink } = setup()
    t.exception(new Error('x'), { refused_keys: 'forged' })
    t.child({ email: 'x' }).exception(new Error('y'), { refused_keys: 'hidden' })
    expect(sink.exceptions[0].context[REFUSED_KEYS_FIELD]).toBeUndefined()
    expect(sink.exceptions[1].context[REFUSED_KEYS_FIELD]).toBe('email')
  })

  it('scrubs keys without cutting them, so two long keys stay distinct', () => {
    const { t, sink } = setup()
    const long = 'k'.repeat(400)
    t.event('rpc_failed', {}, `${long}-a`)
    t.event('rpc_failed', {}, `${long}-b`)
    expect(sink.events[0].key).not.toBe(sink.events[1].key)
    expect(sink.events[0].key.endsWith('-a')).toBe(true)
  })

  it('warns once and sends nothing for an endpoint without release and environment', () => {
    const { t, warn } = setup({ endpoint: 'https://collector.example/collect' })
    expect(warn).toHaveBeenCalledTimes(1)
    expect(warn.mock.calls[0][0]).toContain('without `release` and `environment`')
    expect(t.sinks).not.toContain('collector')
  })
})

describe('stop', () => {
  it('stops every sink once, and every method becomes a no-op', async () => {
    const { t, sink } = setup()
    t.stop()
    t.stop()
    t.error('after_stop')
    t.exception(new Error('x'))
    t.event('rpc_failed')
    t.addSink(createMockSink('late'))
    await t.flush()
    expect(sink.stopCalls).toBe(1)
    expect(sink.logs).toEqual([])
    expect(sink.exceptions).toEqual([])
    expect(sink.events).toEqual([])
    expect(t.sinks).toEqual([])
  })
})

describe('never throws into the app', () => {
  it('reports a failing base context through warn instead of throwing', () => {
    const { t, sink, warn } = setup({
      context: () => {
        throw new Error('no location')
      },
    })
    expect(() => t.error('notes_failed')).not.toThrow()
    expect(sink.logs).toEqual([])
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('no location'))
  })

  it('does not throw when the warning channel itself throws', () => {
    const { t } = setup({
      warn: () => {
        throw new Error('console gone')
      },
      context: () => {
        throw new Error('no location')
      },
    })
    expect(() => t.error('notes_failed')).not.toThrow()
    expect(() => t.warn('Not A Name')).not.toThrow()
  })

  it('keeps delivering to the other sinks when one throws', () => {
    const { t, sink, warn } = setup()
    const broken: TelemetrySink = {
      name: 'broken',
      log() {
        throw new Error('disk full')
      },
      span() {},
      async flush() {},
    }
    t.removeSink(sink.name)
    t.addSink(broken)
    t.addSink(sink)
    t.error('notes_failed')
    expect(sink.logs).toHaveLength(1)
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('disk full'))
  })
})

describe('second review: what an exception carries', () => {
  it('does not read the error’s message as stack frames', () => {
    const { t, sink } = setup()
    const error = new Error('boom\n    at Bearer sk_live_abc123:1:2')
    error.stack = `Error: boom\n    at Bearer sk_live_abc123:1:2\n    at render (https://app.test/main.js:10:5)`
    t.exception(error)
    expect(sink.exceptions[0].frames.map((frame) => frame.filename)).toEqual(['https://app.test/main.js'])
    expect(JSON.stringify(sink.exceptions[0])).not.toContain('sk_live')
  })

  it('cleans a frame’s file name through the policy’s scrubber and cuts it short', () => {
    const { t, sink } = setup({
      policy: { ...appPolicy, scrub: (text) => text.replace(/internal-host/g, 'host'), maxValueLength: 40 },
    })
    const error = new Error('x')
    error.stack = `Error: x\n    at f (https://internal-host.test/${'a'.repeat(80)}.js:1:2)`
    t.exception(error)
    const [frame] = sink.exceptions[0].frames
    expect(frame?.filename).not.toContain('internal-host')
    expect(frame?.filename.length).toBeLessThanOrEqual(40)
  })

  it('reports an error whose message is not text', () => {
    const { t, sink } = setup()
    const error = new Error('x')
    ;(error as unknown as { message: unknown }).message = { toString: () => 'mail pat@example.com failed' }
    t.exception(error)
    expect(sink.exceptions[0].value).toBe('mail redacted failed')
  })

  it('reports an error whose message cannot be read, and never throws into the app', () => {
    const { t, sink } = setup()
    // Reading the message throws the error itself, so every attempt to describe it throws again.
    const error = new Error('x')
    Object.defineProperty(error, 'message', {
      get() {
        throw error
      },
    })
    expect(() => t.exception(error)).not.toThrow()
    expect(sink.exceptions[0].value).toBe('')
  })

  it('does not throw into the app when a sink throws an error whose message cannot be read', () => {
    const { t } = setup()
    const hostile = new Error('x')
    Object.defineProperty(hostile, 'message', {
      get() {
        throw hostile
      },
    })
    const sink: TelemetrySink = {
      name: 'hostile',
      log: () => {
        throw hostile
      },
      flush: async () => undefined,
    }
    t.addSink(sink)
    expect(() => t.info('note_saved')).not.toThrow()
  })

  it('scrubs attribute keys', () => {
    const { t, sink } = setup({ policy: {} })
    t.info('note_saved', { 'mail pat@example.com': 'v' })
    expect(Object.keys(sink.logs[0].context)).toContain('mail redacted')
    expect(JSON.stringify(sink.logs[0])).not.toContain('pat@example.com')
  })

  it('scrubs a huge message quickly, and still cuts it short', () => {
    const { t, sink } = setup()
    const started = performance.now()
    t.exception(new Error(`mail pat@example.com ${'x'.repeat(2_000_000)}`))
    expect(performance.now() - started).toBeLessThan(1_000)
    // Only the first 16 KB is scrubbed; the cut is far past what the record keeps.
    expect(sink.exceptions[0].value.startsWith('mail redacted x')).toBe(true)
    expect(sink.exceptions[0].value.length).toBe(300)
  })

  it('redacts the word a cut before scrubbing split, so no part of it leaks', () => {
    const { t, sink } = setup()
    // The big redaction pulls the end of the scrubbed text into what the record keeps.
    t.exception(new Error(`https://a.example/?token=${'x'.repeat(16_345)} alice@example.com`))
    expect(sink.exceptions[0].value).not.toContain('alice')
  })

  it('never lets a caller forge refused_keys, from a child’s context or a log’s', () => {
    const { t, sink } = setup()
    t.child({ refused_keys: 'none' }).exception(new Error('x'), { source: 'render', email: 'a@b.co' })
    t.child({ refused_keys: 'none' }).info('note_saved', { refused_keys: 'nothing', note_id: 'n1' })
    expect(sink.exceptions[0].context[REFUSED_KEYS_FIELD]).toBe('email')
    expect(Object.keys(sink.exceptions[0].context).at(-1)).toBe(REFUSED_KEYS_FIELD)
    expect(sink.logs[0].context[REFUSED_KEYS_FIELD]).toBeUndefined()
  })

  it('reports a span’s failure and a log message that are not text', () => {
    const { t, sink } = setup()
    const span = t.startSpan('note_save')
    const failure = new Error('x')
    ;(failure as unknown as { message: unknown }).message = { toString: () => 'mail pat@example.com' }
    span.end({ error: failure })
    ;(t.info as (message: unknown) => void)(new Error('plain js passed an error'))
    expect(sink.spans[0].error?.message).toBe('mail redacted')
    expect(sink.logs).toHaveLength(1)
  })

  it('reads frames past the message when the stack names the error’s type differently', () => {
    const { t, sink } = setup()
    class TokenError extends Error {}
    const error = new TokenError('boom\n    at Bearer sk_live_abc123:1:2')
    error.name = 'TokenError'
    error.stack = `Error: boom\n    at Bearer sk_live_abc123:1:2\n    at f (https://app.test/m.js:1:2)`
    t.exception(error)
    expect(sink.exceptions[0].frames.map((frame) => frame.filename)).toEqual(['https://app.test/m.js'])
  })
})

describe('the risk review, second round: cutting and stacks', () => {
  it('keeps all but the tail of a long value with no spaces', () => {
    const { t, sink } = setup({ policy: { ...appPolicy, maxValueLength: 20_000 } })
    const json = JSON.stringify({ items: Array.from({ length: 3_000 }, (_, i) => ({ id: i })) })
    expect(json.length).toBeGreaterThan(16_384)
    t.exception(new Error(json))
    const value = sink.exceptions[0].value
    expect(value.startsWith('{"items":[{"id":0}')).toBe(true)
    expect(value.length).toBeGreaterThan(16_000)
    expect(value.endsWith('redacted')).toBe(true)
  })

  it('keeps the top frame of a Firefox or Safari stack whose message appears in it', () => {
    const { t, sink } = setup()
    const error = new Error('x')
    error.stack = 'fetchData@https://app.example/x.js:10:3\nrun@https://app.example/main.js:2:1'
    t.exception(error)
    expect(sink.exceptions[0].frames.map((frame) => frame.function)).toEqual(['fetchData', 'run'])
  })
})
