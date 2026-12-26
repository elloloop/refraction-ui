## Unreleased

The look of most widgets changes a little, and each can now be styled. How to keep an old
look is in
[Upgrading](https://github.com/elloloop/refraction-ui/blob/main/docs/upgrading.md#flutter-from-refraction_ui-052).

Changes that can be seen or can break a build:

- Change `RefractionButton`: it is as wide as its label, not as the space around it. Put
  it in a `SizedBox(width: double.infinity)` or a stretching column for the full width.
- Change `RefractionSelect`: without a `size` it is 36 high, like an input, and was about
  50; `lg` is 44 and was 40. It opens its own list in place of Material's.
- Change the palettes: `primaryForeground` is near-black in the light fintech, wellness
  and productivity themes, where white could not be read. `destructive`, `mutedForeground`
  and `ring` have more contrast in many of them.
- Change `muted` in the dark minimal and fintech themes, which had the colour of a card, and
  `borderSubtle` in every theme: both can be seen on a card in dark mode.
- Change the initials of a `RefractionAvatar`: they are the first letters of the first and the
  last word, so "Jane Doe" is "JD" and no longer "JA", and one word gives one letter.
- Change `secondaryForeground` in the base themes to stand out from `mutedForeground`.
  Secondary buttons and badges looked disabled.
- Change menus, selects, comboboxes and command lists to one look, with rows 32 high and,
  on a phone, 44. A menu row without `onSelected` is disabled.
- Change `RefractionDialog`: it is 280 to 512 wide with a title of 20, and has no
  `AlertDialog` inside. A sheet from the side is at most 384 wide.
- Change toasts to stack in the bottom end corner. They lay on top of each other before.
- Change the label of a `RefractionField` to the type scale's `label`, 13 instead of 14.
- Change `RefractionCheckbox` and `RefractionSwitch` without `onChanged`, and the links of
  a `RefractionFooter` without `onNavigate`, to look disabled and take no focus.
- Change `RefractionCallControls` to wrap in a narrow window. `Expanded` and `Spacer`
  cannot be among its children any more.
- Change the default colour of `RefractionWaveform` to `primary` and the fill of
  `RefractionCodeBlock` to `surfaceSubtle`.
- Change the text roles so that letters stand in the middle of their line. Text moves by
  about a pixel, which golden pictures show.
- Change `RefractionLineChart` and `RefractionBarChart`: the default colour is `chart1`, not
  `primary`. There are no vertical gridlines, a bar is at most 40 wide, and a negative bar
  hangs below the zero line where it was left out. `RefractionLineChart.lineWidth` can be
  null, which means 2.
- Change `chart1` to `chart5` of the built-in palettes: any two can be told apart, by people
  who see less red or green too, and all are 3:1 on a card. The palettes the web has too,
  such as `luxe`, have the same ones as there, so `mono` has grays. With a `primary` of your
  own they still follow it, and are made to show on the card.
- Change `RefractionFunnelChart`: its steps are numbered in place of the chevrons, which
  looked like buttons and did nothing. `RefractionFunnelChartStyle.iconColor` is now the
  colour of the number.
- Change `RefractionNavbar`: in a narrow window its links are in a menu that a button at the
  end of the bar opens. They were left out before. `hideMenu` leaves the button out, and
  `menuLabel` names it.
- Change `RefractionSidebar`, `RefractionNavbar` and `RefractionBottomNav` to mark an item
  on every path below its `href` too, so that "/orders/42" marks "/orders". "/" is still
  marked on "/" only.
- Change the font for code: a theme without `fontMono` gets the platform's monospace font,
  not its `fontFamily`, so `resolvedTypography.fontMono` can be null there.
- Add `soft` and `tertiary` to `RefractionButtonVariant`. A `switch` over it needs both.
- Add `success` and `warning` to `RefractionBadgeVariant`. A `switch` over it needs both.
- Add `horizontal` to `RefractionFieldLayout`: the words at the start and the control at the
  end, as on a settings page, with the control below where the words find no room. A
  `switch` over it needs it.
- Change `RefractionButton` while `isLoading`: it keeps its width, its name and the focus,
  and ignores presses. The spinner took the place of the label before, so the button became
  narrower and a screen reader had nothing to say.
- Change `RefractionSelect` without `onChanged`: it is filled, as a field that can only be
  read, and not faded like a disabled one.
- Change the order of a sorted `RefractionDataTable`: 9 comes before 10, upper and lower case
  and accents make no difference, and rows without a value come last in both directions.
- Change `RefractionEventCalendar` to show events before `dayStartHour` and after
  `dayEndHour`. The day grows by whole hours to hold them; they were left out before.
- Change some sizes to be nullable, so that a style or the theme can set them, such as
  `RefractionAvatar.size`, `RefractionStatGrid.gap` and `RefractionWaveform.height`. Code
  that reads them needs a `!` or a default; the full list is in Upgrading.

New:

- Add a style for each widget, such as `RefractionButtonStyle` and `RefractionCardStyle`.
  Give it to one widget as `style`, or to all of a kind with `componentStyles` in
  `RefractionThemeData`. What it leaves out comes from the theme.
- Add `motionDuration`, `motionCurve`, `borderWidth`, `focusRingWidth` and
  `disabledOpacity` to `RefractionThemeData`.
- Add `primaryText`, `destructiveText`, `successText`, `warningText`, `infoText` and
  `pendingText` to `RefractionColors`, each colour as words or an icon on a surface, and
  `successForeground`, `warningForeground` and `infoForeground` for words on a fill.
- Add `error`, `required`, `optional` and `optionalLabel` to `RefractionField`. An error
  takes the place of the hint, marks the control and is said by a screen reader as it comes.
- Add `RefractionFormField` and `RefractionTextFormField`: a field for a `RefractionForm`
  that validates, saves and resets. The first is for a choice, such as a
  `RefractionSelect` or a `RefractionCheckbox`, the second for text.
- Add `keyboardType`, `textInputAction`, `textCapitalization`, `autofillHints`,
  `inputFormatters` and `readOnly` to `RefractionInput`, `RefractionTextarea` and
  `RefractionPasswordField`, and `autocorrect` to `RefractionInput`. A password field offers
  the saved password by itself.
- Add `invalid` to `RefractionTextarea`, `RefractionSelect`, `RefractionCheckbox` and
  `RefractionDatePicker`, and `focusNode` to the select and the date picker.
- Add `indeterminate` to `RefractionCheckbox`, for "Select all" while only some are.
- Add `loadingLabel` to `RefractionButton`, such as "Saving…" beside the spinner.
- Add `onInvalidChanged` to `RefractionTimePicker`, which tells the app of an entry that
  cannot be read or is out of range. The time from before stays in `value` meanwhile.
- Add `controller` to `RefractionOtpInput`, to read, fill in or clear the code from outside.
- Add `controller`, `focusNode` and a button that empties it to `RefractionSearchBar`, and
  `recentSearches`, which open below it while it is empty.
- Add `enabled` and `invalid` to `RefractionOtpInput`, `onFilesChange` and `onRetryFile`
  to `RefractionFileUpload`, `showIcon` to `RefractionAlert` and `RefractionCallout`, and
  `semanticLabel` to `RefractionMascot`, `RefractionMiniMap` and `RefractionRadialGauge`.
- Add `destructive` to `RefractionDropdownItem`, for a row such as Delete.
- Add `variant`, `actionLabel` and `onAction` to `RefractionToast.show`: a success, a
  warning or an error, and one action such as Undo. A toast now waits while a person
  points at it.
- Add `RefractionSnackbar.close`, which closes the snackbar on screen from code.
- Add `RefractionPopoverController`, which opens and closes a `RefractionPopover` from code.

- Add `RefractionSpinner`, a ring that turns while something loads. A screen reader says its
  label, and it stands still under reduced motion.
- Add `action` to `RefractionCallout`, a button at its end, and `captionAlign` to
  `RefractionTableStyle`.
- Add `count` and `countLabel` to `NavTab` and `RefractionAdaptiveTabItem`, for a number on
  the item that a screen reader says with its name.
- Add `headerBesideSidebar` and `leftSidebarCollapsed` to `RefractionAppShell`: a sidebar
  that reaches the top, and one with room for icons only. A `RefractionSidebar` in it leaves
  out its names by itself, and shows them again in the drawer of a phone.
- Add `maxWidth` to `RefractionNavbarStyle`, which keeps the content of a wide bar in the
  middle.
- Add `label` to `RefractionChartDataPoint`, the name under a bar of a `RefractionBarChart`.
  Where there are many bars, as many names are drawn as fit. A screen reader gets every name
  with its value, and `RefractionChartsStyle.axisStyle` sets the text.
- Add an arrowhead to the lines of `RefractionFlowEditor` and `RefractionGraphView`, in
  their own colour, so that their direction can be seen.
- Add `defaultOpen` to `RefractionAccordionItem`, and `headingLevel` to
  `RefractionSectionHead`.
- Add `cell`, `numeric` and `align` to `DataTableColumn`: a widget in a cell, and figures of
  one width that line up at the end. `sortValue` gives a number or a date to sort by, and
  `compare` an order of your own.
- Add `onRowTap` to `RefractionDataTable`, for a press, Enter or Space on a row, and
  `loading`, which keeps the header and shows bars where there are no rows yet.
- Add `selected` to `RefractionTableRow` and `selectedBackground` to `RefractionTableStyle`.
  A screen reader says that the row is selected.
- Add `loading` to `RefractionEventCalendar`, and `onSelectEventAt`, which also gives the
  place of the event on the screen, to put a popover beside it.
- Add `weekStartsOn` and `today` to `RefractionCalendar` and `RefractionDatePicker`, and
  `formatDate` to `RefractionDatePicker`, which writes the chosen date.
- Add `RefractionMessageRow`, a message with its writer, time, quote, state and footer, on
  the side of the reader or of others. `continuation` puts the messages of one person
  together. Each `RefractionMessageAction` is in a toolbar for a mouse and the keyboard, and
  in a menu for a finger that is held.
- Add `icon`, `presence` and `presenceLabel` to `RefractionAvatar`: an icon in place of the
  initials, and a dot that says whether somebody is there.
- Add `controller` to `RefractionConversation`, so that a `RefractionJumpToLatestController`
  can keep it at its newest message.
- Add `onCardMove` to `RefractionKanbanBoard`, so that people can move cards: by dragging,
  with the menu of the button on each card, and with Shift and the arrow keys. The app keeps
  the cards, `KanbanMove.applyTo` changes a list by a move, `canMoveCard` refuses one, and a
  screen reader hears where a card went. Without `onCardMove` a board is as before.
- Add `limit` to `KanbanColumnDef`: the count is shown against it and warns when there are
  more. Add `onAddCard` and `columnFooter` to `RefractionKanbanBoard`, a button or a form
  below the cards. The title of a column is a heading, of the level `headingLevel`.

Keyboard, screen readers and layout:

- Add one focus outline for the keyboard to every control.
- Change tabs, segmented controls and radio groups to one Tab stop each, with the arrow
  keys, Home and End inside. Page Up and Page Down change the month of a calendar, and the
  arrow keys walk across its edges.
- Fix the touch area of `RefractionCheckbox`, `RefractionSwitch` and the options of a
  `RefractionRadioGroup`: a finger has 44 by 44, and nothing is drawn any larger.
- Fix `RefractionTimePicker`, which said nothing of an entry that cannot be read when its
  list was closed and something else was pressed.
- Fix the time in a `RefractionDatePicker`: a part that is left empty or too large shows
  the number that was taken.
- Fix a `RefractionButton` whose words a screen reader could join with the text around it.
- Fix `RefractionPopover`, which a screen reader could not open. Its trigger is now a button
  that is said to be expanded or collapsed.
- Fix `RefractionSnackbar`, which drew the page again and again for as long as it was open.
  In a widget test `pumpAndSettle` now leaves it on screen.
- Fix a `RefractionListItemGroup` of choices that threw when a row got the focus other than
  by Tab or an arrow key.
- Fix list items, file cards, message rows, `RefractionSkipToContent` and other rows that
  Enter did not press in a browser.
- Fix an inline `RefractionField` that took all the height it was offered: it is as high as
  its words and its control.
- Fix Tab stops that a screen reader said nothing at: the message field's frame and round
  buttons in `RefractionComposer`, the grid of a `RefractionEventCalendar`, a
  `RefractionInfiniteCanvas`, and every code block, log, terminal, table and list that can
  be scrolled with the arrow keys. `RefractionCodeBlock`, `RefractionLogger`,
  `RefractionDataTable` and `RefractionHierarchyCanvas` take a `semanticLabel` for it.
- Fix `RefractionSortableList`, which called `onReorder` for a row that was put back where
  it was.
- Fix `RefractionCardFooter`, whose `Wrap` or long text ran out of the card.
- Fix `RefractionSeriesLineChart`, which wrote 0.4 as 0. Its values keep two decimals, and
  a value below 1 three digits; `formatValue` still writes them your way.
- Fix a `RefractionNavbar` whose logo and actions ran out of it with large text. It now
  grows with the text.
- Fix `RefractionSidebar`, which could not go in a `RefractionSheet` or another place that
  scrolls.
- Fix `RefractionSnackbar`, which covered a `RefractionBottomNav` or
  `RefractionAdaptiveTabNav` at the bottom of the window. It stands above them.
- Fix `RefractionJumpToLatest` with `stickToEnd`, which lost the end of a message that grew
  while it was being written. A reader who scrolled up is left alone, and a list that is
  pulled past its end still counts as being there.
- Fix long labels, large text and narrow windows that overflowed in many widgets.

## 0.52.0

The stable release of 0.51.0-dev.1, 0.52.0-dev.1 and 0.52.0-dev.2 below, with these
changes as well.

- Accept every `super_clipboard` above 0.9.1 and below 0.11.0. That is 0.10.0-dev.2 today,
  a prerelease, and 0.10.0 itself once it is out.
- Add `RefractionField`, a control with a label and a hint that a screen reader says as
  the control's own; a press on the label focuses the control, or presses a checkbox.
- Add `RefractionMarkupText`: bold words, code and widgets in a line of text or, for a
  chat message, links and mentions. Only http, https and mailto addresses are links.
- Add `RefractionInstructionList`, numbered steps on a quiet surface, and
  `RefractionStepCard`, one step of a guided setup whose status a screen reader says as
  it changes.
- Add `RefractionColorChip`, a label with a colour of its own, and
  `RefractionCategoryColors`, the eight colours of the web themes. The same key has the
  same colour on every platform.
- Add `RefractionThreadSummary`, the line under a message that opens its thread.
- Add `RefractionJumpToLatest`, a button over a list that goes back to its newest item,
  and `RefractionJumpToLatestController`, which counts the items that came in meanwhile.
- Add `RefractionPinnedBar`, the pinned messages of a conversation, one at a time.
- Add `RefractionReactionTray`, a few reactions to choose from with the rest behind a
  button.
- Add `RefractionGifPicker`, a search for GIFs that the app loads from any source. Under
  reduced motion it shows pictures that do not move.
- Add `RefractionAdaptiveTabNav`, the main sections of an app: pills in the bar of a wide
  window, a tab bar at the bottom of a narrow one.
- Add `RefractionCollapsibleRail`, a page with a rail that can be made small and that
  slides over the page in a narrow window.
- Add `RefractionIncomingCallCard`, a ringing call with accept, decline and a countdown.
- Add `RefractionVoiceNote`, a recorded message with a waveform to seek on. The app plays
  the sound.
- Add `RefractionLinkPreview`, a web page's site, title, description and picture.
- Add `RefractionFileCard`, a file with its size, its upload and its actions.
- Add `RefractionFunnelChart`, a funnel of steps with the share and the drop between them.
- Add `RefractionSeriesLineChart`, several series over labelled categories.
- Add `RefractionTable`, a table whose cells hold any widget.
- Add `RefractionHierarchyCanvas`, a tree of cards laid out for you.
- Add `RefractionVirtualList`, a list that builds what is near the view and can open at
  and follow its end.
- Add `RefractionEventCalendar`, events by day, week or month.
- Add `RefractionSplitButton`, a main action with a menu beside it.
- Add `RefractionContextMenu`, with plain, checkbox and radio items.
- Add `RefractionMultiCombobox`, for picking several options.
- Add `RefractionTimePicker`, for typing or picking a time of day.
- Add `size` to `RefractionSelect`, for a compact one in a filter bar.
- Add `RefractionShortcutsDialog`, a searchable list of keyboard shortcuts.
- Add `RefractionCommandDialog`, a search palette with filters and recent items.
- Add `RefractionFloatingPanel`, a small window that rests in a corner.
- Add `RefractionImageViewer`, for looking at images with zoom and pan.
- Add `color` to `RefractionSkeleton`, for one on a card in a dark theme whose muted
  colour is the card's.
- Fix the accent of `minimalDark` and `fintechDark`, which was the colour of a menu, so
  that no row under the pointer or the keyboard showed.
- Fix `RefractionSelect` and the device lists of `RefractionPreCallLobby`, which did not
  use the font of the theme.
- Fix `RefractionCheckbox` and `RefractionSwitch`, which the keyboard could not reach.
- Fix `RefractionTooltip`, whose words were made larger twice when the text of the device
  is large.
- Fix `chart2` to `chart5` being one gray in a palette whose primary is black, white or
  gray, such as the default one.

## 0.52.0-dev.2

- Add `RefractionLiveDot`: a small dot that breathes while something is live. Under
  reduced motion its halo holds still as a soft ring.
- Add `RefractionStatusBadge`: a badge with a leading dot or icon for a status in a
  word, such as "Allowed"; `pulsing` draws a breathing dot while it is worked out.
- Add `RefractionLevelBars`, which draws the audio levels it is given, and
  `RefractionLiveLevelBars`, which keeps a scrolling history of one live level.
- Add `RefractionPageHeader`, the heading of an application page: its actions move
  under the text where the page is narrow.
- Add `RefractionPaneHeader`, the bar across the top of one pane. Every pane header
  has the same height, so the lines under neighbouring panes meet.
- Add `RefractionActionList`, a list whose rows are each one button.
- Add `RefractionMediaFrame`, a box that keeps its shape before the media loads.
- Add `RefractionHighlightText`, which marks the parts of a text that match a search.
  By default "creme" finds "Crème".
- Add `RefractionKeycap` and `RefractionKeyLegend`, a key as it is on a keyboard: a
  legend prints ⌥ on an Apple keyboard and Alt on any other.
- Add `RefractionIconButton`, a button that is only an icon: its `label` is what a
  screen reader says and the tooltip, and a finger has at least 44 pixels to hit.
- Add `RefractionNavItem`, a destination of a sidebar or, `collapsed`, of a rail, with
  a count that a screen reader hears in its name: "Chats, 2 unread".
- Add `RefractionListItem` and `RefractionListItemGroup`, rows to open or to choose
  from. In a group of choices, the arrow keys, Home and End move between the rows.
- Fix a disabled ghost, outline or link `RefractionButton` being drawn on a grey box.
- Fix `RefractionBadge` ignoring the font of the theme.

## 0.52.0-dev.1

- Add `RefractionSwatchPicker`: one colour from a few, as round swatches. It is a
  group of radios: Tab reaches the chosen swatch, the arrow keys move between the
  colours and choose as they go, and a screen reader says the name of each.
- Add `RefractionSnackbar.show`: a short message about something that just
  happened, with at most one action, such as Undo. It closes by itself, waits
  while a person points at it or has focus inside it, and its future says why it
  closed (`timeout`, `action` or `dismiss`). A new one takes the place of the one
  on screen.

- The package brings the `refraction` command, the same one the web packages have:
  `dart run refraction_ui:refraction`. It reads the version an app resolved, so
  `search`, `show` and `tokens` print the widgets, parameters and colours that
  version really has; `doctor` checks the package, the theme and the imports;
  `check` finds Material widgets that have a Refraction widget, fixed colours and
  imports of files under `src/`; `update` lists what a newer version changes for
  the widgets an app uses; `create` starts a new app. It needs Node.js 22 or
  newer, uses no AI model and sends nothing about a project anywhere. See the
  README's "Command line".

## 0.51.0-dev.1

- Allow compatible super_clipboard versions from 0.10.0-dev.2, as required by pub.dev library validation. Publish as a prerelease while the clipboard dependency is itself a prerelease. Consumers retain reproducible exact Refraction pins and lockfiles. Version 0.51.0 was not published because validation rejected its exact dependency range.

## 0.51.0

- Pin upstream `super_clipboard` 0.10.0-dev.2 so clipboard images can coexist with current LiveKit calling SDKs. Requires Flutter 3.44+ for upstream native hooks. This is a minimum-SDK change; retain clipboard interaction verification before release.

## 0.50.0

- Browser clipboard paste captures the current DOM selection before async reads, including rapid select-all after undo/redo. Ctrl/Cmd undo and redo use the same Flutter history; later edits still discard stale clipboard reads.

- Support keyboard focus and Enter/Space activation for buttons, with a visible
  focus indicator and inactive controls excluded from activation.

- Add `ComposerLayoutBuilder`, `RefractionComposerStackedLayout` and
  `RefractionComposerToolbar` for a full-width editor above compact actions,
  retaining the composer's editor, validation and default submit behavior.
- Give icon-only buttons an optional accessible `semanticLabel` and dropdown
  menus an interactive `triggerBuilder` whose button owns the menu toggle.

- Build impact: image clipboard support adds Superlist native plugins to every
  consumer, including composers without the callback. Cargokit uses precompiled
  Rust binaries or rustup and needs network access/cache; Android requires API 23
  or newer, AGP/Gradle 8 and the Flutter-provided NDK. AGP/Gradle 9 is not
  supported by Superlist 0.9.x. See README and COMPOSER_TESTING for the
  native build gates and platform limits.

- Opt-in composer PNG/JPEG image paste, native shortcuts/context Paste and user browser paste events. Hosts stage attachments with `onImagesPasted`; mixed text preserves editor selection/undo, failures are visible and stale reads are dropped.

- Apply accessibility scaling once to native composer emoji artwork and preserve
  canonical picker metadata for shared composer/display renderers.
- Verify actual artwork paint and placement in both text directions; register
  the Unicode example in the generated Widgetbook showcase.

- Paint supported keyboard/pasted Unicode emoji over the composer's original
  grapheme boxes while preserving canonical text, selection, IME and undo.
- Expose complete-grapheme matching, display-only emoji spans and a shared Noto
  animation renderer with exact-asset Twemoji fallback and reduced-motion support.

## 0.49.1

- Expose optional Flutter `inputFormatters` for host-controlled platform edits
  without disconnecting the focused editor.

- Defer composer controller notifications during widget flag synchronization so
  external ListenableBuilder hosts can toggle disabled/read-only safely.

- Preserve backward text-selection direction in the composer when synchronizing
  the Flutter editor with the core; Shift+Arrow selection can extend normally.
- Gate composer interactions and real-browser input retention on PRs; exclude
  only golden baselines rather than swallowing every Flutter test failure.

- Constrain long date-picker month headers between navigation buttons so September does not overflow.

- Preserve the composer's editor and input connection when autocorrect, paste,
  or deletion switches between animated and immediate resizing. Keep composer
  accessibility ordering stable as lines wrap so Flutter web does not move
  and blur the focused browser input.

## 0.49.0

- **Theme (additive, non-breaking): a much richer, semantic-role token vocabulary so a product's whole look is token-driven.** Every new token is **optional** with a getter that **derives a sensible default from the existing tokens**, so all curated palettes, the six named-theme statics, and every existing `RefractionColors`/`RefractionThemeData` construction keep compiling and rendering **pixel-identically** — nothing new is required.
  - **`RefractionColors` — new color roles** (each a nullable field + default-deriving getter, all wired through `copyWith`/`lerp`):
    - Brand depth: `primaryHover` (primary darkened ~6%), `primaryActive` (primary darkened ~12%), `primarySoft` (primary blended ~12% over `background`), `primarySoftForeground` (→ `primary`), `primaryGradient` (`List<Color>`, → `[primary, primary]`).
    - Second brand hue: `tertiary` (→ `secondary`), `tertiaryForeground` (→ `secondaryForeground`), `tertiarySoft` (tertiary blended ~12% over `background`), `tertiarySoftForeground` (→ `tertiary`).
    - Ink/surface: `placeholder` (→ `mutedForeground`), `surfaceSubtle` (→ `muted`), `borderSubtle` (`border` pulled ~50% toward `background`).
    - Status: `positive` (→ `success`), `positiveForeground` (→ white), `caution` (→ `warning`), `cautionForeground` (→ white), `done` (→ `success`), `neutral` (→ `mutedForeground`), `neutralForeground` (→ `foreground`), `pending` (→ `warning`), `pendingForeground` (→ white).
    - Charts: `chart1`–`chart5` — a categorical ramp seeded from `primary` (`chart1` = `primary`; the rest are hue-rotations of it).
  - **`RefractionThemeData` — new non-color scales** (nullable + default-deriving getters, all wired through `copyWith`):
    - Radius scale: `radiusSm`/`radiusMd`/`radiusLg` (→ base `borderRadius`), `radiusPill` (999), `radiusSheet` (`borderRadius * 3.5`).
    - Elevation scale: `elevationSm`/`elevationMd`/`elevationLg` + `shadowTint` (→ `colors.foreground`). `softShadow`/`heavyShadow` are now back-compat aliases of `elevationSm`/`elevationLg` (resolved both directions).
    - Spacing scale: `spacingXs`/`spacingSm`/`spacingMd`/`spacingLg`/`spacingXl` (4/8/12/16/24) + `gutter` (16); control sizing `controlHeightSm`/`controlHeightMd`/`controlHeightLg` (32/36/44).
    - Typography: a new `RefractionTypography` token type — fonts-by-role (`fontDisplay`/`fontBody`/`fontMono`/`fontSerif`, defaulting to the theme `fontFamily`), a role-based type scale (`display`/`headline`/`title`/`body`/`label`/`caption`/`kicker`), optional variable-font weight (`FontVariation`), and a `textScale` factor (default 1.0) — wired as an optional `typography` field with a default instance and a `resolvedTypography` getter.
  - **Components**: `RefractionButton` now reads `radiusMd`, `controlHeight*`, and the `spacing*` scale; `RefractionCard` reads `radiusLg`/`elevationSm` and its header/content/footer paddings read `spacingXl`. Every derived default equals the value these components used before, so appearance is unchanged.

## 0.48.0

- **BREAKING — Media components moved out of core.** The media/conferencing
  components `RefractionVideoPlayer`, `RefractionVideoTile`, and
  `RefractionVideoGrid` (with `RefractionVideoState`, `RefractionVideoTileData`,
  `RefractionVideoTileMicState`, and `RefractionVideoGridLayout`) have moved to a
  new sibling package, **`refraction_ui_media`**. As a result, `refraction_ui`
  core no longer depends on the native `video_player` plugin (ExoPlayer /
  AVFoundation) — apps that never render video no longer pull it into their
  plugin registrant. **Migration:** if you use any of these widgets, add
  `refraction_ui_media` to your `pubspec.yaml` and import
  `package:refraction_ui_media/refraction_ui_media.dart`; the widget APIs are
  unchanged. All other core components are unaffected.

## 0.47.1

- **Theme**: Add `success`, `warning`, and `info` status tokens to `RefractionColors` (wired through `copyWith`/`lerp` and every curated palette) and route the previously hardcoded status hues through them: `RefractionCallout` success/warning/info variants, `RefractionEmptyState` tones, the `RefractionInput` valid state, the `RefractionAudioRoom` raised-hand badge, `RefractionLogger` warning level, and the `RefractionBrowserChromeMock` live badge. One token swap now re-skins every status surface. Note: the callout success/warning variants and the browser-chrome live badge adopt the shared token hues (green-500 `0xFF22C55E`, amber-500 `0xFFF59E0B`), replacing their slightly different ad-hoc greens/oranges; every other routed surface is pixel-identical.
- **Tests**: Add widget tests for the 13 exported widgets that had none — `RefractionAlert`, `RefractionCallout`, `RefractionBottomNav`, `RefractionBreadcrumbs`, `RefractionRichChatInput`, `RefractionCommandMenu`, `RefractionFooter`, `RefractionInputGroup`, `RefractionMobileNav`, `RefractionNavbar`, `RefractionSearchBar`, `RefractionSelect`, and `RefractionSkeleton` — plus direct unit coverage of the new status tokens.
- **Widgetbook**: Add example use cases for the 7 widgets missing from the catalog (`RefractionBottomNav`, `RefractionBreadcrumbs`, `RefractionDialog`, `RefractionFooter`, `RefractionInputGroup`, `RefractionSearchBar`, `RefractionSkeleton`) and regenerate the directories index.
- **Docs**: README corrections (accurate install/snippet details).
- **Chore**: Set the Dart SDK floor to `>=3.27.0` and drop the unused `widgetbook_annotation` dev dependency from the package.
- **Chore**: Remove the duplicate `RefractionCallout` class from `alert.dart` — the exported implementation lives in `callout.dart` (the barrel already hid the duplicate).
- **Chore**: Move store-compliance notes under `store_compliance/`, clean up the analyze gate, and refresh the example lockfile.

## 0.47.0

- **Feature**: Jumbo emoji-only chat messages now **animate** — the package bundles Google's animated Noto emoji (Lottie, ~190 of the most-used emoji, `assets/emoji_animated/`, SIL OFL 1.1 / Apache 2.0 — see NOTICE). `RefractionChatBubble` plays the Lottie for any jumbo glyph that has an asset and falls back to the static glyph for the rest. **Bundle-size note:** this adds ~12 MB of Lottie JSON.
- **Feature**: `RefractionChatBubble` now follows WhatsApp's emoji/sticker conventions — emoji-only messages (1–3 emoji, grapheme-cluster safe, ZWJ sequences count as one) render jumbo (56/44/36px by count) with no bubble background, and a `sticker` parameter renders `EmojiSticker` messages bubble-less at 96px, so animated (Lottie) stickers actually animate in chat.
- **Feature**: Add `RefractionChatBubble` + `RefractionChatAttachment` — a WhatsApp-style message renderer so apps can compose a chat transcript out of the box: text bubbles, image/video media grids (1 large, 2-up, 2×2, "+N" overflow) with the message text as the media caption, audio rows, file cards with formatted sizes, author headers, and timestamp + delivery-status tick footers. Includes a `RefractionChatAttachmentView` single-attachment renderer (shared by `RefractionConversation` and `RefractionThreadView` — both now render attachments as media/files instead of filename chips), an `imageBuilder` seam for host media stacks, and an `onAttachmentTap` hook for viewers/players.
- **Fix**: `RefractionComposer` now resigns the field when the user taps outside the composer surface — mobile soft keyboards don't dismiss on their own, and every messaging app closes the keyboard when the conversation is tapped. The pill, attachment tray, counter, accessory panel, and the suggestion overlay (including its rows) share one `TapRegion`, so interactions with them never steal focus; an uncontrolled accessory panel closes on an outside tap as well (a controlled `showAccessoryPanel` remains the host's call).
- **Fix**: `RefractionComposer` action slots (attach/send/stop) were optically misaligned with the input text — slots laid out as `iconSlotSize` squares bottom-anchored against a shorter single-line text box, putting the glyph's center (iconSlotSize − lineHeight)/2 (2–5 px by density) above the text's center. A slot's vertical layout contribution is now exactly one scaled text line, so the glyph centers on the text line when single-line and on the last line when the field has grown. Width, glyph size, and hit targets are unchanged.
- **Feature**: Add `ComposerActionSlot` — a public action slot for `RefractionComposer`'s `leadingBuilder`/`trailingBuilder`, sized and aligned exactly like the built-in attach/send slots (one scaled text line tall, full-density hit target), so host-built slots (e.g. an emoji toggle) don't hand-roll sizes.

