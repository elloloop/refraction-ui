## Unreleased

- New `refraction theme build`: writes one theme file, `refraction.theme.json`, as Dart for Flutter and as
  CSS for the web, with the same value for every colour. A few values are enough. `--check` fails in CI when
  a written file is out of date, and text that is hard to read is named.
- New `refraction theme import`: makes that file from the CSS of a web app, with all its themes.

## 0.57.2

- `RefractionComposer` can write for a coding agent, as its web version does:
  - `prefixModes`: a first character, such as `!`, switches the message into a mode. The composer
    shows its name, Backspace in the empty field leaves it, and `ComposerSubmission.prefixMode`
    says which one it was. `ComposerTrigger.prefixModes` keeps a trigger on inside a mode.
  - `history` and `maxHistory`: ArrowUp and ArrowDown go through the messages sent before, and
    Ctrl+R searches them.
  - `collapsePastes`: a long paste shows as one short piece. Sending, copying and the validator
    get all of its text.
  - `ComposerCandidate.hint`: what may follow a command shows behind it until somebody types.
- `RefractionComposerStrings` has words for the search and for leaving a mode.
- The file chips of `RefractionComposer` are 28 high, as on the web, instead of 30.
- Seven more emoji move: ✅ 👀 ➕ 💡 ❓ 🚀 ⏳. In `RefractionChatBubble` that is with
  `emojiArtwork: true`.
- The animated emoji are under CC BY 4.0, and not under the licences that `NOTICE` named. An app
  that shows them has to credit them: the new `registerRefractionUiLicenses()` adds the credits for
  them and for Twemoji to Flutter's licence page.
- New `tool/fetch_animated_emoji.dart` fetches the animations that `tool/animated_emoji.txt` lists.

## 0.57.1

- These follow the theme's `motionDuration`, with the same times as before by default: tooltips,
  the upload bar, the ring of a speaker in `RefractionAudioRoom` and the handle of
  `RefractionFloatingPanel`.
- The task checkbox of `RefractionMarkdownRenderer` follows the theme's `borderRadius`, up to 3.
  New `taskRadius` of `RefractionMarkdownRendererStyle` sets it.
- The focus ring of the list in `RefractionShortcutsDialog` follows `focusRingWidth`.
- The focus ring of links in `RefractionSlideViewer` follows the theme's radius, up to 2.
- The initials in `RefractionThreadView` follow the theme's typography.

## 0.57.0

Every component was compared with its web version, in light and dark, on a phone and a computer,
and brought to the same look and behaviour. An app made before will look and behave a little
differently.

### Change your code if you use these

- `RefractionSlider` goes from 0 to 100 in steps of 1. For the old one, pass `max: 1, step: null`.
  With only `max: 1` it takes 0 or 1.
- `RefractionProgressDisplay.max` is 100 by default. For a `value` of 0 to 1, pass `max: 1`.
- `RefractionDialog` scrolls its content. Pass `scrollable: false` for content that scrolls itself
  or has `Expanded` or `Flexible`.
- `RefractionSlideViewer.renderSlide` is in a scroll view: its content cannot use `Expanded` or an
  unshrunk list.
- Line, bar, histogram and scatter charts have a `padding` of 75/40/30/40. A small chart needs less.
- `RefractionThemeProvider.of()` throws a `FlutterError` without a provider, also in release.
- `RefractionStickyNote` shows `text` over `child`. Leave `text` out to show the child.
- Escape closes a dialog or a sheet also with `barrierDismissible: false`. Pass
  `closeOnEscape: false` to keep it open.
- `RefractionContentProtection` is locked only with `isLocked: true`. Pass it to stay locked.
- `RefractionAvatarGroup` shows everybody by default. Pass `max: 3` for the old count.
- A `RefractionSkeleton` without a `shape` is a line of text. Pass `SkeletonShape.rounded` for a block.
- `RefractionNavbar` is `blur` by default. Pass `RefractionNavbarVariant.solid` for the old one.
- `RefractionSidebar` is not drawn in a window under 768 wide unless a shell, a sheet, a dialog or
  a drawer holds it.
- An 8-digit accent of the kanban board is read as `#RRGGBBAA`. Reorder one written as `AARRGGBB`.
- `KanbanBoard` has no height of 500 by default, and `LogViewer` is 320 high. Set `height` as needed.
- `NavLink.icon` is a `Widget?`: wrap an `IconData` in an `Icon`.
- `RefractionTabs.initialIndex`, `TestResultData.durationMs`, `RefractionAlert.title` and
  `RefractionPayment.currencySymbol` have new types: `int?`, `num?`, `String?` and `String?`.
- The open and collapsed flags of `RefractionAppShell` are `bool?`.
- `RefractionTimeline`, `RefractionChecklist`, `RefractionRatingScale`, `RefractionDataTable` and
  `RefractionTable` have no default screen reader name. Pass `semanticLabel`.
- `TelemetryConfig`: `batch`, `batchSize` and `beaconFlush` are gone. A configured endpoint now
  sends data.
- `createMockSink` of analytics is now `createMockAnalyticsSink`. Telemetry keeps `createMockSink`.
- Analytics and telemetry files are in the app's data folder. What was queued before is not sent.
- The ids of the starter stickers are the web's, such as `thumbs-up` for `sticker_thumbs_up`.
- Tests: default icons are no longer Material icons, and `OtpInput` is one text field, not one per box.

### Fonts and icons

- The package brings Inter for text and JetBrains Mono for code, about 1.35 MB, and every theme
  uses them. Your own `fontFamily` and typography still win.
- Components no longer take the font of `ThemeData`. For your own `Text`, set
  `ThemeData(fontFamily: RefractionFonts.sans)`.
- New `RefractionIcon`, `RefractionIcons` and `RefractionIconShape`, the web's line icons, which
  components now draw by default. Icons you pass are unchanged.

### New

- Auth: `RefractionAuthProvider`, `RefractionAuthGuard`, `createAuth`, role checks and a mock adapter.
- AI and speech: `createAI`, `createTTS`, `RefractionAIProvider`, `RefractionTTSProvider` and mock providers.
- Composer: `onAttachmentAdd`, `takesFiles`, `suggestionsHeading` and `emojiArtwork`; on the web
  pasted and dropped files are staged.
- `emojiArtwork` and `emojiRenderer` on the chat, chat bubble and Markdown renderer.
- Inputs: `semanticLabel`. Date picker: `previousMonthLabel` and `nextMonthLabel`.
- Tooltip: `open`, `defaultOpen`, `onOpenChanged` and a `duration` style. Sheet: `withOverlay`.
- `RefractionFileCard.href`, and the `codeBackground` and `labelDisabledOpacity` styles.
- Button: `RefractionButtonStyle.focusRingInside`.
- Badge: `icon`, `href`, `link` and `announced`. Social sign-in button: `shortcut`, `action`, `touchTarget`.
- Radio: `RefractionRadioSet`, `semanticLabel`, and `child` and `descriptionChild` of an item.
- Segmented control: `tabs`. Swatch picker: `checkEdgeColor`.
- Combobox: `align` and `sideOffset`. Dropdown and context menus: `semanticLabel`.
- Command: `query`, `onQueryChanged`, `enabled` and `autofocus`.
- Date and time pickers: `autofocus`. OTP input: `focusNode`. Textarea: a drag grip and `autofocus`.
- Tabs: `RefractionTabItem.trailing` and `RefractionTabsStyle.contentRadius`.
- App shell: `footerBesideSidebar`. Bottom nav: `isHeader`.
- Cards: `href`, and `newTabLabel` of a link preview. Action list item: `href`; `onPressed` is optional.
- `RefractionProgressDisplay.labelChild`, `RefractionWizardScope`, `RefractionCodeBlock.highlighted`,
  `RefractionInstallPrompt.canInstall` and `RefractionPieChart.meantSize`.

### Fixes

- All controls: a turned-off one shows the not-allowed cursor, and a press area of 44 by 44 takes no
  room in the layout.
- Choices: selects, comboboxes, radio groups, checklists and pickers keep their own choice when you
  do not hold it.
- Buttons: holding Space presses once, and long labels wrap.
- Links: they open with Enter only, not Space, and open on the web without a handler of yours.
- Popover and emoji picker: a screen reader on the web hears their names.
- Tooltips: they show on keyboard focus at once, hide on a press, and Escape also reaches what is around.
- Menus: arrow keys wrap, and a submenu opens with a press or a key, not on focus.
- Popovers: a press outside also reaches what is under it.
- Dialogs and sheets: a dialog focuses its first control, both stay in the safe areas, and they close
  without an exit animation.
- Keyboard: text keys are left to fields, and page shortcuts are silent behind a newer modal.
- Screen readers: the web's names and roles wherever Flutter has them; Ctrl is said as "Ctrl".
- Forms: Enter in an input submits its `RefractionForm`; a hint stays with its error; a press on a
  field's label reaches its checkbox, switch or select.
- Fields: the focus ring is half outside, and on phones and tablets the web build uses text of at
  least 16 px.
- Slider: a screen reader says the number, and Page Up and Page Down move further.
- Dates and times: UTC values are shown in local time, and full-width digits are read.
- Text: code, thread messages and more can be selected and copied.
- Tabs: `initialIndex` may be left out, and the panel is a Tab stop as wide as the room.
- Breadcrumbs, table of contents and pagination: real links and named buttons.
- Cards, table rows, data tables, popovers, contents lists and empty states fill the width there is.
- Data table: columns are sized by what they hold.
- Charts: gridlines only when `yTicks` are given, and a pie keeps its proportions at any size.
- Graph and flow canvases: their own height unless the parent sets one, and no zoom button tooltips.
- Emoji: the web's set, search order and shortcodes, drawn by the platform unless you turn
  `emojiArtwork` on.
- Composer: the web's two rows, sizes and focus ring; Enter breaks the line in a phone's browser.
- Chat: attachments open in a browser without a handler, and Markdown keys work without the toolbar.
- Themes: shadows are as soft as the web's, and `primaryGradient` ends in `primaryActive`.
- Markdown: inline code has room beside it, and table columns are shared by their words.
- Terminal and diff viewer: tabs stand on columns of four; two diff columns start at 560 px.
- Language and version selectors: typing goes to the entry that starts so.
- Rich editor: tooltips name their keys, such as `Bold (Ctrl+B)`.
- Marquee: a round takes 30 seconds by default, whatever its length.
- Payment: the sign of the `currency`, and thousands separators.
- Auth guard: `redirectTo` navigates.
- Level bars, media frame and mascot: a wrong interval or ratio no longer asserts, and a mascot
  without a size is medium.
- Code editor and diff viewer: the editor has a fixed height and scrolls; diff lines do not wrap.
- Telemetry and analytics: the web's defaults and wire form; a failing sink warns instead of throwing.
- Read aloud: two prices or `a < b and c > d` are no longer cut out.

## 0.56.0

- `RefractionQuestionFlow` can fill the screen with `fullScreen: true`: the progress stays at the
  top, the question is in the middle and scrolls when it is long, and the buttons stay in reach,
  above the keyboard of a phone too. `logo` and `onClose` fill its top, and the `background` of
  `RefractionQuestionFlowStyle` sets what is behind it.
- `RefractionMarkdownRenderer` takes `allowImage`, which says by its address whether a picture is
  shown. Any other is a link of its description and is not loaded. Without it, all pictures are
  shown as before.

## 0.55.0

- `RefractionThemeData.light()` and `.dark()`, and `RefractionColors.light` and `.dark`, are now
  the `refraction` theme, which is the web's default too, so an app for phones and one for the
  web look the same from the start. To keep the old look, name it:
  `RefractionThemeData.minimalLight()` and `.minimalDark()`. `RefractionColors.light` and `.dark`
  are not constants any more; `RefractionColors.minimalLight` and `.minimalDark` still are.
- An app made with `refraction create` is light or dark as the device is, and
  `refraction doctor` accepts an app in a `RefractionThemeProvider`.
- A screen reader hears the same names in `RefractionComposer` as in the web's: "Message",
  "Send", "Attach a file", "Remove attachment" with the name, and how many suggestions are
  available. A suggestion is read with its second line, and no longer with the id of its trigger.

## 0.54.0

- Add `eventAppearance: RefractionEventCalendarAppearance.tint` to `RefractionEventCalendar` for
  quiet fills, `eventOverlap: RefractionEventCalendarOverlap.cascade` for titles that stay
  readable where times overlap, and `leadEventId` for an event a cascade always shows.
