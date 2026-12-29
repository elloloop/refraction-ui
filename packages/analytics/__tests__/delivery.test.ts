import { describe, it, expect, vi } from 'vitest'
import { createAnalytics } from '../src/analytics-manager.js'
import { createMockSink } from '../src/mock-sink.js'
import { createMemoryStorage } from '../src/storage.js'
import type { AnalyticsConfig, AnalyticsSink } from '../src/types.js'

function make(config: Partial<AnalyticsConfig> = {}) {
  return createAnalytics({
    app: 'app',
    env: 'development',
    session: { storage: createMemoryStorage() },
    identity: { storage: createMemoryStorage() },
    consent: { granted: ['analytics'] },
    ...config,
  })
}

describe('delivery', () => {
  it('sends values JSON cannot carry without losing the batch', async () => {
    const bodies: string[] = []
    const inits: RequestInit[] = []
    const analytics = make({
      env: 'production',
      endpoint: 'https://c.test',
    })
    vi.stubGlobal('fetch', async (_url: string, init: RequestInit) => {
      inits.push(init)
      bodies.push(init.body as string)
      return { status: 200 }
    })
    const loop: Record<string, unknown> = {}
    loop.self = loop
    analytics.track(
      'e',
      {
        at: new Date(0),
        big: 1n,
        bad: NaN,
        tags: new Set(['a']),
        map: new Map([['email', 'pat@example.com']]),
        loop,
      },
      { context: { since: new Date(0) } as never },
    )
    await analytics.flush()
    vi.unstubAllGlobals()

    const [event] = JSON.parse(bodies[0]!).batch
    expect(event.properties).toEqual({
      at: '1970-01-01T00:00:00.000Z',
      big: '1',
      bad: null,
      tags: ['a'],
      map: { email: '[REDACTED]' },
      loop: { self: null },
    })
    expect(event.context.since).toBe('1970-01-01T00:00:00.000Z')
    expect(inits[0]!.keepalive).toBe(true)
  })

  it('drops keepalive for a batch a browser would refuse with it', async () => {
    const inits: RequestInit[] = []
    vi.stubGlobal('fetch', async (_url: string, init: RequestInit) => {
      inits.push(init)
      return { status: 200 }
    })
    const analytics = make({
      env: 'production',
      endpoint: 'https://c.test',
    })
    for (let i = 0; i < 4; i++) analytics.track('e', { v: 'x'.repeat(20_000) })
    await analytics.flush()
    vi.unstubAllGlobals()
    expect(inits[0]!.keepalive).toBe(false)
  })

  it('redacts session properties like any other', () => {
    const sink = createMockSink()
    const analytics = make({ sinks: [sink] })
    analytics.session.set({ email: 'pat@example.com' })
    analytics.track('e')
    expect(sink.events[0]!.properties).toEqual({ email: '[REDACTED]' })
  })

  it('keeps a failing sink away from the app and the other sinks', async () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const broken = (name: string, deliver: AnalyticsSink['deliver']) => ({
      name,
      consentCategories: ['analytics'],
      deliver,
    })
    const last = createMockSink({ name: 'last' })
    const analytics = make({
      sinks: [
        broken('throws', () => {
          throw new Error('no')
        }),
        broken('rejects', async () => {
          throw new Error('no')
        }),
        last,
      ],
    })
    expect(() => analytics.track('e')).not.toThrow()
    await analytics.flush()
    expect(last.events).toHaveLength(1)
    expect(warn).toHaveBeenCalledTimes(2)
    warn.mockRestore()
  })

  it('makes a second delivery wait for a sink still starting', async () => {
    const order: string[] = []
    let ready: () => void = () => {}
    const analytics = make({
      sinks: [
        {
          name: 'slow',
          consentCategories: ['analytics'],
          init: () => new Promise<void>((r) => (ready = r)),
          deliver: (batch) => {
            order.push(batch[0]!.event!)
          },
        },
      ],
    })
    analytics.track('one')
    analytics.track('two')
    expect(order).toEqual([])
    ready()
    await Promise.resolve()
    await Promise.resolve()
    expect(order).toEqual(['one', 'two'])
  })

  it('ends an idle session by the configured clock', () => {
    let at = 0
    const sink = createMockSink()
    const analytics = make({ sinks: [sink], now: () => new Date(at) })
    analytics.track('a')
    at = 60 * 60 * 1000
    analytics.track('b')
    expect(sink.events[0]!.sessionId).not.toBe(sink.events[1]!.sessionId)
  })
})
