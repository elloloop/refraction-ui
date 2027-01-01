# @refraction-ui/astro

## 0.34.3

### Patch Changes

- 2e7df6d: The telemetry logger's receiver no longer takes a report for every exception whose message is new each time, one with an id in it, say. One type of exception from one `source` and top frame sends at most 10 different ones a minute, as one log name does; those past it are counted together, and the last of them goes when the minute ends, saying in `repeated` how many more there were. Another type, source or place has 10 of its own. What is sent still adds up to what happened.

## 0.34.2

### Patch Changes

- 5166ba0: Derive transition durations in `file-card`, `audio-room`, `mascot`, and `video-stage` from `--transition-duration` (keeping all default timings unchanged) so web and Flutter honor theme motion settings consistently.

## 0.34.1

### Patch Changes

- 1b3ae20: Delegate the app-shell drawer shadow directly to `--shadow-lg` without raw `rgb(...)` shadow fallbacks.
- 1b3ae20: Scale file upload progress bar transition duration from `--transition-duration` (defaulting to `150ms * 2 = 300ms`) to match Flutter's `upload_bar` motion duration token.
- 1b3ae20: Tokenize the markdown task checkbox corner radius with `--rfr-markdown-renderer-task-radius` falling back to `min(var(--radius),3px)`.
- 1b3ae20: Use the `tracking-wider` (`--letter-spacing-wider`) token on sidebar section headings instead of `tracking-[0.05em]`.
- 1b3ae20: Use semantic `background` and `foreground` theme tokens in `createSkipLink` instead of hardcoded white and black focus classes.

## 0.34.0

### Minor Changes

- a173e3b: `styles.css` brings Inter for text and JetBrains Mono (without ligatures) for code, and every theme
  names them, so an app looks the same on every device. The new `./fonts.css` export has the fonts
  alone. A page gets them where it uses `var(--font-sans)` and `var(--font-mono)`, as the Tailwind
  preset and the templates do; your own values of these and of `--font-heading` still win. A page in
  English loads 64 KB, and 40 KB more when it shows code.
- a173e3b: Components are compared with their Flutter versions and brought to the same look and behaviour.
  What you may have to change:

  - Tooltips: a press hides them, and only keyboard focus shows them.
  - Tabs choose the first enabled tab without `defaultValue`.
  - Navbar, BottomNav and Sidebar mark no entry without `currentPath`: pass it.
  - The static BottomNav also shows on wide screens.
  - Toaster is a region only while it holds toasts: look it up after the first one.
  - On phones the Navbar actions come before the menu button, also in the Tab order.
  - Resizable panes without sizes share the room, and `defaultSizes` of the wrong length is ignored.
  - The install prompt is a `region`, not a `banner`, and cookie consent titles are `h2`.

  What else you may notice:

  - Long words wrap in buttons and command rows.
  - Turned-off parts show the not-allowed cursor, and links open with Enter only.
  - StatGrid columns follow the width of the grid, and SortableList calls `onReorder` once per drop.
  - The search placeholder is `Search...`, a field hides an error or hint of spaces only, and the OTP
    input refuses spaces.
  - PaymentButton takes `loading`, and a press while loading reaches no listener.
  - A long Navbar logo is cut off with an ellipsis, and collapsed Sidebar entries and footer icon
    links show tooltips.
  - A tooltip stays while the pointer is on it.
  - The combobox list keeps 8px from the sides of the window, and a long option is one line.
  - CodeBlockContent and Terminal are tab stops only while they scroll.
  - New: `tabs` on SegmentedControl, the `SheetBody` part of Sheet, and `tabsVariants`.

### Patch Changes

- b9cbed4: - The emoji picker finds an emoji by its best name: `joy` gives 😂 first.
  - The rows of the GIF picker keep their shape at any width.
  - A large button is as high as it says; its caret in a split button is square again.
  - The composer's emoji list opens at the second letter, not at a smiley typed by hand.

## 0.33.0

### Minor Changes

- 86c5ff3: `MarkdownRenderer` takes `allowImage`, which says by its address whether a picture is shown. Any other
  is a link of its description and is not loaded. Without it, all pictures are shown as before.

## 0.32.0

### Minor Changes

- 3dabfa3: DiffViewer follows the page into light and dark by default. It was always dark before; for
  that, give it `theme="dark"`.

### Patch Changes

- 3dabfa3: The Markdown cleaner also takes out event handlers behind a slash or a quote, as in
  `<svg/onload=…>`.

## 0.31.0

### Minor Changes

- 8da4414: The telemetry logger keeps what it holds when the receiver is busy, and sends one request at a time:

  - A page has one request to the receiver on its way at a time. A timed batch, a full batch of call spans, a retry and an app's own `flush()` each wait for the receiver's answer to the request before them. When that answer comes and as much as a request carries still waits (20 reports, 50 spans or 20 measurements), the next goes at once, so a slow receiver or a pause that just ended does not leave the queues full. Before, a burst of calls could have four requests in flight beside the timer's, enough to fill a receiver that bounds how many it takes at once, so the page's own next request was refused.
  - **Changed:** a pause no longer throws away what was made during it. After a request and its one retry are not taken, sending still pauses (30 seconds at first, up to 5 minutes), but reports, call spans and measurements wait in their queues, up to each queue's limit, and go when the pause ends. Only the batch that was not taken, and what came in past a full queue, is counted in `diagnostics_dropped`. Before, everything made during a pause was counted as lost.
  - **Changed:** a page hidden or closed during a pause sends nothing and keeps what waits, so a page that was only hidden sends it when the pause ends. Outside a pause a closing page sends all it has at once, as before.
  - **Changed:** an app's own `flush()` sends its batches one after another, each when the one before is taken, and stops at one that is not.
  - A request the receiver has not answered in 30 seconds (`REQUEST_TIMEOUT_MS`) is given up as one that may be tried again, so one request that never ends cannot hold back the rest. A custom `deliver` must settle, as before.
  - **Removed:** `MAX_EARLY_REQUESTS`. With one request at a time there is no such number. A burst now has room for 150 call spans (50 on their way and 100 waiting) before the oldest waiting are dropped and counted.

## 0.30.1

### Patch Changes

- 3b1b5d7: - `EventCalendar` has `eventAppearance="tint"` for quiet fills, `eventOverlap="cascade"` for titles
  that stay readable where times overlap, and `leadEventId` for an event a cascade always shows.
  - On a phone, `PageHeader` puts its actions beside the title whenever both fit.
  - A finger presses 44 by 44 px around each button of a `ReactionBar`.
  - The layouts and guides of `refraction` are tidier on a phone and a desktop.

## 0.30.0

### Minor Changes

- c384b7c: Screen layouts and design rules in the `refraction` command

  - Add `refraction guide`, which lists layouts for the common kinds of screen, such as a dashboard, a list with details, settings and sign-in, and rules for arranging a product. `refraction guide list-detail` prints one: when to use it, how to arrange it, its states, small screens and common mistakes, and then the code of the whole screen to start from. `--no-code` leaves the code out, and `--json` is for scripts.
  - In the Astro package the code of a layout is the React screen, to show the arrangement, and the command says which components Astro does not have.
  - `refraction search` finds guides too, by the names people give a screen, in a list of their own after the components.
  - The skill that `refraction skills add` installs starts with where a screen sits and which layout it has, and ends with a check against the rules.
  - Add `refraction map`, which checks the plan of a product before its screens are written: areas, screens, what people come to do and how many steps it takes. The format is in `refraction guide product-structure`.
  - Add `refraction review <url>`, which looks at a running screen and says where its arrangement breaks the rules: two main actions, a skipped heading level, crowded or uneven spacing, lines too long to read, targets too small for a finger. Each finding names the guide that explains it.

### Patch Changes

- c384b7c: On a touch screen, the button that shows a password, the one that opens a date picker the links of a footer and those of breadcrumbs answer to 44 px.

## 0.29.0

### Minor Changes

- f56e9df: Astro components that work by themselves

  - Components that could only be reached through a deep path can be imported by name: `Accordion`, `Badge`, `Calendar`, `Card`, `Carousel`, `Checkbox`, `Command`, `DataTable`, `Dialog`, `DropdownMenu`, `Input`, `Select`, `Table`, `Tabs`, `Toast`, `Tooltip`, `Wizard` and their parts.
  - **Changed:** `Pagination` without `page` moves by itself, and starts at `defaultPage`. With `page` it only sends `rfr-page-change`, as before. `InfiniteCanvas` without `zoom`, `x` and `y` pans and zooms.
  - `Wizard`, `SlotPicker`, `SortableList`, `KanbanBoard`, `GraphView` and `FlowEditor` send events when the user does something, such as `rfr-wizard-step`, `rfr-slot-change` and `rfr-reorder`. The events that were there keep their names.
  - **Changed:** Some internal `data-rfr-*` attributes are gone, such as `data-rfr-select-item-value` and `data-rfr-dialog-modal`. Use the events instead.
  - `Callout` and `Toast` have a slot `icon`, `Input` has `leadingIcon`, and the triggers of `Dialog` and `DropdownMenu` take `asChild`.
  - `DataTable` draws what the `cell` of a column gives, which it left out before, and takes `getRowProps`. `FlowEditor` takes `renderNode`. Each gives text or an Astro component, and so may the `icon` of a `Sidebar` item.

- f56e9df: Charts, code and diffs take the colours of the theme

  - **Changed:** `Bars`, `Line`, `Circles`, `Histogram`, `ScatterPlot` and `PieChart` start with the theme's colours for series. They were `currentColor`, `steelblue` or a fixed list. `fill`, `stroke` and `colors` set them as before.
  - **Changed:** `CodeBlock` follows the page. It was always dark. `className="dark"` keeps it dark.
  - **Changed:** `DiffViewer` draws the code in its own colours, which you can set. `monacoTheme="vs-dark"` brings the old ones back.
  - **Changed:** `Waveform` falls back to `--primary` in a theme without `--accent-2`.
  - **Changed:** `Bars` are at most 40 px wide and stand on a zero line, with negative ones below it. `Histogram` labels the edges of its bins. The slices of a `PieChart` have a small gap.
  - **Changed:** the text on the axes of `LineChart` is 12 px, was 9 px, and labels that would meet are left out. The tooltip sits beside the line under the pointer, not over the points.

- f56e9df: Small additions to files, payments and pages

  - `FileUpload` can be controlled with `files` and `onFilesChange`, and offers to send a failed file again with `onRetry`. Add `FileInput`, the plain field for a file.
  - `ThreadView` reports a press on an attachment with `onAttachmentClick`. `Callout` takes an `icon`, `Footer` a `year` and `FunnelChart` a `gainedLabel`.
  - **Changed for TypeScript:** `CalendarAPI` and `FileUploadAPI` have new members, which matters only where you build such an object yourself. `StatCardData.value` is a number or a string.
  - `Textarea` grows with its text up to `maxRows` rows and then scrolls; `maxRows` did nothing before. A browser without `field-sizing` keeps `rows`.
  - `@refraction-ui/react` exports `DEFAULT_DATE_PICKER_LABELS`, `DatePickerLabels` and `DatePickerInvalidReason`.
  - `CardTitle` takes a `size` in React too: `sm`, `default` or `lg`, whatever its heading level.
  - `Bars`, `Line` and `Circles` take a `yDomain`, to end the axis on a round number and to draw several series on one scale.
  - `Checkbox` runs your own `onClick` and `onKeyDown` first and then changes, unless you call `preventDefault()`; before, they took the place of the change.
  - `Checklist` in Astro ticks its items, counts them, and tells of it with an `rfr-checklist-change` event. Before, it only showed them.
  - Tab indents in `CodeEditor` in React, as it does in Astro. Shift and Tab, or Escape and then Tab, moves the focus on.
  - The popover of `StandaloneCommandInput` in React closes when the page is pressed or focused elsewhere, and `renderPopover` is given `replace(text)`, which puts a choice in place of the word at the caret.
  - Cancelling an edit in `RefractionComposer` brings the draft back also when another message was edited in between.
  - `FileUpload` says "Images, PDF" for `accept="image/*,.pdf"` instead of showing the value. `formatAccept` does the same for your own text.
  - `createBreadcrumbsFromPath` turns an encoded path such as `caf%C3%A9` into readable words.
  - `Badge` with a status and an `href` stays a link in React.
  - An icon-only `Button` that is loading shows its spinner alone.
  - `@refraction-ui/astro` exports `resolveWeekStart`.

- f56e9df: Set every part of a component with a CSS property

  - Every visual component reads its own custom properties: colours, corners, edges, shadows, sizes and text. Set them on `:root` for the whole app, or on one element: `--rfr-button-radius`, `--rfr-card-bg`, `--rfr-dialog-overlay-bg`. Each one falls back to a token of the theme, so nothing has to be set.
  - The names follow one pattern, `--rfr-<component>-<part>-<property>`. The exported token contracts, such as `buttonTokens` and `cardTokens`, list them with their defaults.
  - **Changed:** Properties that these contracts named before now work. Most were never read, so a `--rfr-button-bg` or `--rfr-card-bg` that did nothing in your CSS takes effect now. Search your code for `--rfr-` before you upgrade.
  - **Changed:** Some of the names that were never read are different now: `--rfr-diff-*` is `--rfr-diff-viewer-*`, `--rfr-markdown-*` is `--rfr-markdown-renderer-*`, `--rfr-otp-*` is `--rfr-otp-input-*`, `--rfr-slide-*` is `--rfr-slide-viewer-*`, `--rfr-switch-thumb` is `--rfr-switch-thumb-bg`, and `--rfr-mascot-primary`, `-secondary` and `-accent` are one property for each part of the mascot. `--rfr-diff-header-bg` and `--rfr-code-editor-line-number` are gone. The full list is in https://github.com/elloloop/refraction-ui/blob/main/docs/upgrading.md#renamed-properties.
  - `--rfr-voice-pill-accent` can be set from outside. The component wrote over it before.

