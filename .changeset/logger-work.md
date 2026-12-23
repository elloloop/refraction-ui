---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The telemetry logger traces a piece of the app's work with one call, counts repeats without losing any, and no longer drops call spans in a burst:

- `telemetry.work(name, run)` runs `run` and sends one trace of it, as an OTLP internal span beside the call spans: its start and end, status error when it threw or called `fail()`, the base context's `screen` and, in `logged`, the worst it logged. `run` gets `{ traceId, log, fail }`, and lines written with that `log` carry the trace's id in `work_trace_id`. What `run` returns or throws always comes back unchanged. A cancellation the policy ignores sends nothing. Without `spans`, or under a name `checkName` refuses, the work only runs and `traceId` is undefined.
- `telemetry.reportWork(work)` sends finished work timed elsewhere in the same way, with no screen.
- `TelemetrySink` gains an optional `work` method, and the mock sink records it. `LogRecord.key` now holds a line's details.
- A log line repeats another only when its details are the same too, less the ids of the trace it is about. When a minute with copies ends, or the page is hidden or closed, the last copy goes with `repeated` saying how many **more** there were, so the lines sent plus every `repeated` are exactly what happened. Before, a count was said only with the next copy, and lost when none came. This holds for exceptions and events too.
- One log name sends at most 10 different lines a minute at each level (`MAX_LINES_PER_NAME`). Those past it are counted together, and the last of them goes when the minute ends.
- A lost line is counted in `diagnostics_dropped` with every copy it stood for.
- As soon as 50 call spans wait they are sent, not only on the 5 second timer, so a screen that makes many calls at once does not overrun the queue. At most 4 such early requests are in flight (`MAX_EARLY_REQUESTS`), and none is made while a failed request waits for its retry or sending is paused.
