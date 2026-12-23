import type {
  CallRecord,
  EventRecord,
  ExceptionRecord,
  LogRecord,
  MeasurementRecord,
  SpanRecord,
  TelemetrySink,
  WorkRecord,
} from './types.js'

export interface MockSinkExtended extends TelemetrySink {
  /** Every log record received, in order. */
  logs: LogRecord[]
  /** Every span record received, in order. */
  spans: SpanRecord[]
  /** Every exception record received, in order. */
  exceptions: ExceptionRecord[]
  /** Every event record received, in order. */
  events: EventRecord[]
  /** Every call record received, in order. */
  calls: CallRecord[]
  /** Every record of work received, in order. */
  works: WorkRecord[]
  /** Every measurement record received, in order. */
  measurements: MeasurementRecord[]
  /** Number of times {@link TelemetrySink.flush} was called. */
  flushCalls: number
  /** Number of times {@link TelemetrySink.stop} was called. */
  stopCalls: number
}

/**
 * createMockSink — a {@link TelemetrySink} that records everything for
 * assertions instead of doing I/O. Used to test the manager and network
 * engines without any network. Mirrors `createMockAIProvider` in `packages/ai`.
 */
export function createMockSink(name: string = 'mock'): MockSinkExtended {
  const sink: MockSinkExtended = {
    name,
    logs: [],
    spans: [],
    exceptions: [],
    events: [],
    calls: [],
    works: [],
    measurements: [],
    flushCalls: 0,
    stopCalls: 0,

    log(record: LogRecord): void {
      sink.logs.push(record)
    },

    span(record: SpanRecord): void {
      sink.spans.push(record)
    },

    exception(record: ExceptionRecord): void {
      sink.exceptions.push(record)
    },

    event(record: EventRecord): void {
      sink.events.push(record)
    },

    call(record: CallRecord): void {
      sink.calls.push(record)
    },

    work(record: WorkRecord): void {
      sink.works.push(record)
    },

    measurement(record: MeasurementRecord): void {
      sink.measurements.push(record)
    },

    async flush(): Promise<void> {
      sink.flushCalls++
    },

    stop(): void {
      sink.stopCalls++
    },
  }

  return sink
}
