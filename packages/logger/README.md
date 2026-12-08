# @refraction-ui/logger

Headless, vendor-neutral telemetry/logging core. Manager + provider (sink)
pattern, mirroring [`@refraction-ui/ai`](../ai). No framework, no UI, no
required network dependency.

- **Vendor-neutral** — engines implement a `TelemetrySink` interface. No
  third-party SDK is involved.
- **Policy first** — every record passes through the config's `policy`
  (ignored errors, allowed names, refused keys, scrubbing) before any sink.
- **Console in development** — records go to the console by default only when
  `env` is `development`.
- **Kill switch** — `enabled: false` returns a tree-shakeable noop logger
  that produces zero emissions and never imports an engine.
- **Env presets** — `development` (pretty console, `debug`) vs `production`
  (no console, `>= warn`). `error`, `fatal`, exceptions and events are never
  sampled; batching belongs to a network sink.
- **Child loggers** with bound context, async **spans**, **redaction**.

## Install

```sh
pnpm add @refraction-ui/logger
```


## Quick start

```ts
import { createTelemetry } from '@refraction-ui/logger'

const telemetry = createTelemetry({
  app: 'interview-service',
  env: 'production',
  endpoint: 'https://collector.example/ingest', // optional
  sample: { debug: 0 },                          // optional
  redactKeys: ['password', 'token'],             // optional
  enabled: true,                                 // optional (default true)
})

telemetry.warn('rate limited', { route: '/v1/answer' })

const session = telemetry.child({ sessionId: 's-123' })
const turn = session.child({ turnId: 't-7' })

const span = turn.startSpan('llm-call', { model: 'gpt' })
try {
  // ... async work ...
  span.end()
} catch (err) {
  span.end({ error: err })
}

await telemetry.flush()
```

## API

### `createTelemetry(config): Telemetry`

| Config field | Type | Notes |
| --- | --- | --- |
| `app` | `string` | Logical app/service name on every record. **Required.** |
| `env` | `'development' \| 'production'` | Selects a behavior preset. **Required.** |
| `endpoint` | `string?` | A browser receiver's collect URL. With `release` and `environment`, attaches the collector sink; otherwise warns once and sends nothing. |
| `release` / `environment` | `string?` | The receiver's `release` and `env` labels. Required with `endpoint`. |
| `sdk` | `{ name, version }?` | Who wrote the payload. Default `refraction-ui-telemetry`. |
| `sendSpans` | `boolean?` | Whether the collector sends spans, as `span.<name>` events. Default `false`. |
| `collector` | `{ scope?, deliver?, setTimer? }` | The collector's seams, for tests or an own transport. |
| `enabled` | `boolean?` | `false` → tree-shakeable noop, zero emissions. Default `true`. |
| `minLevel` | `LogLevel?` | Records below it are dropped. Defaults to the preset. |
| `sampleRate` | `number?` | `0..1` kept fraction of `debug`/`info`/`warn`. Default `1`. `error`, `fatal`, exceptions and events are never sampled. |
| `sample` | `{ debug?, info?, warn? }` | Per-level fraction; overrides `sampleRate`. |
| `redactKeys` | `string[]?` | Context keys (case-insensitive) whose values become `[REDACTED]`, before the policy. |
| `policy` | `TelemetryPolicy?` | What may leave: `checkName`, `refusedAs`, `ignore`, `ignoreMessages`, `describeError`, `scrub`, `maxValueLength`. |
| `context` | `() => Record<string, string>` | Base context read per record; wins over a caller on logs/events/spans, loses on exceptions. |
| `captureGlobalErrors` | `boolean?` | Report uncaught errors and unhandled rejections as exceptions (`source` `window_error` / `unhandled_rejection`). One instance per page. Default `false`. |
| `captureScope` | `CaptureScope \| null` | The page it listens on. Default `window`. |
| `console` | `boolean?` | Console output. Default: `env === 'development'`. |
| `now` / `random` / `warn` | functions | Injected clock, sampling RNG and the core's own warning channel. |

Returns a `Telemetry` — which **is** a `Logger` bound to an empty root
context, plus sink management.

### `Logger`

| Member | Description |
| --- | --- |
| `debug/info/warn/error/fatal(message, context?, error?)` | Emit a record at that level. `error` adds `describeError`'s context (a trace id) after the base context. |
| `exception(error, context?, key?)` | Report an unexpected failure: type, scrubbed value, stack frames. |
| `event(name, attributes?, key?)` | Report a named fact. Never sampled. |
| `child(context)` | Derive a logger with merged bound context (e.g. `sessionId`, `interviewId`, `turnId`). Parent is unaffected. |
| `startSpan(name, attributes?) → Span` | Begin a timed span. |
| `flush()` | Flush every sink. |

### `Span`

| Member | Description |
| --- | --- |
| `end(opts?)` | End and emit a `SpanRecord`. `opts.error` → `status: 'error'`; `opts.attributes` merges in. Idempotent. |

### `Telemetry` (extends `Logger`)

| Member | Description |
| --- | --- |
| `sinks` | Registered sink names, insertion order. |
| `addSink(sink)` | Register an additional `TelemetrySink`. |
| `removeSink(name)` | Remove a sink by name. |
| `stop()` | Stop every sink; every method becomes a no-op. |

### Presets

| | development | production |
| --- | --- | --- |
| min level | `debug` | `warn` |
| sample rate | `1` | `1` |
| console output | pretty | off (structured JSON with `console: true`) |

Exposed as `PRESETS` and `resolvePreset(env)`.

### Sinks (transports)

`TelemetrySink` is the vendor-neutral engine contract:

```ts
interface TelemetrySink {
  name: string
  log(record: LogRecord): void
  span(record: SpanRecord): void
  exception?(record: ExceptionRecord): void
  event?(record: EventRecord): void
  flush(): Promise<void>
  stop?(): void
}
```

Built-ins:

- `createConsoleSink(options?)` — the development console transport.
- `createCollectorSink(options)` — sends to a browser receiver (Grafana Alloy
  `faro.receiver`) in Faro's payload shape, with no third-party code: batches
  of 20 within 5 s, repeats counted per minute, losses counted
  (`diagnostics_dropped`), a pause that doubles to 5 minutes for a receiver
  that cannot be reached, one retry while the page is open, and a closing
  page's requests kept within the browser's 60 KB keepalive budget.
- `createNoopTelemetry()` — the kill-switch logger (used internally when
  `enabled: false`).

### Utilities

- `redact(context, keys)` — case-insensitive, cycle-safe redaction.
- `scrubText(text)` / `scrubUrl(url)` — the default scrubber.
- `stackFrames(stack)` — an error stack's top frames, URL secrets redacted.
- `createMockSink(name?)` — recording sink for tests (`logs`, `spans`,
  `exceptions`, `events`, `flushCalls`, `stopCalls`). Mirrors `createMockAIProvider`.
- `LEVEL_ORDER` — numeric level ordering for threshold comparisons.

## License

MIT
