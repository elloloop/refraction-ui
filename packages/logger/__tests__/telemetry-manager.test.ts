import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { createTelemetry } from '../src/telemetry-manager.js'
import { createMockSink } from '../src/mock-sink.js'
import type { TelemetryConfig } from '../src/types.js'

const baseDev: TelemetryConfig = { app: 'test-app', env: 'development' }
const baseProd: TelemetryConfig = { app: 'test-app', env: 'production' }

describe('createTelemetry', () => {
  // --- Construction / config ---
  describe('config', () => {
    it('returns a logger with all level methods', () => {
      const t = createTelemetry(baseDev)
      expect(typeof t.debug).toBe('function')
      expect(typeof t.info).toBe('function')
      expect(typeof t.warn).toBe('function')
      expect(typeof t.error).toBe('function')
      expect(typeof t.fatal).toBe('function')
      expect(typeof t.child).toBe('function')
      expect(typeof t.startSpan).toBe('function')
      expect(typeof t.flush).toBe('function')
    })

    it('registers a console sink by default (no endpoint)', () => {
      const t = createTelemetry(baseDev)
      expect(t.sinks).toEqual(['console'])
    })

    it('addSink / removeSink manage extra sinks in order', () => {
      const t = createTelemetry(baseDev)
      t.addSink(createMockSink('a'))
      t.addSink(createMockSink('b'))
      expect(t.sinks).toEqual(['console', 'a', 'b'])
      t.removeSink('a')
      expect(t.sinks).toEqual(['console', 'b'])
    })

    it('removeSink is a no-op for unknown sink', () => {
      const t = createTelemetry(baseDev)
      t.removeSink('nope')
      expect(t.sinks).toEqual(['console'])
    })

    it('addSink with same name replaces in place', () => {
      const t = createTelemetry(baseDev)
      const a1 = createMockSink('x')
      const a2 = createMockSink('x')
      t.addSink(a1)
      t.addSink(a2)
      expect(t.sinks).toEqual(['console', 'x'])
    })
  })

  // --- Preset selection ---
  describe('preset selection', () => {
    it('development preset emits debug-level records synchronously', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      t.debug('hello')
      expect(sink.logs).toHaveLength(1)
      expect(sink.logs[0].level).toBe('debug')
      expect(sink.logs[0].app).toBe('test-app')
      expect(sink.logs[0].env).toBe('development')
    })

    it('production preset drops records below warn', async () => {
      const t = createTelemetry({ ...baseProd, sampleRate: 1 })
      const sink = createMockSink()
      t.addSink(sink)
      t.debug('drop me')
      t.info('drop me too')
      t.warn('keep me')
      t.error('keep me too')
      expect(sink.logs.map((l) => l.level)).toEqual(['warn', 'error'])
    })

    it('explicit sampleRate samples warn and below, never error or fatal', () => {
      const t = createTelemetry({ ...baseProd, sampleRate: 0 })
      const sink = createMockSink()
      t.addSink(sink)
      t.warn('sampled out')
      t.error('always kept')
      t.fatal('kept too')
      expect(sink.logs.map((l) => l.message)).toEqual(['always kept', 'kept too'])
    })

    it('sampleRate=1 keeps everything', () => {
      const t = createTelemetry({ ...baseDev, sampleRate: 1 })
      const sink = createMockSink()
      t.addSink(sink)
      for (let i = 0; i < 10; i++) t.info(`m${i}`)
      expect(sink.logs).toHaveLength(10)
    })
  })

  // --- Child-logger context binding ---
  describe('child context binding', () => {
    it('child binds context onto every record', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      const child = t.child({ sessionId: 's1', interviewId: 'i1' })
      child.info('joined', { turnId: 't1' })
      expect(sink.logs[0].context).toEqual({
        sessionId: 's1',
        interviewId: 'i1',
        turnId: 't1',
      })
    })

    it('nested children merge and override parent context', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      const a = t.child({ sessionId: 's1', role: 'root' })
      const b = a.child({ interviewId: 'i1', role: 'child' })
      b.warn('nested')
      expect(sink.logs[0].context).toEqual({
        sessionId: 's1',
        interviewId: 'i1',
        role: 'child',
      })
    })

    it('parent logger is unaffected by child context', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      t.child({ sessionId: 's1' })
      t.info('root only')
      expect(sink.logs[0].context).toEqual({})
    })

    it('child shares the same sink registry as the parent', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink('shared')
      t.addSink(sink)
      const child = t.child({ a: 1 })
      expect(child.sinks).toEqual(['console', 'shared'])
    })
  })

  // --- Span lifecycle ---
  describe('span lifecycle', () => {
    it('startSpan/end emits a span record with duration', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      const span = t.startSpan('load-model', { model: 'gpt' })
      span.end()
      expect(sink.spans).toHaveLength(1)
      expect(sink.spans[0].name).toBe('load-model')
      expect(sink.spans[0].status).toBe('ok')
      expect(sink.spans[0].context).toMatchObject({ model: 'gpt' })
      expect(sink.spans[0].durationMs).toBeGreaterThanOrEqual(0)
    })

    it('span end is idempotent', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      const span = t.startSpan('once')
      span.end()
      span.end()
      expect(sink.spans).toHaveLength(1)
    })

    it('span end with error sets status=error and captures message', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      const span = t.startSpan('risky')
      span.end({ error: new Error('boom') })
      expect(sink.spans[0].status).toBe('error')
      expect(sink.spans[0].error).toEqual({ name: 'Error', message: 'boom' })
    })

    it('span inherits bound child context', () => {
      const t = createTelemetry(baseDev)
      const sink = createMockSink()
      t.addSink(sink)
      const child = t.child({ sessionId: 's1' })
      child.startSpan('work', { step: 1 }).end({ attributes: { step: 2 } })
      expect(sink.spans[0].context).toEqual({ sessionId: 's1', step: '2' })
    })
  })

  // --- Redaction ---
  describe('redaction', () => {
    it('strips configured keys from log context', () => {
      const t = createTelemetry({ ...baseDev, redactKeys: ['password', 'token'] })
      const sink = createMockSink()
      t.addSink(sink)
      t.info('login', { user: 'a', password: 'hunter2', token: 'abc' })
      expect(sink.logs[0].context).toEqual({
        user: 'a',
        password: '[REDACTED]',
        token: '[REDACTED]',
      })
    })

    it('redacts case-insensitively, and every value arrives as text', () => {
      const t = createTelemetry({ ...baseDev, redactKeys: ['secret'] })
      const sink = createMockSink()
      t.addSink(sink)
      t.info('m', { SECRET: 'x', ok: 1 })
      expect(sink.logs[0].context).toEqual({ SECRET: '[REDACTED]', ok: '1' })
    })

    it('redacts span context too', () => {
      const t = createTelemetry({ ...baseDev, redactKeys: ['apikey'] })
      const sink = createMockSink()
      t.addSink(sink)
      t.startSpan('call', { apikey: 'sk-1', endpoint: '/x' }).end()
      expect(sink.spans[0].context).toEqual({
        apikey: '[REDACTED]',
        endpoint: '/x',
      })
    })
  })

  // --- Behavior: disabled => zero emissions ---
  describe('disabled kill switch', () => {
    it('enabled:false produces zero emissions and no sinks', () => {
      const t = createTelemetry({ ...baseDev, enabled: false })
      const sink = createMockSink()
      t.addSink(sink)
      t.info('nope')
      t.error('still nope')
      t.startSpan('x').end()
      expect(sink.logs).toHaveLength(0)
      expect(sink.spans).toHaveLength(0)
      expect(t.sinks).toEqual([])
    })

    it('disabled child loggers are also silent', () => {
      const t = createTelemetry({ ...baseDev, enabled: false })
      const sink = createMockSink()
      t.addSink(sink)
      t.child({ a: 1 }).warn('quiet')
      expect(sink.logs).toHaveLength(0)
    })
  })

  // --- Behavior: no endpoint => console only ---
  describe('no endpoint => console only', () => {
    let logSpy: ReturnType<typeof vi.spyOn>

    beforeEach(() => {
      logSpy = vi.spyOn(console, 'info').mockImplementation(() => {})
    })
    afterEach(() => logSpy.mockRestore())

    it('uses only the console sink and writes to console', () => {
      const t = createTelemetry(baseDev)
      expect(t.sinks).toEqual(['console'])
      t.info('to console')
      expect(logSpy).toHaveBeenCalledTimes(1)
      expect(String(logSpy.mock.calls[0][0])).toContain('to console')
    })
  })

  // --- Delivery: records reach the sinks at once; batching is a network sink's job ---
  describe('delivery', () => {
    it('hands every record to the sinks as it is made', () => {
      const t = createTelemetry(baseProd)
      const sink = createMockSink()
      t.addSink(sink)
      for (let i = 0; i < 19; i++) t.warn(`w${i}`)
      expect(sink.logs).toHaveLength(19)
    })

    it('flush() calls every sink\'s flush', async () => {
      const t = createTelemetry(baseProd)
      const sink = createMockSink()
      t.addSink(sink)
      await t.flush()
      expect(sink.flushCalls).toBe(1)
    })

    it('production has no console sink unless asked for', () => {
      expect(createTelemetry(baseProd).sinks).toEqual([])
      expect(createTelemetry({ ...baseProd, console: true }).sinks).toEqual(['console'])
      expect(createTelemetry({ ...baseDev, console: false }).sinks).toEqual([])
    })

    it('adds no page listeners of its own', () => {
      const g = globalThis as unknown as { addEventListener?: unknown }
      const had = 'addEventListener' in g
      const added: string[] = []
      g.addEventListener = (type: string) => added.push(type)
      try {
        createTelemetry(baseProd).warn('x')
        expect(added).toEqual([])
      } finally {
        if (!had) delete g.addEventListener
      }
    })
  })
})

