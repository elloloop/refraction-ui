import { describe, it, expect } from 'vitest'
import { createTelemetry } from '../src/telemetry-manager.js'
import { createMockSink } from '../src/mock-sink.js'
import type { CaptureScope } from '../src/global-capture.js'
import type { TelemetryConfig } from '../src/types.js'

/** A page stand-in: the test fires its listeners with event-shaped objects. */
function page() {
  const listeners = new Map<string, Set<(event: Event) => void>>()
  const scope: CaptureScope = {
    addEventListener: (type, listener) => {
      const set = listeners.get(type) ?? new Set()
      set.add(listener)
      listeners.set(type, set)
    },
    removeEventListener: (type, listener) => {
      listeners.get(type)?.delete(listener)
    },
  }
  const fire = (type: string, fields: Record<string, unknown>): void => {
    for (const listener of listeners.get(type) ?? []) listener(fields as unknown as Event)
  }
  const count = (): number => [...listeners.values()].reduce((total, set) => total + set.size, 0)
  return { scope, fire, count }
}

function setup(scope: CaptureScope | null, extra: Partial<TelemetryConfig> = {}) {
  const t = createTelemetry({
    app: 'notes',
    env: 'production',
    captureGlobalErrors: true,
    captureScope: scope,
    context: () => ({ screen: 'notes' }),
    policy: {
      ignore: (error) => error instanceof Error && error.name === 'AbortError',
      ignoreMessages: [/^ResizeObserver loop/],
      describeError: (error) =>
        error instanceof Error && error.message === 'call failed' ? { context: { trace_id: 'abc123' } } : undefined,
    },
    ...extra,
  })
  const sink = createMockSink()
  t.addSink(sink)
  return { t, sink }
}

describe('captureGlobalErrors through createTelemetry', () => {
  it('reports an error nothing caught, with its stack and source', () => {
    const p = page()
    const { sink } = setup(p.scope)
    const error = new TypeError('cannot read items')
    error.stack = 'TypeError: cannot read items\n    at renderRow (https://app.example.test/chunk.js:10:20)'
    p.fire('error', { error, message: 'Uncaught TypeError: cannot read items' })
    expect(sink.exceptions).toHaveLength(1)
    expect(sink.exceptions[0]).toMatchObject({
      type: 'TypeError',
      value: 'cannot read items',
      context: { screen: 'notes', source: 'window_error' },
    })
    expect(sink.exceptions[0]?.frames[0]?.function).toBe('renderRow')
  })

  it('reports the browser’s words when the error event carries no error', () => {
    const p = page()
    const { sink } = setup(p.scope)
    p.fire('error', { error: null, message: 'Script error.' })
    expect(sink.exceptions[0]).toMatchObject({ type: 'string', value: 'Script error.' })
  })

  it('reports a rejection nobody handled, with what describeError adds', () => {
    const p = page()
    const { sink } = setup(p.scope)
    p.fire('unhandledrejection', { reason: new Error('call failed') })
    expect(sink.exceptions[0]?.context).toEqual({
      screen: 'notes',
      source: 'unhandled_rejection',
      trace_id: 'abc123',
    })
  })

  it('leaves out the resize note, empty rejections and what the policy ignores', () => {
    const p = page()
    const { sink } = setup(p.scope)
    p.fire('error', { error: null, message: 'ResizeObserver loop completed with undelivered notifications.' })
    p.fire('unhandledrejection', { reason: undefined })
    p.fire('unhandledrejection', { reason: null })
    const abort = new Error('aborted')
    abort.name = 'AbortError'
    p.fire('unhandledrejection', { reason: abort })
    expect(sink.exceptions).toEqual([])
  })

  it('listens on one instance per page: a second replaces the first, so nothing is reported twice', () => {
    const p = page()
    const first = setup(p.scope)
    const second = setup(p.scope)
    expect(p.count()).toBe(2)
    p.fire('error', { error: new Error('once'), message: 'once' })
    expect(first.sink.exceptions).toEqual([])
    expect(second.sink.exceptions).toHaveLength(1)
  })

  it('stops listening once stopped, and stopping an old instance leaves a newer one listening', () => {
    const p = page()
    const first = setup(p.scope)
    const second = setup(p.scope)
    first.t.stop()
    expect(p.count()).toBe(2)
    second.t.stop()
    expect(p.count()).toBe(0)
  })

  it('never throws into the page, even when the policy throws while describing a captured failure', () => {
    const p = page()
    const warnings: string[] = []
    const { sink } = setup(p.scope, {
      warn: (message) => warnings.push(message),
      policy: {
        describeError: () => {
          throw new Error('describe failed')
        },
      },
    })
    expect(() => p.fire('error', { error: new Error('x'), message: 'x' })).not.toThrow()
    expect(() => p.fire('unhandledrejection', { reason: new Error('y') })).not.toThrow()
    expect(sink.exceptions).toEqual([])
    expect(warnings).toHaveLength(2)
    expect(warnings[0]).toContain('describe failed')
  })

  it('matches an ignored message every time, whatever the pattern’s flags', () => {
    const p = page()
    const { sink } = setup(p.scope, { policy: { ignoreMessages: [/^ResizeObserver loop/g] } })
    for (let i = 0; i < 3; i += 1) {
      p.fire('error', { error: null, message: 'ResizeObserver loop limit exceeded' })
    }
    expect(sink.exceptions).toEqual([])
  })

  it('does not listen unless asked, or without a page', () => {
    const p = page()
    setup(p.scope, { captureGlobalErrors: false })
    expect(p.count()).toBe(0)
    expect(() => setup(null)).not.toThrow()
  })
})