- f56e9df: One size, one focus outline and one look for all controls

  Pages look different after this upgrade. What changed, and the property or prop that brings each old look back, is in https://github.com/elloloop/refraction-ui/blob/main/docs/upgrading.md.

  - **Changed:** `Button`, `IconButton`, `Input`, `Select`, `NativeSelect`, `Combobox`, `DatePicker`, `InputGroup`, `SearchBar` and the other fields take their height from the theme's `--input-height`. That is 40 px in the default theme, and 44 px for `lg`. They were 36 and 40 px in every theme. `:root { --input-height: 2.25rem }` brings the old size back.
  - **Changed:** `Input`, `Select` and `Textarea` are filled with the page colour instead of being see-through, and `aria-invalid` alone shows a field as invalid.
  - **Changed:** Filled buttons are flat. `--button-shadow: var(--shadow-sm)` brings their shadow back. Corners follow `--button-radius` of the theme.
  - **Changed:** Keyboard focus is an outline of 2 px with a gap to the control, in place of Tailwind's ring. Its colour is `--ring`.
  - **Changed:** `Dialog`, `Sheet`, `Toast`, `CookieConsent` and `InstallPrompt` are filled with `--popover`, like menus, and the page behind a dialog or sheet is 50% black instead of 80%.
  - **Changed:** Rows of menus, selects, comboboxes and command lists have one height, one highlight and one set of properties, `--rfr-menu-*`.
  - **Changed:** Card titles are 20 px instead of 24 px. The `subtle` and `tertiary` cards are flat. `LinkCard` looks like a card.
  - **Changed:** `CardGrid` is a grid by itself: at most `columns` cards side by side, fewer where they would get too narrow. `Steps` draws a line between two steps. `StatGrid` shows larger values, and its labels as you write them.
  - **Changed:** `Mascot` has its own green in the happy mood instead of the theme's `--primary`.
  - Classes you pass for size and padding, such as `h-12`, `px-6` or `p-0`, win over ours without `!important`.
  - Long labels, narrow screens and right-to-left pages no longer break the layout of controls and cards.

- f56e9df: Bugs found while looking at every component on its page

  - `FeedbackDialog` has a Cancel button. Without an Escape key, as on a phone, there was no way out of it. What was written stays.
  - The `EditorTabs` for Astro work: a press or the arrow keys, Home and End choose a tab, and the close button or Delete closes it. The events are `rfr-editor-tabs-select` and `rfr-editor-tabs-close`.
  - The first React `DiffViewer` of a page no longer stays at "Loading editor…", and two columns fit a window of 560 px. Neither viewer shows "+0" beside lines that were only taken away.
  - `Chat` starts at its newest message and stays there while new ones arrive, without a script.
  - `DataTable` shows the arrow of a column that can be sorted on touch screens too. It waited for a pointer.
  - The line of `EventCalendar` at the time it is now can be seen in dark themes: it follows `--destructive-text`. An event between others leaves its time out where only a piece of it would fit.
  - `Sheet` in React keeps Tab inside while it is open and gives the focus back to its trigger.
  - `ResizableLayout` brings the sizes kept under `persistKey` back after hydration.
  - The arrow keys and Enter work in the results of a `SearchBar`, and it calls your own `onKeyDown`.
  - `RadioGroup` in React sends its choice with a form: `name` did nothing before. `aria-label` and `id` reach the group.
  - `Payment` that is `disabled` cannot be changed with the keyboard either. `RatingScale` for Astro reacts to a press and to the keyboard. `OtpInput` with letters no longer calls its boxes digits.
  - `StatusIndicator` for Astro shows what is put inside it. `Switch` and `Checkbox` change once while Space is held down. `TaskList` reports one change for one press, so a range can be chosen with Shift.
  - `TableOfContents` follows the reader inside a box that scrolls.
  - The Reply button of `ThreadView` in React calls `onReply`. A `Tooltip` for Astro that the pointer opened closes with Escape, unless `closeOnEscape` is `false`. `VersionSelector` has a name for screen readers.
  - `Waveform` draws its full height: `intensity` was applied twice. The rings of `VoicePill` follow the voice smoothly.
  - Your own words in a `LiveTranscript` can be told apart in dark themes.
  - `CommandInput` reports a line break typed with Enter, and what is pasted into it loses its formatting.

- f56e9df: DatePicker has its own field and calendar

  - **Changed:** `DatePicker` opens our calendar, in the colours of the theme, instead of the browser's. A date can also be typed, in the order of the language or as `YYYY-MM-DD`. `native` keeps the field of the browser. A form still gets `YYYY-MM-DD`, or `YYYY-MM-DDTHH:mm` with `showTime`.
  - **Changed:** `onChange` of the React `DatePicker` gives midnight where the user is. It gave midnight in UTC, which is the day before in the Americas. Read the day with `getDate()`, not from `toISOString()`.
  - Add `locale`, `weekStartsOn` and `labels` to `DatePicker` and `Calendar`, and `defaultValue`, `onClear` and `invalidMessage` to `DatePicker`.
  - Page Up and Page Down change the month of a `Calendar`, and the arrow keys walk across its edges.

- f56e9df: Gaps found while building screens

  - The chosen one of `Tabs`, `SegmentedControl` and the segments of `ThemeToggle` and `Conversation` is lighter than its track in dark mode too, where it looked pressed in. `--rfr-tabs-trigger-bg-active` and `--rfr-segmented-control-item-bg-checked` still set it.
  - `NumberedSteps` keeps its rows even where its columns do not fit: four steps go from four columns to two, never to three and one.
  - `getInitials` keeps an emoji or an accented letter whole, and leaves two capitals such as "JD" as they are. `Avatar`, `AvatarGroup`, `ThreadSummary` and `IncomingCallCard` use it.
  - `AuthShell` in React takes `aria-label` and `aria-labelledby`, as it does in Astro.
  - `SocialAuthRow` has two columns where two buttons fit in the row itself, not by the width of the window. `--rfr-social-auth-button-row-min-width` is the least a button needs.
  - `MessageRow` calls `onLongPress` for a held finger or pen only. A held mouse button, which is about to select text, no longer opens what a long press opens.
  - `useJumpToLatest` with `stickToEnd` also follows a last message that grows while it is being written, and a list that changes its height. A reader who scrolls up is never pulled back, and without `stickToEnd` the pill shows as soon as the end is out of view.
  - `AppShell.Header` has the button for the drawer only when the shell has a sidebar, and `hideToggle` leaves it out. The `sidebarCollapsedOnTablet` setting narrows the sidebar to its icons between the two breakpoints.
  - `AppShell.Content` with a `maxWidth` narrows what is inside, so the scrollbar stays at the edge. `className` then goes to the narrowed content.
  - `BottomNav` inside `AppShell.MobileNav` makes one landmark, fixed once. Elsewhere `position="static"` keeps it where it stands.
  - `BottomNav` and `AdaptiveTabNav` show a `count` on an item, said to a screen reader in the words of `formatCountLabel`.
  - `Navbar` keeps its links behind a menu button on a phone, where they were out of reach. `hideMenu` leaves the button out and `menuLabel` names it.
  - `Sidebar` shows inside the drawer of `AppShell`, a `Sheet` and a `Dialog` on a phone, and draws the `children` of an item, which open and close below it.
  - `Sidebar`, `Navbar` and `BottomNav` in React take `renderLink`, for the link of your router.
  - `Snackbar` stands above a `BottomNav` or `AdaptiveTabNav` at the bottom of the window.
  - `PageHeader` has `fullWidthActions`: on a phone the actions fill the width.
  - `TableOfContents` marks the right section after scrolling back up, at the end of the page, and when it appears in the middle of an article.
  - `MarkdownRenderer` gives headings ids to link to with `headingIds`, the ones `TableOfContents` uses.
  - `CalloutTitle`, `NumberedSteps` and `PricingCard` take `as`, the heading level of the title.
  - `Spinner` is new: a turning ring with a `label` for screen readers, which stands still for a reader who wants less motion.
  - `PricingCard` without `cta` has no button.
  - `IconButton` in React takes `shortcutHint`, such as `Ctrl+K`: its tooltip shows the keys after the label.
  - `AvatarGroup` in React takes `aria-label` and `aria-labelledby`, as it does in Astro. It is still "5 users" without them.
  - Two fingers zoom an `InfiniteCanvas`, where they zoomed the page. In React a controlled one with `onTransformChange` is also moved by dragging and the arrow keys; `pan={false}` keeps it still.
  - `FlowEditor` takes `zoom`, `x` and `y`, and in React tells of a change with `onTransformChange`.
  - `DropdownMenuItem` takes `variant="destructive"`, as `ContextMenuItem` does.
  - The page behind an open React `Dialog` or `Sheet` no longer scrolls, and does not jump sideways. It scrolls again when the last of several is closed.
  - A React `Sheet` without a title or a description no longer points a screen reader at ids that are not there.
  - A `Dialog` stays above the on-screen keyboard of a phone, and scrolls inside what is left.
  - `EmojiPicker` is one Tab stop. The arrow keys, Home and End move between the emoji, and with Ctrl or ⌘ Home and End go to the first and the last of all.
  - `FeedbackDialog` takes `labels` for all its words. Where sending fails it says so and keeps the text: in React when `onSubmit` rejects, in Astro when the promise given to `event.waitUntil` does.
  - `useCookieConsent` starts from what the server drew, so React no longer reports a mismatch for a visitor who has answered.
  - An Astro `Popover` focuses its first control when it opens, as the React one does.
  - `PopoverContent` has `sheetOnPhone`: on a phone it is a sheet at the bottom of the screen.
  - `PopoverTrigger` in React takes `asChild`, for a button of your own.
  - `CalloutAction` is new: a button or a link at the end of a `Callout`, which goes below the text where both do not fit.
  - `Field` takes an `error`, which stands in the place of the hint, is read out with the control and marks it invalid. `required` and `optional` mark the label, and `optionalLabel` is the word for it.
  - `Field` takes `layout="horizontal"`, the usual row of a settings page: label and hint at the start, the control at the end, one below the other where both do not fit.
  - `FormControl` names a description or an error only while there is one.
  - Text a person types is at least 16px on touch screens in every field, so iPhone Safari no longer zooms into it. The height of a field stays. `--input-touch-font-size` sets another size.
  - A read-only field has a fill of its own and no outline under the pointer, so it can be told from an editable and a disabled one.
  - `Switch` takes a touch 44px high and wide on touch screens; its drawing is the same.
  - The ref of a React `OtpInput` has `focus()`.
  - `SearchBar` lists `recentSearches` while it is empty and has the focus.
  - `SearchBar` is a `combobox` for a screen reader only when it has a list, and a `searchbox` without one.
  - `TimePicker` and `DatePicker` tell of a text that is no time or date: React calls `onInvalidChange`, the Astro `DatePicker` sends `rfr-date-invalid`. A form no longer gets the old value then, and the time below the calendar keeps the text and says what is wrong, where it went back to the old time without a word.
  - A `Button` with `loading` keeps the keyboard focus. It is `aria-disabled` and `aria-busy` in place of `disabled`, and a press neither calls `onClick` nor sends a form.
  - `RadioGroup` with `aria-invalid` outlines its circles. `--rfr-radio-border-invalid` sets the colour.
  - `KanbanBoard` lets people move cards with `onCardMove`: by dragging with a mouse or a finger, with the button on each card, and with Shift and the arrow keys. The app owns the cards, `canMoveCard` refuses a move, and a screen reader hears where a card went. `applyKanbanMove` changes a list by a move. In Astro it is `movable` and the event `rfr-kanban-move`.
  - `KanbanBoard` calls `onCardClick`, which did nothing. Each card is a real button then, and a link on it still works. In Astro it is `clickable` and the event `rfr-kanban-card-click`.
  - A column of `KanbanBoard` can have a `limit`: the count is shown against it and warns when there are more. `onAddCard` puts a button below the cards, and `columnFooter` a form of your own.
  - The title of a `KanbanBoard` column is a heading, of the level `headingLevel`. With `scrollCards` the cards scroll under it.
  - `Bars` draws the name of each bar under it, which it was given as `x` (`labels` in Astro) and left out. As many are drawn as fit, an `XAxis` in the chart takes their place, and `showLabels={false}` leaves them out.
  - **Changed:** `Chart`, `Histogram`, `ScatterPlot` and `PieChart` keep the size of their text in a narrow container. The plot is drawn again at the width it has, with fewer names and numbers, where the whole drawing was made smaller.
  - The charts show the value of a bar, a point or a slice under the pointer, and the arrow keys go through them. A chart with a name is described by its values to a screen reader. `name`, `label` (`labels` in Astro) and `formatValue` say what a value is.
  - `LineChart` shows the decimals of a value, so 0.4 no longer reads as 0, and gives a screen reader all of its values.
  - `RadialGauge` tells a screen reader what `label` and `sublabel` say, and the second label of a small one is 11px.
  - **Changed:** `FunnelChart` numbers its steps in place of the chevrons, which looked like buttons and did nothing.
  - The lines of `FlowEditor` and `GraphView` have an arrowhead in their own colour, so that their direction can be seen.
  - `GraphView` takes `labels` for the words of its states.
  - `DataTable` sorts numbers by amount, dates by time and text as in the reader's language. It sorted all of them as text. Rows without a value come last in both directions, equal rows stay as the data has them, and `compare` gives a column an order of its own.
  - `DataTable` in React follows `sortBy`, `sortDir` and `filters` when they change, where it only started with them, and tells of a filter with `onFilter`.
  - `DataTable` takes `loading`: the header stays, and so do rows that are there. Without any, `loadingRows` rows of bars take their place, as high as rows of text.
  - `DataTable` has rows to select with `selectable`: a box before each row, and one in the header for the rows that are shown. In React `selectedIds` and `onSelectedIdsChange` hold the selection, in Astro the event `rfr-data-table-select` tells of it.
  - `DataTable` has pages with `pageSize`. In React `page` and `onPageChange` hold the page. An Astro `Pagination` that keeps its own page can be changed with the event `rfr-pagination-update`.
  - `EmptyState` takes `as`, the heading level of its title. It is still an `h3` without it.
  - `SearchBar` shows its spinner while a person types only when there is a search to wait for: `onSearch` in React, a list in Astro. `loading` still shows it.
  - `EventCalendar` in React shows events before `dayStartHour` and after `dayEndHour`: the day grows by whole hours to hold them. They were left out without a word.
  - `EventCalendar` in React takes `loading`, and `onSelectEvent` gets the button that was pressed as well, to put a popover beside it.
  - A shortcut listed by `useShortcut` runs again when its keys are pressed. One made of a single character, such as `?`, works on every keyboard layout and stays quiet while someone types in a field.
  - `LanguageSelector` in React takes `aria-label` and `aria-labelledby`, and a screen reader hears the chosen language with the name.
  - `LiveCaptions` with `position="absolute"` reaches from side to side of what it lies on.
  - `InstallPrompt` shows at once with `delay={0}`.
  - The parts of an `InputGroup` line up at every size.
  - An Astro `RadioGroup` with nothing chosen can be reached with Tab before its script has loaded.
  - `sanitizeMarkdownHtml` also takes out a script that only forms once another one is removed.
  - A server component of Next.js can import from `@refraction-ui/react` again: its entry names every export, where Next.js refused `export *`.
  - The paged grid of a `VideoStage` keeps the participant in front when it changes shape. In Safari a call could open past its first participant.
  - The Astro `FeedbackDialog` keeps the keyboard focus when the page refuses what was written at once.
  - `sanitizeMarkdownHtml` reads a long run of spaces once, however long it is.

