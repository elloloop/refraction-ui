import { describe, it, expect, vi } from 'vitest'
import { createTelemetry } from '../src/telemetry-manager.js'
import { BATCH_DELAY_MS, type Deliver } from '../src/collector.js'
import { COLLECTOR_SINK, createCollectorSink, type CollectorScope } from '../src/collector-sink.js'
import type { CollectorBody } from '../src/collector-wire.js'
import type { TelemetryConfig } from '../src/types.js'

const RECEIVER = 'https://telemetry.example.test/collect'
const CHROME_MAC =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'

/** A page stand-in whose listeners the test fires. */
function page(path = '/notes/n1?token=abc') {
  const listeners = new Map<string, () => void>()
  const documentListeners = new Map<string, () => void>()
  const document = {
    visibilityState: 'visible',
    addEventListener: (type: string, listener: () => void) => documentListeners.set(type, listener),
    removeEventListener: (type: string) => documentListeners.delete(type),
  }
  const scope: CollectorScope = {
    addEventListener: (type, listener) => listeners.set(type, listener),
    removeEventListener: (type) => listeners.delete(type),
    location: { origin: 'https://app.example.test', pathname: path.split('?')[0] ?? path },
    navigator: { userAgent: CHROME_MAC },
    document,
  }
  return { scope, listeners, documentListeners, document }
}

function setup(extra: Partial<TelemetryConfig> = {}, scope: CollectorScope | null = page().scope) {
  const bodies: { body: CollectorBody; keepalive: boolean }[] = []
  const timers: (() => void)[] = []
  const deliver: Deliver = vi.fn(async (_url, body, init) => {
    bodies.push({ body: JSON.parse(body) as CollectorBody, keepalive: init.keepalive })
    return { taken: true }
  })
  const t = createTelemetry({
    app: 'notes',
    env: 'production',
    minLevel: 'info',
    endpoint: RECEIVER,
    release: '1.4.2+abcdef123456',
    environment: 'prod',
    sdk: { name: 'notes-web', version: '1' },
    context: () => ({ screen: 'notes', client: 'web' }),
    now: () => Date.UTC(2026, 11, 4, 12, 0, 0),
    collector: {
      scope,
      deliver,
      setTimer: (run, ms) => {
        expect(ms).toBe(BATCH_DELAY_MS)
        timers.push(run)
      },
    },
    ...extra,
  })
  return {
    t,
    bodies,
    deliver,
    tick: async () => {
      for (const run of timers.splice(0)) run()
      await new Promise<void>((resolve) => setTimeout(resolve, 0))
    },
  }
}

