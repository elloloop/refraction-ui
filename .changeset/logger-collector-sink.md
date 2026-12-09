---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The telemetry logger can send to a browser receiver again, with no third-party code. With `endpoint`, `release` and `environment`, `createTelemetry` attaches the new collector sink (`createCollectorSink`), which posts records in Faro's payload shape to a Grafana Alloy `faro.receiver`:

- Reports wait up to 5 seconds and go 20 to a request; the same report within a minute is counted and the count sent with its next one (`repeated`).
- A receiver that cannot be reached is paused (30 seconds, doubling to 5 minutes); what it missed is counted and sent as a `diagnostics_dropped` event with the next request it takes. The console says so once.
- A failed request (network error, 408, 429 or 5xx) is retried once while the page is open, honouring a readable `Retry-After` up to 30 seconds.
- When the page is hidden or closed, what is waiting goes at once, kept alive. Requests made then stay, with every keepalive request still in flight, within a 60 KB keepalive budget: stacks are cut to 5 frames, then reports are dropped and counted in the same request, rather than sent as ordinary requests the browser would cancel. A larger batch sent as an ordinary request while the page was open can still be cancelled if the page closes before it completes.
- Each request carries the app, release, environment, the page address and a coarse browser summary (`browserSummary`), never the user-agent string. Spans are sent, as `span.<name>` events, only with `sendSpans: true`.
- The page address is the origin and path only: no query or fragment, every path segment that holds an email address or phone number, or names one record (an id, a hash, a reset code), redacted (`scrubPath`), and the policy's scrubber applied.
- An `endpoint` without `release` and `environment` sends nothing, and the logger warns once. The Astro `TelemetryScript` takes `release` and `environment` props for this.
- A loss count waiting when the receiver is paused is counted for the reports it stands for, not as one.
- `@refraction-ui/react` re-exports the logger's whole public API (the policy and error-description types, the collector's payload and delivery types, `captureGlobalErrors`, `stackFrames`, `browserSummary`, and the collector's timing and size constants), so an app needs no other package to configure, test or type against it.
