// Types (vendor-neutral)
export type {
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

// Kill switch
export { createNoopTelemetry } from './noop.js'

// Utilities
export { redact } from './redact.js'
export { REDACTED, scrubText, scrubUrl } from '@refraction-ui/shared'

// Mock sink (for testing)
export { createMockSink } from './mock-sink.js'
export type { MockSinkExtended } from './mock-sink.js'
