// Telemetry provider and hooks
export { TelemetryProvider, useTelemetry, useLogger } from './telemetry-provider.js'
export type {
  TelemetryProviderProps,
  TelemetryInstanceProviderProps,
  TelemetryConfigProviderProps,
  TelemetryContextValue,
} from './telemetry-provider.js'

// Span hook
export { useSpan } from './use-span.js'
export type { UseSpanAPI } from './use-span.js'

// Error boundary
export { TelemetryErrorBoundary } from './error-boundary.js'
export type { TelemetryErrorBoundaryProps } from './error-boundary.js'

// The headless core's public API, so an app needs only @refraction-ui/react
export {
  createTelemetry,
  createNoopTelemetry,
  createConsoleSink,
  createCollectorSink,
  createCollector,
  createMockSink,
  deliverByFetch,
  captureGlobalErrors,
  collectorBody,
  browserSummary,
  stackFrames,
  exceptionTypeOf,
  redact,
  scrubText,
  scrubUrl,
  REDACTED,
  LEVEL_ORDER,
  PRESETS,
  resolvePreset,
  MAX_VALUE_LENGTH,
  MAX_FRAMES,
  REFUSED_NAME,
  REFUSED_KEYS_FIELD,
  COLLECTOR_SDK,
  COLLECTOR_SINK,
  BATCH_DELAY_MS,
  MAX_BATCH,
  MAX_QUEUE,
  MAX_KEYS,
  REPEAT_WINDOW_MS,
  FIRST_PAUSE_MS,
  LONGEST_PAUSE_MS,
  DROPPED_EVENT,
  RECEIVER_UNREACHABLE,
  KEEPALIVE_BUDGET_BYTES,
  CLOSING_FRAMES,
  RETRY_DELAY_MS,
  LONGEST_RETRY_WAIT_MS,
} from '@refraction-ui/logger'

export type {
  Telemetry,
  Logger,
  Span,
  LogLevel,
  SampledLevel,
  AttributeValue,
  LogContext,
  RecordContext,
  LogRecord,
  SpanRecord,
  StackFrame,
  ExceptionRecord,
  EventRecord,
  TelemetryConfig,
  TelemetryEnv,
  TelemetrySink,
  TelemetryPolicy,
  ErrorDescription,
  TelemetryPreset,
  ConsoleSinkOptions,
  MockSinkExtended,
  CollectorScope,
  CollectorSinkOptions,
  Collector,
  CollectorOptions,
  CollectorReport,
  Deliver,
  Delivery,
  CollectorBody,
  CollectorEvent,
  CollectorException,
  CollectorItem,
  CollectorLevel,
  CollectorLog,
  CollectorMeta,
  BrowserSummary,
  CaptureScope,
  CaptureSource,
} from '@refraction-ui/logger'
