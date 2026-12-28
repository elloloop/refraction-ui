---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

The telemetry logger keeps what it holds when the receiver is busy, and sends one request at a time:

- A page has one request to the receiver on its way at a time. A timed batch, a full batch of call spans, a retry and an app's own `flush()` each wait for the receiver's answer to the request before them. When that answer comes and as much as a request carries still waits (20 reports, 50 spans or 20 measurements), the next goes at once, so a slow receiver or a pause that just ended does not leave the queues full. Before, a burst of calls could have four requests in flight beside the timer's, enough to fill a receiver that bounds how many it takes at once, so the page's own next request was refused.
- **Changed:** a pause no longer throws away what was made during it. After a request and its one retry are not taken, sending still pauses (30 seconds at first, up to 5 minutes), but reports, call spans and measurements wait in their queues, up to each queue's limit, and go when the pause ends. Only the batch that was not taken, and what came in past a full queue, is counted in `diagnostics_dropped`. Before, everything made during a pause was counted as lost.
- **Changed:** a page hidden or closed during a pause sends nothing and keeps what waits, so a page that was only hidden sends it when the pause ends. Outside a pause a closing page sends all it has at once, as before.
- **Changed:** an app's own `flush()` sends its batches one after another, each when the one before is taken, and stops at one that is not.
- A request the receiver has not answered in 30 seconds (`REQUEST_TIMEOUT_MS`) is given up as one that may be tried again, so one request that never ends cannot hold back the rest. A custom `deliver` must settle, as before.
- **Removed:** `MAX_EARLY_REQUESTS`. With one request at a time there is no such number. A burst now has room for 150 call spans (50 on their way and 100 waiting) before the oldest waiting are dropped and counted.
