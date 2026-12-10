import { describe, it, expect } from 'vitest'
import { COLLECTOR_SDK, collectorBody, type CollectorMeta } from '../src/collector-wire.js'

const META: CollectorMeta = {
  app: { name: 'notes', version: '1.2.3+abc', environment: 'prod' },
  page: { url: 'https://app.example.test/chat' },
  browser: { name: 'Chrome', version: '131', os: 'macOS', mobile: false },
  sdk: COLLECTOR_SDK,
}

const EXCEPTION = { type: 'TypeError', value: 'x is undefined', timestamp: 't', context: {} }
const EVENT = { name: 'rpc_failed', domain: 'notes', timestamp: 't', attributes: {} }
const LOG = { message: 'call_reconnect_slow', level: 'warn', timestamp: 't', context: {} } as const

describe('collectorBody', () => {
  it('puts each kind under its own key, as the receiver reads them', () => {
    expect(collectorBody(META, [EXCEPTION, EVENT, LOG])).toEqual({
      meta: META,
      exceptions: [EXCEPTION],
      events: [EVENT],
      logs: [LOG],
    })
  })

  it('leaves out a kind with nothing in it', () => {
    expect(collectorBody(META, [EVENT])).toEqual({ meta: META, events: [EVENT] })
    expect(collectorBody(META, [EXCEPTION])).toEqual({ meta: META, exceptions: [EXCEPTION] })
    expect(collectorBody(META, [LOG])).toEqual({ meta: META, logs: [LOG] })
  })

  it('writes the kinds in a fixed order: exceptions, events, logs', () => {
    expect(Object.keys(collectorBody(META, [LOG, EVENT, EXCEPTION]))).toEqual([
      'meta',
      'exceptions',
      'events',
      'logs',
    ])
  })
})
