---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The telemetry logger can send an app's calls as OTLP spans and its timings as measurements, to the same browser receiver, with no tracing library in the app:

- `createTelemetry` takes `spans: { serviceName }`. With it, `telemetry.reportCall(call)` sends one finished attempt of a call (`traceId`, `spanId`, `name`, `startTime`, `endTime` in milliseconds since the epoch, `failed`, `attributes`) as an OTLP client span in OTLP's JSON encoding under the body's `traces` key: status error when `failed`, times as nanosecond text, and a resource naming the service, the release as `service.version` and the environment as `deployment.environment`. Without it, `reportCall` and `measure` do nothing and keep nothing.
- `telemetry.measure(type, durationMs)` sends `{ type, values: { duration_ms }, timestamp, context }` under the body's `measurements` key, with the base context's `screen` and `client`.
- `telemetry.spansOn()` says whether reported calls are sent: `spans` is set and the collector sink is running.
- A call's attributes pass the policy (refused keys dropped, values scrubbed and cut short), then the base context's `screen` is added. A call with ids or times a receiver would refuse is not sent, and `warn` says why.
- Spans have a queue of their own, 100 long, so they never take a report's place: past it the oldest is dropped and counted in `diagnostics_dropped` with `kind: 'spans'`. A request carries up to 20 reports, 50 spans and 20 measurements; retries and pauses are shared with reports; a closing page sends reports first and fills what is left of the keepalive budget with spans. Reports' own format, queue sizes and timers are unchanged.
- `TelemetrySink` gains optional `call` and `measurement` methods, and the mock sink records both. `@refraction-ui/react` re-exports the new types and constants.