- f56e9df: Keyboard, focus and screen readers in every control

  - **Changed:** A React `Popover` closes on a press outside it, takes the focus when it opens and gives it back when it closes. `closeOnPressOutside`, `focusOnOpen` and `returnFocus` set to `false` keep the old behaviour. A `Tooltip` closes with Escape, unless `closeOnEscape` is `false`.
  - Menus, selects, tabs, trees, calendars and radio groups are one Tab stop each. The arrow keys, Home and End move inside them.
  - Dialogs and sheets that are taller than the window scroll. They fade in and out, and stand still for people who asked for less motion.
  - **Changed:** The close button of `EditorTabs` stands beside its tab instead of inside it, and Delete closes the tab that has the focus. The rows of the `ThemeToggle` menu are `menuitemradio`. `MobileNav` takes its closed content out of the page's layout.
  - **Changed:** The children of a React `SearchBar` are inside the bar, so its results open right under it. Put anything else after the `SearchBar`.
  - **Changed:** `PreCallLobby` no longer writes the ids `pcl-camera-select`, `pcl-mic-select` and `pcl-speaker-select`. Two lobbies on a page had the same ids. Each list has a label.
  - `VideoPlayer` plays and pauses with a click on the picture. `MarqueeStrip` stops under the pointer. `ContentProtection` lets text be selected where copying is allowed.
  - **Changed:** `Navbar`, `Sidebar` and `BottomNav` mark a link for its page and the pages below it, and no longer for a longer name: `/doc` is not marked on `/documents`. `isWithinPath` does the same for your own links.
  - `@refraction-ui/react` exports `PageShell`, `AuthShell` and `useAppShell`.
  - A right-hand sidebar of `AppShell` stands on the right, a closed drawer takes no keyboard focus, and Escape closes an open one. Dividers of `ResizableLayout` move with the arrow keys and follow the pointer on right-to-left pages.
  - The `Composer` for Astro sends on Enter, as the React one does. `submitOnEnter={false}` keeps the old behaviour.
  - A React `Dialog` gives the focus back to its trigger in Safari, which does not focus a button that is clicked.
  - A `DropdownMenu` and a `ContextMenu` leave the focus where a choice has put it, in a field it opens for example. It went back to the trigger every time.
  - Every React component gives its elements the same ids on the server and in the browser, so labels keep pointing at what they name after hydration. The core functions behind them take an `idPrefix`.
  - The heading of `EventCalendar` writes a week the same in Node and in the browser. The difference made React render the page again.
  - `MarkdownRenderer` keeps its emoji artwork, and the text a reader has selected, when the page around it is drawn again. So does `Chat` when a new message arrives. A video in a slide of `SlideViewer` no longer starts over.
  - A React `Input` keeps the focus and the text while its `validationState` or `leadingIcon` comes and goes. It was replaced by a new field. An input that is given one of these props, even as `undefined`, now always has its wrapper.