describe('createCollectorSink through createTelemetry', () => {
  it('is attached for an endpoint with release and environment', () => {
    expect(setup().t.sinks).toEqual([COLLECTOR_SINK])
  })

  it('sends records in the receiver’s shape, fields in a fixed order', async () => {
    const { t, bodies, tick } = setup()
    const error = new TypeError('cannot read items')
    error.stack = 'TypeError: cannot read items\n    at renderRow (https://app.example.test/chunk.js:10:20)'
    t.exception(error, { source: 'window_error' })
    t.event('rpc_failed', { service: 'notes', code: 'unavailable' })
    t.warn('call_reconnect_slow', { room_id: 'r1' })
    await tick()
    expect(bodies).toHaveLength(1)
    const json = JSON.stringify(bodies[0]?.body)
    expect(json).toBe(
      JSON.stringify({
        meta: {
          app: { name: 'notes', version: '1.4.2+abcdef123456', environment: 'prod' },
          page: { url: 'https://app.example.test/notes/n1' },
          browser: { name: 'Chrome', version: '131', os: 'macOS', mobile: false },
          sdk: { name: 'notes-web', version: '1' },
        },
        exceptions: [
          {
            type: 'TypeError',
            value: 'cannot read items',
            stacktrace: {
              frames: [{ filename: 'https://app.example.test/chunk.js', function: 'renderRow', lineno: 10, colno: 20 }],
            },
            context: { screen: 'notes', client: 'web', source: 'window_error' },
            timestamp: '2026-12-04T12:00:00.000Z',
          },
        ],
        events: [
          {
            name: 'rpc_failed',
            domain: 'notes',
            attributes: { service: 'notes', code: 'unavailable', screen: 'notes', client: 'web' },
            timestamp: '2026-12-04T12:00:00.000Z',
          },
        ],
        logs: [
          {
            message: 'call_reconnect_slow',
            level: 'warn',
            context: { room_id: 'r1', screen: 'notes', client: 'web' },
            timestamp: '2026-12-04T12:00:00.000Z',
          },
        ],
      }),
    )
  })

  it('leaves out the stack of an exception that has none, and sends fatal as error', async () => {
    const { t, bodies, tick } = setup()
    t.exception('plain words')
    t.fatal('app_crashed')
    await tick()
    expect(bodies[0]?.body.exceptions?.[0]).not.toHaveProperty('stacktrace')
    expect(bodies[0]?.body.logs?.[0]?.level).toBe('error')
  })

  it('sends no span unless asked, then sends it as an event', async () => {
    const off = setup()
    off.t.startSpan('load', { note_id: 'n1' }).end()
    await off.tick()
    expect(off.bodies).toEqual([])

    const on = setup({ sendSpans: true })
    on.t.startSpan('load', { note_id: 'n1' }).end()
    await on.tick()
    expect(on.bodies[0]?.body.events?.[0]).toMatchObject({
      name: 'span.load',
      domain: 'notes',
      attributes: { note_id: 'n1', screen: 'notes', client: 'web', duration_ms: '0', status: 'ok' },
    })
  })

  it('sends what is waiting, kept alive, when the page is hidden or closed', async () => {
    const { scope, listeners, documentListeners, document } = page()
    const { t, bodies } = setup({}, scope)
    t.error('notes_save_failed')
    document.visibilityState = 'visible'
    documentListeners.get('visibilitychange')?.()
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    expect(bodies).toEqual([])
    document.visibilityState = 'hidden'
    documentListeners.get('visibilitychange')?.()
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    expect(bodies).toHaveLength(1)
    expect(bodies[0]?.keepalive).toBe(true)
    t.error('notes_load_failed')
    listeners.get('pagehide')?.()
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    expect(bodies).toHaveLength(2)
  })

  it('removes its listeners and sends nothing more once stopped', async () => {
    const { scope, listeners, documentListeners } = page()
    const { t, bodies, tick } = setup({}, scope)
    t.stop()
    expect(listeners.size).toBe(0)
    expect(documentListeners.size).toBe(0)
    t.error('after_stop')
    await tick()
    expect(bodies).toEqual([])
  })

  it('stops a collector sink it replaces, so the old one stops listening', () => {
    const first = page()
    const { t } = setup({}, first.scope)
    expect(first.listeners.size).toBe(1)
    t.addSink(createCollectorSink({ url: RECEIVER, app: 'notes', release: '1', environment: 'prod', scope: page().scope }))
    expect(first.listeners.size).toBe(0)
    expect(first.documentListeners.size).toBe(0)
    expect(t.sinks).toEqual([COLLECTOR_SINK])
  })

  it('works without a page: no page address or browser in the meta', async () => {
    const { t, bodies, tick } = setup({}, null)
    t.error('server_failed')
    await tick()
    expect(bodies[0]?.body.meta).toEqual({
      app: { name: 'notes', version: '1.4.2+abcdef123456', environment: 'prod' },
      sdk: { name: 'notes-web', version: '1' },
    })
  })
})

describe('createCollectorSink on its own', () => {
  it('names the default sdk when the app names none', async () => {
    const bodies: CollectorBody[] = []
    const timers: (() => void)[] = []
    const sink = createCollectorSink({
      url: RECEIVER,
      app: 'notes',
      release: '1',
      environment: 'prod',
      scope: null,
      now: () => 0,
      setTimer: (run) => timers.push(run),
      deliver: async (_url, body) => {
        bodies.push(JSON.parse(body) as CollectorBody)
        return { taken: true }
      },
    })
    sink.log({ level: 'info', message: 'm', timestamp: 0, app: 'notes', env: 'production', context: {}, key: 'k' })
    for (const run of timers.splice(0)) run()
    await new Promise<void>((resolve) => setTimeout(resolve, 0))
    expect(bodies[0]?.meta.sdk).toEqual({ name: 'refraction-ui-telemetry', version: '1' })
  })
})

describe('the page a report names', () => {
  it('redacts personal data and identifiers in the path, and drops the query', async () => {
    const at = page('/users/alice@example.com/reset/7f3a9c1e2b?token=abc')
    const { t, bodies, tick } = setup({}, at.scope)
    t.warn('call_reconnect_slow')
    await tick()
    expect(bodies[0]?.body.meta.page).toEqual({ url: 'https://app.example.test/users/redacted/reset/redacted' })
  })

  it('applies the policy’s own scrubber to it', async () => {
    const at = page('/acme-corp/notes')
    const { t, bodies, tick } = setup({ policy: { scrub: (text) => text.replace('acme-corp', 'company') } }, at.scope)
    t.warn('call_reconnect_slow')
    await tick()
    expect(bodies[0]?.body.meta.page?.url).toBe('https://app.example.test/company/notes')
  })
})
