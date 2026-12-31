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
| `spans` | `{ serviceName }?` | Turns on `reportCall`, `measure` and the traces of `work`: calls and work go as OTLP spans of `serviceName`, measurements beside the reports. Absent: nothing of them is sent or kept, and `work` only runs. |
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
| `reportCall(call)` | Report one finished attempt of a call as an OTLP client span (see below). Nothing without `spans`. |
| `work(name, run)` | Run a piece of the app's work and send one trace of it (see below). Gives back what `run` returns or throws, unchanged. |
| `reportWork(work)` | Report finished work timed elsewhere, to be sent the same way with no screen. Nothing without `spans`. |
| `measure(type, durationMs)` | Report a timing (`app_start`), with the base context's `screen` and `client`. Nothing without `spans`. |
| `spansOn()` | Whether reported calls are sent: `spans` is set and the collector sink is running. |

### Call spans and timings

With `spans: { serviceName }` beside `endpoint`, `release` and `environment`,
the collector also sends the calls an app reports, as OTLP spans in OTLP's
JSON encoding under the body's `traces` key, and its timings under
`measurements`. The JSON is written by hand: no tracing library runs in the
app.

```ts
const telemetry = createTelemetry({
  app: 'notes',
  env: 'production',
  endpoint: 'https://collector.example/collect',
  release: '1.4.2+abcdef1',
  environment: 'prod',
  spans: { serviceName: 'notes-web' },
  context: () => ({ screen: currentScreen(), client: 'web' }),
})

// After each attempt of a call, with the ids its traceparent header carried:
telemetry.reportCall({
  traceId,                 // 32 hex digits
  spanId,                  // 16 hex digits: the parent id of the attempt's traceparent
  name: '/notes.v1.NoteService/GetNote',
  startTime,               // ms since the epoch, fractions kept
  endTime,
  failed: false,           // true: status error
  attributes: { code: 'ok', request_id: requestId },
})

telemetry.measure('app_start', 1234)
```

- A span is kind client (3), with status error (2) when `failed`, else ok (1),
  and times as nanosecond text. Its resource names `serviceName`, `release` as
  `service.version` and `environment` as `deployment.environment`, under the
  scope `app-calls`.
- Its attributes are the caller's after the policy (refused keys dropped,
  values scrubbed and cut to 300 characters), then the base context's
  `screen`. A child logger's bound context is not added.
- A call whose ids are not hex of the right length (or are all zero), whose
  times are not milliseconds since the epoch or end before they start, or
  that has no name, is not sent, and `warn` says why: a receiver would refuse
  the whole request.
- A measurement is `{ type, values: { duration_ms }, timestamp, context }`,
  its context the base context's `screen` and `client`.
- Spans wait in a queue of their own, 100 long, so they never take a report's
  place: past it the oldest is dropped and counted in a `diagnostics_dropped`
  event with `kind: 'spans'`. One request carries up to 20 reports, 50 spans
  and 20 measurements. It goes on the 5 second timer, or as soon as 50 spans
  wait, so a screen that makes many calls at once does not overrun the queue
  between two ticks. A page has one request on its way at a time: the next
  goes when the receiver has answered, at once if as much as a request
  carries still waits, and none is made while a failed request waits for its
  retry or sending is paused. What is made meanwhile waits in its queue. Retries and pauses are the reports' own. When the page
  closes, reports go first and spans fill what is left of the keepalive
  budget.

### Work

`work` wraps a piece of the app's work once and sends one trace of it. It needs
`spans`, as call spans do.

```ts
// One call around a piece of work: one trace of it, however it ends.
const file = await telemetry.work('notes_export', async (work) => {
  const saved = await exportNote(note.id)
  work.log.info('notes_export_saved', { note_id: note.id }) // carries work_trace_id
  if (saved.partial) work.fail() // failed, though nothing was thrown
  return saved.file // comes back unchanged, as does anything thrown
})

// Work timed in another process, with its own ids:
telemetry.reportWork({
  name: 'notes_index_rebuild',
  traceId,              // 32 hex digits
  spanId,               // 16 hex digits
  startTime,            // ms since the epoch, fractions kept
  endTime,
  failed: false,
  logged: 'warn',       // optional: the worst it logged
})
```

