# @refraction-ui/react

## 0.34.0

### Minor Changes

- 6897998: Combobox: a field to type in, and a list that opens where it belongs.
  
  - `ComboboxField` replaces `ComboboxTrigger` and `ComboboxInput` with one field. It shows the selected label, empties for typing when it is focused or clicked, and brings the label back when it is left without a choice.
  - `ComboboxMatch` marks the letters of an option that match what is typed. `useComboboxQuery` gives any part of the combobox the typed text.
  - `ComboboxContent` opens next to its trigger or field, in both `portal` modes, instead of at the end of the page. It goes above when there is no room below, stays inside the viewport, follows the page and never moves its layout. New props: `align` and `sideOffset`.
  - The highlighted option scrolls into view inside the list, and opening the list highlights the selected option.
  - A pointer at rest over the list no longer takes the highlight from the arrow keys in Safari.
  - The selected label stays after the list closes when the items are composed by hand, `ComboboxList` without children lists `options`, and server-rendered ids match in the browser.

## 0.33.0

### Minor Changes

- ef68ca9: The telemetry logger traces a piece of the app's work with one call, counts repeats without losing any, and no longer drops call spans in a burst:
  
  - `telemetry.work(name, run)` runs `run` and sends one trace of it, as an OTLP internal span beside the call spans: its start and end, status error when it threw or called `fail()`, the base context's `screen` and, in `logged`, the worst it logged. `run` gets `{ traceId, log, fail }`, and lines written with that `log` carry the trace's id in `work_trace_id`. What `run` returns or throws always comes back unchanged. A cancellation the policy ignores sends nothing. Without `spans`, or under a name `checkName` refuses, the work only runs and `traceId` is undefined.
  - `telemetry.reportWork(work)` sends finished work timed elsewhere in the same way, with no screen.
  - `TelemetrySink` gains an optional `work` method, and the mock sink records it. `LogRecord.key` now holds a line's details.
  - A log line repeats another only when its details are the same too, less the ids of the trace it is about. When a minute with copies ends, or the page is hidden or closed, the last copy goes with `repeated` saying how many **more** there were, so the lines sent plus every `repeated` are exactly what happened. Before, a count was said only with the next copy, and lost when none came. This holds for exceptions and events too.
  - One log name sends at most 10 different lines a minute at each level (`MAX_LINES_PER_NAME`). Those past it are counted together, and the last of them goes when the minute ends.
  - A lost line is counted in `diagnostics_dropped` with every copy it stood for.
  - As soon as 50 call spans wait they are sent, not only on the 5 second timer, so a screen that makes many calls at once does not overrun the queue. At most 4 such early requests are in flight (`MAX_EARLY_REQUESTS`), and none is made while a failed request waits for its retry or sending is paused.

## 0.32.0

### Minor Changes

- c295f0d: The `refraction` command works in Flutter apps. A Dart project is found by its `pubspec.yaml`, and
  every command reads the catalogue of the `refraction_ui` version that project resolved: `list`,
  `search`, `show` and `tokens` print Dart imports, constructor parameters and
  `context.refractionColors.<name>`; `doctor` checks the package, the theme and the imports; `check`
  applies its five rules to Dart files; `describe`, `info`, `update`, `init` and `create` follow.
  `refraction_ui` brings the command itself, as `dart run refraction_ui:refraction`.
  
  `refraction update` no longer offers the latest release to a project that is on a pre-release
  ahead of it.

## 0.31.0

### Minor Changes

- 1b3b281: Add the `refraction` command. It looks up components, props and tokens for the installed version (`list`, `search`, `show`, `tokens`), checks a project (`doctor`, `check`, `describe`, `info`, `update`), draws components and photographs a running app (`preview`, `screen`, `layout`), and sets projects up (`create`, `init`, `skills`). `@refraction-ui/astro` also ships the default theme as `@refraction-ui/astro/styles.css`.
- 623c833: Add `Snackbar`: a transient message with at most one action, such as Undo. It announces itself politely, waits while pointed at or focused, and closes by itself.
- 623c833: Add `SwatchPicker`: one colour from a few, as round swatches. It is a group of native radios, so the arrow keys move between the colours and a screen reader names each one.

## 0.30.0

### Minor Changes

- c81072b: The telemetry logger can send an app's calls as OTLP spans and its timings as measurements, to the same browser receiver, with no tracing library in the app:
  
  - `createTelemetry` takes `spans: { serviceName }`. With it, `telemetry.reportCall(call)` sends one finished attempt of a call (`traceId`, `spanId`, `name`, `startTime`, `endTime` in milliseconds since the epoch, `failed`, `attributes`) as an OTLP client span in OTLP's JSON encoding under the body's `traces` key: status error when `failed`, times as nanosecond text, and a resource naming the service, the release as `service.version` and the environment as `deployment.environment`. Without it, `reportCall` and `measure` do nothing and keep nothing.
  - `telemetry.measure(type, durationMs)` sends `{ type, values: { duration_ms }, timestamp, context }` under the body's `measurements` key, with the base context's `screen` and `client`.
  - `telemetry.spansOn()` says whether reported calls are sent: `spans` is set and the collector sink is running.
  - A call's attributes pass the policy (refused keys dropped, values scrubbed and cut short), then the base context's `screen` is added. A call with ids or times a receiver would refuse is not sent, and `warn` says why.
  - Spans have a queue of their own, 100 long, so they never take a report's place: past it the oldest is dropped and counted in `diagnostics_dropped` with `kind: 'spans'`. A request carries up to 20 reports, 50 spans and 20 measurements; retries and pauses are shared with reports; a closing page sends reports first and fills what is left of the keepalive budget with spans. Reports' own format, queue sizes and timers are unchanged.
  - `TelemetrySink` gains optional `call` and `measurement` methods, and the mock sink records both. `@refraction-ui/react` re-exports the new types and constants.

## 0.29.1

### Patch Changes

- 1f67979: The telemetry scrubber closes three gaps a review found. A `Cookie:` or `Set-Cookie:` line is redacted to its end, so every cookie on it goes, not only the first. A secret written after a bare `:` is redacted to the end of its line (`password: correct horse battery staple`), not only its first word. `pw`, `pass`, `pin` and `passphrase` are recognised; `pw`, `pass` and `pin` only after `=`, so `pass: true` and `pin: 2` stay readable.

## 0.29.0

### Minor Changes

- a9a55f0: `RefractionComposer` takes `attachmentTray` (default `true`). Set it to `false` when the host draws its own row of attached files (thumbnails, upload progress, retry): the composer stops drawing its chips but still stages, validates and submits the attachments. The behaviour matches a local patch an app carried on 0.27.0, so that app can drop the patch.
  
  A pasted, dropped or picked file's preview link (`previewUrl`) is now released however its attachment is removed: through the built-in chip, through `apiRef`'s `removeAttachment` or `reset`, or by the composer unmounting with it still staged. Before, only the built-in chip released it, so a host drawing its own chips leaked every link it removed. A submitted file's link is kept, since it goes to the host with the submission, and a link the host added itself stays the host's to release.
- bb49a94: The telemetry logger can send to a browser receiver again, with no third-party code. With `endpoint`, `release` and `environment`, `createTelemetry` attaches the new collector sink (`createCollectorSink`), which posts records in Faro's payload shape to a Grafana Alloy `faro.receiver`:
  
  - Reports wait up to 5 seconds and go 20 to a request; the same report within a minute is counted and the count sent with its next one (`repeated`).
  - A receiver that cannot be reached is paused (30 seconds, doubling to 5 minutes); what it missed is counted and sent as a `diagnostics_dropped` event with the next request it takes. The console says so once.
  - A failed request (network error, 408, 429 or 5xx) is retried once while the page is open, honouring a readable `Retry-After` up to 30 seconds.
  - When the page is hidden or closed, what is waiting goes at once, kept alive. Requests made then stay, with every keepalive request still in flight, within a 60 KB keepalive budget: stacks are cut to 5 frames, then reports are dropped and counted in the same request, rather than sent as ordinary requests the browser would cancel. A larger batch sent as an ordinary request while the page was open can still be cancelled if the page closes before it completes.
  - Each request carries the app, release, environment, the page address and a coarse browser summary (`browserSummary`), never the user-agent string. Spans are sent, as `span.<name>` events, only with `sendSpans: true`.
  - The page address is the origin and path only: no query or fragment, every path segment that holds an email address or phone number, or names one record (an id, a hash, a reset code), redacted (`scrubPath`), and the policy's scrubber applied.
  - An `endpoint` without `release` and `environment` sends nothing, and the logger warns once. The Astro `TelemetryScript` takes `release` and `environment` props for this.
  - A loss count waiting when the receiver is paused is counted for the reports it stands for, not as one.
  - `@refraction-ui/react` re-exports the logger's whole public API (the policy and error-description types, the collector's payload and delivery types, `captureGlobalErrors`, `stackFrames`, `browserSummary`, and the collector's timing and size constants), so an app needs no other package to configure, test or type against it.
- bb49a94: The telemetry logger can report a page's uncaught failures. With `captureGlobalErrors: true`, `createTelemetry` listens for every error nothing caught (a `reportError` call is one) and every promise rejection nobody handled, and reports each through `exception()` with `source` `window_error` or `unhandled_rejection`, so the policy applies: `policy.ignore` leaves out what the app never reports (a request it cancelled), `policy.ignoreMessages` matches the browser's own words for an error event (`/^ResizeObserver loop/`), and a rejection with no reason is left out. Only one instance listens on a page: a later one replaces an earlier one, so no failure is reported twice, and `stop()` removes the listeners. `captureGlobalErrors` is also exported for use on its own.
- bb49a94: The telemetry logger gains `exception()`, `event()` and `stop()`, and a `policy` that decides what may leave the app. Every record passes through the policy before any sink sees it, whichever way it was made (a logger method, a child logger, `useLogger`, the error boundary).
  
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
- bb49a94: `TelemetryProvider` takes an instance the app made itself: `<TelemetryProvider telemetry={telemetry}>`, for a telemetry instance created at module scope, which may start (and capture failures) before React renders. Hooks and error boundaries below it use that instance; the provider makes none of its own. Passing the `createTelemetry` config as props still works and makes one instance, once.
  
  `TelemetryErrorBoundary` reports a caught render error through `exception()`, with `source: 'render'` and its `context` prop, so the error's type, scrubbed message and stack frames come from the policy like every other failure. It no longer logs the raw message, stack and component stack at `error` level.
- d39380e: Add `SplitButton` to `@refraction-ui/react`: a primary action fused with a caret that opens a menu of secondary actions. `SplitButtonAction` and `SplitButtonTrigger` are two real buttons with their own accessible names (the caret defaults to "More options"); `SplitButtonMenu` is DropdownMenu's content, filled with `DropdownMenuItem`s. ArrowDown on the caret opens the menu, Escape returns focus to the caret, both parts take Button's variants and sizes and follow `disabled`, and each part's hit area extends to 44 px. (#301)

### Patch Changes

- d39380e: Fix `DropdownMenuContent` with `align="end"` or `align="center"` opening at the left edge of the page the first time it opens. The menu is now measured at its own width, not the width of `<body>`, before it is placed against the trigger.

## 0.28.0

### Minor Changes