- e1d6a86: React and Flutter in sync

  - `TableRow` takes `selected`: it fills the row with `--rfr-table-row-bg-selected` and tells a screen reader. `--rfr-table-caption-align` moves the caption of a `Table` to the start or the end.
  - `LinkCard` takes a `title`, a `description`, a `url` and an `icon`, each with its own `--rfr-link-card-*` properties, and `disabled`. With `children` of your own it is what it was, and `title` stays the tooltip.
  - **Changed:** Buttons in a `CardFooter` that do not fit side by side go on to the next line. `className="flex-nowrap"` keeps them on one.
  - **Changed:** A toast stays for 4 seconds, where it was 3. Pass `duration: 3000` for the old time.
  - `--rfr-toast-width`, `--rfr-toast-margin`, `--rfr-snackbar-width` and `--rfr-snackbar-margin` set how wide toasts and snackbars are and how far from the edges of the screen. Toasts stand at the bottom left in right-to-left text, and above a phone's home indicator.
  - Escape inside a `Snackbar` dismisses it.
  - The style classes and icons of a toast are exported, for a toast of your own that looks the same.
  - `Pagination` takes `boundaryCount`, `showControls`, `previousLabel`, `nextLabel`, `previousIcon`, `nextIcon`, `ellipsisIcon` and `pageLabel`. Previous and next have an arrow beside their text, a page number of two digits is as narrow as one of one digit (`--rfr-pagination-page-padding-x`), dots never stand for one page alone, a screen reader hears "Page 3" and not "3", and nothing is drawn with `totalPages={0}`. `--rfr-pagination-justify` moves the row to the middle or the end.
  - `Input` takes a `trailingIcon`, after the check mark of a valid one. In Astro it is the slot `trailingIcon`.
  - **Changed:** A reaction in a `ReactionBar` without `onToggle`, or in a `ThreadView` without `onReact`, is a picture with a name and no longer a button that does nothing. In Astro, `interactive` and `canReact` say whether the page listens.
  - **Changed:** A `ThreadView` without `onReply` has no Reply button. In Astro it is `canReply={false}`.
  - `ThreadView` opens the replies to a message from their number, shows a picture as one and the size of a file, and names the writer on each Reply button. `--rfr-thread-view-avatar-gap`, `--rfr-thread-view-indent` and `--rfr-thread-view-replies-fg` are new.
  - **Changed:** Your own reaction in a `ThreadView` has the tint of a `ReactionBar`, and no longer `--primary-soft`.
  - `ReactionBar` takes `showCounts` and `renderGlyph`. A count of 0 is not shown, and the emoji is 16px, as in Flutter.
  - `ReactionTray` puts fewer reactions in a row where there is no room for all, and none runs out of the page. The arrow keys follow right-to-left text, and the button for the rest has a tooltip.
  - `Calendar` takes several days and ranges: `selectionMode` is `single`, `none`, `multiple` or `range`, with `selectedDates` and `onDatesSelected`, `selectedRange` and `onRangeSelected`, and a `default…` of each. The band behind a range is `--rfr-calendar-day-bg-range` and `--rfr-calendar-day-fg-range`.
  - `Calendar` takes `selectedDate`, `defaultSelectedDate` and `onDateSelected`; `value`, `defaultValue` and `onSelect` still work and are deprecated. With `onDateSelected`, or with no callback at all, a press on the chosen day clears it; `allowDeselect={false}` keeps it.
  - `Calendar` takes `defaultMonth`, `showOutsideDays`, `renderDay` and `renderEventMarkers`. Control or Command with Home and End goes to the ends of the month, and today is marked beside the month as well.
  - `StepCard`, `AudienceFeatureCard` and `SectionHead` take a `headingLevel`. The `as` of a `SectionHead` still works and is deprecated.
  - **Changed:** The title of an `AudienceFeatureCard` is a heading, `h3`, and names the card for a screen reader. The text in its footer is muted, and `--rfr-audience-feature-card-footer-fg` sets it.
  - **Changed:** A `StepCard` without `onAction` has a disabled button, not one that does nothing. In a `StepCard`, an `InstructionList` and the lede of a `SectionHead`, lines of text are 1.5 apart, as in Flutter.
  - `align="left"` of a `SectionHead` is the right in right-to-left text.
  - `PasswordInput` takes a `leadingIcon` (a slot in Astro), such as a lock. The browser no longer corrects, capitalises or checks the spelling of a password while it is shown. The eye of a disabled one is off now; that of a read-only one still works.
  - `MessageRow` takes `outgoing` for your own messages: the row starts from the other side, and `[data-message-row][data-outgoing]` reaches it in CSS. The arrow keys of its toolbar follow right-to-left text.
  - **Changed:** A finger held on a `MessageRow` that has actions and no `onLongPress` opens a menu with all of them. The buttons in its toolbar are 28px, where they were 32px, as in Flutter.
  - `ThreadSummary` takes `participants`, the people who wrote; `avatars` still works and is deprecated. In a narrow row the detail stands under the count, beside the faces.
  - **Dialog and Sheet**: `closeOnPressOutside` and `closeOnEscape` keep them open where something typed could be lost. `--rfr-dialog-margin`, `--rfr-dialog-title-gap`, `--rfr-sheet-height`, `--rfr-sheet-title-gap` and `--rfr-sheet-handle-bg` are new, and the Astro and React packages export all of their style functions.
  - **Sheet** is there for Astro. It stands on an on-screen keyboard, not under it; `SheetContent showDragHandle` gives it a handle that drags it away, and `SheetTrigger asChild` makes your own button open it. A sheet from the bottom no longer leaves room for the notch, nor one from the top for the home bar, and Escape closes only the innermost of two.
  - **Changed:** A click on the open item of an `Accordion` closes it. `collapsible={false}` keeps one item open, as before. The content has lines 1.5 apart.
  - `Accordion` takes a `headingLevel`.
  - `CollapsibleContent` closes with the same motion as it opens, and leaves the page after it. `--rfr-collapsible-trigger-bg-hover` fills the trigger under the pointer.
  - `DataTable` takes a `size`: `sm`, `md` or `lg`. The header, the filters and the caption keep in line with the cells of each. `filterLabel` and `filterPlaceholder` are the texts of its filters. `--rfr-data-table-head-height-sm` and `--rfr-data-table-caption-align` are new.
  - **Changed:** `tableVariants({ size })` of the data table sets the room beside the header, the filters and the caption too, and the header of `sm` is 32px high.
  - `OtpInput` takes `onComplete`, called with the code when every box is filled. In Astro the same character typed over itself moves on to the next box.
  - **Changed:** A text pasted into an `OtpInput` that holds nothing for its boxes, such as words where digits go, leaves the code as it is. It cleared it before.
  - A reaction in the lane at the edge of a narrow `FloatingReactions` is no longer cut, and `emit` with an `id` that is on its way up shows it once. `REACTION_LIFETIME_MS` is exported.
  - `refraction show button` says what the component is called in Flutter, or why it is not there, and how many custom properties style it. `--json` lists them. What is deprecated in the code is marked so there.
  - `Navbar` takes `forceMobileLayout`, for a bar inside a narrow part of a page, and its `aria-label` names the navigation. `--rfr-navbar-menu-shadow` is new.
  - **Changed:** The menu of a `Navbar` has a shadow, and a bar without a logo has its actions and the button of the menu at the end on a phone.
  - **Changed:** A chosen link closes a `MobileNav`. Its `<nav>` is called "Main navigation", and an `AdaptiveTabNav` without a `label` has a name too, where you give none.
  - `--rfr-nav-ring-width` and `--rfr-nav-icon-size` set the focus ring and the icons of every navigation at once.
  - `BottomNav` takes `showLabels`: without them a screen reader still reads the names. `AdaptiveTabNav` takes `docked`, for the bar at the edge in a window of any width, and `--rfr-adaptive-tab-nav-padding-x-docked` and `-padding-y-docked`.
  - The words for a count are `countLabel` in `NavItem`, `BottomNav` and `AdaptiveTabNav`. `formatCountLabel` still works and is deprecated.
  - `--rfr-tabs-content-gap` sets the room between the tabs and their panel.
  - `ListItem` takes `href`, with `target`, `rel` and `renderLink` for the link of a router: the row is then a link, which opens in a new tab like any other. A selected one is `aria-current="page"`.
  - `ListItemGroup` and `ListItem` take `kind`, `navigation` or `choice`, as in Flutter. `context` still works and is deprecated; its `listbox` is now `choice`.
  - **Changed:** a `ListItem` has 8 pixels above and below its text and a compact one 4, where it was 10 and 6. A row with two lines is now as high as one with a single line, 56 pixels.
  - `ActionListItem` takes `href`, `target` and `rel`, and in React `renderLink`. A disabled row leads nowhere. In Astro its lines are also the slots `title`, `description` and `meta`.
  - **Changed:** a compact `ActionListItem` is at least 44 pixels high under a finger.
  - **Changed:** A `FeedbackDialog` shades the page behind it and holds it still, and a press on the shade closes it; what was written stays. `withOverlay={false}` is for a form that stands in the page. `labels.description` is a line under its title, and it stands clear of an on-screen keyboard. The React and Astro packages export all of its style classes.
  - `DatePicker` in React takes `formatDate`, which writes the date in words of yours. It is still typed in the form of `format`, or of the language.
  - Add `size` to `SearchBar`, with the three sizes of an `Input`, and `clearLabel` and `loadingLabel` for its words in another language.
  - **Changed:** A read-only `SearchBar` is filled as every other read-only field is, and Escape no longer clears it. `--rfr-search-bar-bg-readonly` and `--rfr-search-bar-placeholder-readonly` set its look.
  - `ShortcutsDialog`: the label `generalGroup` names the heading of the shortcuts without a group.
  - `TimePicker` takes `use24HourClock`, as in Flutter. `hourCycle` still works and is deprecated.
  - A `TimePicker` leaves an arrow key with Shift, Control or Command to the text, and the keys to what is being composed in Japanese or Chinese.
  - **Changed:** A time that is outside the `min` and `max` of a `TimePicker` from the start is refused only once somebody changes it, not when the field is left.
  - `PopoverContent`: `align` lines up an edge with the trigger (`start` is the right one in right-to-left text) and `sideOffset` sets the gap. In Astro `Popover` also takes `closeOnPressOutside`, `focusOnOpen` and `returnFocus`. `popoverButtonClass` is exported.
  - `Carousel` has `type="slides"` (React and Astro): pages that slide from side to side, turned by a swipe, the buttons, the dots, the arrow keys or by themselves (`autoPlay`), with `defaultPage`, `page`, `onPageChange`, `showArrows`, `showIndicators`, `indicatorAlignment` and the words for a screen reader. It is what `RefractionCarousel` is in Flutter.
  - `Carousel` without `type="slides"` is a list of panels as before, and deprecated: use `Accordion`, which is the same. As there, the open panel can now be closed again unless `collapsible={false}`, and the text of a panel has the line height 1.5.
  - A finger drags a row of a `SortableList` by its grip at once; until now it took a long press, where the browser knew one. The grip is easier to hit with it.
  - A screen reader says the new place of a row of a `SortableList`: "Moved to 2 of 3". `movedLabel` and `gripLabel` are its words in another language, and `--rfr-sortable-list-grip-gap` the room beside a grip. A key at either end of the list no longer scrolls the page.
  - `SlotPicker` takes `selectedDayId`, `defaultSelectedDayId` and `onDaySelected`, to open on a day and to load the times of the one that is picked, and `labels` for its words. In Astro a picked day is told with `rfr-slot-day-change`.
  - The arrow keys of a `SlotPicker` follow right-to-left text, and Home and End go to the first and the last. Its times are 44px high under a finger.
  - `TooltipContent`: `sideOffset` sets the gap to the trigger. `tooltipSurfaceClass` is exported.
  - `FormError` shows what went wrong with a form as a whole: the message of `setError('root', …)`, read out as it appears. `--rfr-form-error-*` set its look.
  - `FormItem` takes `required`, `optional` and `optionalLabel`: an asterisk or a few words after the label, and `aria-required` on the control.
  - **Changed:** A label in a form keeps its colour while the value is not valid, and the message under the control is no longer medium: they look as those of a `Field`. `--rfr-form-label-fg-invalid: hsl(var(--destructive-text))` and `--rfr-form-message-font-weight: 500` bring the old look back.
  - `AppShell` has a second sidebar (`AppShell.RightSidebar`, with `rightSidebarWidth`), an `AppShell.Body` for a header that reaches over the sidebar, and an `AppShell.Footer`. In Astro they are `AppShellRightSidebar`, `AppShellBody` and `AppShellFooter`.
  - `AppShell` in React takes `sidebarOpen`, `sidebarCollapsed` and `rightSidebarOpen`, each with its `on…Change`, for an app that keeps or remembers the state. `toggleLabel` of the header names its button.
  - **Changed:** The drawer of an `AppShell` takes the focus when it opens, so that the next Tab goes to what is in it. A `Sidebar` in the shell no longer has two lines beside it.
  - `--rfr-app-shell-bg` and `--rfr-app-shell-drawer-bg` are new.
  - KanbanBoard: `labels.more` changes the words of the button for the cards a column leaves out (React and Astro).
  - KanbanColumn: `header` and `footer` put your own parts above and below the cards of a column without a board. In Astro they are slots.
  - `useCollapsibleRail` takes `onCollapsedChange`, and gives `open` and `close`. `openMobile` and `closeMobile` still work and are deprecated. `--rfr-collapsible-rail-toggle-ring-width` is new, and the round control stays in the middle of the edge in every `--rfr-collapsible-rail-toggle-size`.
  - `EmojiPicker` takes a `search` to begin with and `maxRecent`. The clear button and the tooltip of an emoji say what it is, and a cell is named by the emoji alone. `addRecentEmoji` and `RECENT_EMOJI_LIMIT` keep a list of recent ones the way the picker does.
  - **Changed:** An `EmojiPicker` keeps 24 recent emoji, where it was 20. One that is picked shows under Recent at the next change of category or search, so nothing moves under the pointer. Spaces or a lone colon are no search.
  - **Changed:** An `EmojiPicker` without `onStickerSelect` and without `stickerSets` has no sticker tab. The tab shows the icon of the first set.
  - `InlineEditor` takes a `placeholder` for a text that is empty, in the colour of `--rfr-inline-editor-placeholder`, and `labels` for another language.
  - **Changed:** An empty `InlineEditor` says "Click to edit..." where it was blank.
  - `Breadcrumbs` with `maxItems={1}` shows the first step and the current page; it showed the whole trail.
  - `GifPicker` with one tab alone shows no tabs. In its grid the arrow keys follow right-to-left text, and the one down goes to the end of a short last row. The note on a GIF and the attribution stand at the start and the end of the line.
  - `TableOfContents` takes `items`, for headings the page does not hold yet, which are then in the page from the server on, and `activeId`, the entry to mark instead of the section being read. `--rfr-table-of-contents-border-current-width` sets the width of the mark. A scroll in a box beside the headings, such as a side bar, no longer makes it measure them again.
  - `PageHeader`: the kicker is semibold and not medium, as the one of `SectionHead`, and the title takes `--heading-line-height`. `as` goes down to `h6`, and `--rfr-page-header-description-width` sets how wide the description gets.
  - `PaneHeader`: `onTitleClick` and `titleHint` are the names of what were `onTitleTap` and `titleTapHint`, which still work and are deprecated. `--rfr-pane-header-actions-gap` sets the room between the actions, and the title takes `--heading-weight`.
  - `CommandInput` takes `onCommandCommit`, for Enter in a word that starts with a trigger, `onCommandCancel`, for one that is given up, and `disabled`. `--rfr-command-input-disabled-opacity` is new.
  - **Changed:** What a `CommandInput` has open goes with the caret: it closes when an arrow key or a press takes the caret out of the word. Enter that ends the typing of a Japanese or Chinese word no longer picks.
  - EventCalendar works from right to left: the arrow keys, the arrows of its header, its lanes and its lines are mirrored.
  - EventCalendar turns the page when the keyboard goes to a day that belongs to the next or the previous month, and says so once.
  - EventCalendar no longer calls `onDateChange` or `onViewChange` when nothing changes, and leaves keys with Ctrl, Alt or Cmd to the browser and the app.
  - EventCalendar has a pointer and a tint under it only where a press does something: on empty times with `onCreate`, on events with `onSelectEvent`. Events without it are `aria-disabled`.
  - EventCalendar keeps a day at least `--rfr-event-calendar-day-width` (4.5rem) wide in a week and scrolls sideways where there is less room. Its hours scroll within `--rfr-event-calendar-grid-max-height`, now 35rem (was 40rem).
  - EventCalendar gives a day of a month room for all the events `maxEventsPerCell` lets it show, in rows of 24px; `--rfr-event-calendar-day-height` sets the least height itself.
  - EventCalendar draws long events as high as they last: the lines between the hours were left out, 1px for each. `--rfr-event-calendar-event-tint-hover` colors an event under the pointer.
  - New from `@refraction-ui/event-calendar`: `isInEventCalendarPeriod` and `eventCalendarTimeGridBodyClass`.
  - **VoiceNote**: `samples` is the name of the waveform's data, as in Waveform; `peaks` still works. New: `playbackRates` for its own list of speeds, `labels.position` for the place as screen readers say it, and the custom properties `--rfr-voice-note-max-width` and `--rfr-voice-note-speed-fg`.
  - **VoiceNote**: in a right-to-left language the waveform runs from right to left, and so do the pointer and the arrow keys; the clock and the speed keep their order. Without a known length a press on the waveform no longer jumps to the start. The play and speed buttons stand in line with the waveform.
  - `Footer`: `--rfr-footer-icon-size` sets the size of the icons among the social links.
  - `SkipToContent` says "Skip to main content" where nothing else is given, in React and Astro as in Flutter.
  - **Changed:** A `Button` with `loading` shows the spinner in the place of its words, where it was beside them. It keeps its width and its name, and is dimmed. `loadingLabel="Saving…"` puts words beside the spinner and is the button's name meanwhile; a square button shows the spinner alone. The same goes for `asChild` and for Astro. `SocialAuthButton` keeps its words beside the spinner, and takes `loadingLabel` for others.
  - **Changed:** The text of a `lg` Button is 16px, where it was 14. `--rfr-button-font-size-lg: 0.875rem` brings the old size back.
  - **Changed:** An icon right inside a `Button` that has no size of its own is 16px. `--rfr-button-icon-size` sets another.
  - `Mod` in a shortcut is ⌘ on a Mac and Ctrl elsewhere: `<Button shortcut="Mod+S">`, `useShortcut({ keys: ['Mod', 'K'] })`. `Cmd`, `Option`, `Esc` and other common words are read as the keys they mean, in any case.
  - **Changed:** The keys of a common `action`, such as `save`, are Ctrl+S on a keyboard without ⌘. They were Meta+S, which is the Windows key there.
  - **Changed:** Off a Mac a shortcut prints `Win` for the key that it called `Meta` or `Cmd`, and a longer name as you write it, not in capitals.
  - **Changed:** A key that a menu, a dialog or an editor has already acted on does not trigger a shortcut of the page as well. Behind an open dialog the shortcut of a `Button` waits. `isReady` of `useShortcut` lets a shortcut of your own do that.
  - A `Button` with a `shortcut` or an `action`, and an `IconButton` with a `shortcutHint`, tell a screen reader their keys with `aria-keyshortcuts`. `useAriaKeyShortcuts` and `getAriaKeyShortcuts` do it for a control of your own. The hint of a `Button` stands at its end in right-to-left text, and is not there while the button is disabled or loading.
  - `ShortcutListener` is the new name of `KeyboardShortcut`, which still works and is deprecated: the badge draws keys and the listener listens for them. It takes `description` and `group` for the `ShortcutsDialog`, and is there for Astro too. `ShortcutBadge` takes a `semanticLabel`, for keys that no text beside them names.
  - `Keycap` and `KeyLegend` take `platform="apple"` and `platform="other"`, the same words as `ShortcutBadge`. `mac` and `windows` still work.
  - **Changed:** A `KeyLegend` calls the key between Ctrl and Alt `Windows`, where it was `Meta`, and `show="both"` prints `Escape`, where it was `Esc Escape`. The lower edge of a `Keycap` is 1px thicker than its outline, whatever `--border-width` is.
  - **Changed:** The caret of a `SplitButton` shows its name in a tooltip while its menu is closed.
  - `StatusIndicator` and `PresenceIndicator` pass on what else you give them, such as `id` and `data-*`.
  - The classes of `StatusBadge`, `StatusIndicator`, `PresenceIndicator` and `ColorChip`, and in Astro of `ShortcutBadge`, are exported, for parts of your own that look the same.
  - `DropdownMenu` in React has every kind of row a `ContextMenu` has: `DropdownMenuCheckboxItem`, `DropdownMenuRadioGroup` and `DropdownMenuRadioItem`, `DropdownMenuSub` with its trigger and content, `DropdownMenuGroup` and `DropdownMenuShortcut`. The last two are in Astro too. An item takes `inset` and `textValue`, a label `inset`.
  - Typing the first letters of an item of a `DropdownMenu` moves to it, in React and Astro. `--rfr-dropdown-menu-indicator-fg` sets the colour of a check. In Astro the content takes `sideOffset`.
  - **Changed:** A `DropdownMenu` that a pointer opens highlights no item yet: the focus is on the menu, and the arrow keys go in from there. With a key it is on the first item, as before.
  - **Changed:** In right-to-left text a `DropdownMenu` and a `ContextMenu` open from the right, the arrow left opens a submenu, and the check, the shortcut and the arrow of a row change sides. `align="start"` is the right edge there. The rows of `Select` and `Combobox` follow.
  - A row of a long menu that the keyboard moves to scrolls into view.
  - `FileCard` takes `kind` and `formatSize`, and its size is `sizeBytes`, as in Flutter. `size` still works and is deprecated.
  - **Changed:** The name of a `FileCard` goes on to a second line in a narrow card, so its extension is not cut off, and so do the facts below it. The progress bar goes across the whole card. A size in pixels reads `1920 × 1080`, without commas; a `formatNumber` of your own gets `useGrouping: false` for it.
  - `RadioItem` takes a `description`, muted words below its text, with `--rfr-radio-description-fg` and `--rfr-radio-description-font-size`. Home and End go to the first and the last option of a `RadioGroup`, and the arrow keys follow right-to-left text.
  - `Field` names a group of controls inside it, such as a `RadioGroup` or a `Checklist`, for a screen reader. A label alone cannot name one.
  - A finger finds 44px around a `Checkbox` and around a `RadioItem` without text, and a press between two options of a `RadioGroup` goes to the nearer one. Nothing is drawn larger.
  - **Changed:** The outline of an invalid `Checkbox`, `Select`, `NativeSelect`, `Combobox` or `MultiCombobox` stays under the pointer, where it turned into the usual one. `--rfr-checkbox-border-invalid` sets that of a `Checkbox`.
  - **Changed:** An `onClick` or `onKeyDown` of your own on a `Switch`, a `SelectTrigger` or a `SelectItem` runs before that of the component, where it took its place. `preventDefault()` in it keeps the component from acting.
  - `Checklist` takes `disabled`, for the whole list or for an item, and `aria-label` names the list.
  - **Changed:** The focus ring of a `Checklist` row lies inside the row, so a list that is clipped at its edges does not cut it.
  - The arrow keys of a `SegmentedControl`, a `RatingScale`, a `SwatchPicker` and a `Slider` follow right-to-left text, and keys with Control, Alt or Command are left to the browser.
  - **Changed:** An icon in a `SegmentedControl` that has no size of its own is 16px, and 14 in a small one. `--rfr-segmented-control-item-icon-size` and `-sm` set another.
  - **Changed:** A `Slider` is 40px high under a finger. A value between two steps, or a `min` with decimals, is rounded to a step that it can take.
  - **Changed:** The words at the ends of a disabled `RatingScale` fade with it.
  - `SwatchPicker` takes a `color` for an option, in place of `swatchClassName`, for a colour that is only known while the app runs. Home and End go to the ends, a finger can press between two swatches, and `--rfr-swatch-picker-ring-width` and `--rfr-swatch-picker-ring-gap` set the ring.
  - **Changed:** The up arrow opens a `Select` at its last option while none is chosen. A key that is held down opens or chooses once, in a `Select`, a `Combobox` and a `MultiCombobox`.
  - In right-to-left text the list of a `Select` and a `Combobox` starts at the right edge of its trigger, and the arrow of a `NativeSelect` stands at the left.
  - A `Combobox` ignores spaces around what is typed. With Shift, Control or Command the arrows, Home and End stay with the text of a `Combobox` and a `MultiCombobox`.
  - The React and Astro packages export all of the style classes of `Radio`, `Checklist`, `RatingScale`, `SwatchPicker`, `Select`, `NativeSelect` and `MultiCombobox`.
  - ResizableLayout: `panes` takes a size, a smallest and a largest size in px beside percentages (`'280px'`), and a pane that collapses: `collapsible` closes it when its divider is dragged below half of its smallest size or with the Enter key on the divider, and `collapsedSize` leaves a strip of it. `collapsed`, `defaultCollapsed` and `onCollapsedChange` tell which panes are closed; `persistKey` remembers it
  - ResizableLayout: a divider has a name for a screen reader, `dividerLabel`, 'Resize' unless the page says otherwise; an `aria-label` on a divider goes before it
  - ResizableLayout: new custom properties for the line under the pointer, the room between two panes, the part that can be grabbed and the width of the focus ring. That part is at least 24px wide under a finger
  - **Changed:** ResizableLayout: the panes fill the layout when their sizes do not add up to 100 or one of them is left out, as they did in Flutter; there was an empty place
  - Astro ResizableLayout: `rfr-sizes-change` and `rfr-collapsed-change` events, and a button with `data-rfr-pane-toggle` that closes and opens a pane
  - `MediaFrame` takes `aspectRatio` and `labelAlignment`. `ratio` and `labelPosition` still work and are deprecated. `--rfr-media-frame-label-inset`, `-label-padding-x` and `-label-padding-y` are new.
  - **Changed:** A `DeviceFrame` is an iPhone without a `device`. `--rfr-device-frame-radius` and `-border-width` hold for every device unless one has its own, and the thin line around the body, `--rfr-device-frame-edge`, stays when the shadow is taken away.
  - The status of a `BrowserChromeMock` has its tint over the colour of the page, so that it reads the same on any bar.
  - **Changed:** A `BrandNetworkCell` with an `href` is a link as a whole, and no longer in its text alone: it is tinted under the pointer (`--rfr-brand-network-cell-bg-hover`), the focus ring goes around it, and a screen reader says the domain with the link.
  - **Changed:** A `StickyNote` placed with `x` and `y` is at most 15rem wide. `--rfr-sticky-note-max-width: none` lets it grow. Its lines are 1.5 apart, as in Flutter.
  - The values of a `StatGrid` take `--heading-weight`, `--heading-line-height` and `--heading-letter-spacing`, and `--rfr-stat-grid-item-gap` sets the room between a value, its label and its description.
  - **Changed:** The message of a `PinnedBar` has the accent colours under the pointer, `--rfr-pinned-bar-bg-hover` and the new `--rfr-pinned-bar-fg-hover`. The position stands beside the buttons, and where those are under the message, the pin and the toggle stay beside it.
  - `FileUpload` takes `disabled` and `labels`, for its words in another language. `formatAccept`, which names the types of `accept`, is exported.
  - **Changed:** The drop zone of a `FileUpload` reads "Drop files here or click to upload", which was already its name for a screen reader. A failed file without an `error` says "Upload failed".
  - **Themes**: the preset has the five that only Flutter had, `minimal`, `fintech`, `wellness`, `creative` and `productivity`, with the same values. Every theme has the same colours, sizes and shadows in Flutter, and a test on both sides holds them to one list.
  - **Changed:** The shade behind a dialog, a sheet and a drawer is in the theme's own dark colour, and 65% strong in the dark, where it was 50%. `--overlay` and `--overlay-opacity` set it for all of them.
  - **Changed:** A theme made by `generateThemeCSS` has its own shadows for menus, dialogs and the `xl` step. They came from the default theme. A theme of your own can name them: `dropdownShadow`, `dialogShadow` and `shadows.xl`, and `dark` for other shadows in the dark.
  - `validateThemeContrast` accepts a `primary` that is too light for words on the page where the theme has a `--primary-text` for them.
  - `ThemeProvider` takes `onModeChange`, which is called with each new choice, to keep it with an account for example.
  - `ThemeToggle` takes `labels`, its words in another language. In right-to-left text the arrow keys and its menu follow the text.
  - **Changed:** The left and right arrow keys do nothing in the menu of a `ThemeToggle`, as in every other menu.
  - `Command` has a part for the keys of an item, `CommandShortcut`, in React and Astro, and the packages export all of its style classes.
  - **Changed:** A `CommandInput` without a `placeholder` has one, "Type a command or search...".
  - **Changed:** Escape in a `Command` without `onOpenChange` is left to what is around it, such as a dialog. In Astro a listener takes it with `preventDefault()` on `rfr-command-close`.
  - In a `Command` an arrow or Enter with a modifier key, or while an input method composes, belongs to the text. A search that finds nothing is read out.
  - ResizableLayout: the Enter key does not open and close a pane over and over while it is held
  - `FileTree`: Enter and Space on a folder do what a press does, so they also open or close it (they only selected it). An empty folder (`children: []`) has a chevron and opens, so that its content can be fetched then. From right to left the left arrow key opens a folder and the right one closes it. Tab enters at the selected row. A row is 44px high under a finger. A node takes an `icon` of its own, in React and Astro.
  - `FileTree` without `nodes` no longer renders forever in a browser.
  - `CommandDialog` takes `error` and `errorLabel` for a search that failed, and `platform="apple"`; `"mac"` still works.
  - **Changed:** in a `CommandDialog`, Enter does nothing while `loading`, as the results are still those of the text before. Its filters follow right-to-left text, its shortcut also closes it from a filter, and the number of results is read out when a filter is chosen.
  - `@refraction-ui/react-command-dialog` exports `commandDialogContentClass`.
  - `ShortcutsDialog` takes `platform="apple"` and `"other"`; `"mac"` and `"windows"` still work. `@refraction-ui/react-keycap` exports `resolveKeycapPlatform`.
  - `FloatingPanel` leaves an arrow key with Alt, Ctrl, ⌘ or Shift on its handle to the browser: Alt and Left goes back.
  - `CallControls` takes the name of the toolbar from `labels.toolbar` without a dock too.
  - `LiveCursors` keeps the colour of each person when others come and go; `assignCursorColors` hands them out. Names stay readable in right-to-left text.
  - `LiveCaptions` is called "Live captions" by a screen reader, and `--rfr-live-captions-max-width` sets how wide it grows.
  - `LiveTranscript` is called "Live transcript" by a screen reader. An `aria-label` of yours replaces it.
  - `PreCallLobby` says "Choose a camera" where nothing is chosen, and no longer shows the first device as if it were. A `level` that is not a number lights no bars.
  - `IncomingCallCard` takes `avatarUrl` and `detail`; `avatarSrc` and `context` still work and are deprecated. `countdownLabel` also gets the time as `m:ss`, and an hour or more is written `h:mm:ss`.
  - **Changed:** `AudioRoom`, `VideoTile` and `VoicePill` have the initials of an `Avatar`, the first letters of the first and the last word: "Mary Anne Smith" is MS on a tile, where it was MA.
  - `AudioRoom` is called "Audio room" by a screen reader until you name it.
  - **Changed:** The mute button of a `VoicePill` keeps the name "Mute voice" and says that it is pressed; the name changed as well before. Its `start` and `end` positions follow the direction of the text, and somebody whose name has no Latin letters is no longer shown as AI. `--rfr-voice-pill-max-width` is new.
  - The arrow keys of a `SlideViewer` and an `ImageViewer`, and the arrows of the second, follow right-to-left text. Escape in a `SlideViewer` reaches a dialog around it.
  - **Changed:** The corners of a `VideoTile` follow right-to-left text, its badges have icons of 16px, and a ghost `Button` or `IconButton` in its `menu` gets a fill, an edge and a shadow, so that it can be seen on any picture. `--rfr-video-tile-menu-*` sets them.
  - **Changed:** A `VideoGrid` that is less high than its tiles scrolls. `tileLabels` sets the words of its tiles.
  - **Changed:** The scroll buttons of a `VideoStage` go on by whole tiles and work in right-to-left text, and a rail below the large video takes at most a third of the height.
  - **Changed:** `VideoPlayer` has a solid bar with play, sound, a slider and the time, where it had a shaded strip. Its buttons are 32px, and the controls stay for 3 seconds. The left and right arrow keys go back and on by 5 seconds.
  - `VideoPlayer` takes `size` and `labels`, and shows that it loads, that a video cannot be played, and a button to play it again. `autoPlay` is the new name of `autoplay`, which still works and is deprecated.
  - TaskList: when a row that has the focus leaves the list, as a completed task does, the focus goes to what takes its place, so the arrow keys go on from there.
  - TaskRow: tasks completed shortly after each other are all completed. `onCompletedChanged` was called as it had been when the box was ticked, so a list kept in a plain value lost the first one.
  - TaskRow: Space and Enter do their work once while the key is held down.
  - TaskGroup: in a page that reads from right to left the chevron of a folded group points to the left.
  - `Wizard` takes `loading` and `loadingLabel`: its last button shows a spinner while the answers are sent, and the wizard stays on its step. With `openFinishedSteps` a press on a finished step goes back to it. `optionalLabel` and `progressLabel` are its other words, and `--rfr-wizard-indicator-bg-complete-hover` and `--rfr-wizard-ring` are new.
  - **Changed:** The buttons of a `Wizard` are those of `Button`. A horizontal one has 12px between a circle and its label and 8px beside the label, where it had 8px and 4px, "(Optional)" stands 2px lower, and where the steps do not fit the current one is in view. A `step` past the last one shows every step as finished, with the last button.
  - `StepTrigger` in a `StepTitle` makes a whole step one to press, with a focus ring around its circle. Leave it out, or pass `disabled`, for a step that nobody can go to. `StepTitle` takes `as`: a heading from `h1` to `h6`, or `div` for none.
  - `ProgressBar` takes a `label` and `type="circular"`, a circle in the three sizes. `--rfr-progress-display-circle-*`, `--rfr-progress-display-label-*` and `--rfr-progress-display-duration` are new.
  - `StatsGrid` and `BadgeDisplay` take `columns` and icons that are elements, and `BadgeDisplay` a `lockedLabel`. The `badges` of a `StatsGrid`, which it never drew, are deprecated.
  - `AnimatedText` takes one `text` in place of `words`: it fades or slides in once, by its `type` and `duration`. In React both it and `TypewriterText` call `onFinished`. `--rfr-animated-text-curve` and `--rfr-animated-text-slide-distance` are new.
  - `AvatarGroup` takes a `shape`, an `icon` and a `statusLabel` for each person, and an `overflowLabel`.
  - **Changed:** A screen reader hears "Do Not Disturb" for a person in an `AvatarGroup`, where it heard "dnd", as in an `Avatar`. An `svg` without a width in an `AvatarFallback` is half as large as its avatar.
  - `MarkupText` takes `onLinkClick`. `--rfr-markup-text-code-padding-y`, `--rfr-markup-text-mention-padding-x`, `--rfr-markup-text-mention-padding-y` and `--rfr-markup-text-ring-width` are new.
  - **Changed:** The focus ring of a link in a `MarkupText` stands 1px off, where it was 2px, and its underline is 2px under the pointer.
  - **Changed:** The arc of a `Spinner` has straight ends. `--rfr-spinner-stroke-width` and `--rfr-spinner-track` set its ring.
  - A circular `Skeleton` with one side given is as high as it is wide.
  - The title and the body of a step in `NumberedSteps` can be elements. `--rfr-timeline-marker-gap` also holds for a horizontal `Timeline`.
  - The Astro `Mascot` blinks, and takes `animateBobbing`, `animateBlinking` and `animateSprout`. `--rfr-mascot-duration-sway` sets the pace of the sprout. `--rfr-mascot-back-leg-bg` is the new name of `--rfr-mascot-skin-d-bg`, which still works.
  - `CookieConsent` (React and Astro) takes `labels` for the words that were fixed: its buttons, the heading and text of its settings, "Always on" and the name a screen reader gives it. `COOKIE_CONSENT_DEFAULT_LABELS` holds the English ones.
  - CookieConsent: `--rfr-cookie-consent-gap` also sets the room between a category and its switch, and the cookie grows with `--rfr-cookie-consent-icon-size`.
  - CookieConsent (Astro): without a `version` it reads and keeps the choice as React does.
  - `InstallPrompt` (React) takes `onInstall` and `onDismiss`. Its buttons go below the message where they leave it too little room, as with large text on a phone.
  - Payment: `PaymentSummary` lists what is paid for with its sums (React and Astro), in the shop's currency and language or with `formatAmount` and `labels`. `createPaymentSummary` works the lines out without a framework.
  - Payment: `PaymentMethods` (React and Astro) shows the ways to pay as radio cards, which the arrow keys, Home and End move between, and which a form sends under `name`. Everything about both is a `--rfr-payment-*` property.
  - PricingCard: a featured card follows `--rfr-pricing-card-bg` while it has no fill of its own, and a card without features keeps no room for them.
  - **Changed:** in a narrow list, such as on a phone, the due date, the status and the owner of a TaskRow go below its title instead of taking its room, and the counts of a TaskGroup below the title of the group.
  - TaskList: an arrow key with Alt, Ctrl or Command held down is left to the browser.
  - `Composer` takes `onRetry`, which puts a Retry button beside its error.
  - Enter no longer sends or saves a message of `Chat` while a word is being composed, as in Japanese.
  - `LanguageSelector` and `VersionSelector` (React and Astro) take `size` (`sm`, `default` or `lg`), `disabled`, `aria-invalid` and `aria-describedby`, and in React `defaultValue`, for a field that keeps the choice itself. `md` is still a size of `selectorVariants` and `versionSelectorVariants`; its new name is `default`.
  - LanguageSelector and VersionSelector: the up arrow on a closed one opens the list at its last option when none is chosen.
  - VersionSelector: a new `value` replaces the choice made in the field, as in `LanguageSelector`; it was read only once. In a page that reads from right to left its chevron is at the end of the field. `latestLabel` writes its badge in your own words.
  - `LocationSelector` (React and Astro) takes your own `countries` and `languages`, `labels` for the words over its fields, and `disabled`. `--rfr-location-selector-gap` sets the room between the two.
  - **Changed:** the fields of a `LocationSelector` stand side by side where each has 192px, and one above the other in a narrower place. It went by the width of the window, so in a narrow column the two were side by side and cut off their names.
  - LanguageSelector and VersionSelector: Enter or Space held down opens the list and no longer chooses in it at once.
  - `EmptyState`: `--rfr-empty-state-glyph-size` sets the size of the icon in the chip. An `svg` without a `width` or a size class is 24px now; it filled the chip or fell out of it.
  - **Changed:** the title of an `EmptyState` has the line height and the letter spacing of the theme's headings, as the title of a card has: its lines stand a little closer.
  - `EmptyState` (React) keeps no room for `icon`, `description` or `actions` that are `false` or empty, as in `actions={canWrite && <Button />}`.
  - `ChatBubble` (React) is new: one message with its text, pictures, videos, sounds and files, the writer's name, the time and how far it has come. One to three emoji alone, and a sticker, stand large without a bubble. `ChatAttachmentView` shows one attachment on its own, and everything is a `--rfr-chat-bubble-*` property.
  - `CodeBlock` takes `code`, `language`, `header` and `showCopyButton`: it draws the header, the button that copies and the colours of the syntax itself. In Astro `header` is a slot too. `--rfr-code-block-header-font-weight`, `--rfr-code-block-copied-fg` and `--rfr-code-block-copy-*` are new.
  - **Changed:** Code runs from left to right on every page, in a `CodeBlock`, a `CodeEditor`, a `DiffViewer`, a `Terminal` and a `MarkdownRenderer`.
  - **Security:** `MarkdownRenderer` let a prepared link put an event handler of its own into the page. It no longer does, and text such as ` onClick=` in a piece of code stays.
  - **Changed:** `MarkdownRenderer` shows pictures. They are loaded once they come into view and without telling their server which page asked, but from any address the text names: `images={false}` shows a link in place of each, for text from people you do not know.
  - **Changed:** In a `MarkdownRenderer` lines in a row are one paragraph, as Markdown has it; `lineBreaks` keeps each on its own. Tables, lists in one another, tasks, struck text, bare addresses and headings underlined with `---` are shown as such, and code is coloured.
  - **Changed:** In a `MarkdownRenderer` the text of a table is as large as the text around it, with 8px around each cell and a line under the last row, and small headings stand closer to their text. `linkResolver` changes or leaves out an address.
  - `Terminal` is called "Terminal output" without an `aria-label`.
  - `CodeEditor` takes `defaultValue`, `size` and `aria-label`.
  - **Changed:** A `CodeEditor` without `value` can be typed in, and one that is read only does not answer the pointer.
  - `DiffViewer` takes files that bring their own `original` and `modified`, and can do without `files`: then it has no list and no bar. The key V changes between two columns and one, and `onViewModeChange` is called, which it never was. The list and the bars are mirrored on right-to-left pages.
  - **Changed:** In React a `closable` tab of `EditorTabs` without `onClose` has no close button, as it did nothing. The arrows, the edges and the close button follow right-to-left text, and `--rfr-editor-tabs-icon-size` is new.
  - **Changed:** A screen reader hears the segment of an `EditorStatusBar` that changed, and no longer all of them or the place of the cursor. `quiet` keeps a segment of your own silent.
  - `ContentProtection` takes `isLocked` with an `overlay` (a slot in Astro), `blurSigma`, `absorbPointersWhenLocked`, `watermarkOpacity` and `watermarkAngle`. `--rfr-content-protection-scrim-bg` is new.
  - `LogViewer`, for React and Astro, shows log entries: a filter, a level, a time and the details of each, and a button that copies them.
  - **Changed:** The numbers of an `InstructionList` begin under its title, so its text stands 4px further left, and there is more room for them from ten steps on.
  - `RichEditor` is there for React: a text with bold, italic and other formats, links, headings, quotes and lists, with `value`, `defaultValue`, `onValueChange`, `readOnly`, `maxLength`, `showToolbar`, `showCount` and `name`. Its value is HTML that is put into the page as it is, so clean what other people wrote.
  - **Changed:** The toolbar of the Astro `RichEditor` has a button for a link, with a field for its address, and one for a numbered list. Two of its buttons are called "Quote" and "Bullet List", and Control or Command with Alt no longer formats. `content` still works and is deprecated: use `defaultValue`.
  - The classes of `CodeBlock`, `Terminal`, `TestResults`, `DiffViewer`, `EditorTabs`, `EditorStatusBar`, `ContentProtection` and `RichEditor` are exported, for parts of your own that look the same.
  - `MessageList` (React) is new: the messages your app holds, without threads, actions or a field, as `RefractionConversation` draws them in Flutter. The reader's stand at the end of the line, the answers at its start with their picture, name, time and files, and what the system says in the middle; `isLoading` shows the dots. `--rfr-conversation-gap`, `--rfr-conversation-bubble-max-width`, `--rfr-conversation-notice-*` and `--rfr-conversation-typing-dot-size` are new, and its bubbles read `--rfr-chat-bubble-*`.
  - `Line` takes `area`, a light wash between the line and zero in the colour of the line, as strong as `--rfr-charts-area-opacity`. `Line` and `Circles` take `xDomain`, the values at the two ends of the plot, for data that covers only a part of the axis.
  - `Bars` takes `barSpacing`, the room between two bars in pixels, and `PieChart` a `holeRadius`, which makes it a ring.
  - `Bars`, `Circles` and `ScatterPlot` can give each mark its own colour: `fill` also takes a function of the entry and its place, and in Astro a list with one for each. The type of `fill` is wider for it, which code that reads it from `BarsProps`, `CirclesProps` or `ScatterPlotProps` may have to allow for.
  - **Changed:** `Chart` and the charts that are ready to use leave an arrow key with Alt, Ctrl or Command held down to the browser, and a touch elsewhere on the page closes the value that is shown.
  - `LineChart` leaves a gap for a value that is `null`, draws a value with none beside it as a point, and says `noValueLabel` for one that is missing. `LineChartSeries.data` can hold `null` for it, which code that reads it may have to allow for. In the core, `dot` of a `LineChartPath` still works and is deprecated: use `dots`.
  - **Changed:** `LineChart` draws no value that has no label, leaves out only the labels that would meet, and lets the wash of negative values fade towards zero.
  - `LineChart`: a finger that moves sideways goes along the values, and Escape or a touch elsewhere closes them. An arrow key with Alt, Ctrl or Command held down is left to the browser. `--rfr-line-chart-marker-border-width` is the ring around a point.
  - `InfiniteCanvas`, `GraphView` and `FlowEditor` take `labels` for the names of the zoom buttons, which also show as tooltips; those of a `GraphView` name its states and its legend too.
  - **Changed:** the zoom buttons of `InfiniteCanvas`, `GraphView` and `FlowEditor` have a 44px target for a finger. On a right-to-left page they and the legend of a `GraphView` are mirrored.
  - **Changed:** the nodes of a React `FlowEditor` without `onNodeClick` and `onNodeMove` are plain boxes, where they were buttons that did nothing. In Astro `interactive={false}` makes them so.
  - `FlowEditor` takes `size` (`sm`, `md` or `lg`), and `--rfr-flow-editor-node-border-width` sets the line around a node. The name of a node takes up to two lines, where it was cut off after one.
  - `HierarchyCanvas`: `orientation` can be left out, and a right-to-left page mirrors the tree. A screen reader hears the level of each card, in the words of `levelLabel`.
  - `--rfr-waveform-height` sets the height of a `Waveform` without a `height`.
  - `ThemeProvider` goes on following the system in React's strict mode, where it stopped after the first mount.
  - `--rfr-composer-stop-bg` and `--rfr-composer-stop-fg` set the button that stops an answer apart from the send button. `--rfr-composer-panel-bg` fills the panel below the text, and `--rfr-composer-chip-border` outlines an attachment.
  - The width of the focus ring is a property of `FileCard`, `FileTree`, `FileUpload`, `FlowEditor`, `GraphView`, `InfiniteCanvas` and `MiniMap`, such as `--rfr-file-card-ring-width`.
  - `refraction show toast` finds the Flutter toast, and so does every other command that names a widget opened by a static `show`.

