---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The telemetry logger can report a page's uncaught failures. With `captureGlobalErrors: true`, `createTelemetry` listens for every error nothing caught (a `reportError` call is one) and every promise rejection nobody handled, and reports each through `exception()` with `source` `window_error` or `unhandled_rejection`, so the policy applies: `policy.ignore` leaves out what the app never reports (a request it cancelled), `policy.ignoreMessages` matches the browser's own words for an error event (`/^ResizeObserver loop/`), and a rejection with no reason is left out. Only one instance listens on a page: a later one replaces an earlier one, so no failure is reported twice, and `stop()` removes the listeners. `captureGlobalErrors` is also exported for use on its own.