- ea602b0: Add `AdaptiveTabNav`: one primary navigation for a handful of top-level sections, drawn as pill tabs inside a top bar on a wide viewport and docked to the bottom of the screen as a tab bar below 768px (clear of the home indicator), from a single element. Tabs are native buttons with ReactNode icons hidden from assistive tech; `active` (or `null` for a page outside every section) marks one `aria-current="page"`, and `onSelect` hands the chosen id to the caller so a client-side router can navigate. Tabs are at least 2.75rem tall, adjustable with `--rfr-tab-nav-target`; `ADAPTIVE_TAB_NAV_DOCK_MEDIA_QUERY` is the docking breakpoint for padding content.
- ea602b0: AvatarGroup: whole presence dots, a fallback for missing photos, and a "+N" badge that can be a real button.
  
  - The presence dot is no longer cut off by its avatar's edge or hidden under the next avatar in the stack: it sits on top (`z-10`), and the group keeps it within itself (`isolate`).
  - A photo is laid over the initials, which show while it loads and stay when it fails, including a photo that failed before the page hydrated or the Astro script ran. The photo is decoration (`alt=""`); the avatar already carries the name.
  - `onOverflowClick` (React) and `overflowButton` (Astro) make the "+N" badge a button with a visible focus ring, e.g. to open a list of everyone. React passes the button, to anchor a popover to it; in Astro, listen for `click` on `[data-rfr-avatar-group-overflow]`.
  - The group's ids come from `useId` in React, so a server-rendered group hydrates without a mismatch.
  - The `xs` size's text is `0.625rem` instead of `10px`, so it follows the user's font size.
  - `@refraction-ui/astro` now exports `AvatarGroup` (before, the meta exported nothing for it), and `@refraction-ui/react` now exports the `AvatarUser` type.
  
  **Changed:** without a handler, the "+N" badge is labelled as an image ("2 more users"), not as a button that did nothing when pressed. The avatar root no longer clips (`overflow-hidden` is gone from `avatarVariants`); the photo and the initials round and clip themselves (`rounded-[inherit]`). Other content placed in a styled avatar is no longer clipped to its shape.
- ea602b0: Avatar: show presence.
  
  - `presence` (`'online' | 'away' | 'busy' | 'dnd' | 'offline'`) draws a dot at the avatar's bottom end corner, in the same colours as `PresenceIndicator` (both now read one status-to-colour map). `avatarPresenceVariants` exposes its classes. It sits over the edge with a ring in the page background, scales with `size` and sits just off the corner of a `square` avatar.
  - A named avatar (`aria-label`) adds the status to its name, "Ada Lovelace (Away)", and hides the dot from assistive tech; an unnamed avatar names the dot itself ("Away"). `presenceLabel` sets the status words, e.g. for another language. `data-presence` on the root and `data-status` on the dot are styling hooks.
  - `@refraction-ui/astro` now exports `Avatar`, `AvatarImage` and `AvatarFallback` (before, the meta exported nothing for them), and the Astro `Avatar` takes the same `presence` and `presenceLabel`.
  
  **Changed:** so the dot is not cut off, the avatar root no longer clips (`overflow-hidden` is gone from `avatarVariants`). The image and the fallback round and clip themselves instead (`rounded-[inherit]`), and the image is laid over the fallback (`absolute inset-0`), so the initials show while a photo loads. Content other than `AvatarImage` and `AvatarFallback` placed inside an avatar is no longer clipped to its shape; give it `rounded-[inherit] overflow-hidden` to keep that.