- f56e9df: Theme colours that can be read, and tokens for coloured text

  - **Changed:** In every theme, `--success`, `--positive`, `--info` and `--done` are darker in light mode. The words on `--pending`, and in dark mode on `--success`, `--info` and `--positive`, are near-black instead of white. `--placeholder` has more contrast.
  - Add `--primary-text`, `--destructive-text`, `--success-text`, `--warning-text`, `--info-text` and `--pending-text`: each colour as words or an icon on a surface, as `text-success-text` in the Tailwind preset. A theme without them uses the fill colour, as before.
  - **Changed:** `colors.category` of the Tailwind preset has flat keys: `category['1-wash']` instead of `category[1].wash`, and `category['1']` instead of `category[1].DEFAULT`. The class names are the same, and Tailwind CSS 4 now builds them.
  - **Changed:** `--chart-2` to `--chart-5` in every theme. In light mode all are 3:1 on a card, where some were 1.5:1, and any two of the five can be told apart by people who see less red or green. The hues are the same, a little darker or lighter, and `mono` has its grays in another order. `--chart-1` is still the primary colour.
  - Themes set `color-scheme`, so scrollbars and the browser's own controls follow light and dark. A part of a page can have the other mode with `.light`, `.dark` or `data-theme`.
  - The classes of the components need Tailwind CSS 4 and the browsers it asks for.
  - **Changed:** `--secondary-foreground` stands out from `--muted-foreground` in every theme, light and dark. Secondary buttons and badges had the grey of muted text and looked disabled.
  - The faint red behind an error, a failed file and a deleted line can be seen in dark mode: it is made from `--destructive-text`, as the others were.