- The trace is one span of kind internal (1), in the call spans' queue and
  format, with status error (2) when the work threw or called `fail()`, else ok
  (1). Its attributes are the base context's `screen`, and `logged`: `warn` or
  `error`, the worst the work logged through `work.log`. It has no parent, so
  work inside work is a trace of its own.
- An error the policy's `ignore` or `ignoreMessages` names, such as a
  cancellation, sends nothing.
- `work.log` is the logger's own `info`, `warn` and `error`. Its lines also
  carry the trace's id in `work_trace_id`. Logging an error does not fail the
  work.
- The name passes the policy's `checkName`: give it a fixed one, never an id.
  Under a refused name the work runs, `warn` says so, and no trace is sent.
- `work.traceId` is undefined when no trace will be sent: without `spans`,
  without a sink that takes work, under a refused name, or once telemetry is
  stopped. Lines then carry no `work_trace_id`.
- On the no-op logger (`enabled: false`, or outside a provider) `work` only
  runs what it is given, and `work.log` logs nothing, as the logger's own calls
  do.
- No failure inside telemetry changes what the app gets.
- `reportWork` checks ids and times as `reportCall` does, and the name as `work`
  does.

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
  call?(record: CallRecord): void
  work?(record: WorkRecord): void
  measurement?(record: MeasurementRecord): void
  flush(): Promise<void>
  stop?(): void
}
```

Built-ins:

- `createConsoleSink(options?)` — the development console transport.
- `createCollectorSink(options)` — sends to a browser receiver (Grafana Alloy
  `faro.receiver`) in Faro's payload shape, with no third-party code: batches
  of 20 within 5 s, repeats counted (see below), losses counted
  (`diagnostics_dropped`), one request on its way at a time, one retry while
  the page is open, a pause that doubles to 5 minutes for a receiver that
  cannot be reached, through which what waits is kept up to each queue's
  limit, a request with no answer given up after 30 s, and a closing page's
  requests kept within the browser's 60 KB keepalive budget. With
  `spans`, reported calls and work go as OTLP spans and timings as measurements.
- `createNoopTelemetry()` — the kill-switch logger (used internally when
  `enabled: false`).

### Repeats

The collector sends a report once a minute. The same report within it is
counted, and when the minute ends the last copy goes, with `repeated` saying
how many **more** there were.

- 5 copies are one line, then one with `repeated: 3`; 2 copies are two lines,
  the second without `repeated`. The lines sent plus every `repeated` are
  exactly what happened.
- A log line is the same when its level, name and details are, in any order.
  The ids of the trace it is about (`trace_id`, `work_trace_id`) and the base
  context do not count.
- One log name sends at most 10 different lines a minute at each level. Past
  that lines are counted together, and the last of them goes when the minute
  ends, saying how many more there were: 11 different lines are 10, then the
  11th.
- What is counted also goes when the page is hidden or closed, and with
  `flush()`. Counts wait through a pause, and give way to new reports. One that
  is lost is counted in `diagnostics_dropped` with every copy it stood for.
- An exception is the same by its type, value, `source` and top frame. One type
  from one `source` and top frame sends at most 10 different values a minute, in
  the same way: a message with an id in it is new every time, and one page that
  fails in a loop would otherwise send a report for each.
- An event is the same by its key, with no limit on how many differ.

### Utilities

- `redact(context, keys)` — case-insensitive, cycle-safe redaction.
- `scrubText(text)` / `scrubUrl(url)` — the default scrubber.
- `stackFrames(stack)` — an error stack's top frames, URL secrets redacted.
- `createMockSink(name?)` — recording sink for tests (`logs`, `spans`,
  `exceptions`, `events`, `calls`, `works`, `measurements`, `flushCalls`,
  `stopCalls`). Mirrors `createMockAIProvider`.
- `LEVEL_ORDER` — numeric level ordering for threshold comparisons.

## License

MIT