- ea602b0: Add an opt-in `touchTarget` prop to Button. It grows the clickable area to at least 44×44 CSS px (the WCAG 2.5.5 target size, and larger when the reader's root text size is larger) with an invisible centred pseudo-element, so the small icon sizes (`icon`, `icon-sm`, `icon-xs`) can meet the target without changing how the button looks or the space it takes. It is off by default, so existing layouts do not shift. The button gets `data-touch-target`, and the class string is exported from the core as `buttonTouchTargetStyles` for custom controls. Keep neighbouring targets' centres at least 44px apart; an ancestor with `overflow: hidden` clips the extension.
- ea602b0: `CallControls` can now be a call dock. Pass the controls as props — `mic`, `camera`, `screenShare`, `hand`, `reactions`, `captions`, `pip`, `record`, `chat`, `people` and `onLeave` — and it draws them in named groups (audio and video, call actions, panels) with a leave button. Each control renders only when given, keeps one name and reports its state with `aria-pressed`; counts show as badges and are read with the name ("Chat (3)"); a pending control stays focusable with `aria-disabled`. The mic and camera take a `menu` slot joined to the toggle, for a device picker's trigger (style it with `callControlsMenuTriggerClass`). When the dock's own width is under 600 px, the call actions and panel toggles move into a "More controls" panel. Left/right arrows, Home and End now move between the toolbar's buttons in both the dock and the composable toolbar. Strings and icons can be replaced through `labels` and `icons`. The existing children API is unchanged, and the grouping and state rules are a headless core with their own tests.
- ea602b0: Add `CollapsibleRail`, `RailEdgeToggle`, `RailBackdrop` and `useCollapsibleRail`: a side navigation rail with a full and a collapsed width that becomes an off-canvas overlay below 768px. The hook remembers the wide-viewport width under an optional `storageKey` (narrow-viewport use never overwrites it, and unusable storage warns once in development), server-renders a closed overlay so a phone never paints it before hydration, makes a closed overlay inert, moves focus into the overlay when it opens and back to the opener when it closes, and closes it on Escape. A click on the rail's empty space flips the width; clicks on its links, controls or portals do not.
- ea602b0: `DatePicker` takes `presets`: one-click dates shown as buttons after the input, such as "Today", "Tomorrow" and "Next week".
  
  - `createDefaultDatePresets({ labels, weekStartsOn })` gives those three, with translated labels and the locale's first day of the week ("Next week" is the next one). Add your own presets as data: `{ id, label, weekday?, days? }` moves to the next `weekday` after today, then adds `days`.
  - Each preset is a native button in the tab order after the input, chosen with Enter or Space, inside a group named by `presetsLabel` (default "Date shortcuts"). Labels are shown as given.
  - A preset outside `minDate` or `maxDate` is disabled. Each resolves again when chosen, so a page left open past midnight picks the right day. With `showTime`, the time already chosen is kept.
  - React calls `onChange` with the chosen day. Pass `today` when server-rendering presets with `minDate` or `maxDate` so the server and the browser agree on which are disabled.
  - Astro resolves presets in the browser, so a statically built page stays correct, and fills the input with `input` and `change` events like a typed date. `DatePicker` is now exported by name from `@refraction-ui/astro`.
- ea602b0: Add `Field`: a labelled form control with an optional hint that works with any control and any (or no) form library. The label names the control by id, the hint describes it, and a render-function child wires a control nested inside a wrapper. Stacked and inline layouts, `labelTone` for a regular or eyebrow label, and `grow` for wrapping rows.
- ea602b0: LiveTranscript shows both sides of a call, interim lines that settle into their finals, and can follow the live line.
  
  - `TranscriptEntry` gains `side` (`'me' | 'them'`), `interim` and `startMs`. Your lines sit at the end edge and theirs at the start edge, each in its own bubble. Interim lines are muted with a dotted underline, carry a screen-reader "still listening" suffix (`interimLabel`) and are kept out of the log's announcements until their final replaces them.
  - New `applyTranscriptUpdate(entries, result)`: each side keeps one interim line, a final replaces it, and finals from both sides are ordered by `startMs`.
  - The panel is focusable by default (`tabIndex` 0) so it can be scrolled from the keyboard; pass `tabIndex={-1}` (React) or `tabindex={-1}` (Astro) to opt out.
  - React only: `autoFollow` keeps the newest line in view, pauses when the reader scrolls up, and shows a "Jump to live" control (`jumpToLiveLabel`) that resumes it, without animation under reduced motion.
  
  Breaking for direct users of the core helpers only: `TranscriptBlock.texts` is now `lines` (`{ id, text, interim }`), and `transcriptTextLineClass` is now `transcriptTextLineVariants`. Neither is exported by `@refraction-ui/react` or `@refraction-ui/astro`.
- ea602b0: Add `MediaFrame`: a fixed-aspect box for an image, a video or a live preview on a letterbox surface, with an optional corner caption. `ratio` takes a number, `"w:h"` or `"w/h"` and falls back to a square (with a development warning) when it is unusable; the frame exposes `data-orientation`. `labelPosition` corners are logical, so they follow the writing direction, and `tone` switches the letterbox between the neutral surface and the theme's tertiary accent.
- ea602b0: ReactionBar: show who reacted, fold long bars behind "+N", and hand the add button to a picker.
  
  - A `Reaction` takes an optional `label` (its accessible name; defaults to the emoji) and `reactors` (who reacted). A pill with reactors gets a tooltip, "Ana, Sam and 3 others reacted with Agree", on hover and keyboard focus but not on touch; Escape dismisses it before an enclosing dialog sees the key, and the pill references it with `aria-describedby`. The tooltip lines up with the pill's start edge, or its end edge when that keeps it on screen (`getReactorsTooltipAlign`). `formatReactorNames` is exported for the same sentence elsewhere.
  - `maxVisible` shows that many reactions and a "+N" button (`aria-expanded`, "Show N more reactions") that expands the bar in place and collapses it again.
  - `strings` overrides every user-facing string: the group label, the add label, the overflow text and labels, each pill's name and the who-reacted sentence.
  - Pills, the add button and the overflow button show a focus-visible ring, and drop their colour transition under reduced motion.
  - The Astro bar now toggles, expands and shows who reacted in the browser too, with every string resolved on the server, and `@refraction-ui/astro` exports it: `import { ReactionBar } from '@refraction-ui/astro'` (before, the meta exported nothing for it).
  
  **Breaking change:** the add button no longer reports a hard-coded 👍. (This is technically a breaking change but is being shipped as a `minor` per `0.x` semver convention.)
  
  Migration:
  
  - React: `onAdd(emoji)` is now `onAddReaction(trigger)`, called with the add button so a picker can anchor to it and return focus to it. The add button renders only when `onAddReaction` is given; `showAddButton={false}` still hides it.
  - Headless core: `createReactionBar` no longer takes `onAdd` or returns `add()`; open your picker from the add button and call `toggle(emoji)` or update `reactions` with the choice.
  - Astro: the `rfr-reaction-add` event's detail is `{ trigger }` (the add button) instead of `{ emoji }`.
- ea602b0: Toasts can carry a title and an action such as Undo: `toast(message, { title, action: { label, onClick } })`. Choosing the action closes the toast, then runs the callback once. `toast(message)` and `toast(message, { variant, duration })` work as before.
  
  The React `Toaster` is now a labelled landmark region (`aria-label`, default "Notifications") with a polite and an assertive live region that exist before any toast, so each new toast is announced once: errors assertively, other variants politely. Toasts inside a `Toaster` are no longer `role="alert"` themselves, so no toast is announced twice; a standalone `Toast` still is. Select rendered toasts with `[data-rfr-toast]`.
  
  The auto-dismiss countdown now really pauses while a toast is hovered or holds focus, and resumes with the time it had left (the manager gains `pause(id)` and `resume(id)`). Escape closes the focused toast, and focus returns to where it was before it entered the toasts. The action and dismiss buttons get a keyboard-only focus ring, the dismiss button's name can be set with `dismissLabel`, and toast transitions are off for users who prefer reduced motion (in Astro too).
- ea602b0: Add `VideoStage`, the stateful stage of a video call, built on `VideoTile`. It shows a grid that pages past four tiles (two rows that scroll sideways on a landscape stage, two columns that scroll down on a portrait one, with previous and next buttons and a scroll thumb), and a presentation layout with one participant on the stage and the rest in a rail beside it or, on a portrait or narrow (under 600 px) stage, below it. Each tile's options pin it to the stage ("Spotlight") or maximize it over the whole stage, and `renderTileActions` adds your own actions. A pin beats a shared screen, which beats the active speaker; a screen share that starts during the call is pinned, and `autoSpotlightSpeaker` puts the speaker on the stage until someone else speaks. Pin and zoom can be controlled or uncontrolled. Media comes in through `renderMedia`, so the stage works with any call SDK. Escape closes the options and leaves the maximized view, focus follows the participant after each action, the layout under a maximized tile is inert, and paging respects reduced motion. The layout and selection rules are a headless core with their own tests.
- ea602b0: Show live media and call state on video tiles. `VideoGrid` gains `renderMedia` (a participant's `<video>`, transport-agnostic) and `renderTile` (custom or extended tiles, with the region and default tile props), and its participant type is generic so your own fields reach both. Grid rows now pack to the top instead of stretching into each other when the parent is shorter than the grid, and the speaker-view spotlight tile fills its area instead of overflowing it.
  
  `VideoTile` gains `handRaised`, `screenShare` (a "Presenting" qualifier on the name, a screen icon and letterboxed media), a `menu` slot for tile options, `fill` and localisable `labels`. The speaking and pinned highlights move from an outer ring, which a clipping parent cut off, to an inset edge drawn above the media with the success and primary tokens, plus a sound-wave icon and a pin badge so neither cue is colour-only. Media children now fill the tile, a long name truncates inside the chip, and the avatar circle and its initials shrink with the tile so they never run under the name chip. The Astro `VideoTile` matches and is exported by name.

### Patch Changes

- ea602b0: `FloatingReactions` now ships its own motion. The overlay renders the keyframes it animates with, so reactions rise and fade without any global CSS; before, they stayed still unless the app defined a `float-up` keyframe itself (that rule is no longer used and can be removed). Each reaction animates for exactly `REACTION_LIFETIME_MS`, the time `useFloatingReactions` removes it after. Under `prefers-reduced-motion: reduce` a reaction no longer moves: it stays where it appeared and fades out. In React 19 the stylesheet is hoisted into the document head once, however many overlays render. `ReactionBurst` stays a still preview of one reaction in its lane and never floats away.
- ea602b0: Show a keyboard focus ring on every ThreadView, Calendar and AppShell control without relying on a global `:focus-visible` rule in the host app. ThreadView reaction pills and the Reply action, Calendar days and month buttons, and the AppShell sidebar toggle now carry the shared `focus-visible` ring, and ThreadView reveals its hover-only actions while one of them has focus. The Astro calendar's client re-render now uses the core day styles, so its days keep the ring after a month change.
- ea602b0: Size small text in rem instead of pixels so it follows the reader's browser text-size setting. Badge (`sm`), SocialAuthButton's "Last used" badge, SectionHead, PageHeader and AudienceFeatureCard kickers, the Table eyebrow header, AudioRoom badges, the CallControls label, BrowserChromeMock, FunnelChart, LineChart, DiffViewer and the Composer trigger menu heading now use rem values equal to their former pixel sizes at the default 16px root, so nothing moves for readers who keep the default. DiffViewer's file tabs and status bar heights are in rem too, so they grow with their text instead of clipping it.
- ea602b0: Toasts no longer let the page show through or spill off small screens.
  
  - The tinted variants (success, error, warning) paint their tint over an opaque background, so content behind a toast no longer shows through.
  - The toaster keeps a 16px gutter on both sides. On a phone it spans the screen minus the gutters instead of overflowing the left edge; on wider screens it stays at the bottom right, capped at `max-w-sm`.
  - A long unbroken message, such as a URL, wraps instead of pushing the dismiss button out of the toast.
  - The React `Toaster` and `Toast` carry the `data-rfr-toaster` and `data-rfr-toast` hooks the Astro ones already had.
  - The Astro programmatic toast uses the shared variant classes instead of its own copy, and an unknown variant falls back to `default`.

## 0.27.0

### Minor Changes

- 84a3384: Add `ColorChip` to `@refraction-ui/react`: a label with a categorical colour (`dot` on a `wash`) and an optional `hint`; with `onEdit` the whole chip is one button named by `editLabel` with an `editTooltip`. `colorFor(key)` picks a stable category for an id. `@refraction-ui/tailwind-config` gains an eight-entry categorical palette (`--category-N`, `-wash`, `-foreground`; Tailwind `category-N` colours), contrast-checked in light and dark for every theme. (#593)
- 84a3384: Add `CommandDialog` to `@refraction-ui/react`: the existing Command inside Dialog, toggled by ⌘K on Apple platforms and Ctrl+K elsewhere (`shortcut`, `platform`, or `false`), with filter chips (`filters`, `activeFilter`), recent items (`recentItems`, `maxRecentItems`) and caller-driven grouped results (`groups`, `groupOrder`, `loading`, `onQueryChange`) whose matches are highlighted with HighlightText. (#583)
- 84a3384: Add `ContextMenu` to `@refraction-ui/react`: a menu opened at the pointer on right-click or long-press (`longPressDelay`) and at the focused element on Shift+F10 / the ContextMenu key, with `ContextMenuItem` (shaped like `DropdownMenuItem`: `disabled`, `onSelect`, plus `variant="destructive"`), checkbox and radio items, labels, separators, shortcuts and `ContextMenuSub` submenus with hover intent. Roving focus, typeahead, collision-aware flip/shift positioning in a portal, and focus return on Escape or outside press. (#562)
- 84a3384: Add `EmojiGlyph` to `@refraction-ui/react` (#575): `<EmojiGlyph emoji="👍" size={20} animate />` draws the animated Noto art where the library ships one, otherwise the Twemoji still, otherwise the native glyph — the same props, art keys and manifest as Flutter's `RefractionEmojiGlyph`. Animation (lottie-web plus one Lottie file) loads on first use only, from `animatedBaseUrl` (a pinned jsDelivr mirror of the Flutter assets by default); `animate={false}` and `prefers-reduced-motion` always show the still. Also exports `emojiGlyphKey`, `resolveEmojiGlyphSources` and an injectable `loadAnimation` seam.
- 84a3384: Add `EventCalendar` to `@refraction-ui/react`: day, week and month views with today / previous / next and a view switch, an all-day row, a current-time line and month "+N more" overflow, with overlapping events laid out in lanes by a pure, clock-free core (events and `now` are display-zone `{ date, minutes }` values). Supports click / drag / keyboard create via `onCreate`, `onSelectEvent`, keyboard navigation between days and events, and controlled or uncontrolled `view` / `date`. (#587)
- 84a3384: Add `FileCard` to `@refraction-ui/react`: an attachment card with a kind icon from the MIME type or extension, a middle-truncated name that keeps the extension, size, duration and pixel size, and `uploading` (progress bar, `onCancel`), `failed` (`error`, `onRetry`) and `done` (`onDownload`, `actions`) states; it opens as a `<button>` (`onOpen`) or a link (`href`). The pure helpers `formatFileCardBytes`, `formatFileCardDuration`, `formatFileCardDimensions`, `truncateFileCardName` and `resolveFileCardKind` are exported too. (#577)
- 84a3384: Add `FloatingPanel` to `@refraction-ui/react`: a non-modal, named-region mini panel (e.g. a call preview) that is dragged by a "Move panel" handle and snaps to the nearest viewport corner, moves corner-to-corner with the arrow keys, stays inside the viewport on resize and collapses to its header. Position (`corner` / `defaultCorner` / `onCornerChange`) and `collapsed` are controllable; the snap is instant under reduced motion. (#589)
- 84a3384: Add `GifPicker` to `@refraction-ui/react`: a provider-agnostic GIF grid with Popular / Recent / Yours tabs and debounced search (`debounceMs`). Pass `results` (`{ id, previewUrl, animatedUrl, width, height, alt, title?, badge? }`), `status` and an `onSearch(query, tab)` / `onLoadMore` loader; it renders lazy, aspect-preserving images (stills under reduced motion), per-item badges, empty / loading / error states, an `attribution` slot, and arrow-key grid navigation with `onSelect`. (#581)
- 84a3384: Add `HighlightText` to `@refraction-ui/react`: renders `text` with the parts matching `query` (a phrase or an array of terms) or explicit `ranges` wrapped in `<mark>`, case- and diacritic-insensitive by default with `caseSensitive`, `diacriticSensitive` and `wholeWord` options. The pure `getHighlightSegments`, `findHighlightRanges`, `mergeHighlightRanges` and `splitHighlightQuery` helpers are exported too, with offsets that always point into the original string. (#584)
- 84a3384: Add `IconButton` to `@refraction-ui/react`: an icon-only button built on Button's variants with a required `label` (accessible name and hover/focus tooltip, `showTooltip` to turn it off), a 44 px minimum hit area (`minTapTarget`) that leaves the visual size and layout unchanged, `size`/`iconSize`, and a `pressed` toggle form exposed as `aria-pressed`. (#571)
- 84a3384: Add `ImageViewer` to `@refraction-ui/react`: a modal lightbox built on `Dialog` and `IconButton` that zooms 1×–8× by wheel, trackpad or touch pinch, `+`/`−`, buttons or double-click (`0` resets), pans by drag or arrow keys when zoomed, and steps through `images` (`{ src, alt, caption? }`) with previous/next (clamped, or `loop`), with an `actions` slot, localisable `labels` and a polite live region for "Image 2 of 5" and the zoom level. (#578)
- 84a3384: Add `IncomingCallCard` to `@refraction-ui/react`: a ringing audio or video call as an `alertdialog` with caller avatar and name, optional context, Accept and Decline, an optional self-running or app-driven countdown (`timeoutSeconds`, `remaining`, `onTimeout`), configurable Esc (`escapeBehavior`), and `overlay` or `window` layouts. Focus lands on the card, not Accept, so a stray Enter cannot answer. (#588)
- 84a3384: Add `JumpToLatest` and `useJumpToLatest` to `@refraction-ui/react`: a pill that returns a scrolled-back reader to the newest item. The hook tracks "at end" for a plain scroller (`scrollRef`) or a VirtualList (`listRef`) and counts items that arrived while away (`keys` or `count`); the pill shows "3 new messages" (overridable with `formatNewCount`) or "Jump to latest", jumps smoothly (instantly under reduced motion) to the end or, with `jumpTo="first-unread"`, to the first missed item, and politely announces arrivals. (#568)
- 84a3384: Add `Keycap` and `KeyLegend` to `@refraction-ui/react`: a key as it is printed, rendered as `<kbd>` in `sm`/`md`/`lg` with `pressed`, `highlighted`, `minWidth` and `semanticLabel`. `KeyLegend` takes a `word` (`Alt`, `Option`, `Mod`, `K`, …), an optional `icon` and `side`, prints platform-aware glyphs from ShortcutBadge's mapping (⌥ on macOS, Alt elsewhere; `Mod` is ⌘ or Ctrl), and gives screen readers the name ("Right Option"), not the glyph. (#591)
- 84a3384: Add `LevelBars` and `LiveLevelBars` audio level meters to `@refraction-ui/react`. `LevelBars` draws the given 0–1 `levels` exactly (`color` token, `height`, `barWidth`, `gap`, `taper`); `LiveLevelBars` samples a live `level` every `interval` ms into a scrolling history of `bars` entries. Both are decorative by default and become a `role="meter"` with a `label`. (#590)
- 84a3384: Add `LinkPreview` to `@refraction-ui/react`: an unfurled link card under a message, built from caller-supplied metadata (`url`, `siteName`, `siteIcon`, `title`, `description`, `image`) in `full` and `compact` variants. The card is one `rel="noopener noreferrer nofollow"` link named "title, site", only absolute http(s) URLs render, the image loads lazily into a fixed aspect box, and `onDismiss` adds a remove button beside the link. (#573)
- 84a3384: Add `ListItem`, `ListItemGroup` and `ListItemAction` to `@refraction-ui/react` (#563): a selectable row with `leading`, `title` + `meta`, `subtitle`, `trailing` and a separate `action`, `selected` / `emphasized` (unread) states and `compact` / `comfortable` density. `ListItemGroup context="listbox"` gives a roving-focus listbox (Arrow keys, Home / End; `selected` → `aria-selected`); `context="navigation"` gives a list of buttons where `selected` → `aria-current`.
- 84a3384: Add `LiveDot` to `@refraction-ui/react`: a status dot whose halo swells and fades while `live` (plain dot when `live={false}`, still under `prefers-reduced-motion`), drawn in a semantic `color` token at a named or rem `size`; decorative by default, with an opt-in `label`. Exports `liveDotVariants`, `liveDotCoreVariants` and `liveDotHaloVariants` for composition (e.g. StatusBadge). (#565)
- 84a3384: Add `MarkupText` to `@refraction-ui/react`: renders `**bold**` runs and `{token}` placeholders from an `inline` node map, or (with `mode="message"`) mention chips from structured `mentions` ranges, safe auto-linked URLs (`rel="noopener noreferrer nofollow"`, no `javascript:`/`data:` links) and inline code, all as React nodes. The pure `parseMarkupText` parser is exported alongside it. (#567)
- 84a3384: Add `MessageRow` to `@refraction-ui/react`: a chat message row (`role="article"` labelled by author, time and text) with `continuation` grouping, a hover-and-focus toolbar (`toolbarLeading` plus `actions` that overflow into a menu past `maxInlineActions`, hidden while text is selected), `quote` / `labels` / `editedLabel` / `status` / `footer` slots, a `tombstone` variant, a fading `highlighted` jump target, and `onTap` / `onLongPress` / `onContextMenu` gestures. (#561)
- 84a3384: Add `MultiCombobox` to `@refraction-ui/react`: a multi-select combobox whose selected options render as removable chips (Backspace removes the last), with caller-driven async options (`onQueryChange`, `loading`, `filter={false}`), an optional create-from-query item (`onCreate`), an optional `max`, a per-option leading slot (`renderOptionLeading`), controlled or uncontrolled `value`, and an ARIA 1.2 combobox with a multi-selectable listbox. (#572)
- 84a3384: Add `NavItem` to `@refraction-ui/react`: a sidebar or rail destination with `icon`/`activeIcon`, a `count` badge capped by `maxCount` ("99+"), `selected` (`aria-current="page"`), an icon-only `collapsed` mode with a label tooltip, `asChild` link rendering and a `liveDot` slot. The accessible name includes the count ("Chats, 2 unread"), with the wording overridable via `formatCountLabel` or `semanticLabel`. (#564)
- 84a3384: Add `PaneHeader` to `@refraction-ui/react`: the fixed-height bar across the top of a pane, with `leading`, `avatar`, `title`, `subtitle`, `actions`, an optional `onTitleTap` title button and a configurable `headingLevel`. Panes share one height through the `--pane-header-height` custom property (default `3.5rem`, set with `paneHeaderHeightStyle()` or the `height` prop), so the rules under side-by-side panes line up. (#566)
- 84a3384: Add `PinnedBar` to `@refraction-ui/react`: the pinned-items strip above a conversation. It shows the current pin's author, a one-line snippet and its position ("2 of 5") inside a labelled `role="region"`, with wrapping previous/next, optional `onOpen`, `onOpenList` and `onUnpin` controls, a collapse toggle (`collapsed`/`defaultCollapsed`/`onCollapsedChange`), overridable `labels`, and polite live-region announcements when the current pin changes. (#582)
- 84a3384: Add `ReactionTray` to `@refraction-ui/react`: a grid of toggle reactions (`options` with `id`, `glyph`, `label`, `isActive`; `onSelected`) showing `inlineCount` quick reactions with the rest behind a More/Fewer toggle (`initiallyExpanded`, `moreLabel`, `fewerLabel`), sized by `cellSize`/`glyphSize` (44 px minimum), with 2-D arrow/Home/End navigation, `autofocus`, a `renderGlyph` seam and a select pop that respects reduced motion. (#570)
- 84a3384: Add `SandboxFrame` to `@refraction-ui/react`: shows untrusted `html` in a `srcdoc` iframe with an opaque-origin `sandbox` (scripts opt-in via `allowScripts`, refused together with `allow-same-origin`) and an injected `default-src 'none'` CSP (`csp` overrides), forwarding theme tokens, with nonce-reporter auto-height, a `maxHeight` cap with a Show more control, loading/error states and a required `title`. (#580)
- 84a3384: Add `ShortcutsDialog` to `@refraction-ui/react`: keyboard shortcut help generated from the shortcut registry, opened by ⌘/ (Ctrl+/) or `?`, grouped and searchable, with platform-aware Keycaps. `useShortcut` gains optional `description` and `group` options, and `globalShortcutRegistry` now lists them through `subscribe` / `getSnapshot` (with `SANE_DEFAULT_SHORTCUT_INFO` describing every `SANE_DEFAULTS` action). (#594)
- 84a3384: Add `StatusBadge` to `@refraction-ui/react`: a status in a word (`label`, always shown) on a Badge `variant` pill, with a leading `icon` or a `dotColor` LiveDot that breathes while `pulsing`. (#585)
- 84a3384: Add `StepCard` and `InstructionList` to `@refraction-ui/react`: a setup step with an icon, title, reason, a live `status` (`'notDetermined' | 'needed' | 'checking' | 'granted' | 'failed'`, icon + text, announced politely on change), one action, numbered MarkupText `instructions`, collapsible `troubleshooting`, a `liveHint` while checking and `expanded`; `InstructionList` is the numbered list in a muted well. Props match Flutter's `RefractionStepCard` / `RefractionInstructionList`. (#592)
- 84a3384: Add `TaskList`, `TaskGroup`, `TaskRow` and `BulkActionBar` to `@refraction-ui/react`: a to-do list grouped by due state (folding groups, Done folded by default, "4 open · 1 overdue" header counts), rows with a read-only-capable completion checkbox, due chip, owner/status slots and an unseen marker, arrow/Space/Enter keyboard control, and a selection mode with Shift ranges, select all and a polite bulk action bar. Clock-free helpers (`groupTasksByDue`, `countTaskGroup`, `describeTaskDue`, `reduceTaskSelection`) take an injected "today". (#576)
- 84a3384: Add `ThreadSummary` to `@refraction-ui/react`: the replies line under a message (stacked replier `avatars`, a `label` such as "12 replies" and a `detail` such as "Last reply 2 h ago") rendered as one button that calls `onTap` to open the thread, wraps on narrow rows, and takes its accessible name from `semanticLabel` or `label` + `detail`. (#569)
- 84a3384: Add `TimePicker` to `@refraction-ui/react`: an ARIA combobox time-of-day field (value in minutes since midnight) with forgiving typed entry ("930", "9:30pm", "21:30"), a locale-driven 12/24-hour clock, `min`/`max`/`step` with arrow-key stepping, and suggestions that show durations from a `start` for end times. The pure `parseTime`, `formatTime`, `suggestTimes` and `stepTime` helpers are exported too. (#586)
- 84a3384: Add `VirtualList` to `@refraction-ui/react`: a zero-dependency virtualised list for long, variable-height histories (#574). It measures rows with a ResizeObserver, opens at the bottom and sticks there with `anchor="end"`, prepends older rows without the view jumping, keeps the focused row mounted, and exposes `scrollToIndex` / `scrollToKey` / `scrollToEnd` through its ref plus `onAtEndChange` and the shared `isVirtualListAtEnd` helper.
- 84a3384: Add `VoiceNote` to `@refraction-ui/react`: an audio-message player (`src`, pre-computed `peaks`, optional `duration`) with a play/pause IconButton, the Waveform as a `role="slider"` scrubber ("0:12 of 0:45" value text, arrows seek 5 s, Home/End, pointer seek), elapsed/total time, a 1×/1.5×/2× speed control (`playbackRate`/`defaultPlaybackRate`/`onPlaybackRateChange`), and loading and error states. (#579)

## 0.26.0

### Minor Changes

- 0332e51: Add HierarchyCanvas for scrollable top-down and left-to-right hierarchies with real DOM card slots, configurable geometry, decorative connectors and focus-preserving viewport updates. Export the deterministic hierarchyLayout core through the React meta package.

### Patch Changes

- 3f2927e: Activate focus containment and restoration for React modal dialogs. Skip hidden, disabled and negative-tabindex controls in the shared focus utility, focus empty panels, and keep nested Escape handling and consumer cancellation scoped to their dialog.
- f595b07: Cancel pending SearchBar debounced searches on unmount so callbacks and loading updates do not run after the component is removed.

## 0.25.0

### Minor Changes

- e9eb007: Add opt-in PNG/JPEG clipboard handoff with original files, atomic size validation, mixed-text selection preservation and visible errors. React preserves generic file staging with an additive raw File callback; Astro gains an opt-in interactive composer backed by the same headless core. Paste never sends or uploads.
- e9eb007: Paint complete supported Unicode artwork in the React composer mirror while preserving the real textarea and native IME composition. Add a canonical read-only Unicode value to the Astro composer shell.

  Artwork is opt-in for private drafts and messages. Configure `twemojiBaseUrl`
  with a same-origin SVG directory such as `/emoji`. Explicit artwork without a
  custom URL requests emoji-codepoint assets from jsDelivr and exposes the user IP
  to that CDN. Configure CSP `img-src` for the chosen origin. Twemoji graphics are
  CC-BY 4.0: retain attribution and the graphics license when self-hosting:
  https://github.com/jdecked/twemoji/blob/main/LICENSE-GRAPHICS

- e9eb007: Add EmojiText for complete keyboard Unicode graphemes with shared Flutter artwork coverage, canonical selectable text, and native load/error fallback. Astro picker SSR and client search now use the same artwork matching as React.

  Artwork is opt-in for private drafts and messages. Configure `twemojiBaseUrl`
  with a same-origin SVG directory such as `/emoji`. Explicit artwork without a
  custom URL requests emoji-codepoint assets from jsDelivr and exposes the user IP
  to that CDN. Configure CSP `img-src` for the chosen origin. Twemoji graphics are
  CC-BY 4.0: retain attribution and the graphics license when self-hosting:
  https://github.com/jdecked/twemoji/blob/main/LICENSE-GRAPHICS

- e9eb007: Enhance sanitized markdown and conversation display text with complete Unicode artwork while preserving canonical selectable text, links, literal code, and editing nodes.

  Use linear heading/list/rule block scans to eliminate polynomial whitespace matching exposed by message input.

  Artwork is opt-in for private drafts and messages. Configure `twemojiBaseUrl`
  with a same-origin SVG directory such as `/emoji`. Explicit artwork without a
  custom URL requests emoji-codepoint assets from jsDelivr and exposes the user IP
  to that CDN. Configure CSP `img-src` for the chosen origin. Twemoji graphics are
  CC-BY 4.0: retain attribution and the graphics license when self-hosting:
  https://github.com/jdecked/twemoji/blob/main/LICENSE-GRAPHICS

### Patch Changes

- e9eb007: Restore menu trigger focus after Escape/selection and focus enabled items for keyboard navigation in React dropdowns. Export shared button classes for native Astro trigger composition without nested buttons. Add leading and trailing action slots to the read-only Astro composer shell. Document native named icon actions and the existing React stacked-editor composition; interactive editing still requires a hydrated adapter.

## 0.24.0

### Minor Changes

- e390dca: Add opt-in PNG/JPEG clipboard handoff with original files, atomic size validation, mixed-text selection preservation and visible errors. React preserves generic file staging with an additive raw File callback; Astro gains an opt-in interactive composer backed by the same headless core. Paste never sends or uploads.

### Patch Changes

- e390dca: Restore menu trigger focus after Escape/selection and focus enabled items for keyboard navigation in React dropdowns. Export shared button classes for native Astro trigger composition without nested buttons. Add leading and trailing action slots to the read-only Astro composer shell. Document native named icon actions and the existing React stacked-editor composition; interactive editing still requires a hydrated adapter.

## 0.23.3

### Patch Changes

- f5506f4: Honor DialogTrigger asChild without nested buttons, preserve child refs and click cancellation, and use stable React IDs across server rendering and hydration.
- f5506f4: Wrap PageHeader actions below the text in narrow containers instead of squeezing the title into broken words.
- f5506f4: Use hydration-stable React IDs for Tabs and DropdownMenu so server request history cannot break their ARIA relationships on the client.

  Respect avatar images that finished loading or failed before hydration, so cached failures show initials and cached successes hide the fallback.

## 0.23.2

### Patch Changes

- 3fad3b0: DataTable `getRowProps` and StatGrid item `props` accept `data-*` attributes without a cast (new shared `DataAttributes` type). An object of only data attributes previously failed TypeScript's weak-type check against `HTMLAttributes`.

## 0.23.1

### Patch Changes

- 2154c6a: Fix: 0.23.0's ESM entry imported the unpublished `@refraction-ui/shared` (for the new `cn`/`cva` root exports), so importing `@refraction-ui/react` failed to resolve. The ESM split build now bundles every workspace package the entry re-exports and refuses to emit any `@refraction-ui/*` import.

## 0.23.0

### Minor Changes

- e6f567a: `Avatar` gains `shape` (`circle` default, `square`). The root no longer has an unnamed `role="img"` (which hid the inner image's alt and fallback text); it becomes `role="img"` only when given an `aria-label`.
- 397f6ba: `DataTable` renders real content: columns take `cell` (`(row, index) => ReactNode`), a ReactNode `header`, `align` (`start | center | end`), `numeric` (tabular figures, end-aligned), `className` and `headerClassName`; `accessor` is now optional for display-only columns. New table props `getRowKey`, `getRowProps`, `onRowClick` (rows become focusable and activate with click/Enter/Space), `caption`, `wrapperClassName`, and table attributes pass through. Sortable headers are now buttons, so sorting works from the keyboard. New core helpers `resolveColumnAlign`, `resolveRowKey`, `getColumnValue`; new type `DataTableColumn`.
- 0a74513: Add `NativeSelect`: a styled native `<select>` (`size` `sm | default | lg`, `containerClassName`, every native attribute, ref to the select) for forms and filter bars that want platform pickers and native `change` semantics.
- 076b89f: `StatGrid` reflows: columns are responsive classes (1 on phones, up to the requested count) instead of a fixed inline `grid-template-columns`, and `columns="auto"` fits as many ~12rem items as the width allows. New `variant` (`plain` callouts | `card` KPI cards), `layout` (`value-first` | `label-first`), and per-item `id`, `description`, `tone` (`default | positive | negative | caution`) and `props` (item attributes).
- 5bdf4fb: Add composable `Table` primitives — `Table`, `TableHeader`, `TableBody`, `TableRow`, `TableHead`, `TableCell`, `TableCaption` — mapping one-to-one to the HTML table elements so cells can hold components. `Table` takes `density` (`compact | default`), `headTone` (`default | eyebrow`), `fixed` and `containerClassName` (horizontal scroll container); `TableHead`/`TableCell` take `align` (`start | center | end`), `TableCell` takes `numeric`, and `TableHead` defaults `scope="col"`.

### Patch Changes

- 672c3ec: Importing anything from `@refraction-ui/react` no longer makes webpack / Next.js warn "Critical dependency: the request of a dependency is an expression". The optional analytics and telemetry SDKs are loaded with `import(/* webpackIgnore: true */ …)`, so bundlers leave those runtime-optional imports alone.
- 3584e35: Fix `Command`: items never registered with the root, so `CommandEmpty` always rendered, no item was ever `aria-selected`, typing did not filter and Enter did nothing. Items are now known from the element tree (so the first and server render are correct) plus registration on mount; the search filters them (custom `filter` honoured), Arrow keys move the highlight, Enter and click run the item's `onSelect`, hovering highlights, and the input's `aria-activedescendant` follows the highlight. Ids are stable (`useId`). An item's value is its `value` prop, else its text.
- 18b1d70: `DialogContent` only sets `aria-labelledby` / `aria-describedby` when a `DialogTitle` / `DialogDescription` is actually rendered. Previously both always pointed at ids that might not exist, leaving an unnamed dialog that looked labelled; without a title, name the dialog with `aria-label`.
- 11d5dcb: `DropdownMenuContent` is anchored under its trigger: it was portalled to `<body>` with no positioning. It now uses fixed coordinates from the trigger (following scroll and resize), gains `align` (`start | center | end`) and `sideOffset`, and closes on a pointer press outside the menu and trigger. `computeMenuPosition` is exported for reuse.
- 19fb58d: `LineChart` fixes: y-axis ticks are now round numbers on a "nice" 1-2-5 scale (e.g. 0, 2000, 4000, 6000) instead of fractions of `max × headroom` (e.g. 5999.9999), so tick formatters print clean labels; `niceScale` is exported. In React the chart measures its container (ResizeObserver, SSR falls back to `width`) and draws at that width, so axis text and `height` stay at their authored size in narrow panels instead of being scaled down; x labels thin automatically to fit.
- 38dd5ca: - `cn` and `cva` are now exported from `@refraction-ui/react` (the meta's docs already said so).
  - `Button asChild` no longer forces `type="button"` onto a non-button child such as a link.
  - `TabsTrigger` sets `aria-controls` only when its panel is actually rendered (the selected tab with a `TabsContent`), instead of pointing at missing elements.

## 0.22.0

### Minor Changes

- b1a5348: Add four app-surface components:

  - `PageHeader` — heading cluster for an application page: `kicker`, `title`, `description`, trailing `actions`, `as` (`h1`–`h3`). App-sized, never centred (use `SectionHead` for marketing sections).
  - `ActionList` + `ActionListItem` — a vertical list whose rows are each one keyboard-reachable action (a full-width native button with `title`, `description`, `meta`, `trailing`, `density`, `disabled`).
  - `LineChart` — responsive multi-series line chart on one shared y-scale with gridlines, category labels, hover/keyboard crosshair + tooltip, legend and optional area fill; series colours default to the `--chart-N` tokens.
  - `FunnelChart` — stepped conversion funnel with each step's share of the top step, continue-rate and drop-off, all copy and number formatting overridable.

- c243df1: `Card` gains a `padding` prop in React (`'none' | 'default' | 'compact'`, already in the core and Astro) and `variant` in Astro; `CardTitle` gains `as` (`h1`–`h6`, default `h3`) in both. New types `CardPadding`, `CardTitleLevel`, `CardTitleProps`.
- 85a8a6b: `Select` fixes and `SelectValue`:

  - Trigger/listbox ids are now stable (`useId`), so `aria-controls` / `aria-labelledby` resolve. The trigger no longer labels itself (`aria-labelledby` pointed at an id from a different render and overrode a caller's `aria-label`); name it with `aria-label` or a `<label for>`.
  - New `SelectValue` shows the selected item's label (or the placeholder) inside `SelectTrigger`, even while the list is closed.
  - New uncontrolled `defaultValue`.
  - The listbox now floats under the trigger (the root renders a `relative` wrapper, `className` applies to it) and closes on a pointer press outside.
  - `SelectTrigger` `size="sm"` / `"lg"` now apply: the base classes no longer hard-code the default height and text size.

### Patch Changes

- 2e9d116: `Callout` no longer defaults to an unnamed `role="region"` landmark (an axe violation). Non-destructive callouts get no role unless named with `aria-label`/`aria-labelledby` (then `region`); `destructive` stays `alert`; an explicit `role` always wins.
- 9a70dc4: Size variants now actually apply. `cn` does not merge Tailwind conflicts, so size-owned utilities in a cva `base` (e.g. `h-9 text-sm`) beat the variant (`h-8 text-xs`) by stylesheet order. Moved them into the variants for `Input`, `Textarea`, `Button`, `Badge` and `ProgressBar`. `Button` also gains `icon-sm` and `icon-xs` sizes.
- 26ae862: Fix `Tabs` keyboard access: `TabsList` now implements WAI-ARIA roving focus — Arrow keys (Left/Right, or Up/Down when `orientation="vertical"`) and Home/End move focus between tabs and select them, skipping disabled tabs. When no tab is selected the first enabled tab is the tab stop, so the list is always reachable with Tab. A consumer `onKeyDown` that calls `preventDefault()` opts out.

## 0.21.0

### Minor Changes

- cf18f7e: Add semantic-role token vocabulary (issue #485, React half)

  Additive, non-breaking. Every new token defaults from an existing one, so
  existing palettes and components keep their exact look.

  New CSS custom properties (light + dark, across all six themes):

  - Brand depth: `--primary-hover`, `--primary-active`, `--primary-soft`,
    `--primary-soft-foreground`, plus a `--primary-gradient` convention built
    from `--primary` → `--primary-active`.
  - Second brand accent: `--tertiary`, `--tertiary-foreground`,
    `--tertiary-soft`, `--tertiary-soft-foreground`.
  - Ink / surface: `--placeholder`, `--surface-subtle`, `--border-subtle`.
  - Extended status: `--positive`, `--positive-foreground`, `--caution`,
    `--caution-foreground`, `--done`.
  - Shape roles: `--radius-pill` (9999px) and `--radius-sheet`.

  Wired into Tailwind (`bg-tertiary`, `bg-primary-soft`, `bg-surface-subtle`,
  `border-border-subtle`, `bg-primary-gradient`, `rounded-pill`, `rounded-sheet`,
  …) and into components as new variants: Button (`soft`, `tertiary`), Badge
  (`tertiary`, `positive`, `caution`, `done`), Card (`subtle`, `tertiary` tones),
  and Separator (`tone="subtle"` hairline).

## 0.20.1

### Patch Changes

- c7d825f: Add `pending` (orange) and `neutral` (gray) status tokens end-to-end (vars in all themes + light/dark, preset utilities), and route status-indicator pending/neutral, presence-indicator offline, and avatar-group offline through them (offline now shares the neutral token). Completes the status token set — no status colors remain hardcoded.

## 0.20.0

### Minor Changes

- 4a20b5e: feat(react): `asChild` composition for Card, Badge, Callout, and LinkCard

  An external review noted `asChild` existed only on a handful of components
  (Button, Dialog, DropdownMenu, FileTree, Form's Slot), so a clickable Card or
  a linked Badge could not be composed. This adds Radix-style `asChild` to the
  root of `Card`, `Badge`, `Callout`, and `LinkCard`:

  - `<Card asChild><a href="/x">…</a></Card>` renders the anchor with the
    card's classes/props merged — className concatenated, ref forwarded,
    remaining props spread onto the child. Each expects exactly one React
    element child; the default render path is untouched when `asChild` is
    absent.
  - The shared `Slot` primitive (previously private to `react-form`) is
    extracted into `@refraction-ui/react-slot` and re-exported from the meta
    root, so every adapter builds on the same implementation.
    `@refraction-ui/react/form` keeps re-exporting `Slot` unchanged.

### Patch Changes

- 59d1965: fix(astro): consumer builds no longer fail on optional analytics vendor SDKs

  Measuring the Astro meta's tree-shaking (mirroring yesterday's React meta
  probe) showed the output-side story was already healthy — a scratch Astro site
  importing a single component ships only that component plus its headless core
  in the server bundle, with zero code from the other 251 embedded packages —
  but the build itself was broken for real consumers: the embedded analytics
  sinks dynamically imported `posthog-js` and `@microsoft/applicationinsights-web`
  via statically-analyzable string literals. Those are optional peers of the
  private sink packages, so consumers don't have them installed, and vite/rollup
  fails the whole `astro build` at module-graph resolution time — long before
  tree-shaking can drop the unused modules. The repo never noticed because
  `auto-install-peers` makes the peers resolvable inside the workspace.

  The sink sources now route those specifiers through module-level consts
  (`posthogJsSpecifier`, `appInsightsWebSpecifier`), keeping the imports
  runtime-only — the same idiom `logger`'s faro engine already uses. A
  `/* @vite-ignore */` annotation (previously present on the App Insights
  import) does not help: vite still resolves literal dynamic-import specifiers
  in SSR builds.

  React ripple: the React meta previously _vendored_ both vendor SDKs into its
  published chunks (resolvable at build time via workspace auto-installed
  peers). Its dist now also keeps them as runtime imports, matching the
  documented "fully optional peer" contract — consumers who opt into
  `client-sdk` mode or session replay install the SDK themselves; everyone else
  never resolves it.

  Adds `packages/astro-meta/__tests__/treeshake.test.ts` guardrails: the shipped
  entry must stay a pure re-export module, no shipped module may reference a
  bare specifier besides the `astro` peer, and a real `astro build` of a
  one-component consumer site (without the optional peers) must succeed and
  bundle only that component.

- 5cfcf9d: fix(react,astro): route hardcoded status colors through theme tokens

  Status-semantic variants in the shared headless cores now use the semantic
  token utilities instead of fixed Tailwind palette classes, so they follow
  the active theme's CSS variables in both frameworks:

  - **Toast** — `success`/`error`/`warning` use the `success`/`destructive`/
    `warning` tokens (dropping the per-mode `dark:` overrides; the variables
    flip per mode). Astro's programmatic `showToast` variant map matches.
  - **Callout** — `info` uses the new `info` token (`bg-info/10`,
    `border-info/20`, `text-info`).
  - **StatusIndicator** — dot/pulse `success`/`error`/`warning`/`info` use
    the matching tokens (`pending`/`neutral` keep their fixed orange/gray —
    no tokens exist for them).
  - **ProgressDisplay** stat cards — `success`/`warning` tints use tokens.
  - **PresenceIndicator** / **AvatarGroup** presence dots — online→`success`,
    away→`warning`, busy/dnd→`destructive` (`offline` stays gray).
  - **EmptyState** icon chip — `success`/`warning` tones use tokens.
  - **Input** — `valid` state uses `border-success`/`ring-success`, and the
    React valid-state check icon uses `text-success`.

  Rendered hues shift slightly from the old fixed palette values, matching
  the earlier Badge/Callout `success`/`warning` token change.

## 0.19.2

### Patch Changes

- cdd92bc: Badge and Callout `success`/`warning` variants now use the theme token utilities (`bg-success`, `text-success-foreground`, `bg-success/10`, …) instead of hardcoded `green-500`/`yellow-500` palette classes, so they follow the active theme's `--success`/`--warning` variables. Rendered hues shift slightly from the old fixed palette values.
- cdd92bc: Fix tree-shaking of the published meta package. Previously `import { Button } from '@refraction-ui/react'` bundled the entire library (494 kB minified) because tsup collapsed all ~128 adapters into a single `dist/index.js`, anchoring every component behind impure module-scope statements.

  Two changes fix it:

  1. All 249 top-level `X.displayName = '…'` assignment side effects in the react adapters are gone. `forwardRef` arrow bodies are now named function expressions (`React.forwardRef(function Foo(props, ref) { … })`) and components whose binding name already matched simply dropped the line, so React DevTools keeps showing the same component names without the impure assignments.
  2. The meta's ESM build is now emitted as one module per adapter (plus shared chunks) with `dist/index.js` reduced to pure re-export statements, so consumer bundlers can drop unused component modules at module granularity (`sideEffects: false`). The CJS build and the published export surface are unchanged.

  Importing a single component now bundles ~8 kB instead of 494 kB.

## 0.19.1

### Patch Changes

- 765ad2c: Fix six issues surfaced by the test-backfill waves:

  - **DiffViewer**: the sidebar heading (`Files (N)`) and per-file stats (`+additions` / `-deletions`) now render as single template literals, so SSR no longer splits them with `<!-- -->` comment nodes (the same bug class previously fixed in the status bar).
  - **FileUpload**: the drop zone no longer emits a dangling `aria-describedby` pointing at a generated label id that nothing renders; it keeps its `aria-label`.
  - **DatePicker**: the `format` prop is now honored — the selected date renders as adjacent display text via the core's `formatDate` (the native input value stays ISO).
  - **CommandInput**: the core's `handleKeyDown` now takes a structural `CommandKeyEvent` (`{ preventDefault(): void }`) instead of `Event`, so the React adapter passes its synthetic event without an `as any` cast.
  - **HttpClient**: per-request `headers` given as a `Headers` instance or tuple array are normalized and merged instead of being silently dropped, and the default `Content-Type` dedup now compares header names case-insensitively (a caller's lowercase `content-type` no longer gets a duplicate).
  - **location-selector core**: removed unused `detectCountry`/`detectLanguage` imports and a `let` that should be `const`; added the missing `lint` scripts to `@refraction-ui/http`, `@refraction-ui/location-selector`, and `@refraction-ui/react-location-selector` so CI lint actually covers them.

## 0.19.0

### Minor Changes

- 75dac80: feat: real accordion/carousel/pagination/slider headless cores + FileTree implementation

  - `@refraction-ui/accordion` core owns the disclosure state machine (single/multiple, collapsible, controlled+uncontrolled); `react-accordion` consumes it (public API unchanged).
  - `@refraction-ui/carousel` core shares that state machine (the shipped "Carousel" is an expand/collapse panel set, as demoed on the docs site); `react-carousel` consumes it (public API unchanged).
  - `@refraction-ui/pagination` core computes the windowed page range with ellipses plus prev/next edges and nav ARIA; `react-pagination` now renders a real pagination nav (children still override the generated controls).
  - `@refraction-ui/slider` core owns value clamping/step rounding, keyboard rules, and slider ARIA; `react-slider` is wired to it (`onChange` now reports the numeric value, as the docs already promised).
  - `@refraction-ui/file-tree` core + `react-file-tree` implement a real tree view (node model, expand/collapse, selection, treeview keyboard navigation, ARIA); `<FileTree />` no longer renders an empty div.

### Patch Changes

- 2b5ad57: Adapter standards fixes across the React adapter packages (all ride the `@refraction-ui/react` meta):

  - **forwardRef coverage**: root components in avatar-group, calendar (Calendar + CalendarHeader), conversation (Chat + Composer), cookie-consent, device-frame, emoji-picker, file-upload, inline-editor, language-selector, location-selector, app-shell (root + all subcomponents), keyboard-shortcut (ShortcutHint), radio (RadioGroup + RadioItem), search-bar (ref to the input), version-selector, reaction-bar, thread-view, presence-indicator, status-indicator, and tabs now forward refs to their root element; `TabsProps` now extends `React.HTMLAttributes<HTMLDivElement>` and spreads rest props.
  - **charts**: all chart components (Chart, Bars, Circles, Gradient, Histogram, Line, PieChart, ScatterPlot, XAxis, YAxis) accept `className`, forwarded to the root `<svg>`/`<g>`.
  - **call-controls**: core `ariaProps` retyped from `Partial<AccessibilityProps>` to `Record<string, string | number | boolean>`; the adapter spreads `{...api.ariaProps}` directly without an `as React.AriaAttributes` cast.
  - **command / dropdown-menu**: `CommandItemProps`/`DropdownMenuItemProps` now `Omit` the DOM-colliding `onSelect` from `React.HTMLAttributes`, fixing a consumer-facing type break.
  - **diff-viewer**: status-bar strings render as single template literals (SSR-safe composed output).
  - **core ARIA typing**: thread-view, voice-pill, device-frame, reaction-bar, emoji-picker, presence-indicator, and status-indicator cores return `Record<string, string | number | boolean>` instead of `Record<string, unknown>`.
  - **payment**: added missing vitest wiring (test script + config) and an SSR renderToString test.

- 5992000: - **Core determinism**: headless cores no longer hard-depend on ambient time/randomness — each now accepts an optional, injectable clock/rng at its config seam (defaults stay ambient, so existing usage is unchanged):
  - **Conversation**: `now?: () => Date` for conversation/message timestamps.
  - **Calendar** / **DatePicker**: `today?: Date` reference date — fixes SSR/CSR hydration mismatch when server and client render on different days (also drives time-default fallbacks in DatePicker).
  - **Toast**: `now?: () => number` for timer pause/resume math and manager `createdAt` stamps.
  - **Analytics**: `now?: () => Date` (default event `timestamp`, HTTP-sink `sentAt`) and `random?: () => number` (sample-rate decisions); per-call `timestamp` override still wins.
  - **Logger**: `now?: () => number` (record timestamps, span timing) and `random?: () => number` (sampling).
  - **Footer**: `year?: number` for the default copyright text — fixes year-boundary SSR/CSR mismatch.
  - **Calendar**: ARIA prop returns are now typed `Record<string, string | number | boolean>` (spread-safe), with `aria-current` omitted rather than `undefined` on non-today cells.

## 0.18.4

### Patch Changes

- 0a1d8a9: Wire previously missing component packages into the framework metas so they actually reach consumers:

  - Both metas: wire in `location-selector` (devDependency + re-export) for the first time — `LocationSelector` is now available from `@refraction-ui/react` and `@refraction-ui/astro`.
  - `@refraction-ui/react`: re-export `react-ai` (`AIProvider`/`useAI`/`TTSProvider`/`useTTS`) and `react-charts` (`Chart`/`Bars`/`Line`/`Circles`/`XAxis`/`YAxis`/`Gradient`/`Histogram`/`ScatterPlot`/`PieChart`/`ChartContext`), removing the stale "stubs with no exports yet" comment.
  - `@refraction-ui/react`: re-export `react-command-input` — its `CommandInput`/`CommandInputProps` clash with `react-command`'s compound palette input (which keeps the stable public name), so the standalone trigger-detection input is exposed as `StandaloneCommandInput`/`StandaloneCommandInputProps`.
  - `@refraction-ui/react`: re-export `react-diff-viewer` (`DiffViewer` and its headless API); its `sidebarVariants`/`sidebarItemVariants` clash with `react-sidebar`, so they are exposed as `diffViewerSidebarVariants`/`diffViewerSidebarItemVariants` following the established alias pattern.

  Also includes two patch fixes affecting `@refraction-ui/react`:

  - fix command-input trigger detection after whitespace (broken `\s` regex in the core)
  - fix ThemeToggle conditional hook calls when variant changes

## 0.18.3

### Patch Changes

- caeeb87: SlideViewer: arrow-key navigation (ArrowRight/ArrowLeft) now actually re-renders the component — previously the headless state advanced and `onSlideChange` fired, but the slide counter, progress bar, content, and button states stayed stale until the next click.

  Also re-aligns the version/changelog history: a stale merge tree in #442 clobbered the 0.18.1 bump and its changelog entry (the slide-viewer change was then written as a duplicate 0.18.1 in #445), so this patch publishes the SlideViewer fix for real.

## 0.18.2

### Patch Changes

- 3ccc1b3: SlideViewer: arrow-key navigation (ArrowRight/ArrowLeft) now actually re-renders the component — previously the headless state advanced and `onSlideChange` fired, but the slide counter, progress bar, content, and button states stayed stale until the next click.

  Also re-aligns the version/changelog history: a stale merge tree in #442 clobbered the 0.18.1 bump and its changelog entry (the slide-viewer change was then written as a duplicate 0.18.1 in #445), so this patch publishes the SlideViewer fix for real.

## 0.18.1

### Patch Changes

- 76a8ae1: Composer: the suggestion menu (`@` mentions, `/` commands, `:emoji:`) now opens on whichever side of the composer has more viewport space — previously it always opened above, which could render it off-screen when the composer sat near the top of the viewport. The menu also caps its height to the available space and scrolls.

## 0.18.0

### Minor Changes

- f5a21d7: Composer: full emoji experience, WhatsApp-style expression panel, and motion polish.

  - **Full emoji set** — the composer's `:` trigger and the emoji picker now share one generated Unicode 16.0 dataset (~1,900 emoji) sourced from `@refraction-ui/emoji-picker`; `rich-editor`'s shortcode map is built from the same source (no more divergent hand-lists).
  - **Uniform rendering** — default `emojiRenderer` is Twemoji (uniform across platforms; CC-BY 4.0, attribution in NOTICE/README), lazy per-glyph and swappable to native or a self-hosted base URL with one prop.
  - **Stickers** — sticker types + a starter set (with one animated example) + a `stickerRenderer` seam (svg/image/lottie); hidden when no sticker sets are supplied.
  - **Inline expression panel** — `accessoryPanel` docks host content directly below the field (never a portal/overlay that covers the message you're typing), with an animated toggle.
  - **Surface variant** — `surface="outlined" | "filled"`; filled uses a muted fill + hairline and keeps a tasteful focus ring.
  - **Motion** — attachment chips animate in/out, the `@`/`:` menus and send⇄stop swap animate, all reduced-motion and SSR safe.

## 0.17.1

### Patch Changes

- 7cf3572: Composer: use the theme `ring` token for the focus indicator (single focus ring on the pill surface) instead of a foreground-tint border, so keyboard focus is clearly visible and consistent with other Refraction inputs.

## 0.17.0

### Minor Changes

- c443a6c: Add Composer — a headless-core chat composer (`RefractionComposer`) with auto-grow and viewport cap, IME-safe Enter-to-send with Shift+Enter newline, `@`/`/`/`:`/`#`/custom trigger suggestion menus with atomic mention/emoji/tag tokens and structured output, grapheme-safe max-length clamping, typed attachments with paste/drag-drop capture, draft persistence, edit-in-place, busy/stop state for AI surfaces, density-aware theming, RTL, and full combobox/listbox ARIA. Also generalizes trigger detection into a single `detectTriggerInText` in `rich-editor` (consumed by mentions, slash commands, and the conversation composer).

## 0.16.2

### Patch Changes

- c7c6ba4: Fix React DatePicker calendar day updating bug. Changed DatePicker API to accept currentMonth prop to support controlled updates from the React adapter.

## 0.16.1

### Patch Changes

- c3158d7: feat: add Mascot component (Tobi the Tortoise) supporting interactive bobbing, sprout swaying, and blinking states across React and Astro adapters.

## 0.16.0

### Minor Changes

- 69f42ee: Add 3 components from the loopwyse Interview Loops design: `KanbanBoard`
  (stage-column board with cards, counts, and overflow), `SortableList`
  (drag-to-reorder list with a grip handle and keyboard reordering), and
  `SlotPicker` (Calendly-style day + time-slot booking picker). Each ships as a
  headless core plus React and Astro adapters, with a docs-site page and
  Storybook story. Available from the `@refraction-ui/react` and
  `@refraction-ui/astro` metas.

## 0.15.0

### Minor Changes

- 3fb0f32: Add 9 marketing / landing components: `SectionHead`, `StatGrid`,
  `NumberedSteps`, `PricingCard`, `BrandNetworkCell`, `MarqueeStrip`,
  `BrowserChromeMock`, `MasteryBar` (a standalone labelled linear progress bar),
  and `AudienceFeatureCard`. Each ships as a headless core plus React and Astro
  adapters, with a docs-site page and Storybook story. Available from the
  `@refraction-ui/react` and `@refraction-ui/astro` metas.

## 0.14.0

### Minor Changes

- 342214a: Add 23 net-new components from the easyloops design-parity audit, across three
  product surfaces:

  - **Video conferencing**: `VideoTile`, `VideoGrid`, `CallControls`,
    `LiveCaptions`, `LiveTranscript`, `AudioRoom`, `FloatingReactions`,
    `PreCallLobby`.
  - **Canvas / diagramming**: `InfiniteCanvas`, `StickyNote`, `FlowEditor`,
    `GraphView`, `LiveCursors`, `MiniMap`.
  - **Code-IDE chrome**: `EditorTabs`, `Terminal`, `TestResults`,
    `EditorStatusBar`.
  - **Forms / assessment**: `RatingScale`, `Wizard`, `RadialGauge`, `Timeline`,
    `Checklist`.

  Each ships as a headless core plus React and Astro adapters, with a docs-site
  page and Storybook story. Available from the `@refraction-ui/react` and
  `@refraction-ui/astro` metas.

## 0.13.0

### Minor Changes

- 117fad0: Add auth-surface components (#330–#334), each as a headless core + React and Astro adapters wired into the metas:

  - **SegmentedControl / SegmentedControlItem** — compact, radio-semantics single-choice value picker (roving focus, arrow keys, `sm|md`, controlled/uncontrolled).
  - **PasswordInput** — `Input` wrapper with a show/hide toggle; plus a new `validationState` (`valid|invalid`) affordance and `leadingIcon` slot on **Input** itself.
  - **SocialAuthButton / SocialAuthRow** — OAuth provider buttons with bundled brand icons, `loading`, and a "Last used" badge.
  - **Separator** — horizontal/vertical rule with an optional centered label (the `──── or ────` divider).
  - **EmptyState / ConfirmationCard** — centered icon-chip + title + body + actions stack with `tone` tints and an optional bordered surface.

## 0.12.3

### Patch Changes

- 69bb85c: API ergonomics + parity:

  - **Button** — `<Button variant="primary">` now renders as the default (most-emphasized) button instead of silently falling through to the unstyled base. `primary` is a typed alias of `default`; behaviour is identical. Fixes muscle-memory regressions seen migrating from MUI/Chakra/Mantine. (issue #201)
  - **StatusIndicator** — accepts composable `children` as a fallback for `label`, matching every other refraction-ui primitive. `<StatusIndicator type="success">Microphone · ready</StatusIndicator>` now renders the children instead of dropping them. `aria-label` is derived from children when they are a string. (issue #200)
  - **ThemeScript** — gains `defaultMode` and `enableSystem` props so the pre-paint inline script stays in sync with `ThemeProvider` on the no-storage path. Setting `defaultMode="light"` (or `enableSystem={false}`) now skips the `prefers-color-scheme` fall-through, fixing dark→light flashes for brand-consistent apps. Defaults preserve the prior behaviour. (issue #317)
  - **Astro meta** — wires up `@refraction-ui/astro-voice-pill` and `@refraction-ui/astro-waveform` so they're reachable from `@refraction-ui/astro` (they were listed as deps but not re-exported). (issues #191, #192)

- bcb7b78: Docs + Storybook follow-up to the API ergonomics fixes:

  - **Button** — new `PrimaryAlias` story + dedicated docs section showing `variant="primary"` renders identically to `variant="default"`. Variants table updated.
  - **StatusIndicator** — fixed broken docs example (was passing `status=` instead of the real prop `type=`). Added `WithChildren` and `DotOnly` stories + new docs sections for the children-fallback and dot-only patterns. Props table now lists `children` and `pulse`'s pending-default behaviour.
  - **Theme** — Storybook stories expanded to three doc cards (Overview / `defaultMode` / Resolution Order). New `/theme/api` docs page documents `ThemeProvider`, `ThemeScript`, and `useTheme` together with the full SSR-safe setup pattern (mirrors `defaultMode` between head script and provider).

  No runtime/source changes — pure docs + Storybook.

## 0.12.2

### Patch Changes

- b6cf952: Composer focus: replace the loud bright-primary outline + ring with a subtle border darkening + soft shadow lift (Claude/ChatGPT-style). Same accessible focus signal, much quieter.

## 0.12.1

### Patch Changes

- b76f773: Composer polish: replace the text/emoji toolbar labels with proper Lucide-style SVG icons (paperclip · B / I / code / link · quote / bulleted / numbered list), regroup with a vertical divider, swap the send button to a circular arrow-up (`disabled` state shown subtly). Cleaner default placeholder ("Send a message…"); the `/`, `@`, `:` trigger menus are unchanged behaviourally.

## 0.12.0

### Minor Changes

- 60ddb5a: Visual redesign of the Chat composer and the CookieConsent banner. The Chat composer is now a unified rounded input card (textarea + bottom bar with attach / formatting toolbar / send), with the inline error + retry banner restored (new optional `error`/`onRetry` props on `Composer`). The CookieConsent banner gets a cookie-icon header, a clearer button hierarchy (Customize / Reject all / Accept all), and switch-style category toggles in the settings view; the Astro `CookieConsent` mirrors the new look.

## 0.11.0

### Minor Changes

- 24c5a7b: Conversation — refine the reply-threading strategy. Replies to _any_ message in a thread (the root or a mid-thread reply) now group under the originating root (one level deep) while remembering the specific message replied to via `replyToId` (used for the quote). The "💬 N replies" count now shows on the originating message in **both** inline and panel modes, and a new `replyTo(messageId)` action + `replyTarget` state lets a reply target a specific mid-thread message while still grouping under the root.

## 0.10.0

### Minor Changes

- 73e3632: Add Conversation / Chat.

  A headless multi-conversation chat store (`createConversation`) with reply-threads, two threading modes (`inline` — replies quote their parent in the timeline and open a thread panel; `panel` — Slack-style, only roots in the timeline), reactions, edit/delete, retry/stop, and streaming through a backend-agnostic `ChatTransport` (SSE / WebSocket / fetch — the consumer's choice; nothing about the backend leaks into the UI).

  - **React** (`@refraction-ui/react`): `useConversation()` hook + a batteries-included `Chat` component — conversation sidebar, mode toggle, thread side panel, rich content (markdown / code / gifs / attachments), reactions, edit/delete, and a streaming typing indicator.
  - **Astro** (`@refraction-ui/astro`): a server-rendered `Chat` that renders both modes from the headless store and surfaces interactivity as semantic `rfr:*` CustomEvents the host app wires to its backend.

- 0cf2f56: Add CookieConsent — a headless, GDPR-style cookie-consent store (categories, accept all / reject all / save preferences, versioned persistence via a swappable storage adapter) with a React banner (`useCookieConsent` + `CookieConsent`, localStorage by default) and a server-rendered Astro `CookieConsent` banner that persists via localStorage and emits `rfr:cookie-consent`.

## 0.9.3

### Patch Changes

- 8dc1ca8: RSC: every published `@refraction-ui/react` JS entry (`.`, `./theme`,
  `./form`, ESM + CJS) now ships the `'use client'` directive as its module
  prologue. Previously the package shipped the directive nowhere, so importing
  it from a Next.js App Router **Server Component** — e.g. mounting
  `<AnalyticsProvider>` / `<TelemetryProvider>` / `<ThemeProvider>` in
  `app/layout.tsx` — broke `next build` with the "`createContext` only works
  in a Client Component" error. The directive is restored deterministically
  post-build (tsup's bundling + `treeshake` strip both a source directive and
  an esbuild banner), and a regression test locks it in. Server-safe headless
  factories also re-exported here (`createAnalytics`/`createTelemetry`/
  `createAI`/`cn`/`cva`) are now part of this client module — instantiate them
  inside the client/provider boundary.

## 0.9.2

### Patch Changes

- 817d8f2: react-analytics: `useAnalytics()` and `useTrackEvent()` no longer throw when
  used outside an `<AnalyticsProvider>`. They now return a shared no-op
  `Analytics` (via `createNoopAnalytics()`) and emit a dev-only warn-once hint,
  mirroring the `react-logger` behaviour shipped in 0.9.0. Instrumenting a
  component with analytics must never crash the host (including in tests).

## 0.9.1

### Patch Changes

- 3be83e5: Remove Angular support entirely and make `@refraction-ui/shared` private.

  - Deleted all `packages/angular-*` packages, including the `@refraction-ui/angular` meta (`angular-meta`), `angular-logger`, and `angular-analytics`. `@refraction-ui/angular` is no longer published.
  - Removed Angular wiring from `update-meta-packages.cjs`, the now-dead `update-angular-meta.cjs` script, the root `@angular/*` pnpm overrides, and the root `zone.js` devDependency/override.
  - Removed all Angular pages, framework tabs, code samples, and references from the docs site, README, instrumentation policy, and the Flutter package README/comments.
  - `@refraction-ui/shared` is now `private: true` (no `publishConfig`). It is embedded into the published `@refraction-ui/react` and `@refraction-ui/astro` metas and is never published standalone. Both metas remain fully self-contained — verified by the meta self-containment tests and a pack-test (0 `@refraction-ui/*` import/require/export references in the packed runtime/declaration/shipped-source output).

  The published npm packages are now exactly: `@refraction-ui/react`, `@refraction-ui/astro`, and `@refraction-ui/tailwind-config`. The patch bump on the metas reflects the changed embedded `@refraction-ui/shared` source.

## 0.9.0

### Minor Changes

- 956188b: react-logger: `useTelemetry`/`useLogger`/`useSpan` no longer throw when used
  outside a `<TelemetryProvider>` — they return a shared `createNoopTelemetry()`
  (a dev-only warn-once hint is still emitted). Components/hooks instrumented
  with logging render safely without a provider (tests, standalone usage);
  telemetry activates when a provider is mounted. Instrumentation must never
  crash the host.

## 0.8.0

### Minor Changes

- 6c85463: feat: re-surface the GA4 / Azure App Insights / PostHog analytics sinks through the per-framework metas, embedded so no meta ships a private package reference

  The framework analytics adapters again re-export `createGA4Sink`,
  `createAppInsightsSink`, and `createPostHogSink` (plus their direct-mode
  factories, option/type contracts, and the optional lazy PostHog
  `startSessionReplay`). Consumers of `@refraction-ui/react|astro|angular`
  can fan analytics out to GA4 / Azure / PostHog without depending on the
  private sink packages directly.

  Unlike the reverted attempt, the sinks are now genuinely **embedded** by the
  metas:

  - `@refraction-ui/react`: `embed-internal-types` now rewrites subpath
    specifiers (e.g. `@refraction-ui/analytics-sink-posthog/replay`) to the
    embedded declaration entry, so the shipped `.d.ts`/`.d.cts` and bundled JS
    contain zero `@refraction-ui/*` references.
  - `@refraction-ui/astro`: the meta build now rewrites subpath specifiers to
    the copied source, so the shipped `dist/` contains zero bare
    `@refraction-ui/*` import/export/require references (Astro components ship
    as raw `.astro`/`.ts` source by necessity — the consumer's Astro toolchain
    compiles them).

  Each meta now carries a `__tests__/meta.test.ts` self-contained guardrail to
  prevent this drift from recurring.

## 0.7.0

### Minor Changes

- 7ecb568: feat: surface the GA4, Azure App Insights, and PostHog analytics sink factories through the per-framework meta packages

  The framework analytics adapters now re-export `createGA4Sink`,
  `createAppInsightsSink`, and `createPostHogSink` (plus their direct-mode
  factories, option/type contracts, and the optional lazy PostHog
  `startSessionReplay`), so consumers of `@refraction-ui/react|astro|angular`
  can fan analytics out to GA4 / Azure / PostHog without depending on the
  private sink packages directly.

## 0.6.0

### Minor Changes

- f31e058: feat: surface telemetry (logger) and analytics adapters through the per-framework meta packages

## 0.5.0

### Minor Changes

- 42ecaad: Keep React Hook Form-backed exports behind the `@refraction-ui/react/form` subpath, remove stale Monaco peer metadata, and embed internal declaration files in the consolidated React package so consumers do not need private workspace packages installed for TypeScript.

## 0.4.2

### Patch Changes

- 01c7f71: Fix VoicePill and Waveform docs behavior, add inline VoicePill placement and Waveform amplitude control, smooth generated waveform animation, and patch audited dependency versions.

## 0.4.1

### Patch Changes

- Publish the React framework package to npm `latest` after `0.4.0` was already present under the `canary` dist-tag.

## 0.4.0

### Minor Changes

- a41fd2f: Add `@refraction-ui/react-combobox` — searchable select with keyboard navigation.

  Compound API: `Combobox`, `ComboboxTrigger`, `ComboboxContent`, `ComboboxInput`, `ComboboxList`, `ComboboxItem`, `ComboboxEmpty`. Supports controlled/uncontrolled value and open state, default case-insensitive substring filter (overridable via `filter` prop), arrow / Home / End keyboard navigation, ESC / Tab / click-outside dismiss, portal rendering, ARIA `combobox` / `listbox` / `option` roles with `aria-activedescendant`, and `data-state` / `data-highlighted` theming hooks.

  Implemented from scratch — no Radix, no Headless UI, no downshift — and shipped via the `@refraction-ui/react` meta package.

- a41fd2f: Add `@refraction-ui/react-form` — opinionated wrappers around `react-hook-form` for consistent validation styling.

  Components: `Form` (alias of `FormProvider`), `FormField` (Controller wrapper), `FormItem`, `FormLabel`, `FormControl` (Slot that injects `id` / `aria-describedby` / `aria-invalid`), `FormDescription`, `FormMessage`. Plus the `useFormField()` hook for custom controls, and convenience re-exports of the most common RHF symbols (`useForm`, `Controller`, `useFormContext`, etc.).

  `react-hook-form` is an **optional peer dependency** (`>=7.43.0`). The `@refraction-ui/react` meta package adds the same optional peer so consumers who don't use the form helpers don't need to install it. A small inline `Slot` (~80 LOC) replaces the typical `@radix-ui/react-slot` dependency, keeping zero non-RHF runtime deps.

- a41fd2f: Add `@refraction-ui/react-sheet` — a transient slide-in panel primitive (Sheet / Drawer).

  Distinct from `@refraction-ui/react-sidebar` (persistent navigation), Sheet is for mobile nav, share menus, and side-modals. Symmetric API to `Dialog`: compound components (`Sheet`, `SheetTrigger`, `SheetOverlay`, `SheetContent`, `SheetHeader`, `SheetFooter`, `SheetTitle`, `SheetDescription`, `SheetClose`), controlled/uncontrolled `open`, `onOpenChange`, focus trap, ESC-to-close, click-outside, focus restoration. Adds a `side` prop (`'top' | 'right' | 'bottom' | 'left'`, default `'right'`).

  Implemented from scratch — no Radix or Headless UI dependency. Re-exported from the `@refraction-ui/react` meta package.

- Add voice-focused primitives for AI and audio interfaces.

  - `VoicePill` adds a fixed-position speaker status pill with safe-area-aware placement, intensity-driven pulse rings, speaker-keyed theming, polite live-region metadata, and an optional icon mute toggle.
  - `Waveform` adds a canvas waveform visualizer for analyser nodes, media streams, sample arrays, and low-cost intensity streams with resize-aware rendering, smoothing, paused state, reduced-motion behavior, and bars / line / rings variants.

- a41fd2f: Ship a default `styles.css` bundle for opt-in consumers.

  `@refraction-ui/react` is fully headless — every component reads CSS custom properties from `:root`. Consumers who didn't already define ~18 tokens (background, foreground, primary, border, radius, shadows, etc.) had to set them up before components looked right.

  You can now opt in with a single import:

  ```ts
  import "@refraction-ui/react/styles.css";
  ```

  This stylesheet defines 177 tokens grouped by colors, charts, sidebar, shape, typography, shadows, glass/overlay, spacing, layout, borders, behavior, selection, and motion — sourced from the canonical `refractionTheme` (formerly `glassaTheme`) at `packages/tailwind-config/src/themes/glassa.ts`. Dark mode covers both `.dark` and `[data-theme="dark"]` selectors so it works regardless of how `ThemeProvider` is configured.

  The import is fully opt-in — consumers who already define their own tokens (e.g. via Tailwind config or app `globals.css`) should not import it and will see no change in behavior. Override any individual token by redefining it in your own stylesheet after this one.

- a41fd2f: Ship TypeScript declaration files (`.d.ts` / `.d.cts`).

  Previously the meta package was published with `dts: false` because of historical export-name conflicts. Those conflicts have already been resolved via renamed re-exports (`progressBarVariants` / `optionVariants` / `STATUS_COLORS` / `STATUS_LABELS` / etc.), so DTS generation has now been enabled. Consumers using `@refraction-ui/react` no longer need a manual ambient shim and will get full IntelliSense and type-checking.

- a41fd2f: **Breaking change:** `ThemeProvider`, `ThemeToggle`, `useTheme`, `ThemeScript`, and theme types are no longer exported from the main entry of `@refraction-ui/react`. They've moved to an opt-in subpath so they don't clash with consumers' existing theme systems (e.g. `next-themes`).

  Migration:

  ```diff
  - import { ThemeProvider, useTheme } from '@refraction-ui/react'
  + import { ThemeProvider, useTheme } from '@refraction-ui/react/theme'
  ```

  `@refraction-ui/react-theme` is unaffected — if you import directly from there, no change is needed.

  (This is technically a breaking change but is being shipped as a `minor` per `0.x` semver convention.)

### Patch Changes

- a41fd2f: Eliminate internal `Card2` / `STATUS_COLORS2` / `progressBarVariants2` / `optionVariants2` symbols from the `@refraction-ui/react` bundled output.

  When esbuild bundled the meta package, it had to disambiguate two top-level symbols with the same name across subpackages — even though the public export map already aliased them — so it appended digits to the local. Public APIs were unaffected, but the artifact was visible to anyone reading the dist.

  Renamed the underlying internal locals so they no longer collide:

  - `react-app-shell`: internal `Card` helper → `AuthShellCard` (the `<AuthShell.Card>` compound API is unchanged).
  - `status-indicator`: internal `STATUS_COLORS` / `STATUS_LABELS` → `STATUS_INDICATOR_COLORS` / `STATUS_INDICATOR_LABELS`, re-exported under their original names.
  - `slide-viewer`: internal `progressBarVariants` → `slideViewerProgressBarVariants`, re-exported as `progressBarVariants`.
  - `version-selector`: internal `optionVariants` → `versionSelectorOptionVariants`, re-exported as `optionVariants`.

  No public API change for any consumer; this is a pure bundle-hygiene patch.

## 0.3.6

### Patch Changes

- 6319dc8: Trigger full publish cycle to synchronize npm latest tag

## 0.3.5

### Patch Changes

- 96260fb: feat(keyboard-shortcut): introduce global Alt-to-reveal shortcut system

  - Added global `AltHintState` and `SANE_DEFAULTS` to the core `keyboard-shortcut` package.
  - Created `ShortcutProvider`, `useShortcut` hook, and `ShortcutHint` component in `react-keyboard-shortcut`.
  - Integrated `ShortcutHint` and `useShortcut` into `react-button`.
  - Updated `docs-site` to use the global `ShortcutProvider`.

## 0.3.4

### Patch Changes

- fix: trigger fresh release for select component fixes

  - Fixed select keyboard navigation and hover styles that were missed in the previous force-pushed release.

## 0.3.3

### Patch Changes

- fix: direct version bump to bypass canary tag and publish to latest

## 0.3.2

### Patch Changes

- d6c99d0: fix: force version bump to resolve npm registry canary conflict

## 0.3.1

### Patch Changes

- a1bbf02: fix: move all internal workspace package references to devDependencies to prevent EUNSUPPORTEDPROTOCOL during npm install of meta-packages

## 0.3.0

### Minor Changes

- 29a896e: feat(command-input): add robust headless rich text command input primitive (like Slack/ChatGPT) for complex mentions and slashed commands
- 29a896e: feat: add robust HTTP wrapper client with auth interceptors and type safety
  feat: add location-selector component featuring independent, autocomplete-enabled Country and Language selection dropdowns (powered by core i18n logic)

### Patch Changes

- Updated dependencies [29a896e]
- Updated dependencies [29a896e]
  - @refraction-ui/react-command-input@1.0.1
  - @refraction-ui/react-payment@0.3.0

## 0.2.1

### Patch Changes

- dabcbd6: chore: force release to update latest npm tags
  - @refraction-ui/react-callout@0.1.2
  - @refraction-ui/react-card-grid@0.1.2
  - @refraction-ui/react-carousel@0.1.2
  - @refraction-ui/react-code-block@0.1.2
  - @refraction-ui/react-link-card@0.1.2
  - @refraction-ui/react-pagination@0.1.2
  - @refraction-ui/react-payment@0.2.1
  - @refraction-ui/react-skip-to-content@0.1.2
  - @refraction-ui/react-slider@0.1.2
  - @refraction-ui/react-steps@0.1.2
  - @refraction-ui/react-table-of-contents@0.1.2

## 0.2.0

### Minor Changes

- f7c05bb: feat: Massive multi-framework expansion! Added Table of Contents, Carousel, Slider, and Pagination components across React, Astro, Angular, and Vue. Updated all documentation pages to natively display code tabs for every supported framework. Implemented Design Tokens Zod Schema and EngineAdapter interface with a proof-of-concept Radix Dialog wrapper.
- 871b0cc: feat: add payment component wrapper for Stripe integration
- b6293a6: feat: add remaining requested components (Callout, Steps, FileTree, Icon System, SkipToContent, CodeBlock, LinkCard, CardGrid) across all supported frameworks

### Patch Changes

- 89882b5: feat: add accordion component
- ec93176: chore: verify automated canary publish from GitHub Actions
- 33d3a5e: fix: resolve horizontal scrollbar/overflow issues on mobile viewports for DataTable, Tabs, and Breadcrumbs components
- 6f4b3cd: fix: add trailingSlash to next config to fix Next.js 404 issue on GitHub Pages
  feat: implement Accordion interactive examples
- c083c7d: docs: update readme to reflect supported and planned frameworks and trigger a final release test
- 4bd4185: chore: final verification of per-package OIDC publishing logic
- Updated dependencies [8a746a4]
- Updated dependencies [ecacee5]
  - @refraction-ui/react-payment@0.2.0
  - @refraction-ui/react-table-of-contents@0.1.1
  - @refraction-ui/react-carousel@0.1.1
  - @refraction-ui/react-slider@0.1.1
  - @refraction-ui/react-pagination@0.1.1
  - @refraction-ui/react-callout@0.1.1
  - @refraction-ui/react-steps@0.1.1
  - @refraction-ui/react-skip-to-content@0.1.1
  - @refraction-ui/react-code-block@0.1.1
  - @refraction-ui/react-link-card@0.1.1
  - @refraction-ui/react-card-grid@0.1.1

## 0.1.2

### Patch Changes

- 30d38ee: chore: test new changesets + oidc release workflow
