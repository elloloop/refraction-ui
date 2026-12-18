import { describe, it, expect } from 'vitest'
import {
  COLLECTOR_SDK,
  collectorBody,
  otlpAttribute,
  unixNanos,
  type CollectorMeasurement,
  type CollectorMeta,
  type CollectorSpan,
} from '../src/collector-wire.js'

const META: CollectorMeta = {
  app: { name: 'notes', version: '1.2.3+abc', environment: 'prod' },
  page: { url: 'https://app.example.test/chat' },
  browser: { name: 'Chrome', version: '131', os: 'macOS', mobile: false },
  sdk: COLLECTOR_SDK,
}

const EXCEPTION = { type: 'TypeError', value: 'x is undefined', timestamp: 't', context: {} }
const EVENT = { name: 'rpc_failed', domain: 'notes', timestamp: 't', attributes: {} }
const LOG = { message: 'call_reconnect_slow', level: 'warn', timestamp: 't', context: {} } as const
const RESOURCE = [otlpAttribute('service.name', 'notes-web')]
const SPAN: CollectorSpan = {
  traceId: '4bf92f3577b34da6a3ce929d0e0e4736',
  spanId: '00f067aa0ba902b7',
  name: '/notes.v1.NoteService/GetNote',
  kind: 3,
  startTimeUnixNano: '1',
  endTimeUnixNano: '2',
  status: { code: 1 },
  attributes: [],
}
const MEASUREMENT: CollectorMeasurement = {
  type: 'app_start',
  values: { duration_ms: 1234 },
  timestamp: 't',
  context: {},
}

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

describe('collectorBody with call spans and measurements', () => {
  it('puts spans under traces, in OTLP’s shape, and measurements after them', () => {
    expect(collectorBody(META, [LOG], { resource: RESOURCE, spans: [SPAN] }, [MEASUREMENT])).toEqual({
      meta: META,
      logs: [LOG],
      traces: {
        resourceSpans: [
          { resource: { attributes: RESOURCE }, scopeSpans: [{ scope: { name: 'app-calls' }, spans: [SPAN] }] },
        ],
      },
      measurements: [MEASUREMENT],
    })
  })

  it('leaves out traces with no span, and measurements with none', () => {
    expect(collectorBody(META, [LOG], { resource: RESOURCE, spans: [] }, [])).toEqual({ meta: META, logs: [LOG] })
  })
})

describe('unixNanos', () => {
  it('writes milliseconds since the epoch as decimal nanoseconds, keeping the fraction', () => {
    expect(unixNanos(1_796_385_600_000)).toBe('1796385600000000000')
    expect(unixNanos(1_796_385_600_000.125)).toBe('1796385600000125000')
    expect(unixNanos(1_796_385_600_042.5)).toBe('1796385600042500000')
  })

  it('carries a fraction that rounds up to a whole millisecond', () => {
    expect(unixNanos(0.9999999)).toBe('1000000')
    expect(unixNanos(2.9999999)).toBe('3000000')
  })

  it('writes a time within the first millisecond without leading zeros', () => {
    expect(unixNanos(0)).toBe('0')
    expect(unixNanos(0.5)).toBe('500000')
  })
})