- `RefractionQuestionFlow`: a form that asks one question at a time, or all on one page, from a
  `QuestionFlowDefinition` in plain JSON, with branching, keyboard, drafts, retries, loaded
  choices, checks and uploads through your own functions, and `validateResponse` for a server.
- On a phone, `RefractionPageHeader` puts its actions beside the title whenever both fit.
- A finger above or below a `RefractionReactionBar` presses the button there.
- The layouts and guides are tidier on a phone and a desktop.

## 0.53.1

- Add `dart run refraction_ui:refraction guide`: layouts for the common kinds of screen, such as
  a dashboard, settings and sign-in, with the Dart code of each, and rules for arranging an app.
  `refraction map` checks the plan of an app before its screens are written, and
  `refraction review <url>` says where a screen that runs in a browser breaks the rules.

## 0.53.0

The look of most widgets changes a little, and each can now be styled. How to keep an old
look is in
[Upgrading](https://github.com/elloloop/refraction-ui/blob/main/docs/upgrading.md#flutter-from-refraction_ui-052).

Changes that can be seen or can break a build:

- Remove the native code for images from the clipboard. `refraction_ui` does not depend on
  `super_clipboard` any more, and an app needs no Rust toolchain to build. To go on pasting
  images into a `RefractionComposer` on iOS, Android, macOS, Windows or Linux, add the new
  package `refraction_ui_clipboard` and call `RefractionSuperClipboard.register()` before
  `runApp`. In a browser it works without. Text is pasted as before everywhere.
- Remove the parameter `reader` of `readComposerClipboard`, which had a type of
  `super_clipboard`. `RefractionSuperClipboard.readFrom(reader)` takes it now. Without a
  registered clipboard, `readComposerClipboard` reads text only, in a browser too.
- Change `RefractionButton`: it is as wide as its label, not as the space around it. Put
  it in a `SizedBox(width: double.infinity)` or a stretching column for the full width.
- Change `controlHeightMd` of `RefractionThemeData` from 36 to 40, the height of a field and
  a button on the web. Rows of a sidebar, a table, a calendar and the like stay 36.
  `copyWith(controlHeightMd: 36)` gives fields and buttons their old height; those rows, 4 less
  than a field, are 32 then.
- Change the type scale to the web's: `display` is 36 and was 32, `headline` 30 and was 28,
  `label` 14 and was 13. The three headings have weight 600, lines of 1.2 and letters 2% of
  their size closer together. `RefractionTypography(display: …)` sets one of your own.
- Change the corners: `radiusSm`, which fields and rows have, is 2 less than `borderRadius`,
  and `radiusSheet` is 3 times as large as it, where it was 3.5 times. `copyWith(radiusSm: 8,
  radiusSheet: 28)` gives the old ones of a theme with a `borderRadius` of 8.
- Change `motionDuration` from 200 to 150 milliseconds and `motionCurve` to
  `Curves.fastOutSlowIn`.
- Change the six themes that the web has too, `refraction`, `luxe`, `warm`, `signal`, `pulse`
  and `mono`: they have everything the web's have, and not its main colours alone. That is the
  colours of a status, a sidebar and a chart, the shadows, the corners of cards, buttons,
  badges and avatars, the room in a card, the headings, the strength of what is disabled and
  the height of a field: 44 in `luxe`, 32 in `signal`, 36 in `mono`. `luxe` has no line around
  a card, `mono` no shadows, and the buttons of `luxe` and `pulse` are round.
- Change the shade behind a dialog, a sheet and a drawer to the theme's own dark colour, half
  strong in a light theme and 65% in a dark one. It was black. `RefractionColors.overlay` and
  `RefractionThemeData.overlayOpacity` set it.
- Change `RefractionSelect`: without a `size` it is 40 high, like an input, and was about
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
- Change `RefractionDialog`: it is 512 wide where there is room, and has no `AlertDialog`
  inside. In a window less than 640 wide its buttons, and those of a sheet, are one above
  the other with the last one, the main one, first.
- Change `RefractionSheet`: one from the side is at most 384 wide, and one from the top or
  the bottom is as high as what is in it, where it was 40% of the screen.
  `RefractionSheetStyle(height: …)` sets a height.
- Change toasts to stack in the bottom end corner. They lay on top of each other before.
- Change `RefractionCheckbox` and `RefractionSwitch` without `onChanged`, and the links of
  a `RefractionFooter` without `onNavigate`, to look disabled and take no focus.
- Change `RefractionCallControls` to wrap in a narrow window. `Expanded` and `Spacer`
  cannot be among its children any more.
- Change the default colour of `RefractionWaveform` to `primary` and the fill of
  `RefractionCodeBlock` to `surfaceSubtle`.
- Change the text roles so that letters stand in the middle of their line. Text moves by
  about a pixel, which golden pictures show.
  Their letters stand as far apart as the font says, where Material's text themes spread them.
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
- Add `success`, `warning`, `tertiary`, `positive`, `caution` and `done` to
  `RefractionBadgeVariant`. A `switch` over it needs them.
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
- Change `RefractionCardGrid`: at most three cards stand side by side, and `columns` sets
  another number. A row is as high as its tallest card; it was square. `childAspectRatio: 1`
  brings the square cards back, and is needed around a card with a `LayoutBuilder` in it.
  `minCardWidth`, `crossAxisSpacing`, `mainAxisSpacing` and `childAspectRatio` can be null,
  and a card is at least 224 wide instead of 250.
- Change `RefractionLinkCard`: it has 24 of room inside, like a card, and had 16;
  `RefractionLinkCardStyle(padding: EdgeInsets.all(16))` brings that back. Its outline and
  shadow answer to the pointer too, and the focus ring stands around it.
- Change `RefractionCardContent` and `RefractionCardFooter`: one that comes first in its
  card has room at the top. `padding` sets its own.
- Change `RefractionToast`: it is 384 wide and was 320, has a cross that dismisses it, and
  the outline of a status is stronger. `RefractionToastStyle(width: 320)` keeps the width.
- Change the outline of toasts and of `RefractionSnackbar` to be at least 1 wide, so that
  they stand out from the page in a theme without borders. `borderWidth: 0` leaves it out.
- Change `RefractionPagination`: where it has more room than it needs, or goes on in a
  second line, its items stand at the start, not in the middle.
  `RefractionPaginationStyle(alignment: WrapAlignment.center)` puts them back.
- Change `RefractionInput`, `RefractionInputGroup` and the fields built on them to have the
  soft shadow `elevationSm`, as every field on the web has. One whose text can only be read
  has none.
- Change a disabled field to keep its fill and only fade. It was filled with `muted`, as one
  that is read only is.
- Change `RefractionInput`: the error of the `RefractionField` around it wins over a
  `validationState` of `valid`.
- Change `RefractionInputGroup`: its parts are as high as the input in the row, a line
  stands only beside addons and buttons and between two inputs, and an invalid input colors
  the outline also while another one has the focus.
- Change `RefractionReactionBar` without `onToggle` and `RefractionThreadView` without
  `onReact`: a reaction is a picture with a name, and cannot be pressed or focused.
- Change the room between the reactions of a `RefractionReactionBar` to 4; it was 8.
  `RefractionReactionBarStyle(gap: 8)` brings it back.
- Change `RefractionReactionTray.cellSize` and `glyphSize` to be nullable, so that a
  style or the theme can set them. They are 44 and 24 as before.
- Change `RefractionCalendar`: it lies on a card with an outline and 12 of room, and is as
  wide as its days. It had no surface and took all the width there was. A `SizedBox` with a
  width, or a column that stretches, makes it wider;
  `RefractionCalendarStyle(background: Colors.transparent, borderWidth: 0, padding:
  EdgeInsets.zero)` takes the card away. There are 2 between two days and two weeks, and a
  chosen day has the weight 500 instead of 600.
- Change `RefractionCalendar` without `selectedDate`, `selectedDates` or `selectedRange`: it
  keeps what is chosen itself. After a range is complete it follows `selectedRange` again.
- Change the days of a `dayBuilder` in `RefractionCalendar`: with a callback such as
  `onDateSelected` they can be pressed and reached by the keyboard.
- Change the names of months and weekdays in a `RefractionCalendar`: without `monthLabels`
  and `weekdayLabels`, which may now be null, they are those of the app's language. In
  English they are as before.
- Change `RefractionDatePicker`: it is a field to type in, as on the web, and no longer a
  button. A date is written as the app's language does, such as 06/18/2026, and its hint
  shows that form, where they were `2026-06-18` and "Select date...". `format:
  'YYYY-MM-DD'` and `placeholder` bring those back. The week starts with the day of the
  language, and the field has the soft shadow of the others.
- Change the keyboard of a `RefractionDatePicker`: Arrow Down opens the calendar and goes to
  its days. Enter takes what was typed, and Escape brings the old date back.
- Change `RefractionDatePicker` without `showTime`: a chosen day comes at midnight, where it
  kept the hidden time of the date before. With it the time is one field, `9:30 PM` or
  `21:30`, where it was two.
- Change `RefractionLinkPreview`: the pointer darkens its outline, its focus ring stands
  around it and not on it, and the host is a text of its own that a long site name does not
  push out.
- Change `RefractionStepCard`: its status may be as wide as it needs, and its tips stand as
  far apart and as far in as on the web.
- Change `RefractionSectionHead`: its title is 36 in a window of 640 and wider, and 30 below
  that. It was 32 in both. `RefractionSectionHeadStyle` has `titleStyle` and
  `wideTitleStyle` for your own sizes.
- Change `RefractionAudienceFeatureCard`: a screen reader hears its title as a heading, and
  no longer "Audience Feature Card".
- Change `RefractionThreadSummary`: its faces are 24 wide, where they were 20, as on the
  web. `avatarSize` of its style sets it.
- Change `RefractionAccordion`: its chevron is 16 and was 20.
  `RefractionAccordionStyle(chevronSize: 20)` brings that back.
- Change `RefractionCollapsibleTrigger`: it has no fill of its own under the pointer. Give
  `RefractionCollapsibleStyle(hoverBackground: ...)` for one. `onTap` is called before the
  content opens, and the content fades as it opens.
- `RefractionDataTable`: a pressed row has the fill of a selected one, `muted`, where it was
  darker. A header that sorts shows a faint arrow where there is no pointer to hover with.
  The text of an empty table stands 12 from the edges, where it was 16.
- A `RefractionOtpInput` is as high as the other fields, 40 where it was 44, with letters of
  16 in the theme's font for code and a soft shadow. `size: RefractionInputSize.lg` is 44
  high.
- The boxes of a `RefractionOtpInput` stand where the other controls start, under the label
  of a field, and take no more room than they need. They were in the middle of the room they
  got. Put a `Center` around them for that.
- A box of a `RefractionOtpInput` is as wide as the `height` of its style, if that names no
  `width`.
- A `RefractionTextarea` starts with two lines, as on the web, where it had three. Pass
  `minLines: 3` for the old height. It has the soft shadow of the other fields, and while it
  can only be read none, and a hint in `mutedForeground`.
- Change `RefractionCallout`: one without a status has no icon of its own. Pass `icon: const
  Icon(Icons.lightbulb_outline)` for the old one. Its icon, and that of `RefractionAlert`,
  is 18 and was 20.
- Change `RefractionCallout` and `RefractionAlert`: the action goes below the text where the
  two do not fit side by side.
- Change `RefractionTabs` and `RefractionSegmentedControl`: in a dark theme the chosen one is
  lighter than its track, where it looked pressed in. Up and down no longer move between tabs
  that stand side by side.
- Change every navigation entry: its text is 14 and was 13, and its corners are those of
  `radiusSm`. A count is as large as on the web, and its edge follows the fill of the entry.
  The names under the icons of a bar at the bottom keep their size when a
  `RefractionNavStyle` of the theme sets another for every entry.
- Change `RefractionBottomNav`: its tabs are links for a screen reader, and without
  `onNavigate` they answer nothing. So do the items of a `RefractionMobileNav` without
  `onSelect`. Both, `RefractionNavbar`, `RefractionSidebar` and `RefractionAdaptiveTabNav`
  have a name, which `semanticLabel` sets.
- Change `RefractionAdaptiveTabNav`: its tabs are 44 high in a narrow window, and were 52.
- Change `RefractionSidebar`: it is 256 wide, and 64 with icons only; `width` and
  `collapsedWidth` set another. It has the fill of the page and not of a card, items are 36
  high under a mouse and 44 under a finger, and a section without an item to show is left out.
- Change `RefractionNavbar`: its content is at most 1280 wide, the links start the bar where
  it has no logo and end it where it has no actions, and the icon of the menu is 24.
  `RefractionNavbarStyle.maxWidth` sets another width.
- Deprecate `barColor` and `barWidth` of `RefractionNavItemStyle` for `indicatorColor` and
  `indicatorWidth`.
- Change a compact `RefractionActionListItem` on a phone: it is at least 44 high, where a
  row of one line was 37.
- A `RefractionFeedbackDialog` says that the feedback could not be sent when `onSubmit`
  throws, in the words of `errorMessage`; it said nothing. Its Cancel button is outlined,
  its comment field at least 112 pixels high, its title as high as that of every dialog,
  and the thanks 16 pixels. The comment has the focus when it opens, and the buttons get it
  along the way.
- `RefractionShortcutsDialog` is as high as its list, its title is 18 px, its search 44 px
  high, and a cross at its top end closes it in place of a Close button at its bottom.
- Change `RefractionTimePicker`: its list opens around the time it has and is at least 160
  wide, the field has the soft shadow of every other field, and a color in `messageStyle`
  goes before `invalidColor`.
- `RefractionSearchBar` calls it `loading`. `isLoading` still works and is deprecated.
- The spinner of a `RefractionSearchBar` with `onSearch` also shows while a pause in the
  typing is waited for. The button that clears it comes after it.
- `RefractionCarousel`: the dots stand 24 apart instead of 16, so that a finger finds one;
  with fewer than two pages there are no arrows and no dots; `onPageChanged` is called as a
  move begins, and only with the page asked for, not with those passed on the way.
- `RefractionPopover` is 288 px wide with 16 px around its content, opens under the middle
  of its trigger, and moves the focus into it. For the look it had: `align:
  RefractionPlacementAlign.start` and `RefractionPopoverStyle(width: 250, padding:
  EdgeInsets.zero)`.
- `RefractionSortableList` has the measures of the one on the web: rows have 12 pixels at
  the sides and 8 above and below instead of 8 and 4, and are 46 high with one line of text.
  The grip is a square of 28 with a larger icon, and is filled under the pointer.
- Change `RefractionSlotPicker`: `onChange` is called once there is a day and a time, and no
  longer with an empty `slot` for a day alone, which `onDaySelected` tells. The times are 40
  high and, on a phone, 44, with the corners of a button; the two lines of a day are 4
  apart.
- Tooltips, the names of controls without a text among them, are filled with `primary` and
  have no edge, with 10 × 6 px around the text in place of 12 × 8. For the look they had:
  `RefractionTooltipStyle(background: colors.popover, foreground: colors.popoverForeground,
  borderColor: colors.border, borderWidth: 1)`.

- Change `RefractionMarqueeStrip`: its label is 12 high instead of 11 and stands on the line
  of the items, and a moving item fades 32 in from the ends instead of 24.
- Change `RefractionAppShell`: its sidebars are 256 wide, and 64 when collapsed, where they
  were 280 and 72. A sidebar beside the page has a fill and a line of its own. The widths
  can be set as before.
- Change `RefractionAppShellState.toggleLeftSidebar`: beside the page it collapses and widens
  the sidebar, and it only did something in a narrow window before. A drawer that is open is
  closed when the window gets wide.
- When a `RefractionForm` is submitted with a value that is not valid, move the focus to
  the first such field and scroll to it.
- Deprecate `borderWidth`, `borderRadius`, `padding`, `gap` and `textStyle` of
  `RefractionFormStyle` for `errorBorderWidth`, `errorBorderRadius`, `errorPadding`,
  `errorGap` and `errorTextStyle`. They set the look of the error only.
- Change `RefractionCollapsibleRail`: over the page it has a fill and a text colour, for a rail
  that has none, and on a phone its round button can be pressed 10 beside it. In the tertiary
  tone the line around that button is fainter.
- `RefractionKanbanBoard`: the button that adds a card stands right below the cards of its
  column, not at the foot of the board. The bar under a title is 2 pixels nearer to it, and
  a note has a little more room inside.
- `RefractionKanbanCard`: a clickable card has a stronger outline under the pointer, and its
  focus ring stands 2 pixels off its edge as around every other control.
- `RefractionKanbanColumn` without a board keeps the `cardGap` of its style between its
  children. Take out a gap of your own.
- `RefractionEmojiPicker` is the one of the web: Recent is a group above the smileys and
  no tab of its own, the names of the groups stay in view, the tabs are hidden while
  there is a search, and the whole of it is 360 high. A cell is 36 wide with no gap, and
  an emoji you pick shows under Recent at the next change of category or search. The
  words are "Search emojis...", "No emojis found" and "Recent".
- `RefractionEmojiPicker` with `onStickerSelect` has the starter stickers. `stickerSets:
  const []` leaves the tab out.
- `RefractionEmojiPicker.width` and `.emojiSize` can be null, which leaves them to the
  theme. `stickers` still works and is deprecated: use `stickerSets`. So is
  `RefractionEmojiPickerStyle.gridHeight`: use `height`.
- Change `RefractionBreadcrumbs`: 6 stand beside a separator and not 8, the current page is
  medium and not semibold, and its lines are closer. Without `onNavigate` the steps are
  plain text, where they were links that did nothing. A screen reader calls the trail
  "Breadcrumb", which `semanticLabel` changes, and says which step is the current page.
- Give a `RefractionInlineEditor` whose text is only shown a fill and an outline, and not
  only under the pointer: a touch screen has none. Its text has more room, its toolbar
  smaller buttons in the muted color, Cancel no outline, and it lies on a soft shadow
  while editing.
- Deprecate `iconColor` of `RefractionInlineEditorStyle` for `actionForeground`.
- `RefractionGifPicker` has its tabs as wide as the picker and as high as those of the
  web. `maxResultsHeight` still works and is deprecated: use
  `RefractionGifPickerStyle.maxHeight`.
- Change `RefractionTableOfContents`: the lines of a long entry are closer, and it takes less
  room after its text. Without `onActiveIdChange` its entries are disabled, where they were
  links that did nothing. A screen reader calls it "Table of contents", which
  `semanticLabel` changes.
- Change `RefractionPageHeader`: the actions stay beside the text as long as that has 256
  pixels, where they moved below it in every header narrower than 480. More actions than
  fit there go below it together, and no longer pile up beside it. The letters of the
  kicker stand closer.
- Change `RefractionPaneHeader`: the title and subtitle stand on lines of 20 and 16 pixels,
  and the fill of a title that is a button fades in. Its `height` is no longer a constant
  of the widget but the one of the style where none is given.
- Change the look of `RefractionEventCalendar`: its lines have the color of its border, the
  half hours have dashed lines, its title is a small title and its buttons have their
  default size, event titles are of medium weight, the line across the current time has the
  color of destructive text, and a new event is drawn with a dashed outline.
- Change `RefractionEventCalendar` to show the category of an event that lasts whole days
  where there is room.
- Change `RefractionEventCalendar` to write dates in the language of the app, and times on
  the 24-hour clock where the device asks for it, unless its `labels` have other ways.
  English dates are as they were.
- Change `height` of `RefractionEventCalendar` to be null unless given: its default of 560
  can now be set for a whole theme with `gridMaxHeight` of its style.
- `RefractionVoiceNote`: a note that cannot be played has an outline of
  `destructiveText` at half its strength in place of a full `destructive` one, with a
  smaller filled icon; the loading sign is the library's spinner; the focus ring stands
  2 off the waveform. `rate`, `rates` and `onRateChanged` are deprecated: use
  `playbackRate`, `playbackRates` and `onPlaybackRateChanged`.
- Change `RefractionFooter`: 32 pixels of room above and below and 16 at the sides instead
  of 48 and 24, columns that share the width evenly and stand two abreast on a phone, and
  "© 2026 All rights reserved." as the text of a footer without `copyright`. The room at
  its sides counts in `RefractionFooterStyle.maxWidth`.
- A `RefractionCommandInput` grows with its text, and Enter makes a line break in it while
  no word with a trigger is being typed. Its popover opens by typing and not by a caret
  that moves, stays closed after Escape until more is typed, closes by a press or the
  focus going elsewhere, is 4 below the field and above it where there is more room.
  `onChanged` is no longer called when only the caret moves.
- Change `RefractionSkipToContent`: it is as high as a field instead of 12 pixels of room
  above and below the label, takes the theme's motion curve, waits above the screen by its
  whole height however far it stands from the edge, and is a link for a screen reader.
- Deprecate `RefractionSkipToContentStyle.inset`: use `offset`.
- Change `RefractionDropdownMenu`: without a `width` it is as wide as its trigger and its
  rows, and 160 at least, where it was 220. It lines up with the start of its trigger, 4 px
  below it. A trigger that is a button of its own opens it too.
- Change the least width of a `RefractionContextMenu` from 200 to 160.
- Change the check and the dot of a chosen menu row to the colour of its words, and the
  room before a shortcut to 16. `RefractionMenuStyle.indicatorColor` sets another colour.

- Add `xs`, `iconSm` and `iconXs` to `RefractionButtonSize`. A `switch` over it needs them.
- Change the spinner of a `RefractionButton`: it is a ring of the size of an icon, 16, with a
  faint track, the button is dimmed meanwhile, and a long `loadingLabel` ends in an ellipsis.
- Change the outline variant of every button: it has the fill of the page, like a field
  beside it, and was see-through. `background: Colors.transparent` for that variant in a
  `RefractionButtonStyle` brings it back.
- Change the focus ring of buttons, icon buttons, split buttons and call controls: it stands
  2 outside the button in place of inside it. In a `RefractionInputGroup` it stays inside.
- Change `RefractionBadge`: its line of text is 16 high for every font size, and its words
  are of weight 500 unless they name a status. An `outline` badge is 1 narrower on each side
  and has the colour `input` around it, as a field has. The dot or icon of a
  `RefractionStatusBadge` stands 2 nearer to the edge.
- Change `RefractionColorChip`: it is 22 high, with an outline that takes room of its own.
  One with `onEdit` is no higher than the others, and a finger still has 44. The pencil is
  fainter until the chip is pointed at, and where there is no room the hint is cut before
  the label. A screen reader hears "label, hint".
- Change `RefractionKeycap`: held down it looks held down also while it is highlighted, and
  the room before the word for its side goes with the size of its text.
- Change the corners of the keys in a shortcut to the theme's less 2, and at most 6. They were
  half of the theme's.
- `RefractionKeyboardShortcut` is `RefractionShortcutBadge` now. The old name still works and
  is deprecated. Both read `Mod`, `Cmd`, `Option`, `Esc` and other common words as the keys
  they mean, in any case.
- The label of a `RefractionStatusIndicator` and a `RefractionPresenceIndicator` is 20 high,
  where it was 21.
- Change `RefractionSocialAuthButton` while `loading`: its words stay beside the spinner,
  which has the size of the provider's mark. The "Last used" badge is 18 high.
- Change the menu of a `RefractionSplitButton`: it is as wide as its rows and at least 160,
  where it was 220. `menuWidth` can be `null` and is the least width.
- Change `RefractionSocialAuthRow`: in one column its buttons are as wide as the row. Its
  `breakpoint` can be `null` and is then twice the least width of a button and the gap,
  480 as before.
- Change `RefractionFileCard`: its buttons stand 8 from its edge instead of 14, its text is
  a little tighter, and an upload without `progress` shows a soft light across the bar,
  where a part of the bar ran along it. A kind that `labels.kinds` leaves out has its
  English name instead of none.
- Change the options of a `RefractionRadioGroup`: their text has the weight 400 instead of
  500, and stands 8 from the circle instead of 12. `RefractionRadioGroupStyle` sets both.
- Change `RefractionRadioGroup`: an option is as wide as the group, so a press beside a
  short text chooses it too, and a finger between two options gets the nearer one.
- Change `RefractionChecklist`: a description stands 2 below its label.
- Change `RefractionSegmentedControl`: without a value nothing is chosen, where the first
  segment was. Its segments stand 4 apart, a row that is too long scrolls and no longer
  cuts its labels, and the focus ring lies on the edge of a segment. `segmentGap` of its
  style sets the room.
- Change `RefractionSlider`: an arrow key moves it by one `step`, or by a hundredth of its
  range, where it was 5 or 10 percent. It is 20 high, and 40 under a finger, also in a
  taller box. The halo around its thumb is `thumbShadowHover` and `thumbShadowActive` of
  its style, 5 and 7 wide.
- Change `RefractionRatingScale`: its points have the corners `radiusMd` instead of
  `radiusSm`, and 10 of room at the sides instead of 8, or 6 in a small one.
- Change `RefractionSwatchPicker`: its tick has round ends and an edge of its own, the line
  around a swatch is fainter, and the focus ring stands outside the ring of the chosen one.
- Change `RefractionSelect`, `RefractionCombobox` and `RefractionMultiCombobox` to have the
  soft shadow of the other fields, and to keep their fill while disabled. The list of a
  select is at most 384 high, where it was 320, and that of the multi combobox 384, where
  it was 288.
- Change the words of a `RefractionSelect` without a `placeholder`: it says "Select an
  option", where it was empty.
- Change `RefractionCombobox`: its words are "Select…", "Search…" and "No results.", its
  search box has no icon, and its list is at least 160 wide. What is typed is searched
  without the spaces around it.
- Change `RefractionMultiCombobox`: the line that no more can be chosen has no rule below
  it, its list is at least 160 wide, and the text goes on beside the last chip, where it
  began a new line below several lines of chips.
- Change a key that is held down in a `RefractionSelect`, `RefractionCombobox` or
  `RefractionMultiCombobox`: it opens the list or chooses once.
- Deprecate `onValueChange` of `RefractionSegmentedControl` and `RefractionRatingScale` for
  `onChanged`, `defaultValue` of `RefractionRatingScale` and `RefractionMultiCombobox` for
  `initialValue`, and `gap` of `RefractionRatingScaleStyle` for `itemGap`.
- Deprecate `activeColor` and `inactiveColor` of `RefractionSlider`, for `activeTrackColor`
  and `inactiveTrackColor` of its style, and `haloColor` of `RefractionSliderStyle`, for
  `thumbShadowHover` and `thumbShadowActive`.
- Change `RefractionMediaFrame`: its corners are a step smaller, and its label has 2 above
  and below instead of 1 and figures of one width.
- Change `RefractionDeviceFrame`: a screen reader takes it for one picture, called by
  `semanticLabel`, and no longer reads what is on its screen. Text and icons on the screen
  have the colour that is read there. The notch and the home indicator are a few pixels
  shorter.
- Change `RefractionBrowserChromeMock`: a screen reader calls it "Browser preview", or by
  `semanticLabel`. Its status is 20 high, and the dot of a recording breathes: a test that
  waits with `pumpAndSettle` needs reduced motion there.
- Change `RefractionBrandNetworkCell`: a screen reader reads its domain once and no longer
  adds "Brand Cell". The outline of the current one and the focus ring stand outside of the
  cell, and its glyph is bolder.
- Change `RefractionStickyNote`: its shadow grows while it is dragged. A `child` of your own
  has the text style and the icon colour of the note, and its field is called "Note" by a
  screen reader.
- Change `RefractionStatGrid`: from three stats in a row it goes to two before it gets to
  one, by the room it has itself. A stat is never narrower than 192 until there is one in a
  row; `RefractionStatGridStyle(itemWidth: ...)` sets that. Figures have one width.
- Change `RefractionPinnedBar`: its buttons go under the message where they would leave it
  less than 128, and no longer in every bar narrower than 480. With a mouse they stand
  closer together. The pin and the toggle stay beside the message.
- Change `RefractionFileUpload`: the drop zone no longer says "Any file type is supported".
  It names what it takes where you give `accept` or `maxSize`. Its default text has no
  tooltip that repeats it, and `tooltipMessage` can be null. The icons are outlined, the
  rows are a little lower, and a failed file without an `error` says "Upload failed".
- Change `RefractionCommand`: its list is 300 high at most, and no more than half the
  window, where all of it was 400. `maxHeight: 400` brings that back, and
  `RefractionCommandStyle.listHeight` sets the height of the list alone.
  `RefractionCommand.maxHeight` and `RefractionCommandItem.icon` can be null now.
- Change `RefractionCommandMenu`: the arrows go on from the last command to the first and
  back, as in `RefractionCommand`.
- ResizableLayout: the panels meet at the line between them, as on the web; they stood 8
  apart. `dividerExtent` in its style brings the room back. The line is easier to grab under
  a finger: 24 wide, over the panels
- ResizableLayout: a line follows a finger at once inside a page that is swiped or scrolled
  along the same axis
- `RefractionFileTree`: a row is 28 high (was 32), and 44 on a phone or a tablet, and its
  name has a line height of 1.375. Without a `selectedId` the tree shows the row that was
  chosen last as selected. Enter and Space on a folder also select it, as a press does. A
  node with `children` is a folder without `isFolder: true`.
- `RefractionCommandDialog`: its list is at most 300 px high, or half the window (the
  whole palette was at most 420); `RefractionCommandStyle.listHeight` and `dialogHeight`
  say otherwise. The filters go on in a second row instead of scrolling sideways, with a
  smaller tick, and are one stop of the Tab key: the arrows, Home and End move and choose
  there. The filter that was chosen still is when the palette opens again. Without
  `recentItems` it remembers the last five results that were chosen and shows them under
  "Recent"; `maxRecentItems: 0` turns that off.
- `RefractionFloatingPanel`: its handle has the web's fill and dots under the pointer and
  is not smaller or larger with the theme's controls, the button that folds it is 32 px
  instead of 40, and the header has the colour of text on a card. It glides for 200 ms.
- Change `RefractionLiveCursors`: a person keeps their colour when others come and go, a
  cursor glides to its new place, and its name stands to the right in right-to-left text.
  A screen reader no longer reads them.
- Change `RefractionLiveCaptions`: it draws nothing before the first caption, where it said
  "Waiting for captions...", and is at most 672 wide, in the middle.
- Change `RefractionPreCallLobby`: the bars of the level are 6 to 20 high, and the corners of
  the picture are the theme's `radiusSm`. The names for a screen reader are "Device setup",
  "Turn camera off" and "Mute microphone".
- Change `RefractionIncomingCallCard`: the avatar is 64 and was 72, the icons 16 and were 18,
  and the buttons have 16 at their sides, where it was 12. The ring at rest is thin, and the
  card over a page fades in from above.
- Change the initials of `RefractionSpeakingOrb` to those of a `RefractionAvatar`, 24 high.
- Change `RefractionVoicePill`: its mute button is called "Mute voice", is filled while it is
  on and says so. The label is not dimmed then, the pulse takes 1.4 seconds, and the `Start`
  and `End` positions follow the direction of the text.
- Change `RefractionSlideViewer`: it is at most 896 wide, with 20 at its sides and lines 1.625
  apart. `size: RefractionSlideViewerSize.full` fills its place. Its buttons are called
  "Previous slide", "Next slide" and "Toggle bookmark", and it reads "Slide 2 of 3: lesson
  slide".
- Change `RefractionImageViewer.show`: it fills the window on every screen. From 600 pixels up
  it had 32 around it, so a press beside it no longer closes it.
- Change a `RefractionCallControlButton` with `pressed`: a screen reader says that it is on or
  off, as of a `RefractionIconButton`, and no longer that it is selected.
- Change `RefractionMascot`: it stands still unless you give it an `animation`, as on the
  web. `animation: MascotAnimation.float` moves it as before, and `bounce` lets it jump. It
  still blinks, and its arm waves in `wave`. Its colours follow the mood: `think` is purple
  and `wave` is orange. Its lines are a little thinner, and it fills a little more of its box.
- Change `SkeletonShape.rectangular` to square corners. A `RefractionSkeleton` without a
  `shape` is a rounded block, and so is the new `SkeletonShape.rounded`. A `switch` over the
  enum needs it. A skeleton fades to half its colour and back, where it began at 40%.
- Change `RefractionProgressDisplay`, `RefractionRadialGauge` and `RefractionMasteryBar`: a
  new value is reached in 300 milliseconds. `duration` in the style of each sets the time.
- Change `RefractionRadialGauge`: it shows one decimal at most and none that is 0, so 2.96 is
  "3" and no longer "3.0". The value and the second label shrink to fit in the ring.
- Change `RefractionLiveLevelBars`: a silent row shows dots, where it showed nothing. It and
  `RefractionLevelBars` run from left to right in every language, as time does.
- Change `RefractionSteps` with `orientation: Axis.horizontal`: the steps share the width, the
  text stands below the circle, and the line runs between the circles. The title of a step is
  a heading of level 4 for a screen reader; `headingLevel` changes that, and `null` leaves it
  out.
- Change `RefractionNumberedSteps`: 20 between the cards, where it was 24, and 12 below the
  number, where it was 8. Four steps with room for three in a row are two rows of two. A
  screen reader hears a list, and "01" where it heard "Step 01". `gap` can be `null`.
- Change `RefractionWizard`: vertical steps are 36 apart, where it was 24. Horizontal ones are
  at least 88 wide, scroll where they do not fit, and keep the current one in view.
  "(Optional)" is 2 below its label.
- Change `RefractionTimeline` with `RefractionTimelineOrientation.horizontal`: the events
  share the width and are at least 120 wide, where each was 150.
  `RefractionTimelineStyle(itemWidth: 150)` sets another least width.
- Change the size of the initials of a `RefractionAvatar` to the web's: 10, 12, 14, 16 and 20
  in one of 24, 32, 40, 48 and 64. They were 0.4 of its size.
  `RefractionAvatarStyle(textStyle: …)` sets one of your own.
- Change `RefractionAvatarGroup`: the avatars overlap by 2, 4, 6, 8 or 12, by their size, where
  it was 12 in every one. `overlapSpacing: 12` brings that back. The dots of `presence` show.
- Change `RefractionAnimatedText` with `RefractionTextAnimationType.typewriter`: the whole text
  has its place from the start, so a word that is half typed does not change its line. A widget
  test that looks for the text finds all of it at once.
- Change the marks of a `RefractionHighlightText`: they have rounded corners, are as high as
  the letters and reach 1 past them. `RefractionHighlightTextStyle` sets that.
- Change `RefractionMarkupText`: code has a rounded fill around it, and a mention is as high as
  its letters with 0.25 of their size at its sides, where it was 4.
- Change `RefractionJumpToLatest`: it slides by 8 as it comes and goes, where it was a fifth of
  its height.
- Deprecate `gap` of `RefractionNumberedSteps` for that of `RefractionNumberedStepsStyle`, and
  `target` of `RefractionJumpToLatest` for `jumpTo`.
- Deprecate fields of styles for the words of the web: `lineGap` of `RefractionSkeletonStyle`
  for `textGap`, `gap` of `RefractionStepsStyle` for `indicatorGap` and of
  `RefractionTimelineStyle` for `markerGap`, `presenceGapColor` and `presenceGapWidth` of
  `RefractionAvatarStyle` for `presenceBorderColor` and `presenceBorderWidth`, `gapColor` and
  `gapWidth` of `RefractionAvatarGroupStyle` for `borderColor` and `borderWidth`, `focusColor`
  and `focusWidth` of `RefractionMarkupTextStyle` for `focusRingColor` and `focusRingWidth`,
  and `lineColor` and `lineWidth` of `RefractionMascotStyle` for `borderColor` and
  `borderWidth`.
- `RefractionCookieConsent`: "Always on" is a filled badge, which is readable on a fill of
  your own. Its settings have the buttons side by side only from 568 pixels, as its first
  view does. On a phone with a home bar it keeps the larger of its margin and that room,
  not both. The line under the link to the policy is solid, and thicker under a mouse.
- `RefractionInstallPrompt`: on a phone with a home bar it keeps the larger of its padding
  and that room, not both. Its lines are 1.375 high.
- `RefractionPricingCard.cta` can be null: code that reads it as a `String` needs a `!` or a
  default.
- The features of a `RefractionPricingCard` are 10 apart, and as far from their ticks (were
  8).
- The send and stop buttons of `RefractionComposer` are filled discs with an arrow up
  and a square (they were a tinted paper plane and a red square). With nothing to send
  the disc is quiet. The arrow no longer turns around from right to left.
- `RefractionComposer` grows to 6 lines before it scrolls (was 5), says "Pasted text was
  trimmed to fit the length limit", and has a fainter tint behind an error.
- A class that implements `RefractionComposerStrings` needs `editingLabel` and
  `cancelEditLabel`; one that extends it has them.
- `RefractionComposerStyle.iconColor`, `sendColor` and `stopColor` are deprecated: use
  `actionForeground`, `sendBackground` and `stopBackground`.
- `RefractionRichChatInput` and its style are deprecated: use `RefractionComposer`,
  which has a send button, files, mentions and replies as well.
- RefractionLanguageSelector and RefractionVersionSelector keep the choice themselves when
  they are given no `value`: they told `onChanged` and went on showing the placeholder.
- RefractionLanguageSelector is at least 160 wide and RefractionVersionSelector 140, where
  there is the room, and their lists are at most 240 high instead of 320. Under a narrow
  field the list of languages is 160 wide instead of 200.
- RefractionLocationSelector offers 56 countries and 48 languages when it is given none, the
  same as on the web. It offered two of each. Pass `countries` and `languages` to offer
  fewer.
- RefractionLocationSelector stacks its fields as soon as one has less than 192 for itself,
  so with a wider `gap` earlier than at 400.
- Change `RefractionCodeBlock`: its header is 40 high and was 36, its corners are
  `radiusLg`, 14 stand above and below the code instead of 12, and its lines are 1.625
  apart instead of 1.5. Many more languages are coloured. Code runs from left to right on
  every page, as it does in a terminal, a diff, an editor and a log.
- Change `RefractionMarkdownRenderer` to the look of the web's: its text is 16 and was 14,
  with lines 1.625 apart, the room between two blocks goes by their kind, a quote is
  muted, code is coloured, and it is as wide as there is room. `size:
  RefractionMarkdownRendererSize.sm` is the smaller text. HTML in it is shown as text, and
  a picture at an address that is not a web address shows its words.
- `refraction_ui` does not depend on `flutter_markdown` any more.
- Change `RefractionTerminal`: its lines are 1.625 apart instead of 1.5, 14 stand above
  and below them instead of 12, a long command goes on beside its prompt, and copying
  leaves the prompt out. `ariaLabel` still works and is deprecated: use `semanticLabel`.
- Change `RefractionTestResults`: the words "expected" and "actual" are muted and are not
  copied with the value, and a failure has the tint of the theme's destructive text.
- Change `RefractionCodeEditor`: Tab indents, and Escape and then Tab leaves it. Its lines
  are 1.6 apart, it is at least 200 high and was 180, its header is 36 high and was 32,
  and it has the soft shadow of the other fields.
- Change `RefractionDiffViewer`: it shows two columns where it has 560 of room, and one
  below that, with tabs and a status bar when it is given files. It has no outline and no
  round corners of its own, so put it in a box for them. Lines are 20 high and the list of
  files is 220 wide, where it was 240. `RefractionDiffViewerStyle.ringColor` still works
  and is deprecated: use `focusRingColor`.
- Change `RefractionEditorStatusBar`: a screen reader hears a segment that changes, and a
  segment with an empty value is left out.
- Change `RefractionContentProtection`: while it stops copying, Ctrl+C and Ctrl+X, or
  Command on an Apple keyboard, do nothing in a text field inside it either. The words of
  its watermark are 14 and were 13, and stand further apart. `preventSelection` still
  works and is deprecated: use `disableCopy`.
- `RefractionLogger` is `RefractionLogViewer` now, and `RefractionLoggerStyle` is
  `RefractionLogViewerStyle`. The old names still work and are deprecated. Its copy button
  says in its own place that it copied, and no longer in a snackbar.
- Change `RefractionRichEditor`: it is at least 128 high, where it had three lines, its
  buttons are 32 instead of 40 and in the muted colour, lines are 1.625 apart, and an
  empty one says "Start typing...". `minLines: 3` and `placeholder: null` bring those two
  back. A button takes its format away again where the text has it, a heading, a quote or
  a list goes to the start of the line, and Link selects the address to type.
  `RefractionRichEditorStyle.iconColor` still works and is deprecated: use
  `actionForeground`.
- A file in a `RefractionChatBubble` shows the download mark only with
  `onAttachmentTap`, as there is nothing to fetch without it. The same holds for
  `RefractionChatAttachmentView` and its `onTap`.
- Change `RefractionLineChart`, `RefractionBarChart` and `RefractionPieChart`: a pointer, a
  tap or the arrow keys show the value of a point, a bar or a slice, with commas between the
  thousands, and the keyboard has a focus ring. The bars take a little less than two thirds
  of the plot by default, and their names stand nearer to them.
- Change `RefractionPieChartDataPoint.color` and `RefractionBarChart.barSpacing` to be
  nullable. A slice without a colour takes one of the theme's. Code that reads them needs a
  `!` or a default. `RefractionLineChart.fillArea` still works and is deprecated: use `area`.
- Change `RefractionSeriesLineChart`: it runs from left to right in a right-to-left page too,
  and leaves out only the labels that would meet. The numbers have at least 40 beside the
  plot, so charts under one another start at one line. Its tooltip is not cut off in a short
  chart, and a long name in it ends in "…".
- Change `RefractionFlowEditor`: it has a frame, as `RefractionGraphView` has. In a page that
  scrolls, where neither could be drawn, the editor is 384 high and the graph 320.
- Change `RefractionInfiniteCanvas`: a screen reader calls it "Canvas" and not "Infinite
  canvas", the wheel zooms with `pan: false` too, and the button that shows everything
  works without `contentBounds`, by the size of the child. Its zoom buttons are quieter,
  and `RefractionFlowEditor` and `RefractionGraphView` have the same ones.
- Change `RefractionWaveform`: one that is drawn from `intensity` is as loud as asked, where
  a low one was much too quiet, and rings in a see-through colour stay as see-through.
- Change `RefractionFunnelChart`: the lines of its text are a little tighter.

New:

- Add `height`, `offset` and `duration` to `RefractionSkipToContentStyle`.
- Add `year` to `RefractionFooter` for the default copyright text, and `duration` to
  `RefractionFooterStyle`.
- Add `height` and `duration` to `RefractionPaneHeaderStyle`: a theme sets the height that
  the panes of a split view share.
- Add `fullWidthActions` to `RefractionPageHeader`: on a phone the actions stand below the
  text and fill its width.
- Add `borderRadius` and `duration` to `RefractionTableOfContentsStyle`.
- Add `pathname`, `labels` and `maxItems` to `RefractionBreadcrumbs`: a trail from the path of
  the page, with names of yours, and a long one shortened.
- Add `overlayBackground`, `overlayForeground`, `duration`, `toggleSize` and
  `toggleBorderRadius` to `RefractionCollapsibleRailStyle`.
- Add `RefractionAppShellHeader`, `RefractionAppShellContent` and
  `RefractionAppShellMobileNav`, the header with the button for the drawer, the page with
  its margins, and the bar at the bottom of a phone. `RefractionAppShell` takes that bar as
  `mobileNav`, and `RefractionAppShell.layoutOf` says what the shell shows.
- Add `tabletBreakpoint`, `leftSidebarCollapsible`, `leftSidebarCollapsedOnTablet` and
  `onLeftSidebarCollapsedChanged` to `RefractionAppShell`, and `RefractionAppShellStyle`
  fields for everything it draws.
- Add `RefractionPageShell`, a page with a bar, sections and a footer, and
  `RefractionAuthShell`, a page to sign in with a card.
- Add `RefractionMobileNavMenu`, a button and the panel of links it opens in the page, with
  `RefractionMobileNavTrigger`, `RefractionMobileNavContent` and `RefractionMobileNavLink`.
- Add `variant` to `RefractionNavbar`: `solid`, `blur`, `gradient` or `transparent`. Its
  style takes `gap`, `iconGap`, `iconSize` and `menuShadow`.
- Add `items` to `RefractionTabs`, with an icon and an `enabled` for each, and an
  `orientation` for tabs that stand one below the other.
- Add `children` and `roles` to `SidebarItem`, for items below an item and items that only
  some people see, and `userRoles` to `RefractionSidebar`.
- Add `showLabels` to `RefractionBottomNav`, `iconSize` to the style of every navigation, and
  `duration` to `RefractionNavStyle`.
- `dart run refraction_ui:refraction show button` says what the component is called in React,
  or why it is not there.
- Add `RefractionRichClipboard`, which an app extends to read images from the clipboard in
  its own way, and `ComposerClipboardImage.pasted`, which names an image by its place.
- Add a style for each widget, such as `RefractionButtonStyle` and `RefractionCardStyle`.
  Give it to one widget as `style`, or to all of a kind with `componentStyles` in
  `RefractionThemeData`. What it leaves out comes from the theme.
- Add `motionDuration`, `motionCurve`, `borderWidth`, `focusRingWidth` and
  `disabledOpacity` to `RefractionThemeData`.
- Add `buttonRadius`, `badgeRadius`, `avatarRadius`, `cardPadding`, `cardShadow`,
  `dropdownShadow`, `dialogShadow`, `buttonShadow` and `overlayOpacity` to
  `RefractionThemeData`, the tokens that the web has.
- Add `headingWeight`, `headingLetterSpacing` and `headingLineHeight` to
  `RefractionTypography`, for all three headings at once.
- Add `overlay` to `RefractionColors`, and the colours of a sidebar: `sidebarBackground`,
  `sidebarForeground`, `sidebarPrimary`, `sidebarPrimaryForeground`, `sidebarAccent`,
  `sidebarAccentForeground`, `sidebarBorder` and `sidebarRing`. `RefractionSidebar` and the
  sidebars of a `RefractionAppShell` have them. One that is left out is the colour that has
  its name without `sidebar`.
- Add `RefractionThemeProvider`, which holds a light and a dark theme and the choice between
  light, dark and the system's. `RefractionThemeProvider.of(context)` tells and sets it, and
  `onModeChanged` lets an app keep it.
- Add `RefractionThemeToggle`, the control for that choice, as three segments or as a button
  with a menu. `labels` puts it in another language.
- Add `showLabel` to `RefractionSegmentedControlItem`: `false` shows the icon alone, and a
  screen reader still says the label.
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
  label, and it stands still under reduced motion. `size` is a number, and `sizeName` one of
  the web's sizes (`RefractionSpinnerSize`).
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
- Add `headingLevel` to `RefractionSectionHead`.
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
- Add `presets` to `RefractionDatePicker`: one-press dates such as those of
  `RefractionDatePreset.defaults()`, Today, Tomorrow and Next week.
- Add `initialValue`, `onClear`, `onInvalidChanged` with a `RefractionDateInvalidReason`,
  `invalidMessage`, `enabled`, `readOnly`, `semanticLabel`, `chooseDateLabel`, `timeLabel`
  and `presetsLabel` to `RefractionDatePicker`, and `readOnlyBackground`,
  `readOnlyPlaceholderColor`, `hoverIconColor`, `width`, `messageStyle`, `gap` and
  `disabledOpacity` to its style.
- Add `month`, `disabledDates`, `allowDeselect`, `initialSelectedDate`,
  `initialSelectedDates` and `initialSelectedRange` to `RefractionCalendar`, and
  `hoverRangeBackground`, `selectedFontWeight`, `todayFontWeight` and `disabledOpacity` to
  its style. The arrow keys skip days that cannot be chosen.
- Add `RefractionMessageRow`, a message with its writer, time, quote, state and footer, on
  the side of the reader or of others. `continuation` puts the messages of one person
  together. Each `RefractionMessageAction` is in a toolbar for a mouse and the keyboard, and
  in a menu for a finger that is held for `longPressDelay`.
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
- Add `focusRingColor` to `RefractionTableStyle`, the outline of a table that scrolls
  sideways and has the keyboard's focus.
- Add `variant` to `RefractionCard`, with a `subtle` and a `tertiary` tone; `onTap` and
  `isLink`, which make the whole card one button or link; `paddingSize`, the theme's own
  room inside; and `children`, also on `RefractionCardHeader` and `RefractionCardFooter`,
  which leave the room between them. Add `size` and `headingLevel` to `RefractionCardTitle`.
- Add `RefractionCardGridStyle`, and `columns` to `RefractionCardGrid`.
- Add `child` to `RefractionLinkCard`, for content of your own, and `hoverBorderColor`,
  `hoverShadow`, `foreground`, `duration`, `disabledOpacity` and the gaps to its style.
- `RefractionToast.show` gives back a `RefractionToastHandle`, whose `dismiss` closes the
  toast from code. `title` can be left out for a message without a heading, `icon` and
  `showIcon` change or drop the icon of a status, `dismissLabel` names the cross, and
  `Duration.zero` keeps the toast until it is dismissed.
- Add `duration` to `RefractionToastStyle` and `RefractionSnackbarStyle`, `dismissSize` to
  the second, and the colours and the size of the cross to the first.
- Add `page`, `initialPage`, `enabled`, `pageLabel`, `semanticLabel` and `children` to
  `RefractionPagination`. It keeps the page itself without `page`. `currentPage` is
  deprecated: use `page`.
- Add `size` to `RefractionInput`: 32, 40 or 44 high, like the buttons beside it.
- Add `required` and `trailingIcon` to `RefractionInput`, and `disabledOpacity` and
  `readOnlyPlaceholderColor` to its style.
- Add `RefractionInputGroupText` for words that read on into the input, such as "https://",
  and `RefractionInputGroupButton` for a button that is flush with the frame.
  `RefractionInputGroup.semanticLabel` names the whole, and its style has a color for a
  valid and an invalid input, for a row that can only be read, and for the words and
  buttons.
- Add `required` to `RefractionFieldControl`.
- Add `userReacted`, `label` and `reactors` to `RefractionReaction`, and `onToggle`,
  `onAddReaction`, `showAddButton`, `maxVisible`, `showCounts` and `strings` to
  `RefractionReactionBar`: who reacted in a tooltip, a button that adds a reaction, and
  one that shows the rest. `isActive`, `onReactionTapped` and `spacing` are deprecated:
  use `userReacted`, `onToggle` and `gap` of the style.
- Add `cellSize`, `glyphSize` and `iconSize` to `RefractionReactionTrayStyle`.
- Add `onAttachmentTap` to `RefractionThreadView`, which opens a file, and `messageGap`
  and `duration` to its style.
- Add `dismissIcon` to `RefractionLinkPreview`, and `hoverShadow`, `duration`,
  `compactPadding`, `compactTitleStyle`, `siteIconSize` and `siteIconRadius` to its style.
- Add `headingLevel` to `RefractionStepCard` and `RefractionAudienceFeatureCard`.
- Add `collapsedPadding`, `troubleshootingStyle` and `troubleshootingTitleStyle` to
  `RefractionStepCardStyle`, and `foreground` to `RefractionAudienceFeatureCardStyle`.
- `RefractionPasswordInput` is the new name of `RefractionPasswordField`, which still works
  and is marked deprecated. It has `size` and `required`, and `toggleStyle`
  (`RefractionPasswordInputStyle`) for the eye: its colors, focus ring and corners.
- Add `longPressDelay` to `RefractionContextMenu`: how long a finger rests before the
  menu opens.
- Add `duration` and `disabledOpacity` to `RefractionThreadSummaryStyle`.
- Add `RefractionSeparatorTone` and `tone` to `RefractionSeparator`, for a subtle line, and
  `subtleColor` to its style.
- Add `value`, `initialValue`, `onChanged`, `collapsible` and `headingLevel` to
  `RefractionAccordion`, `value` and `enabled` to `RefractionAccordionItem`, and `duration`
  and `disabledOpacity` to its style.
- Add `disabled` to `RefractionCollapsibleTrigger`, for one trigger alone, and `duration` to
  `RefractionCollapsibleStyle`.
- `RefractionDataTable` has rows to select (`selectable`, `selectedIds`,
  `initialSelectedIds`, `onSelectedIdsChanged`, `selectRowLabel`, `selectAllLabel`, and
  `getRowKey` that says what a row is known by), pages (`pageSize`, `page`, `initialPage`,
  `onPageChanged`), three sizes (`size`), a `caption` under it and an `emptyChild`.
  `DataTableColumn.headerCell` draws a header. `filterLabel`, `filterPlaceholder` and
  `sortLabel` are its texts, and its style has `selectedBackground`, `captionTextStyle`,
  `captionPadding`, `captionAlign`, and `sizes` that corrects one size.
- `RefractionOtpInput` takes a `type`, `RefractionOtpInputType.text` for letters and digits,
  and a `size`. `RefractionOtpInputStyle` takes `foreground` and `disabledOpacity`.
- Add `RefractionFloatingReactionsController`, which sends a reaction up and takes it
  off when it has faded, and `RefractionReactionBurst`, one that holds still.
- `RefractionTextarea` takes a `size` and `required`, and its style
  `readOnlyPlaceholderColor` and `disabledOpacity`.
- Add `description`, `closeOnEscape`, `closeLabel` and `scrollable` to
  `RefractionDialog.show`, whose `content` is now optional, and `closeOnEscape` to
  `RefractionSheet.show`. The style classes of both take `foreground`, `gap`, `footerGap`
  and `duration`, that of the dialog a `descriptionStyle`, and that of the sheet a
  `titleGap` and a `radiusSide`. The drag handle of a sheet from the top is at its bottom.

- Add `child` to `RefractionCallout` and `RefractionAlert`, for text with a link in it or a
  list, `titleGap` to their styles, and `headingLevel` and `liveRegion` to
  `RefractionCallout`. Its `description` is optional.
- Add `RefractionAlertVariant.info`. A `switch` over the variants needs a case for it.
- Add `RefractionCalloutVariant.destructive`, the word every other component has.
  `RefractionCalloutVariant.error` is its old name, still works in a `switch`, and is
  deprecated.
- `RefractionListItem.isLink` and `RefractionActionListItem.isLink`: a screen reader says
  that the row leads to another place.
- `RefractionListItemAction`, the button at the end of a list row, whose fill is seen on
  that of the row.
- `RefractionListItemGroup.semanticLabel`, and `multiselectable` for choices of which more
  than one may be taken. Its `kind` can be left out and is then `navigation`.
- `RefractionListItemStyle.foreground`, `pressedBackground`, `selectedSubtitleTextStyle`,
  `emphasizedMetaTextStyle`, `selectedMetaTextStyle` and `actionStyle`.
- `RefractionVirtualListStyle(focusRingColor: …)`, and a `duration` for
  `RefractionVirtualListController.scrollToEnd`.
- `RefractionFeedbackDialog` takes `errorMessage`, and `commentLabel` and `emailLabel`,
  which name its fields for a screen reader. `RefractionFeedbackDialogStyle` takes
  `commentHeight` and `errorStyle`. The email field brings up the keyboard for an address.
- `RefractionShortcutsDialog(includeRegistered:, onOpenChanged:)`: it can list what the
  `RefractionShortcutListener`s on the screen listen for, and tells when it opens and
  closes.
- `RefractionShortcutsDialogStyle`: `top`, `sectionGap`, `alternativeStyle`, `emptyStyle`
  and `close`.
- Add `initialValue`, `readOnly`, `invalid` and `formatDuration` to `RefractionTimePicker`.
  Without a `value` it keeps the time itself. `durationFormatter` still works and is
  deprecated. Its style takes `readOnlyBackground`, `readOnlyPlaceholderColor`,
  `durationColor` and `disabledOpacity`.
- `RefractionSearchBar` takes `results`, a `RefractionSearchResults` of
  `RefractionSearchResultItem`s. The arrow keys move in it and Enter picks, while the focus
  stays in the text.
- `RefractionSearchBar` takes `size`, `disabled`, `readOnly`, `loadingLabel`, `menuStyle`
  and `barStyle`. `RefractionSearchBarStyle` is its look in a theme, before that of an
  input.
- `RefractionInputStyle`, `RefractionTextareaStyle` and `RefractionOtpInputStyle` take
  `sizes`, which corrects one size.
- `RefractionCarousel` starts at an `initialPage`, moves to a `page` you give it, takes the
  words of a screen reader (`semanticLabel`, `previousLabel`, `nextLabel`, `pageLabel`) and
  dots by the direction of the text (`AlignmentDirectional`); its style has
  `hoverIndicatorColor`, `focusRingColor` and `duration`.
- `RefractionPopover`: `placement`, `align`, `sideOffset` (in place of `offset`, which is
  deprecated), `sheetOnPhone`, `closeOnPressOutside`, `focusOnOpen`, `returnFocus`,
  `onOpenChanged` and `semanticLabel`; `RefractionPopover.close(context)` closes it from a
  button in it; `RefractionPopoverStyle`: `foreground`, `sheetRadius` and `duration`.
- `RefractionSortableList` takes `gripLabel`, `movedLabel` and `semanticLabel`. Its style
  takes `shadow`, `draggingBackground`, `gripHoverColor`, `gripHoverBackground`,
  `gripBorderRadius`, `focusRingColor`, `duration` and `gripGap`, which was called `gap`;
  the old name still works and is deprecated.
- Add `selectedDayId`, `initialSelectedDayId`, `onDaySelected`, `dayLabel`, `timeLabel` and
  `emptyLabel` to `RefractionSlotPicker`, and `slotPadding` and `disabledOpacity` to its
  style.
- `RefractionTooltip`: `placement`, `sideOffset` and `closeOnEscape`; it also shows while
  the keyboard's focus is on its child, and stands clear of a child that is higher than 48
  px. `RefractionTooltipStyle.foreground`.

- `RefractionMarqueeStripStyle.duration`, the time the items take to come round once, in
  place of `speed`.
- Add `hintGap` to `RefractionFieldStyle`: the room between a label beside its control and
  the hint.
- `RefractionKanbanBoard`: `onCardTap` makes a button of every card, `columnHeader` puts
  your own part above the cards, `semanticLabel` names the board, and `labels.more` changes
  the words of the button for the cards left out.
- `RefractionKanbanColumn`: `header` and `onAddCard`.
- `KanbanColumnDef` and `RefractionKanbanCard`: `accentColor`, for a `Color` of the theme
  instead of a hex code.
- `RefractionKanbanBoardStyle`: `columnBorderColor`, `columnBorderWidth`,
  `columnVerticalPadding`, `cardHoverBorderColor`, `moreHeight`, `moreBorderRadius`,
  `moreHoverForeground` and `duration`.
- `RefractionEmojiPicker` takes `stickerSets`, each with a name and an icon, and a
  `stickerRenderer`. `refractionStarterStickerSet()` is the set that comes with the
  package. `RefractionEmojiPickerStyle` has `width`, `height`, `emojiSize` and
  `duration`.
- `RefractionEmojiText` draws the emoji in a text the way the picker does.
- Add `placeholder` and `labels` to `RefractionInlineEditor`, and `height`,
  `actionHoverForeground`, `actionHoverBackground` and `actionBorderRadius` to its style.
- `RefractionGifPicker` takes an `initialTab`, and `reducedMotion` for pictures that do
  not move for anyone. The `title` of a GIF is its tooltip. `RefractionGifPickerStyle`
  has a `maxHeight` and a `minHeight`.
- `RefractionEmojiGlyph` draws one emoji as the web's `EmojiGlyph` does: the picture
  that moves, the one that stands still or the emoji of the platform. It stands on a
  line of text like a letter, and `RefractionEmojiGlyphStyle` sets where.
- Add `foreground`, `halfHourLineColor`, `gridMaxHeight`, `dayWidth`, `dayHeight`,
  `eventBarColor`, `eventHoverTint`, `previewBackground` and `loadingColor` to
  `RefractionEventCalendarStyle`. With `dayHeight` a week of a month is as high as its
  fullest day.
- Add `viewSwitch` to `RefractionEventCalendarLabels`, the name of the switch between the
  views.
- `RefractionVoiceNote.initialPlaybackRate`, the speed to start with where the app does
  not keep it, and `RefractionVoiceNoteStyle.foreground`.
- `RefractionCommandInput` takes a `style` (`RefractionCommandInputStyle`), `focusNode`,
  `disabled`, `invalid`, `textCapitalization`, `onCommandCancel` for a word that is given
  up, and `popoverWidth`, which opens the popover at the caret.
  `RefractionCommandInput.replace(context, text)` puts what is picked in place of the word.
- `RefractionDropdownMenu` takes `align`, `sideOffset`, `onOpenChanged` and a `controller`.
  `alignmentOffset` still works and is deprecated.
- `inset` of `RefractionDropdownItem`, `RefractionDropdownGroup` and
  `RefractionDropdownSubmenu` lines a row up with those that have an icon or a check. A
  submenu can be `disabled`, and a `RefractionContextMenuRadioItem` has a `shortcut`.
- `RefractionMenuStyle` has a `width` and a `destructiveActiveBackground`.

- Add `shortcut` and `action` to `RefractionButton` and `RefractionSplitButton`: keys that
  press it from anywhere on the page, such as `Mod+S`. They do nothing while it is disabled
  or loading, or while a dialog is over the page.
- Add `RefractionShortcutListener` for the keys of a part of your own,
  `RefractionShortcutProvider`, which shows the keys on their controls while Alt is held, and
  `RefractionShortcutHint`. `RefractionShortcutRegistry` knows every shortcut on the screen,
  and `RefractionShortcutAction` the usual keys of common actions.
- Add `RefractionShortcutBadge` with `platform`, to print a shortcut for Apple's keyboard or
  another, and `semanticLabel`, for keys that no text beside them names.
- Add `touchTarget` to `RefractionButton`: a finger has 44 by 44, and nothing is drawn any
  larger. `RefractionButtonStyle` takes `gap` and `disabledOpacity`.
- Add `shortcutHint` to `RefractionIconButton`, the keys that its tooltip shows after the
  label. `RefractionIconButtonStyle.shortcut` styles them.
- Add `isLoading`, `loadingLabel`, `isOpen`, `defaultOpen` and `caret` to
  `RefractionSplitButton`, and `ringGapColor` to its style.
- Add the variants `tertiary`, `positive`, `caution` and `done` to `RefractionBadge`, a
  `size`, and `onPressed`, which makes it a link. Its style takes `sizes`, `shadow`,
  `hoverBackground` and `focusRingColor`.
- Add `RefractionLiveDot.xs`, `sm`, `md` and `lg`, the four sizes of the web, and
  `borderRadius` to its style. `RefractionStatusIndicatorStyle` and
  `RefractionPresenceIndicatorStyle` take a `dotBorderRadius`, and
  `RefractionStatusBadgeStyle` a `paddingStart`.
- Add `size` and `loadingLabel` to `RefractionSocialAuthButton`, `style` to
  `RefractionSocialAuthRow`, and `rowGap` and `rowMinWidth` to
  `RefractionSocialAuthButtonStyle`.
- Add `borderWidth`, `dotBorderRadius`, `washColors`, `foregroundColors` and `dotColors` to
  `RefractionColorChipStyle`: a brand's own colours for the categories.
- Add `duration` to `RefractionKeycapStyle`.
- `RefractionFileCard` takes `icon`; `thumbnail` still works and is deprecated. Its style
  has `pressedBackground`, `iconSize` and `duration`, and the bar glides to its new figure.
- Add `tones` to `RefractionMediaFrameStyle`, the look of one tone, and `devices` to
  `RefractionDeviceFrameStyle`, that of one device. The second also has `scale`
  and `foreground`, and `RefractionDeviceFrame` takes a `semanticLabel`.
- Add `statuses` to `RefractionBrowserChromeMockStyle`, the look of one status, and a colour
  for each dot of the window.
- Add `duration` to `RefractionBrandNetworkCellStyle` and to `RefractionPinnedBarStyle`, and
  `activeShadow` to `RefractionStickyNoteStyle`.
- Add `semanticLabel` to `RefractionStickyNote`, and `next` to `StickyNoteColor`, the colour
  after one.
- Add `variant` to `RefractionStatGrid`, for a card around each figure, `layout`, for the
  label first, `RefractionStatGrid.auto`, for as many `columns` as fit, and `semanticLabel`.
  A `RefractionStatGridItem` takes a `description` and a `tone`, which says whether the
  figure is good or bad news.
- Add `open` to `RefractionCollapsible`. `isOpen` still works and is deprecated.
- `RefractionFileUpload` takes `accept` and `maxSize`, which it names below the title, and
  `labels` for its words in another language. Its style has `iconSize`, `itemGap`,
  `buttonStyle`, `disabledOpacity` and `duration`, and its progress bars glide.
- `RefractionCommandItem` takes `value`, what a search is compared with, and `disabled`,
  and needs no `icon`. `RefractionCommand` and `RefractionCommandMenu` take `filter`,
  `emptyLabel`, `onOpenChanged`, which Escape calls, `showSeparators` and `semanticLabel`.
  `RefractionCommandStyle` sets the edge, the shadow, the height of the list and the colour
  of the line for no results.
- ResizableLayout: `panes` gives a panel its size, its smallest and its largest size in
  pixels or percent (`RefractionPaneSize.px(280)`), and lets it collapse: when its line is
  dragged below half of its smallest size, with the Enter key on the line, or by a screen
  reader's tap. `collapsedSize` leaves a strip of it. `collapsed`, `initialCollapsed` and
  `onCollapsedChanged` tell which panels are closed
- ResizableLayout: a panel that leaves and returns has its size again, and the others keep
  the ratio between them and their state. Give such children a `Key`
- ResizableLayout: `dividerLabels` names each line for a screen reader; `dividerGrabExtent`
  and `dividerDuration` in its style. A layout may have a single panel
- ResizableLayout: `orientation` for `direction` and `onSizesChanged` for `onResize`, as on
  the web. The former names still work and are deprecated
- `RefractionFileTree` takes `initialExpandedIds`, `initialSelectedId`, `onExpandedChange`
  with the ids of all open folders, `onSelectionChange` and `semanticLabel`; a
  `RefractionFileTreeNode` can be `disabled`, and `RefractionFileTreeStyle` has
  `disabledOpacity` and `duration`. `onNodeToggle` and `onNodeSelect` go on working and are
  deprecated.
- `RefractionCommandDialog.initialActiveFilter`, `onActiveFilterChanged`, `allFilter` and
  `initialRecentItems`, and `RefractionCommandDialogItem.icon`, which `leading` was; that
  one still works. A recent item keeps the scope of the group it was chosen from.
- `RefractionFloatingPanelStyle.foreground`, `handleHoverColor`, `handleBorderRadius` and
  `duration`.
- `RefractionCallControls` draws the controls of a call itself, as on the web: give it `mic`,
  `camera`, `screenShare`, `hand`, `reactions`, `captions`, `pip`, `record`, `chat`, `people`
  and `onLeave`. They stand in groups, with counts, and move into "More controls" where the
  bar has less than 600 pixels. `labels` and `icons` change its words and its icons, and
  `children` can be left out.
- Add `RefractionCallControlMenuTrigger`, the button of a device menu beside the microphone
  or the camera.
- Add `button`, `leaveWidth`, `badgeBackground`, `badgeForeground`, `badgeSize`,
  `badgeTextStyle`, `menu` and `sizes` to `RefractionCallControlsStyle`, and
  `disabledOpacity` and `duration` to `RefractionCallControlButtonStyle`.
- Add `RefractionCursor`, one cursor with a name, and `assignCursorColors`, which keeps the
  colours of those who stay. `RefractionLiveCursorsStyle` has a `duration`.
- Add to `RefractionLiveTranscript`: `autoFollow` with a "Jump to live" button, a `side` for
  your own words and those of others (`RefractionTranscriptSide`), entries that are still
  `interim`, and `semanticLabel`, `jumpToLiveLabel` and `interimLabel`.
  `applyTranscriptUpdate` puts a line that has changed in its place. The style has
  `compactPadding`, `compactGap`, `meBackground`, `themBackground`, `bubbleRadius`,
  `bubblePadding`, `interimColor`, `interimDecorationColor` and `focusRingColor`.
- Add `foreground` to `RefractionPreCallLobbyStyle`.
- Add `avatarUrl` and `escapeBehavior` to `RefractionIncomingCallCard`. `imageUrl` and
  `escape` still work and are deprecated. Its style has `haloIdleColor`, `pulseColor`,
  `pulseDuration`, `acceptHoverColor`, `declineHoverColor` and `duration`.
- Add `semanticLabel` to `RefractionAudioRoom`, `duration` to its style and `pulseDuration` to
  `RefractionVoicePillStyle`.
- Add `size` to `RefractionSlideViewer`, with `RefractionSlideViewerSize`, and `duration` to
  its style.
- Add `labels` to `RefractionImageViewer`. `messages` and `RefractionImageViewerMessages`
  still work and are deprecated.
- Add `isLoading`, `loadingLabel` and `openFinishedSteps` to `RefractionWizard`: the main
  button is busy while the answers are sent, and a press on a finished step goes back to it.
  `optionalLabel`, `progressLabel` and `semanticLabel` are its other words, and `stepGap` and
  `stepMinWidth` are in its style.
- Add `enabled` and `status` to `RefractionStepItem`. With `onStepTap`, `enabled: false` is for
  a step that nobody can go to yet, and `status` overrules the place of a step in the row.
- Add `headingLevel` to `RefractionSteps` and `RefractionNumberedSteps`, and `semanticLabel` to
  the latter.
- Add `RefractionStatsGrid` and `RefractionBadgeDisplay`, figures and badges in cards, with
  `RefractionStat`, `RefractionStatColor` and `RefractionProgressBadge`.
- Add `size`, `max` and `semanticLabel` to `RefractionProgressDisplay`: a bar of 4, 8 or 12,
  or a circle of 32, 48 or 64 (`ProgressDisplaySize`).
- Add `shape`, `sizeName` and `semanticLabel` to `RefractionAvatar`, with
  `RefractionAvatarShape` and `RefractionAvatarSize`.
- Add `onOverflowPressed`, `sizeName`, `semanticLabel` and `overflowLabel` to
  `RefractionAvatarGroup`: a press on "+2" can show the others.
- Add `RefractionTimelineItem`, one event of a timeline for a layout of your own, and
  `semanticLabel` to `RefractionTimeline`.
- Add `RefractionAnimatedText.words`, which goes through a list of words, and
  `RefractionTypewriterText`, which types letter by letter behind a cursor.
- Add `query` to `RefractionHighlightText`, one phrase to mark.
- Add `animation`, `sizeName`, `MascotAnimation` and `RefractionMascotSize` to
  `RefractionMascot`. Its `size` can be `null`.
- Add `semanticLabel` to `RefractionMasteryBar`.
- Add `sizes` to the styles of `RefractionSpinner`, `RefractionProgressDisplay`,
  `RefractionRadialGauge`, `RefractionMasteryBar`, `RefractionAvatar`, `RefractionAvatarGroup`
  and `RefractionMascot`: a look for each size.
- Add `codeBackground`, `codeBorderRadius`, `codePadding` and `mentionHoverStyle` to
  `RefractionMarkupTextStyle`, `gap` and `duration` to `RefractionJumpToLatestStyle`, and
  `duration` to `RefractionLevelBarsStyle`.
- `CookieConsentController` takes a `storage` (`CookieStorage`), a `storageKey`, the
  `version` of your policy and `onChanged`, and keeps an answer in the same form as the
  web. `RefractionCookieConsent.labels` (`RefractionCookieConsentLabels`) holds the words
  that were fixed, and `RefractionCookieConsentStyle.duration` the time it takes to come
  in.
- `RefractionInstallPrompt.semanticLabel` is what a screen reader calls it, and
  `RefractionInstallPromptStyle.duration` the time it takes to come in.
- `RefractionPaymentCard` is the card around a form to pay: title, description, fields and a
  footer, dimmed and closed to the keyboard while it is not `enabled`.
- `RefractionPayment` takes `labels` (`RefractionPaymentLabels`) for its fixed words and
  `formatAmount` for its amounts. `RefractionPaymentStyle` also has `itemSpacing` and the
  card's fill, outline, corners, shadow, width and rooms.
- `RefractionPricingCard` needs no `cta`: without one it has no button. `headingLevel` makes
  the plan's name a heading for a screen reader, and `RefractionPricingCardStyle.foreground`
  sets its text.
- `RefractionChat`: a whole chat with an assistant, with the list of conversations,
  threads, reactions, editing, and a field that writes markdown and offers `/` commands,
  `@` people and `:` emoji. `RefractionConversationController` holds what was said and
  streams answers through a `RefractionChatTransport`; `RefractionChatStyle` sets the
  look.
- `RefractionComposer.onRetry` puts a Retry button beside an error. `onEditCancel` is
  told when somebody stops editing a sent message, which a line above the field now says
  is going on.
- `RefractionComposerStyle` has fields for the send and stop button (`sendSize`,
  `sendBorderRadius`, `sendBackground`, `sendHoverBackground`, `sendForeground`,
  `sendDisabledBackground`, `sendDisabledForeground`, `stopBackground`,
  `stopForeground`), the other buttons (`actionForeground`, `actionHoverForeground`,
  `actionHoverBackground`), the states of the field (`filledBackground`,
  `readOnlyBackground`, `hoverBorderColor`, `invalidBorderColor`, `errorBackground`,
  `disabledOpacity`), and `hintColor`, `dividerColor`, `chipErrorBackground` and
  `chipIconColor`.
- RefractionLanguageSelector and RefractionVersionSelector take an `initialValue`, a `size`,
  `invalid` and a `semanticLabel`, and RefractionLanguageSelector `disabled`. Their styles
  have `invalidColor`, `disabledOpacity` and `sizes`, for what is different in one size.
- RefractionVersionSelector takes a `latestLabel` for the words of its badge.
- RefractionLocationSelector takes a `countryLabel`, a `languageLabel` and `disabled`.
- `RefractionTaskList` with `RefractionTaskGroup` and `RefractionTaskRow`: tasks in groups
  that fold, each with a box to finish it, a due date, a status and who does it. The arrow
  keys, Home and End go through headers and rows, Space finishes a task and Enter opens it.
  `selectionMode` adds boxes to select rows, ranges with Shift, and one for all.
- `RefractionBulkActionBar`: how many rows are selected and what can be done with them. A
  screen reader hears the count when it changes.
- `RefractionTaskDates` and `RefractionTaskDue`: group tasks by due date, count them, and
  say a date as seen from a day that you give, such as "3d overdue" or "Tomorrow".
- `RefractionTaskListStyle`: the colours, sizes and text of the task list, for one row, a
  group, a list or a whole app.
- `RefractionEmptyState` and `RefractionConfirmationCard` take `headingLevel`, and
  `RefractionEmptyStateStyle.tones` corrects single tones, such as the chip of a success.
- Add `header`, `syntaxColors` and `focusRingColor` for a `RefractionCodeBlock`, and
  `RefractionSyntaxColors`, the colours of code in every component that shows some.
- Add `size`, `lineBreaks`, `images` and `linkResolver` to `RefractionMarkdownRenderer`. A
  link in it is reached with Tab.
- Add `semanticLabel` to `RefractionTerminal`, and `focusRingColor` and `maxHeight` to its
  style. A screen reader hears the lines that are added.
- Add to `RefractionTestResultsStyle` the fill of a row, the badge, the summary and the
  two values of each outcome, such as `rowFailBackground`, `summaryPassForeground` and
  `expectedBackground`.
- Add `initialValue`, `theme`, `size` and `semanticLabel` to `RefractionCodeEditor`, with
  `RefractionCodeEditorSize`, and `readOnlyPlaceholderColor` to its style.
- Add `language`, `theme`, `onViewModeChanged` and `semanticLabel` to
  `RefractionDiffViewer`. It colours code and marks the words that differ, a file can
  bring its own two texts, and the keys J and K go through the changes, B hides the list
  of files and V changes the columns. Its style has `addedWordBackground`,
  `deletedWordBackground`, `tabHeight`, `syntaxColors` and the look of the status bar.
- Add `semanticLabel` to `RefractionEditorTabs` and `duration` to its style.
- Add `quiet` to `StatusSegment`, for one that changes too often to be said, such as the
  place of the caret.
- Add `enabled` and `disableCopy` to `RefractionContentProtection`. What is inside keeps
  its state as it is locked and unlocked.
- Add `copiedColor` to `RefractionLogViewerStyle`.
- Add `initialValue`, `readOnly`, `maxLength`, `showToolbar`, `showCount` and
  `semanticLabel` to `RefractionRichEditor`, with buttons for a heading, undo and redo. A
  button is on while the text at the caret has its format, and Ctrl+B and Ctrl+I, or
  Command on an Apple keyboard, make the text bold and italic. Its style has `height`,
  `readOnlyBackground`, `countStyle` and the look of the buttons, such as
  `actionActiveBackground`.
- Add `RefractionHistogram`, which counts numbers into bars, and `RefractionScatterPlot`, a
  point for each pair of values. Both work out and draw their own axes.
- Add `area`, `name`, `formatValue`, `xTicks` and `yTicks` to `RefractionLineChart`, and
  `minY`, `yTicks`, `showLabels`, `name` and `formatValue` to `RefractionBarChart`. A
  `RefractionChartTick` is a number along an axis. `RefractionPieChart` takes `formatValue`.
- Add the look of the tooltip, such as `tooltipColor` and `tooltipStyle`, and
  `focusRingColor` to `RefractionChartsStyle`.
- Add `zoom`, `x`, `y`, `onTransformChange`, `size`, `semanticLabel` and `labels` to
  `RefractionFlowEditor`, with `RefractionFlowEditorSize`.
- Add `RefractionInfiniteCanvasLabels` and `RefractionGraphViewLabels`, the words of a
  canvas and a graph, for another language.
- Add `height`, `minHeight`, `lineOpacity` and `focusRingColor` to
  `RefractionHierarchyCanvasStyle`, `barBorderColor` and `barBorderWidth` to
  `RefractionFunnelChartStyle`, and `semanticLabel` to `RefractionWaveform`.

Keyboard, screen readers and layout:

- A screen reader hears every bar, point and slice of a chart that has a `semanticLabel`, or
  labels in its data.
- An arrow key with Alt, Ctrl or Command held down is left alone by a canvas, a flow editor
  and a chart.
- Add one focus outline for the keyboard to every control.
- Change tabs, segmented controls and radio groups to one Tab stop each, with the arrow
  keys, Home and End inside. Page Up and Page Down change the month of a calendar, and the
  arrow keys walk across its edges.
- Fix the touch area of `RefractionCheckbox`, `RefractionSwitch` and the options of a
  `RefractionRadioGroup`: a finger has 44 by 44, and nothing is drawn any larger.
- Fix `RefractionTimePicker`, which said nothing of an entry that cannot be read when its
  list was closed and something else was pressed.
- A `RefractionDatePicker` is a text field for a screen reader, which says whether its
  calendar is open and reads out why an entry was refused. Tab stays inside the open
  calendar, and under a finger the calendar opens without the keyboard of the phone.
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
- Fix `RefractionToast` of an error, which waited until a screen reader had finished what
  it was saying. It is said at once.
- Fix `RefractionToast` and `RefractionSnackbar`, which Escape did not close with the focus
  inside.
- Fix `RefractionSnackbar` when `show` was called twice in one frame: both stayed on the
  screen.
- The focus goes into a `RefractionDropdownMenu` that a key or a mouse opens, to its first
  row after a key, and back to the trigger when it closes. A screen reader hears that the
  trigger opens a menu and whether it is open.
- A screen reader hears the command that the arrows highlight in a `RefractionCommand`, a
  `RefractionCommandMenu` and a `RefractionCommandDialog`. The search key of a phone's
  keyboard chooses it.
- A finger on the handle of a `RefractionFloatingPanel` no longer shows the focus ring.
- `RefractionCookieConsent` has a name for a screen reader. Going to the settings moves the
  focus to their heading, and going back to the button that opened them.
- `CookieConsentController.initialPreferences` may leave categories out: they are off, and
  the required ones on.
- `RefractionInstallPrompt` puts its buttons below the message where large text leaves no
  room beside it.
- Fix long labels, large text and narrow windows that overflowed in many widgets.
- Fix the names in a `RefractionPagination` for a screen reader: it is one group called
  "Pagination", and its buttons are "Previous page" and "Next page".
- Fix `RefractionThreadView` for a screen reader: it says who wrote each message and
  when, "(you)" on the reader's own, and how many people reacted with what.
- The host of a `RefractionLinkPreview` is read out after its title.
- The eye of a password input says whether it is on, and its focus ring is as large as on
  the web.
- A long label of a `RefractionSeparator` goes on to a second line, and an upright separator
  can stand where the height is unknown.
- A title of a `RefractionAccordion` is a heading for a screen reader as well as a button.
- `RefractionDataTable` tells a screen reader which cells are headers, and which way the
  table is sorted. What a row holds stays with it when the table is sorted, with
  `getRowKey`.
- The boxes of a `RefractionOtpInput` are a group with a name, that of the `RefractionField`
  around them or its `semanticLabel`. Backspace on a keyboard empties a box and stays there,
  and in an empty one it empties the one before. A letter typed over a digit is refused, and
  no longer deletes it. When the code is whole, the focus stays on the last box, except on a
  phone, where the keyboard goes away.
- Change what a screen reader calls `RefractionFloatingReactions` from "Reactions
  status" to "Reactions"; `semanticLabel` sets other words.
- The title of a `RefractionCallout` is a heading for a screen reader, and a destructive one
  is said when it appears.
- Escape clears a `RefractionSearchBar`, and Enter searches at once. In its lists the arrow
  keys go on from the last row to the first.
- `RefractionCarousel`: its pages are a stop for the keyboard, where the arrow keys turn
  them, and they take the focus of an arrow that has nowhere left to go.
- The grips of a `RefractionSortableList` take the focus: the arrow keys, Home and End move
  their row, and the focus stays on it. A screen reader reads the name of each grip and says
  the new place of a row.
- The arrow keys scroll the cards of a kanban column that hold nothing to press.
- The tabs of a `RefractionEmojiPicker` are one stop for the Tab key, and the arrow keys
  go between them. In its grid they go from group to group, and a cell is named by the
  emoji. `:fire:` can be searched, and the sticker that pulses holds still when the
  system asks for less motion.
- The arrow keys, Home and End go from event to event in a `RefractionEventCalendar`, in the
  order of time, once one has the focus.
- A press on an empty time of a `RefractionEventCalendar` moves the keyboard's place there
  also without `onCreate`, and arrow keys with Ctrl, Alt or Meta are left to the app.
- `RefractionVoiceNote` writes its times and its speed from left to right in every
  language.
- A `RefractionButton`, `RefractionSplitButton` and `RefractionIconButton` with keys of their
  own tell a screen reader which ones.
- The buttons of a `RefractionFileCard` tell a screen reader which file they belong to.
- Add `size` to `RefractionCheckbox`, `RefractionSwitch` and `RefractionCombobox`, each
  with the three sizes of the web, and `sizes` to their styles and to those of
  `RefractionSelect`, `RefractionSegmentedControl` and `RefractionRatingScale`, for what
  differs in one of them.
- Add `initialValue` to `RefractionRadioGroup`, `RefractionSlider`,
  `RefractionRatingScale`, `RefractionSelect`, `RefractionCombobox` and
  `RefractionMultiCombobox`: they keep what is chosen themselves.
- Add `invalid` to `RefractionRadio`, `RefractionRadioGroup`, `RefractionCombobox` and
  `RefractionMultiCombobox`. A `RefractionField` with an error around them does the same,
  and `invalidColor` of their styles sets the colour.
- Add `disabled`, `orientation` and `semanticLabel` to `RefractionRadioGroup`. A
  `RefractionField` around it names it for a screen reader.
- Add `disabled` and `semanticLabel` to `RefractionChecklist`, `disabled` to its items and
  to those of a `RefractionSegmentedControl`, and `showLabel` to the latter, for a segment
  that is an icon alone.
- Add `step`, `disabled`, `semanticLabel`, `semanticFormatterCallback`, `focusNode` and
  `autofocus` to `RefractionSlider`.
- Add `semanticLabel` to `RefractionSegmentedControl`, `RefractionRatingScale` and
  `RefractionSelect`.
- Add `RefractionCombobox.field`, a field to type in whose list shows what matches.
- Add `filter`, `marksMatches`, `semanticLabel`, `focusNode`, `controller` and
  `onOpenChanged` to `RefractionCombobox`, and `leading` and `disabled` to its items.
- Add `disabledOpacity` to the style of every checkbox, radio, switch, checklist, segmented
  control, slider, rating scale, swatch picker, select and combobox, and `duration` to
  those that move.
- Add `emptyColor` to the styles of `RefractionCombobox` and `RefractionMultiCombobox`, for
  the lines that nothing matches or that more is on its way.
- A `RefractionStatGrid` is a list for a screen reader.
- After a file is removed from a `RefractionFileUpload` the keyboard goes on from the next
  one, and it stays with a file that is tried again.
- `RefractionFileTree` has a name, tells a screen reader which row the keys are on, scrolls
  that row into view, and from right to left opens a folder with the left arrow key. A name
  such as `.env` keeps its dot in front from right to left; so does a file name in
  `RefractionFileUpload`.
- The left and right arrow keys, Home and End move between the buttons of a
  `RefractionCallControls`. Its groups and the bar have names, which `labels` translates.
- A screen reader hears a new line of a `RefractionLiveTranscript`. The keyboard scrolls it,
  with a focus ring, and it works in a page that scrolls.
- A `RefractionVoicePill` says who speaks and what it does, and again when that changes.
- The arrow keys of a `RefractionSlideViewer` follow the direction of the text.
- The zoom and the position in a `RefractionImageViewer` are also read out on a phone.
- The steps of a `RefractionSteps` or a `RefractionWizard` that can be pressed are buttons for
  the keyboard and a screen reader, with a focus ring around the circle.
- `RefractionNumberedSteps`, `RefractionTimeline` and `RefractionAvatarGroup` are lists or
  groups with a name for a screen reader, which hears "5 users", each name with its presence,
  and "2 more users".
- A screen reader hears a `RefractionPricingCard` as a group with the plan's name, and each
  part of it apart (was one long text).
- Enter no longer sends the text of a `RefractionRichChatInput` while a word is being
  composed, as in Japanese.
- A screen reader says "Language" and "Version" before the choice of a
  RefractionLanguageSelector and a RefractionVersionSelector that have no RefractionField
  with a label around them.
- A `RefractionEmptyState` tells a screen reader that its title is a heading of level 3,
  apart from the text under it, and skips the icon in the chip.
- A sound in a chat bubble says its name to a screen reader, where it said only its
  size.
- Add `sizes` to `RefractionCodeEditorStyle`, `RefractionMarkdownRendererStyle` and
  `RefractionTerminalStyle`, which corrects one size of each.
- Add `readOnlyPlaceholderColor` to `RefractionComposerStyle`.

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