## 0.46.1

- **Fix**: `RefractionPopover` no longer throws `_ElementLifecycle.defunct` when disposed — it called `setState()` from `dispose()` (via `_closePopover()`); guarded with `isDisposing`. Affected any screen that disposes a popover (e.g. navigating away while one is mounted) in debug builds.

## 0.46.0

- **Chat / Emoji**: Major `RefractionComposer` + `RefractionEmojiPicker` upgrade.
  - Full emoji set (~1,900, Unicode 16.0) from one generated source shared by the picker and the composer's `:` shortcode resolver.
  - Uniform default rendering via a swappable `EmojiRenderer` seam — ships bundled **Twemoji** SVG assets (CC-BY 4.0; attribution in `NOTICE`/README) so emoji look identical on every platform; swap to `defaultEmojiRenderer` (native) to opt out. **Note:** the bundled Twemoji assets add ~8 MB to the package; the native renderer avoids this.
  - Stickers: `EmojiSticker` type + a starter pack (8 SVG + 1 Lottie animated) + host-pack support and a sticker render seam.
  - **Accessory panel** API (`accessoryPanelBuilder`, `controller.openAccessoryPanel()/closeAccessoryPanel()/toggleAccessoryPanel()`) — an emoji/expression panel opens in the keyboard's place with the field still visible above it (WhatsApp/Slack-style), not a modal sheet. Addresses Nesta feedback #432.
  - **Filled surface** (`ComposerSurface.filled`, now default) with a calm caret-based focus (no saturated full-perimeter ring), and an optional external `FocusNode` — both from Nesta feedback #432.
  - Motion polish: `AnimatedSwitcher` send⇄stop, eased suggestion overlay (faster exit), spring-in attachment chips, animated emoji category switching; all reduced-motion aware.