## 0.28.0

### Minor Changes

- ef68ca9: The telemetry logger traces a piece of the app's work with one call, counts repeats without losing any, and no longer drops call spans in a burst:

  - `telemetry.work(name, run)` runs `run` and sends one trace of it, as an OTLP internal span beside the call spans: its start and end, status error when it threw or called `fail()`, the base context's `screen` and, in `logged`, the worst it logged. `run` gets `{ traceId, log, fail }`, and lines written with that `log` carry the trace's id in `work_trace_id`. What `run` returns or throws always comes back unchanged. A cancellation the policy ignores sends nothing. Without `spans`, or under a name `checkName` refuses, the work only runs and `traceId` is undefined.
  - `telemetry.reportWork(work)` sends finished work timed elsewhere in the same way, with no screen.
  - `TelemetrySink` gains an optional `work` method, and the mock sink records it. `LogRecord.key` now holds a line's details.
  - A log line repeats another only when its details are the same too, less the ids of the trace it is about. When a minute with copies ends, or the page is hidden or closed, the last copy goes with `repeated` saying how many **more** there were, so the lines sent plus every `repeated` are exactly what happened. Before, a count was said only with the next copy, and lost when none came. This holds for exceptions and events too.
  - One log name sends at most 10 different lines a minute at each level (`MAX_LINES_PER_NAME`). Those past it are counted together, and the last of them goes when the minute ends.
  - A lost line is counted in `diagnostics_dropped` with every copy it stood for.
  - As soon as 50 call spans wait they are sent, not only on the 5 second timer, so a screen that makes many calls at once does not overrun the queue. At most 4 such early requests are in flight (`MAX_EARLY_REQUESTS`), and none is made while a failed request waits for its retry or sending is paused.

## 0.27.0

### Minor Changes

- c295f0d: The `refraction` command works in Flutter apps. A Dart project is found by its `pubspec.yaml`, and
  every command reads the catalogue of the `refraction_ui` version that project resolved: `list`,
  `search`, `show` and `tokens` print Dart imports, constructor parameters and
  `context.refractionColors.<name>`; `doctor` checks the package, the theme and the imports; `check`
  applies its five rules to Dart files; `describe`, `info`, `update`, `init` and `create` follow.
  `refraction_ui` brings the command itself, as `dart run refraction_ui:refraction`.

  `refraction update` no longer offers the latest release to a project that is on a pre-release
  ahead of it.

## 0.26.0

### Minor Changes

- 1b3b281: Add the `refraction` command. It looks up components, props and tokens for the installed version (`list`, `search`, `show`, `tokens`), checks a project (`doctor`, `check`, `describe`, `info`, `update`), draws components and photographs a running app (`preview`, `screen`, `layout`), and sets projects up (`create`, `init`, `skills`). `@refraction-ui/astro` also ships the default theme as `@refraction-ui/astro/styles.css`.

## 0.25.0

### Minor Changes

- c81072b: The telemetry logger can send an app's calls as OTLP spans and its timings as measurements, to the same browser receiver, with no tracing library in the app:

  - `createTelemetry` takes `spans: { serviceName }`. With it, `telemetry.reportCall(call)` sends one finished attempt of a call (`traceId`, `spanId`, `name`, `startTime`, `endTime` in milliseconds since the epoch, `failed`, `attributes`) as an OTLP client span in OTLP's JSON encoding under the body's `traces` key: status error when `failed`, times as nanosecond text, and a resource naming the service, the release as `service.version` and the environment as `deployment.environment`. Without it, `reportCall` and `measure` do nothing and keep nothing.
  - `telemetry.measure(type, durationMs)` sends `{ type, values: { duration_ms }, timestamp, context }` under the body's `measurements` key, with the base context's `screen` and `client`.
  - `telemetry.spansOn()` says whether reported calls are sent: `spans` is set and the collector sink is running.
  - A call's attributes pass the policy (refused keys dropped, values scrubbed and cut short), then the base context's `screen` is added. A call with ids or times a receiver would refuse is not sent, and `warn` says why.
  - Spans have a queue of their own, 100 long, so they never take a report's place: past it the oldest is dropped and counted in `diagnostics_dropped` with `kind: 'spans'`. A request carries up to 20 reports, 50 spans and 20 measurements; retries and pauses are shared with reports; a closing page sends reports first and fills what is left of the keepalive budget with spans. Reports' own format, queue sizes and timers are unchanged.
  - `TelemetrySink` gains optional `call` and `measurement` methods, and the mock sink records both. `@refraction-ui/react` re-exports the new types and constants.

## 0.24.1

### Patch Changes

- 1f67979: The telemetry scrubber closes three gaps a review found. A `Cookie:` or `Set-Cookie:` line is redacted to its end, so every cookie on it goes, not only the first. A secret written after a bare `:` is redacted to the end of its line (`password: correct horse battery staple`), not only its first word. `pw`, `pass`, `pin` and `passphrase` are recognised; `pw`, `pass` and `pin` only after `=`, so `pass: true` and `pin: 2` stay readable.

## 0.24.0

### Minor Changes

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

## 0.23.0

### Minor Changes

