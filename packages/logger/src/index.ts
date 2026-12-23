// Types (vendor-neutral)
export type {
  LogLevel,
  SampledLevel,
  AttributeValue,
  LogContext,
  RecordContext,
  LogRecord,
  SpanRecord,
  CallReport,
  CallRecord,
  MeasurementRecord,
  Work,
  WorkLog,
  WorkLogged,
  WorkRecord,
  WorkReport,
  StackFrame,
  ExceptionRecord,
  EventRecord,
  TelemetrySink,
  TelemetryEnv,
  ErrorDescription,
  TelemetryPolicy,
  TelemetryConfig,
  Logger,
  Span,
  Telemetry,
} from './types.js'
export { LEVEL_ORDER } from './types.js'

// Manager
export { createTelemetry } from './telemetry-manager.js'
export type { TelemetryPreset } from './telemetry-manager.js'

// Presets
export { PRESETS, resolvePreset } from './presets.js'

// Policy: what may leave the app
export {
  MAX_VALUE_LENGTH,
  REFUSED_NAME,
  REFUSED_KEYS_FIELD,
  exceptionTypeOf,
} from './policy.js'
export { MAX_FRAMES, stackFrames } from './stack-frames.js'

// Built-in transports
export { createConsoleSink } from './console-sink.js'
export type { ConsoleSinkOptions } from './console-sink.js'
export { COLLECTOR_SINK, createCollectorSink } from './collector-sink.js'
export type { CollectorScope, CollectorSinkOptions } from './collector-sink.js'
export {
  BATCH_DELAY_MS,
  CLOSING_FRAMES,
  DROPPED_EVENT,
  DROPPED_SPANS,
  FIRST_PAUSE_MS,
  KEEPALIVE_BUDGET_BYTES,
  LONGEST_PAUSE_MS,
  LONGEST_RETRY_WAIT_MS,
  MAX_BATCH,
  MAX_EARLY_REQUESTS,
  MAX_KEYS,
  MAX_LINES_PER_NAME,
  MAX_MEASUREMENT_BATCH,
  MAX_MEASUREMENT_QUEUE,
  MAX_QUEUE,
  MAX_SPAN_BATCH,
  MAX_SPAN_QUEUE,
  RECEIVER_UNREACHABLE,
  REPEAT_WINDOW_MS,
  RETRY_DELAY_MS,
  createCollector,
  deliverByFetch,
} from './collector.js'
export type {
  Collector,
  CollectorMeasurementReport,
  CollectorOptions,
  CollectorReport,
  Deliver,
  Delivery,
} from './collector.js'
export {
  CALL_SPAN_SCOPE,
  COLLECTOR_SDK,
  OTLP_CLIENT_KIND,
  OTLP_INTERNAL_KIND,
  collectorBody,
  otlpAttribute,
  unixNanos,
} from './collector-wire.js'
export type {
  CollectorBody,
  CollectorEvent,
  CollectorException,
  CollectorItem,
  CollectorLevel,
  CollectorLog,
  CollectorMeasurement,
  CollectorMeta,
  CollectorSpan,
  CollectorSpans,
  CollectorTraces,
  OtlpAttribute,
  OtlpStatusCode,
} from './collector-wire.js'
export { browserSummary } from './browser-summary.js'
export { captureGlobalErrors } from './global-capture.js'
export type { CaptureScope, CaptureSource } from './global-capture.js'
export type { BrowserSummary } from './browser-summary.js'

// Kill switch
export { createNoopTelemetry } from './noop.js'

// Utilities
export { redact } from './redact.js'
export { REDACTED, scrubText, scrubUrl } from '@refraction-ui/shared'

// Mock sink (for testing)
export { createMockSink } from './mock-sink.js'
export type { MockSinkExtended } from './mock-sink.js'