describe('determinism (injected now/random)', () => {
  it('stamps log records from the injected clock', () => {
    const t = createTelemetry({ ...baseDev, now: () => 1_700_000_000_000 })
    const sink = createMockSink()
    t.addSink(sink)
    t.info('hello')
    expect(sink.logs[0].timestamp).toBe(1_700_000_000_000)
  })

  it('span timing comes from the injected clock', () => {
    let tick = 5_000
    const t = createTelemetry({ ...baseDev, now: () => tick })
    const sink = createMockSink()
    t.addSink(sink)
    const span = t.startSpan('op')
    tick += 250
    span.end()
    expect(sink.spans[0].startTime).toBe(5_000)
    expect(sink.spans[0].endTime).toBe(5_250)
    expect(sink.spans[0].durationMs).toBe(250)
  })

  it('sampling decisions follow the injected rng', () => {
    const kept = createTelemetry({ ...baseDev, sampleRate: 0.5, random: () => 0.4 })
    const keptSink = createMockSink()
    kept.addSink(keptSink)
    kept.info('x')
    expect(keptSink.logs).toHaveLength(1)

    const dropped = createTelemetry({ ...baseDev, sampleRate: 0.5, random: () => 0.6 })
    const droppedSink = createMockSink()
    dropped.addSink(droppedSink)
    dropped.info('x')
    expect(droppedSink.logs).toHaveLength(0)
  })
})