- **Fix**: `RefractionEmojiPicker` now renders the complete category set with search, recents, and animated tabs.

## 0.45.0

- **Chat**: Add `RefractionComposer` — a headless-core chat composer with auto-grow (viewport-capped), IME-safe Enter-to-send, `@`mention / `/`slash / `:emoji:` / `#`tag trigger suggestions committing atomic tokens, an attachments tray, injectable drafts, edit-in-place, busy/stop primary action, `compact`/`comfortable`/`spacious` density variants, RTL mirroring, and full Semantics. The pure-Dart `ComposerCore` (`lib/src/core/`) has zero `package:flutter` imports and emits structured `{plainText, tokens[]}` output identical to the React core.
- **Fix**: Export `RefractionMobileNav` from the package barrel (shipped in 0.42.0 but never exported, so consumers couldn't import it).

## 0.44.0

- **Marketing / Landing**: Add `RefractionSectionHead`, `RefractionStatGrid`, `RefractionNumberedSteps`, `RefractionPricingCard`, `RefractionBrandNetworkCell`, `RefractionMarqueeStrip`, `RefractionBrowserChromeMock`, `RefractionMasteryBar`, and `RefractionAudienceFeatureCard` (#385).
- **Video Conferencing**: Add `RefractionVideoTile`, `RefractionVideoGrid`, `RefractionCallControls`, `RefractionLiveCaptions`, `RefractionLiveTranscript`, `RefractionAudioRoom`, `RefractionFloatingReactions`, and `RefractionPreCallLobby` (#384).
- **Canvas / Diagramming**: Add `RefractionInfiniteCanvas`, `RefractionStickyNote`, `RefractionFlowEditor`, `RefractionGraphView`, `RefractionLiveCursors`, and `RefractionMiniMap` (#384).
- **Forms / Assessment**: Add `RefractionRatingScale`, `RefractionWizard`, `RefractionRadialGauge`, `RefractionTimeline`, and `RefractionChecklist` (#384).
- **Pipeline**: Add `RefractionSortableList`, `RefractionKanbanBoard`, and `RefractionSlotPicker` (#389).
- **IDE Chrome**: Add `RefractionEditorTabs`, `RefractionTerminal`, `RefractionTestResults`, and `RefractionEditorStatusBar` (#384).

  Brings the Flutter package to complete component parity with all React/Astro easyloops and loopwyse components (Epics #259).

## 0.43.0

- **Auth surface**: Add `RefractionSegmentedControl` — a pill-shaped, radio-semantics value picker with an animated active segment, `sm`/`md` sizes, controlled/uncontrolled usage, and roving arrow/Home/End keyboard navigation.
- **Auth surface**: Add `RefractionPasswordField` — a password input with a built-in show/hide toggle — and extend `RefractionInput` with `validationState` (valid/invalid border + trailing check) and `leadingIcon`.
- **Auth surface**: Add `RefractionSocialAuthButton` / `RefractionSocialAuthRow` — branded Google/GitHub/Microsoft/Apple sign-in buttons with `loading` and a "Last used" badge, plus a responsive one-/two-column row.
- **Auth surface**: Add `RefractionSeparator` — horizontal/vertical rule with an optional centered label (labeled divider).
- **Auth surface**: Add `RefractionEmptyState` / `RefractionConfirmationCard` — a centered icon-chip + title/body/actions column with tone tints and an optional bordered surface.

  Brings the Flutter package to parity with the React/Astro auth-surface components (#330–#334, #339).

## 0.42.0

- **Navigation**: Add `RefractionMobileNav`, a mobile-first bottom/top navigation bar component with integrated icon and label states.

## 0.41.0

- **Accessibility**: Add `RefractionSkipToContent`, an accessibility-first widget that remains visually hidden until focused via keyboard navigation, allowing screen reader and keyboard users to bypass heavy navigation bars.

## 0.40.0

- **Data Presentation**: Add `RefractionVersionSelector`, a dropdown-like widget tailored for displaying and switching between software documentation versions.

## 0.39.0

- **Data Presentation**: Add `RefractionLogger`, a console/log output viewer widget with severity filtering and copy-to-clipboard functionality.

## 0.38.0

- **Data Presentation**: Add `RefractionKeyboardShortcut`, a widget designed to cleanly format and style keyboard shortcut representations (like ⌘ K).

## 0.37.0

- **Data Presentation**: Add `RefractionStatusIndicator`, a customizable status widget for displaying system states (Operational, Degraded, etc.) with support for pulsing animations.

## 0.36.0

- **Data Presentation**: Add `RefractionPresenceIndicator`, a highly customizable status indicator widget often used in tandem with Avatars to denote online presence.

## 0.35.0

- **Data Presentation**: Add `RefractionConversation`, a wrapper component for rendering highly customizable linear chat streams (like SMS or chatbots).

## 0.34.0

- **Data Presentation**: Add `RefractionThreadView`, a wrapper component designed for rendering linear sequences of messages with robust nesting support.

## 0.33.0

- **Data Entry**: Add `RefractionCalendar`, a highly customizable date selection widget supporting single, multiple, and range selection modes.

## 0.32.0

- **Commerce**: Add `RefractionPayment`, a wrapper component for rendering highly customizable payment summaries and order breakdowns.

## 0.31.0

- **Data Entry**: Add `RefractionForm`, a comprehensive wrapper for managing form state, input validation, submission loading states, and error messaging.

## 0.30.0

- **Data Presentation**: Add `RefractionContentProtection`, a wrapper component for blurring, overlaying, and gating content (e.g., paywalls, age gates).

## 0.29.0

- **Feedback Components**: Add `RefractionFeedbackDialog`, providing a pre-built modal logic for collecting structured user feedback with honeypot and email validation.

## 0.28.0

- **Feedback Components**: Add `RefractionCookieConsent`, providing a customizable headless prompt for managing cookie preferences and GDPR compliance.

## 0.27.0

- **Feedback Components**: Add `RefractionInstallPrompt`, providing a customizable headless prompt for triggering app installation flows (PWA/Home Screen).

## 0.26.0

- **Feedback Components**: Add `RefractionCallout`, providing prominent headless banners for hints, warnings, and error highlights with 5 distinct semantic variants.

## 0.25.0

- **Layout Components**: Add `RefractionSheet`, providing a headless modal side-sheet with drag-to-dismiss gestures for all four edges.

## 0.24.0

- **Data Components**: Add `RefractionDropdownMenu`, providing deeply nested menus with groups, dividers, shortcuts, and disabled states.

## 0.23.0

- **Data Components**: Add `RefractionReactionBar`, providing a headless emoji/icon reaction row with state tracking and tap callbacks.

## 0.22.0

- **Data Components**: Add `RefractionAnimatedText`, providing headless text animations (`fade`, `typewriter`, `slideUp`) with robust typography token integration.

## 0.21.0

- **Data Components**: Add `RefractionCharts`, providing headless data visualization components (`RefractionLineChart`, `RefractionBarChart`, `RefractionPieChart`) with complete theming support.

## 0.20.0

- **Data Components**: Add `RefractionSlideViewer`, providing a headless swipeable slide presentation component with standard web parity.

## 0.19.0

- **Layout Components**: Add `RefractionDeviceFrame`, rendering standard device mockup outlines (iPhone, iPad, Android) powered by `RefractionTheme` styling tokens.

## 0.18.0

- **Data Components**: Add `RefractionDiffViewer`, providing a headless side-by-side or inline code diff visualization powered by `RefractionTheme` styling tokens.

## 0.17.0

- **Data Components**: Add `RefractionMarkdownRenderer`, integrating `flutter_markdown` seamlessly with `RefractionTheme` to map standard markdown tags to Refraction typography tokens.

## 0.16.0

- **Media Components**: Add `RefractionVoicePill`, providing an animated status pill for active recording states, powered by `RefractionTheme` styling tokens.

## 0.15.0

- **Media Components**: Add `RefractionWaveform`, which uses `CustomPainter` to dynamically render audio amplitudes as responsive, theme-aware bars.

## 0.14.0

- **Media Components**: Add `RefractionVideoPlayer`, providing a headless UI shell (play/pause, progress slider, volume controls) overlaying standard video playback, fully synchronized with `RefractionTheme`.

## 0.13.0

- **Data Components**: Add `RefractionTableOfContents` with deep nesting support and semantic token mapping for foreground and muted elements.

## 0.12.0

- **Layout Components**: Add `RefractionAppShell` which provides a foundational layout structure with responsive headers, footers, sidebars, and main content regions.

## 0.11.0

- **Layout Components**: Add `RefractionCardGrid` leveraging responsive algorithms and `LayoutBuilder` constraints to auto-calculate cross-axis alignments.

## 0.10.0

- **Layout Components**: Add `RefractionResizableLayout` providing deeply customizable horizontal/vertical split panels with drag handles and boundary constraints.

## 0.9.0

- **Navigation Components**: Add `RefractionSteps` supporting vertical/horizontal rendering, custom step states, and connector builders.

## 0.8.0

- **Navigation Components**: Add `RefractionPagination` featuring exhaustive logical ellipses boundaries and exact algorithmic match for shadcn/MUI style arrays.

## 0.7.0

- **Data Components**: Add `RefractionFileTree` featuring recursively rendered and deeply nested files/folders with comprehensive keyboard navigation and interaction scaling tests.

## 0.6.0

- **Layout Components**: Add `RefractionCollapsible` leveraging `SizeTransition` for fluid expand/collapse animations and comprehensive state tests.

## 0.5.0

- **Layout Components**: Add `RefractionCarousel` built on top of `PageView` with >100 comprehensive gesture tests and full theme propagation.

## 0.4.0

- **Data Components**: Add `RefractionDataTable` with sorting, filtering, row selection, and comprehensive gesture-based interaction tests.
- **Architecture**: Fix `RefractionCodeEditor` touch interactions by replacing `EditableText` with `TextField`.
- **Theming**: Implement strict `TextSelectionTheme` boundaries across all text inputs (`input.dart`, `code_editor.dart`, `chat_input.dart`, `date_picker.dart`, etc.) to guarantee selection highlights and handles use `RefractionTheme` instead of falling back to the OS Material theme.

## 0.3.0

Implements the "Wave 1" Flutter UI components, bringing 11 new headless, themeable components mapped directly from the Web specifications, closing a major portion of the Component Parity epic.

- **Forms & Inputs**: Add `RefractionInputGroup`, `RefractionSearchBar`, `RefractionDatePicker`, `RefractionFileUpload`, `RefractionEmojiPicker`, `RefractionCodeEditor`, `RefractionCommandInput`, `RefractionInlineEditor`, `RefractionLanguageSelector`, `RefractionLocationSelector`, and `RefractionRichEditor`.
- **Bug Fixes**: Fixed a critical generic inference bug within `RefractionSelect.createState` that caused infinite flex constraints during testing.

## 0.2.0

Adds the Flutter telemetry and analytics surfaces that were missing from the
initial pub.dev release.

- Add the telemetry core with presets, redaction, console/mock/Faro sinks,
  durable delivery, crash capture, lifecycle flush, native context, ATT consent,
  and isolate queue support.
- Add the analytics core with Segment-style envelopes, identity/session
  handling, consent, redaction, HTTP/console/mock sinks, and a namespaced
  `package:refraction_ui/analytics.dart` entrypoint.
- Add mobile analytics adapters for Firebase and PostHog, app background
  session tracking, secure storage abstractions, and iOS privacy/store
  compliance metadata.
- Export telemetry from the main package barrel and analytics from both the
  main barrel and the analytics-specific barrel while preserving the web
  contracts and uniform cross-platform structure.

## 0.1.0

Initial release of `refraction_ui` for Flutter — a headless, highly customizable, fully accessible UI library mirroring the Refraction UI design system.

Components included:

- **Layout & navigation**: Sidebar, Tabs, Accordion
- **Inputs & forms**: Input, Select, Checkbox, Radio, RadioGroup, Switch, OTP Input
- **Buttons & menus**: Button, Command Menu, Dropdown
- **Feedback**: Alert, Toast, Tooltip, Skeleton, Progress, Slider
- **Identity & status**: Avatar, Badge
- **Theming**: `RefractionTheme`, `RefractionThemeData`, `RefractionColors`

All components consume `RefractionThemeData` for theme tokens, matching the headless-and-token-driven approach of the React/Angular/Astro packages.
