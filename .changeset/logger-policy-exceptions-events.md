---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The telemetry logger gains `exception()`, `event()` and `stop()`, and a `policy` that decides what may leave the app. Every record passes through the policy before any sink sees it, whichever way it was made (a logger method, a child logger, `useLogger`, the error boundary).

- `policy.checkName` refuses a log name (sent as `log_name_refused`). `policy.refusedAs` leaves out a context key on a log, event, span or exception (an error boundary's `context` included) and lists it in `refused_keys`; an exception's `source` is the logger's own field and always kept. `policy.ignore` and `policy.ignoreMessages` drop errors that are never reported. `policy.describeError` names an exception's type, value or extra context.
- Every value and message is scrubbed of URL secrets, bearer and basic credentials, JWTs, email addresses and phone numbers, and cut to 300 characters. `scrubText` and `scrubUrl` are exported.
- `exception()` records the error's type, scrubbed value and parsed stack frames (`stackFrames`, top 30, URL secrets redacted). `context` adds a base context read as each record is made.
- The level methods take an optional third argument, the error a line is about: what `describeError` says of it (a failed call's trace id) is added after the base context; its message is not sent.

Behaviour changes:

- **The Grafana Faro engine is removed**, with `createFaroSink` and the optional `@grafana/faro-*` peer dependencies. Setting `endpoint` no longer loads Faro: with `release` and `environment` it attaches the built-in collector sink instead (see its changeset).
- **Context values are text.** Numbers and booleans arrive as strings, `null` and `undefined` are left out, and nested objects are no longer walked.
- **`error`, `fatal`, exceptions and events are never sampled**, and the production preset now keeps every record by default (it was 0.25). `sample` sets a fraction per level for `debug`, `info` and `warn`.
- **The manager no longer batches or flushes on page exit.** Records reach sinks as they are made; batching and page-exit delivery belong to a network sink. The presets lose `batch`, `batchSize` and `beaconFlush`.
- **The console sink is on only in development by default.** Set `console: true` to keep console output in production.
- **`SpanRecord` carries its error name and message scrubbed.**
- **A refused log name's text is scrubbed** before it appears in the core's warning.

What leaves is scrubbed more thoroughly (`scrubText`, `scrubUrl`):

- An email address or phone number in a URL's parameters or path is redacted, encoded or not, and wherever an encoded one is written (`?email=alice%40example.com`, `/users/%2B447700900123`, `phone=%2B44+7700+900123`, `alice%2540example.com`).
- Secrets written outside an absolute URL are redacted: `/callback?code=…`, `{"access_token":"…"}` (escaped `\"` too, and arrays), `password=…`, `Authorization: Token …`. Everyday names (`code`, `state`, `key`, …) count only after `=`, as URLs and form bodies write them, so `error code: 500` and a JSON error body's `"code": "not_found"` are kept.
- More secret names are recognised (`api-key`, `x-api-key`, `access_key`, `auth_code`, `private_key`, and session cookies: `sid`, `connect.sid`, `JSESSIONID`, `PHPSESSID`, `Cookie`).
- A credential after `bearer` or `basic` in another case is redacted when it looks like one (`bearer abc123`), and a plain word is kept (`basic validation failed`).
- URLs carried in parameters are followed four deep, and twice-encoded ones decoded; deeper nesting is redacted instead of overflowing the stack and losing the report. Email addresses with letters beyond ASCII are found.
- An exception's frames are read past the message the stack repeats, so a message line shaped like a frame is not sent as a file name; file names pass through the policy's scrubber and length too.
- An error whose message is not text is reported with it as text; one whose message or name cannot be read is reported without it, and never throws into the app. Attribute keys are scrubbed, and no caller can set or hide `refused_keys`. At most 16 KB of a value is scrubbed before it is cut short, and the word that cut split is redacted. JWTs are found by a linear scan; the old pattern took seconds on a long hostile message.
