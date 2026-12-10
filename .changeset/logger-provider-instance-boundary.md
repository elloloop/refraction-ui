---
'@refraction-ui/react': minor
---

`TelemetryProvider` takes an instance the app made itself: `<TelemetryProvider telemetry={telemetry}>`, for a telemetry instance created at module scope, which may start (and capture failures) before React renders. Hooks and error boundaries below it use that instance; the provider makes none of its own. Passing the `createTelemetry` config as props still works and makes one instance, once.

`TelemetryErrorBoundary` reports a caught render error through `exception()`, with `source: 'render'` and its `context` prop, so the error's type, scrubbed message and stack frames come from the policy like every other failure. It no longer logs the raw message, stack and component stack at `error` level.