- ea602b0: The Astro toasts catch up with the React ones: a title, an action, live-region announcements and a keyboard focus ring.

  - `Toast.astro` takes `title` (a heading above the message), `actionLabel` (an action button such as Undo) and `dismissLabel` (the dismiss button's accessible name). Choosing the action closes the toast, then dispatches a bubbling `rfr-toast-action` event from it. The `title` prop is now this heading; it is no longer passed through as the HTML `title` attribute.
  - `window.__rfr_toast({ message, title, variant, duration, action: { label, onClick } })` shows the same toast from a script; the callback runs once, after the toast starts to close. A bare `window.__rfr_toast('Saved')` works as before.
  - `Toaster.astro` is a labelled landmark region (`aria-label`, default "Notifications") with a polite and an assertive live region that exist before any toast. Each toast in it is announced once, errors assertively and the rest politely, and loses its own `role="alert"` so it is not announced twice. A toast outside a toaster keeps `role="alert"`. `dismissLabel` on the toaster names the dismiss button of scripted toasts.
  - The countdown pauses while a toast is hovered or holds focus. Escape closes the focused toast, and focus returns to where it was before it entered the toaster. The action and dismiss buttons get the keyboard-only focus ring, the dismiss glyph is hidden from assistive technology, and toasts close without the exit animation for users who prefer reduced motion.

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

- ea602b0: Show live media and call state on video tiles. `VideoGrid` gains `renderMedia` (a participant's `<video>`, transport-agnostic) and `renderTile` (custom or extended tiles, with the region and default tile props), and its participant type is generic so your own fields reach both. Grid rows now pack to the top instead of stretching into each other when the parent is shorter than the grid, and the speaker-view spotlight tile fills its area instead of overflowing it.

  `VideoTile` gains `handRaised`, `screenShare` (a "Presenting" qualifier on the name, a screen icon and letterboxed media), a `menu` slot for tile options, `fill` and localisable `labels`. The speaking and pinned highlights move from an outer ring, which a clipping parent cut off, to an inset edge drawn above the media with the success and primary tokens, plus a sound-wave icon and a pin badge so neither cue is colour-only. Media children now fill the tile, a long name truncates inside the chip, and the avatar circle and its initials shrink with the tile so they never run under the name chip. The Astro `VideoTile` matches and is exported by name.

### Patch Changes

- ea602b0: `FloatingReactions` now ships its own motion. The overlay renders the keyframes it animates with, so reactions rise and fade without any global CSS; before, they stayed still unless the app defined a `float-up` keyframe itself (that rule is no longer used and can be removed). Each reaction animates for exactly `REACTION_LIFETIME_MS`, the time `useFloatingReactions` removes it after. Under `prefers-reduced-motion: reduce` a reaction no longer moves: it stays where it appeared and fades out. In React 19 the stylesheet is hoisted into the document head once, however many overlays render. `ReactionBurst` stays a still preview of one reaction in its lane and never floats away.
- ea602b0: Show a keyboard focus ring on every ThreadView, Calendar and AppShell control without relying on a global `:focus-visible` rule in the host app. ThreadView reaction pills and the Reply action, Calendar days and month buttons, and the AppShell sidebar toggle now carry the shared `focus-visible` ring, and ThreadView reveals its hover-only actions while one of them has focus. The Astro calendar's client re-render now uses the core day styles, so its days keep the ring after a month change.
- ea602b0: Size small text in rem instead of pixels so it follows the reader's browser text-size setting. Badge (`sm`), SocialAuthButton's "Last used" badge, SectionHead, PageHeader and AudienceFeatureCard kickers, the Table eyebrow header, AudioRoom badges, the CallControls label, BrowserChromeMock, FunnelChart, LineChart, DiffViewer and the Composer trigger menu heading now use rem values equal to their former pixel sizes at the default 16px root, so nothing moves for readers who keep the default. DiffViewer's file tabs and status bar heights are in rem too, so they grow with their text instead of clipping it.
- ea602b0: Toasts can carry a title and an action such as Undo: `toast(message, { title, action: { label, onClick } })`. Choosing the action closes the toast, then runs the callback once. `toast(message)` and `toast(message, { variant, duration })` work as before.

  The React `Toaster` is now a labelled landmark region (`aria-label`, default "Notifications") with a polite and an assertive live region that exist before any toast, so each new toast is announced once: errors assertively, other variants politely. Toasts inside a `Toaster` are no longer `role="alert"` themselves, so no toast is announced twice; a standalone `Toast` still is. Select rendered toasts with `[data-rfr-toast]`.

  The auto-dismiss countdown now really pauses while a toast is hovered or holds focus, and resumes with the time it had left (the manager gains `pause(id)` and `resume(id)`). Escape closes the focused toast, and focus returns to where it was before it entered the toasts. The action and dismiss buttons get a keyboard-only focus ring, the dismiss button's name can be set with `dismissLabel`, and toast transitions are off for users who prefer reduced motion (in Astro too).

- ea602b0: Toasts no longer let the page show through or spill off small screens.

  - The tinted variants (success, error, warning) paint their tint over an opaque background, so content behind a toast no longer shows through.
  - The toaster keeps a 16px gutter on both sides. On a phone it spans the screen minus the gutters instead of overflowing the left edge; on wider screens it stays at the bottom right, capped at `max-w-sm`.
  - A long unbroken message, such as a URL, wraps instead of pushing the dismiss button out of the toast.
  - The React `Toaster` and `Toast` carry the `data-rfr-toaster` and `data-rfr-toast` hooks the Astro ones already had.
  - The Astro programmatic toast uses the shared variant classes instead of its own copy, and an unknown variant falls back to `default`.

## 0.22.1

### Patch Changes

- 3f2927e: Activate focus containment and restoration for React modal dialogs. Skip hidden, disabled and negative-tabindex controls in the shared focus utility, focus empty panels, and keep nested Escape handling and consumer cancellation scoped to their dialog.

## 0.22.0

### Minor Changes

- e9eb007: Paint complete supported Unicode in the existing interactive Astro composer mirror while preserving its real textarea, shared core, image-paste handoff, native IME composition, clipboard and undo.

  Artwork is opt-in for private drafts and messages. Configure `twemojiBaseUrl`
  with a same-origin SVG directory such as `/emoji`. Explicit artwork without a
  custom URL requests emoji-codepoint assets from jsDelivr and exposes the user IP
  to that CDN. Configure CSP `img-src` for the chosen origin. Twemoji graphics are
  CC-BY 4.0: retain attribution and the graphics license when self-hosting:
  https://github.com/jdecked/twemoji/blob/main/LICENSE-GRAPHICS

- e9eb007: Restore menu trigger focus after Escape/selection and focus enabled items for keyboard navigation in React dropdowns. Export shared button classes for native Astro trigger composition without nested buttons. Add leading and trailing action slots to the read-only Astro composer shell. Document native named icon actions and the existing React stacked-editor composition; interactive editing still requires a hydrated adapter.
- e9eb007: Add opt-in PNG/JPEG clipboard handoff with original files, atomic size validation, mixed-text selection preservation and visible errors. React preserves generic file staging with an additive raw File callback; Astro gains an opt-in interactive composer backed by the same headless core. Paste never sends or uploads.
- e9eb007: Add leading and trailing action slots to the interactive composer, retaining the same editable field and host-owned recording and upload boundaries.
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

## 0.21.0

### Minor Changes

- e390dca: Restore menu trigger focus after Escape/selection and focus enabled items for keyboard navigation in React dropdowns. Export shared button classes for native Astro trigger composition without nested buttons. Add leading and trailing action slots to the read-only Astro composer shell. Document native named icon actions and the existing React stacked-editor composition; interactive editing still requires a hydrated adapter.
- e390dca: Add opt-in PNG/JPEG clipboard handoff with original files, atomic size validation, mixed-text selection preservation and visible errors. React preserves generic file staging with an additive raw File callback; Astro gains an opt-in interactive composer backed by the same headless core. Paste never sends or uploads.
- e390dca: Add leading and trailing action slots to the interactive composer, retaining the same editable field and host-owned recording and upload boundaries.

## 0.20.1

### Patch Changes

- f5506f4: Wrap PageHeader actions below the text in narrow containers instead of squeezing the title into broken words.
- f5506f4: Keep VideoTile conditional branches compatible with the Astro 7 compiler by removing HTML comments inside JavaScript expressions.

## 0.20.0

### Minor Changes

- e6f567a: `Avatar` gains `shape` (`circle` default, `square`). The root no longer has an unnamed `role="img"` (which hid the inner image's alt and fallback text); it becomes `role="img"` only when given an `aria-label`.
- 397f6ba: `DataTable` renders real content: columns take `cell` (`(row, index) => ReactNode`), a ReactNode `header`, `align` (`start | center | end`), `numeric` (tabular figures, end-aligned), `className` and `headerClassName`; `accessor` is now optional for display-only columns. New table props `getRowKey`, `getRowProps`, `onRowClick` (rows become focusable and activate with click/Enter/Space), `caption`, `wrapperClassName`, and table attributes pass through. Sortable headers are now buttons, so sorting works from the keyboard. New core helpers `resolveColumnAlign`, `resolveRowKey`, `getColumnValue`; new type `DataTableColumn`.
- 0a74513: Add `NativeSelect`: a styled native `<select>` (`size` `sm | default | lg`, `containerClassName`, every native attribute, ref to the select) for forms and filter bars that want platform pickers and native `change` semantics.
- 076b89f: `StatGrid` reflows: columns are responsive classes (1 on phones, up to the requested count) instead of a fixed inline `grid-template-columns`, and `columns="auto"` fits as many ~12rem items as the width allows. New `variant` (`plain` callouts | `card` KPI cards), `layout` (`value-first` | `label-first`), and per-item `id`, `description`, `tone` (`default | positive | negative | caution`) and `props` (item attributes).
- 5bdf4fb: Add composable `Table` primitives — `Table`, `TableHeader`, `TableBody`, `TableRow`, `TableHead`, `TableCell`, `TableCaption` — mapping one-to-one to the HTML table elements so cells can hold components. `Table` takes `density` (`compact | default`), `headTone` (`default | eyebrow`), `fixed` and `containerClassName` (horizontal scroll container); `TableHead`/`TableCell` take `align` (`start | center | end`), `TableCell` takes `numeric`, and `TableHead` defaults `scope="col"`.

### Patch Changes

- 19fb58d: `LineChart` fixes: y-axis ticks are now round numbers on a "nice" 1-2-5 scale (e.g. 0, 2000, 4000, 6000) instead of fractions of `max × headroom` (e.g. 5999.9999), so tick formatters print clean labels; `niceScale` is exported. In React the chart measures its container (ResizeObserver, SSR falls back to `width`) and draws at that width, so axis text and `height` stay at their authored size in narrow panels instead of being scaled down; x labels thin automatically to fit.

## 0.19.0

### Minor Changes

- b1a5348: Add four app-surface components:

  - `PageHeader` — heading cluster for an application page: `kicker`, `title`, `description`, trailing `actions`, `as` (`h1`–`h3`). App-sized, never centred (use `SectionHead` for marketing sections).
  - `ActionList` + `ActionListItem` — a vertical list whose rows are each one keyboard-reachable action (a full-width native button with `title`, `description`, `meta`, `trailing`, `density`, `disabled`).
  - `LineChart` — responsive multi-series line chart on one shared y-scale with gridlines, category labels, hover/keyboard crosshair + tooltip, legend and optional area fill; series colours default to the `--chart-N` tokens.
  - `FunnelChart` — stepped conversion funnel with each step's share of the top step, continue-rate and drop-off, all copy and number formatting overridable.

- c243df1: `Card` gains a `padding` prop in React (`'none' | 'default' | 'compact'`, already in the core and Astro) and `variant` in Astro; `CardTitle` gains `as` (`h1`–`h6`, default `h3`) in both. New types `CardPadding`, `CardTitleLevel`, `CardTitleProps`.

### Patch Changes

- 2e9d116: `Callout` no longer defaults to an unnamed `role="region"` landmark (an axe violation). Non-destructive callouts get no role unless named with `aria-label`/`aria-labelledby` (then `region`); `destructive` stays `alert`; an explicit `role` always wins.
- 9a70dc4: Size variants now actually apply. `cn` does not merge Tailwind conflicts, so size-owned utilities in a cva `base` (e.g. `h-9 text-sm`) beat the variant (`h-8 text-xs`) by stylesheet order. Moved them into the variants for `Input`, `Textarea`, `Button`, `Badge` and `ProgressBar`. `Button` also gains `icon-sm` and `icon-xs` sizes.

## 0.18.1

### Patch Changes

- c7d825f: Add `pending` (orange) and `neutral` (gray) status tokens end-to-end (vars in all themes + light/dark, preset utilities), and route status-indicator pending/neutral, presence-indicator offline, and avatar-group offline through them (offline now shares the neutral token). Completes the status token set — no status colors remain hardcoded.

## 0.18.0

### Minor Changes

- c71439d: feat(astro): real Pagination, FileTree, Slider, SkipToContent and Steps components

  Replaces the placeholder astro adapters with real SSR implementations on the
  shared headless cores, mirroring the React adapters' markup and ARIA:

  - **Pagination** — `role="navigation"` landmark with windowed page ranges,
    ellipses, `aria-current="page"` and prev/next edge semantics from
    `@refraction-ui/pagination`. Activation is delivered as a bubbling
    `rfr-page-change` CustomEvent; consumers re-render (or navigate) with the
    requested page.
  - **FileTree** — nested `role="tree"` / `treeitem` / `group` markup with
    level/expansion/selection ARIA from `@refraction-ui/file-tree`. Expansion and
    selection are static SSR props (`expandedIds` / `selectedId`); activation is
    delivered as `rfr-file-tree-select` / `rfr-file-tree-toggle` CustomEvents.
  - **Slider** — new `Slider.astro` (the package previously shipped no
    component): a native `<input type="range">` with core-normalized value and
    slider ARIA; value changes are delivered as `rfr-value-change` CustomEvents.
  - **SkipToContent** — visually-hidden-until-focused skip link from
    `@refraction-ui/skip-to-content`.
  - **Steps** — real `Steps` / `Step` wrappers consuming `@refraction-ui/steps`
    variants and data-slot hooks, alongside the existing step partials.

  Prop-parity fixes: `Calendar` accepts a `today` ISO string (injected reference
  date for `isToday` / `aria-current` and the initial month, keeping SSR and
  client hydration in agreement), and `DatePicker` renders the formatted-date
  text next to the native input when `format` is set, matching the React
  adapter.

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

## 0.17.4

### Patch Changes

- cdd92bc: Badge and Callout `success`/`warning` variants now use the theme token utilities (`bg-success`, `text-success-foreground`, `bg-success/10`, …) instead of hardcoded `green-500`/`yellow-500` palette classes, so they follow the active theme's `--success`/`--warning` variables. Rendered hues shift slightly from the old fixed palette values.

## 0.17.3

### Patch Changes

- b81af1d: Fix name collisions in the meta package's public entry.

  `astro-logger` and `astro-analytics` both re-exported `createConsoleSink`,
  `createMockSink` and the `ConsoleSinkOptions` type from their respective
  headless cores. Under plain `export *` in the meta entry that is a TS2308
  for consumers, and at runtime the ambiguous star exports were dropped from
  the ESM namespace entirely — so none of the three names was actually
  reachable from `@refraction-ui/astro`. Following the react-meta pattern,
  the pre-existing logger names stay canonical and the analytics variants are
  now surfaced under aliases: `createAnalyticsConsoleSink`,
  `createAnalyticsMockSink` and `AnalyticsConsoleSinkOptions`.

  The shipped `dist/index.ts` is now generated from the hand-maintained
  `src/index.ts` (single source of truth — selective re-exports and their
  why-comments can no longer drift between source and artifact), and the meta
  entry is typechecked in CI via the new `tsconfig.json`.

  Also fixes two adapter re-exports that were broken at source level
  (`export *` pointing at a `.astro` file, which has no wildcard surface):
  `@refraction-ui/astro-file-tree` now exports `FileTree` and
  `@refraction-ui/astro-icon-system` exports `IconSystem` — the same named
  exports the meta build previously synthesized for them.

  Story fixtures for the Astro DataTable, DiffViewer, SlideViewer and
  VersionSelector stories were corrected to match their headless core
  contracts (`ColumnDef`, `DiffFile`, `SlideData`, `VersionOption`). Stories
  are not part of the published artifact; the meta export fix is what ships.

## 0.17.2

### Patch Changes

- 5992000: - **Core determinism**: headless cores no longer hard-depend on ambient time/randomness — each now accepts an optional, injectable clock/rng at its config seam (defaults stay ambient, so existing usage is unchanged):
  - **Conversation**: `now?: () => Date` for conversation/message timestamps.
  - **Calendar** / **DatePicker**: `today?: Date` reference date — fixes SSR/CSR hydration mismatch when server and client render on different days (also drives time-default fallbacks in DatePicker).
  - **Toast**: `now?: () => number` for timer pause/resume math and manager `createdAt` stamps.
  - **Analytics**: `now?: () => Date` (default event `timestamp`, HTTP-sink `sentAt`) and `random?: () => number` (sample-rate decisions); per-call `timestamp` override still wins.
  - **Logger**: `now?: () => number` (record timestamps, span timing) and `random?: () => number` (sampling).
  - **Footer**: `year?: number` for the default copyright text — fixes year-boundary SSR/CSR mismatch.
  - **Calendar**: ARIA prop returns are now typed `Record<string, string | number | boolean>` (spread-safe), with `aria-current` omitted rather than `undefined` on non-today cells.

## 0.17.1

### Patch Changes

- 0a1d8a9: Wire previously missing component packages into the framework metas so they actually reach consumers:

  - Both metas: wire in `location-selector` (devDependency + re-export) for the first time — `LocationSelector` is now available from `@refraction-ui/react` and `@refraction-ui/astro`.
  - `@refraction-ui/react`: re-export `react-ai` (`AIProvider`/`useAI`/`TTSProvider`/`useTTS`) and `react-charts` (`Chart`/`Bars`/`Line`/`Circles`/`XAxis`/`YAxis`/`Gradient`/`Histogram`/`ScatterPlot`/`PieChart`/`ChartContext`), removing the stale "stubs with no exports yet" comment.
  - `@refraction-ui/react`: re-export `react-command-input` — its `CommandInput`/`CommandInputProps` clash with `react-command`'s compound palette input (which keeps the stable public name), so the standalone trigger-detection input is exposed as `StandaloneCommandInput`/`StandaloneCommandInputProps`.
  - `@refraction-ui/react`: re-export `react-diff-viewer` (`DiffViewer` and its headless API); its `sidebarVariants`/`sidebarItemVariants` clash with `react-sidebar`, so they are exposed as `diffViewerSidebarVariants`/`diffViewerSidebarItemVariants` following the established alias pattern.

  Also includes two patch fixes affecting `@refraction-ui/react`:

  - fix command-input trigger detection after whitespace (broken `\s` regex in the core)
  - fix ThemeToggle conditional hook calls when variant changes

## 0.17.0

### Minor Changes

- f5a21d7: Composer: full emoji experience, WhatsApp-style expression panel, and motion polish.

  - **Full emoji set** — the composer's `:` trigger and the emoji picker now share one generated Unicode 16.0 dataset (~1,900 emoji) sourced from `@refraction-ui/emoji-picker`; `rich-editor`'s shortcode map is built from the same source (no more divergent hand-lists).
  - **Uniform rendering** — default `emojiRenderer` is Twemoji (uniform across platforms; CC-BY 4.0, attribution in NOTICE/README), lazy per-glyph and swappable to native or a self-hosted base URL with one prop.
  - **Stickers** — sticker types + a starter set (with one animated example) + a `stickerRenderer` seam (svg/image/lottie); hidden when no sticker sets are supplied.
  - **Inline expression panel** — `accessoryPanel` docks host content directly below the field (never a portal/overlay that covers the message you're typing), with an animated toggle.
  - **Surface variant** — `surface="outlined" | "filled"`; filled uses a muted fill + hairline and keeps a tasteful focus ring.
  - **Motion** — attachment chips animate in/out, the `@`/`:` menus and send⇄stop swap animate, all reduced-motion and SSR safe.

## 0.16.1

### Patch Changes

- 7cf3572: Composer: use the theme `ring` token for the focus indicator (single focus ring on the pill surface) instead of a foreground-tint border, so keyboard focus is clearly visible and consistent with other Refraction inputs.

## 0.16.0

### Minor Changes

- c443a6c: Add Composer — a headless-core chat composer (`RefractionComposer`) with auto-grow and viewport cap, IME-safe Enter-to-send with Shift+Enter newline, `@`/`/`/`:`/`#`/custom trigger suggestion menus with atomic mention/emoji/tag tokens and structured output, grapheme-safe max-length clamping, typed attachments with paste/drag-drop capture, draft persistence, edit-in-place, busy/stop state for AI surfaces, density-aware theming, RTL, and full combobox/listbox ARIA. Also generalizes trigger detection into a single `detectTriggerInText` in `rich-editor` (consumed by mentions, slash commands, and the conversation composer).

## 0.15.2

### Patch Changes

- c7c6ba4: Fix React DatePicker calendar day updating bug. Changed DatePicker API to accept currentMonth prop to support controlled updates from the React adapter.

## 0.15.1

### Patch Changes

- c3158d7: feat: add Mascot component (Tobi the Tortoise) supporting interactive bobbing, sprout swaying, and blinking states across React and Astro adapters.

## 0.15.0

### Minor Changes

- 69f42ee: Add 3 components from the loopwyse Interview Loops design: `KanbanBoard`
  (stage-column board with cards, counts, and overflow), `SortableList`
  (drag-to-reorder list with a grip handle and keyboard reordering), and
  `SlotPicker` (Calendly-style day + time-slot booking picker). Each ships as a
  headless core plus React and Astro adapters, with a docs-site page and
  Storybook story. Available from the `@refraction-ui/react` and
  `@refraction-ui/astro` metas.

## 0.14.0

### Minor Changes

- 3fb0f32: Add 9 marketing / landing components: `SectionHead`, `StatGrid`,
  `NumberedSteps`, `PricingCard`, `BrandNetworkCell`, `MarqueeStrip`,
  `BrowserChromeMock`, `MasteryBar` (a standalone labelled linear progress bar),
  and `AudienceFeatureCard`. Each ships as a headless core plus React and Astro
  adapters, with a docs-site page and Storybook story. Available from the
  `@refraction-ui/react` and `@refraction-ui/astro` metas.

## 0.13.0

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

## 0.12.0

### Minor Changes

- 117fad0: Add auth-surface components (#330–#334), each as a headless core + React and Astro adapters wired into the metas:

  - **SegmentedControl / SegmentedControlItem** — compact, radio-semantics single-choice value picker (roving focus, arrow keys, `sm|md`, controlled/uncontrolled).
  - **PasswordInput** — `Input` wrapper with a show/hide toggle; plus a new `validationState` (`valid|invalid`) affordance and `leadingIcon` slot on **Input** itself.
  - **SocialAuthButton / SocialAuthRow** — OAuth provider buttons with bundled brand icons, `loading`, and a "Last used" badge.
  - **Separator** — horizontal/vertical rule with an optional centered label (the `──── or ────` divider).
  - **EmptyState / ConfirmationCard** — centered icon-chip + title + body + actions stack with `tone` tints and an optional bordered surface.

## 0.11.1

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

## 0.11.0

### Minor Changes

- 60ddb5a: Visual redesign of the Chat composer and the CookieConsent banner. The Chat composer is now a unified rounded input card (textarea + bottom bar with attach / formatting toolbar / send), with the inline error + retry banner restored (new optional `error`/`onRetry` props on `Composer`). The CookieConsent banner gets a cookie-icon header, a clearer button hierarchy (Customize / Reject all / Accept all), and switch-style category toggles in the settings view; the Astro `CookieConsent` mirrors the new look.

## 0.10.0

### Minor Changes

- 24c5a7b: Conversation — refine the reply-threading strategy. Replies to _any_ message in a thread (the root or a mid-thread reply) now group under the originating root (one level deep) while remembering the specific message replied to via `replyToId` (used for the quote). The "💬 N replies" count now shows on the originating message in **both** inline and panel modes, and a new `replyTo(messageId)` action + `replyTarget` state lets a reply target a specific mid-thread message while still grouping under the root.

## 0.9.0

### Minor Changes

- 73e3632: Add Conversation / Chat.

  A headless multi-conversation chat store (`createConversation`) with reply-threads, two threading modes (`inline` — replies quote their parent in the timeline and open a thread panel; `panel` — Slack-style, only roots in the timeline), reactions, edit/delete, retry/stop, and streaming through a backend-agnostic `ChatTransport` (SSE / WebSocket / fetch — the consumer's choice; nothing about the backend leaks into the UI).

  - **React** (`@refraction-ui/react`): `useConversation()` hook + a batteries-included `Chat` component — conversation sidebar, mode toggle, thread side panel, rich content (markdown / code / gifs / attachments), reactions, edit/delete, and a streaming typing indicator.
  - **Astro** (`@refraction-ui/astro`): a server-rendered `Chat` that renders both modes from the headless store and surfaces interactivity as semantic `rfr:*` CustomEvents the host app wires to its backend.

- 0cf2f56: Add CookieConsent — a headless, GDPR-style cookie-consent store (categories, accept all / reject all / save preferences, versioned persistence via a swappable storage adapter) with a React banner (`useCookieConsent` + `CookieConsent`, localStorage by default) and a server-rendered Astro `CookieConsent` banner that persists via localStorage and emits `rfr:cookie-consent`.

## 0.8.1

### Patch Changes

- 3be83e5: Remove Angular support entirely and make `@refraction-ui/shared` private.

  - Deleted all `packages/angular-*` packages, including the `@refraction-ui/angular` meta (`angular-meta`), `angular-logger`, and `angular-analytics`. `@refraction-ui/angular` is no longer published.
  - Removed Angular wiring from `update-meta-packages.cjs`, the now-dead `update-angular-meta.cjs` script, the root `@angular/*` pnpm overrides, and the root `zone.js` devDependency/override.
  - Removed all Angular pages, framework tabs, code samples, and references from the docs site, README, instrumentation policy, and the Flutter package README/comments.
  - `@refraction-ui/shared` is now `private: true` (no `publishConfig`). It is embedded into the published `@refraction-ui/react` and `@refraction-ui/astro` metas and is never published standalone. Both metas remain fully self-contained — verified by the meta self-containment tests and a pack-test (0 `@refraction-ui/*` import/require/export references in the packed runtime/declaration/shipped-source output).

  The published npm packages are now exactly: `@refraction-ui/react`, `@refraction-ui/astro`, and `@refraction-ui/tailwind-config`. The patch bump on the metas reflects the changed embedded `@refraction-ui/shared` source.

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

## 0.5.1

### Patch Changes

- 01c7f71: Fix VoicePill and Waveform docs behavior, add inline VoicePill placement and Waveform amplitude control, smooth generated waveform animation, and patch audited dependency versions.

## 0.5.0

### Minor Changes

- Add VoicePill and Waveform primitives to the Astro and Angular framework packages.

## 0.4.7

### Patch Changes

- 6319dc8: Trigger full publish cycle to synchronize npm latest tag

## 0.4.6

### Patch Changes

- fix: trigger fresh release for select component fixes

  - Fixed select keyboard navigation and hover styles that were missed in the previous force-pushed release.

## 0.4.5

### Patch Changes

- fix: direct version bump to bypass canary tag and publish to latest

## 0.4.4

### Patch Changes

- 5f12c8a: fix(astro): bundle transitive workspace dependencies in astro-meta to resolve missing core logic

  - Updated custom build script for astro-meta to dynamically traverse and bundle all internal `@refraction-ui/*` dependencies (e.g. `app-shell`, `ai`, `auth`, `charts`) that are required by the Astro components.
  - Ensures the single-package distribution is completely standalone and does not throw 404s when attempting to resolve internal core packages.

## 0.4.3

### Patch Changes

- d6c99d0: fix: force version bump to resolve npm registry canary conflict

## 0.4.2

### Patch Changes

- dff56a1: fix: implement source copier build strategy for astro meta-package

  - Added a custom build script that consolidates all private `astro-*` workspace components into a single `dist` directory.
  - Updated internal imports to relative paths.
  - Configured the meta-package to export the unified `dist` folder.
  - Ensures consumers can use the library as a single package while retaining Astro's native component optimizations.

## 0.4.1

### Patch Changes

- a1bbf02: fix: move all internal workspace package references to devDependencies to prevent EUNSUPPORTEDPROTOCOL during npm install of meta-packages

## 0.4.0

### Minor Changes

- 29a896e: feat(command-input): add robust headless rich text command input primitive (like Slack/ChatGPT) for complex mentions and slashed commands
- 29a896e: feat: add robust HTTP wrapper client with auth interceptors and type safety
  feat: add location-selector component featuring independent, autocomplete-enabled Country and Language selection dropdowns (powered by core i18n logic)

### Patch Changes

- @refraction-ui/astro-command-input@0.1.1
- @refraction-ui/astro-payment@0.1.3

## 0.3.1

### Patch Changes

- dabcbd6: chore: force release to update latest npm tags
  - @refraction-ui/astro-callout@0.1.2
  - @refraction-ui/astro-card-grid@0.1.2
  - @refraction-ui/astro-carousel@0.1.2
  - @refraction-ui/astro-code-block@0.1.2
  - @refraction-ui/astro-link-card@0.1.2
  - @refraction-ui/astro-pagination@0.1.2
  - @refraction-ui/astro-payment@0.1.2
  - @refraction-ui/astro-skip-to-content@0.1.2
  - @refraction-ui/astro-slider@0.1.2
  - @refraction-ui/astro-steps@0.1.2
  - @refraction-ui/astro-table-of-contents@0.1.2

## 0.3.0

### Minor Changes

- f7c05bb: feat: Massive multi-framework expansion! Added Table of Contents, Carousel, Slider, and Pagination components across React, Astro, Angular, and Vue. Updated all documentation pages to natively display code tabs for every supported framework. Implemented Design Tokens Zod Schema and EngineAdapter interface with a proof-of-concept Radix Dialog wrapper.
- 871b0cc: feat: add payment component wrapper for Stripe integration
- b6293a6: feat: add remaining requested components (Callout, Steps, FileTree, Icon System, SkipToContent, CodeBlock, LinkCard, CardGrid) across all supported frameworks

### Patch Changes

- 89882b5: feat: add accordion component
- ec93176: chore: verify automated canary publish from GitHub Actions
- 33d3a5e: fix: resolve horizontal scrollbar/overflow issues on mobile viewports for DataTable, Tabs, and Breadcrumbs components
- c083c7d: docs: update readme to reflect supported and planned frameworks and trigger a final release test
- 4bd4185: chore: final verification of per-package OIDC publishing logic
  - @refraction-ui/astro-table-of-contents@0.1.1
  - @refraction-ui/astro-carousel@0.1.1
  - @refraction-ui/astro-slider@0.1.1
  - @refraction-ui/astro-pagination@0.1.1
  - @refraction-ui/astro-payment@0.1.1
  - @refraction-ui/astro-callout@0.1.1
  - @refraction-ui/astro-steps@0.1.1
  - @refraction-ui/astro-skip-to-content@0.1.1
  - @refraction-ui/astro-code-block@0.1.1
  - @refraction-ui/astro-link-card@0.1.1
  - @refraction-ui/astro-card-grid@0.1.1

## 0.2.0

### Minor Changes

- 370a1c7: feat: add Astro component wrappers for all UI components

  Added Astro versions of all 60 refraction-ui components, wrapping the
  headless core packages with native .astro component files.
