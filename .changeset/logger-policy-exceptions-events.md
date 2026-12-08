---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The telemetry logger gains `exception()`, `event()` and `stop()`, and a `policy` that decides what may leave the app. Every record passes through the policy before any sink sees it, whichever way it was made (a logger method, a child logger, `useLogger`, the error boundary).

- `policy.checkName` refuses a log name (sent as `log_name_refused`). `policy.refusedAs` leaves out a log, event or span attribute key and lists it in `refused_keys`. `policy.ignore` and `policy.ignoreMessages` drop errors that are never reported. `policy.describeError` names an exception's type, value or extra context.
- Every value and message is scrubbed of URL secrets, bearer and basic credentials, JWTs, email addresses and phone numbers, and cut to 300 characters. `scrubText` and `scrubUrl` are exported.
- `exception()` records the error's type, scrubbed value and parsed stack frames (`stackFrames`, top 30, URL secrets redacted). `context` adds a base context read as each record is made.
- The level methods take an optional third argument, the error a line is about: what `describeError` says of it (a failed call's trace id) is added after the base context; its message is not sent.

Behaviour changes:

- **The Grafana Faro engine is removed**, with `createFaroSink` and the optional `@grafana/faro-*` peer dependencies. Setting `endpoint` no longer loads Faro; a network sink for it comes in a later release. Until then records go to the console (in development) and to sinks added with `addSink`.
- **Context values are text.** Numbers and booleans arrive as strings, `null` and `undefined` are left out, and nested objects are no longer walked.
- **`error`, `fatal`, exceptions and events are never sampled**, and the production preset now keeps every record by default (it was 0.25). `sample` sets a fraction per level for `debug`, `info` and `warn`.
- **The manager no longer batches or flushes on page exit.** Records reach sinks as they are made; batching and page-exit delivery belong to a network sink. The presets lose `batch`, `batchSize` and `beaconFlush`.
- **The console sink is on only in development by default.** Set `console: true` to keep console output in production.
- **`SpanRecord` carries its error name and message scrubbed.**
- **A refused log name's text is scrubbed** before it appears in the core's warning.
