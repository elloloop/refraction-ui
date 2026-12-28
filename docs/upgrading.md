# Upgrading

What changes for an app that takes a new release, and how to keep the old look where you want it.
The newest step comes first.

- [Web](#web-from-react-037-or-astro-030)
- [Flutter](#flutter-from-refraction_ui-054)
- [Web, before that](#web-from-react-034-astro-028-or-the-tailwind-preset-04)
- [Flutter, before that](#flutter-from-refraction_ui-052)

## Web: from React 0.37 or Astro 0.30

`DiffViewer` follows the page into light and dark. It was always dark before; for that, give it
`theme="dark"`.

## Flutter: from `refraction_ui` 0.54

`RefractionThemeData.light()` and `.dark()` are the `refraction` theme now, which is the web's
default too. To keep the old look, name it: `RefractionThemeData.minimalLight()` and
`.minimalDark()`.

`RefractionColors.light` and `.dark` changed with them and are not constants any more. Take the
`const` away where one is used, or name `RefractionColors.minimalLight` or `.minimalDark`.

`RefractionComposer` tells a screen reader the same names as the web's composer. A test that
finds a part by its name needs the new one: "Message", "Send", "Attach a file" and
"Remove attachment photo.png". Your own `RefractionComposerStrings` stay as they are.

## Web: from React 0.34, Astro 0.28 or the Tailwind preset 0.4

No export was removed and no required prop was added. The look changes, some defaults change, and
each part of a component can now be set with a CSS custom property.

### Before you start

- The classes are written for **Tailwind CSS 4**. Tailwind 3 does not know all of them, such as
  `starting:` and `p-0!`.
- Components use `:has()`, `color-mix()` and container queries. The browsers Tailwind CSS 4 asks for
  have them: Chrome and Edge 111, Safari 16.4, Firefox 128.
- If you import our `styles.css`, you have the new theme values already. If you wrote your own tokens,
  add the ones under [Theme colours](#theme-colours); without them the old colours are used.
- Tests that look for our utility classes (`h-9`, `min-h-11`, `focus-visible:ring-2`) and pictures of
  pages need an update.

### What looks different

Write the last column in your own CSS, after the import of `styles.css`.

| What | Before | Now | The old look |
| --- | --- | --- | --- |
| Fields, selects and buttons | 36 px, `lg` 40 px | 40 px, `lg` 44 px in the default theme | See [heights](#heights) |
| Icon buttons | 36 px | 40 px | The same as buttons |
| Text of a `lg` button | 14 px | 16 px | `--rfr-button-font-size-lg: 0.875rem` |
| A button with `loading` | A spinner beside its words | The spinner in the place of its words, at the same width | `loadingLabel` with the same words, or with better ones such as "Saving…" |
| `Input`, `Select`, `Textarea` | See-through | Filled with `--background` | `--rfr-input-bg`, `--rfr-select-bg`, `--rfr-textarea-bg`: `transparent` |
| Filled buttons | A small shadow | Flat | `--button-shadow: var(--shadow-sm)` |
| Keyboard focus | A ring of 1 or 2 px in Tailwind's ring | An outline of 2 px, on most components with a gap of 2 px | Colour only: `--ring`, or `--rfr-button-ring`, `--rfr-input-ring` and so on |
| Dialog and sheet | Filled with `--background`, page behind at 80% black | Filled with `--popover`, page behind under the theme's own dark colour, at 50% and in the dark at 65% | `--rfr-dialog-bg: hsl(var(--background))`, `--rfr-dialog-overlay-bg: rgb(0 0 0 / 0.8)`; the same with `--rfr-sheet-…`. `--overlay` sets the shade of all of them |
| Toast, cookie consent, install prompt | Filled with `--background` | Filled with `--popover` | `--rfr-toast-bg`, `--rfr-cookie-consent-bg`, `--rfr-install-prompt-bg`: `hsl(var(--background))` |
| Card title | 24 px (`sm` 18, `lg` 30) | 20 px (`sm` 16, `lg` 24) | `--rfr-card-title-font-size: 1.5rem`, `-sm: 1.125rem`, `-lg: 1.875rem` |
| `subtle` and `tertiary` cards | A shadow | Flat | `--rfr-card-subtle-shadow`, `--rfr-card-tertiary-shadow`: `var(--shadow-sm)` |
| Side sheet | 75% wide, up to 24 rem | 85% wide, up to 24 rem | `className="w-3/4"`; the limit is `--rfr-sheet-width` |
| Code block | Always dark | Follows the theme of the page | `className="dark"`, or `--rfr-code-block-bg` and `--rfr-code-block-fg` |
| Steps | No line between two steps | A line of 2 px | `--rfr-steps-connector-width: 0px` |
| Plain stats | Value 20 to 24 px | 30 px | `--rfr-stat-grid-value-font-size: 1.5rem` |
| Label above a stat | In capitals | As you write it | Write it in capitals |
| Kanban columns | 260 to 300 px | 280 px | `--rfr-kanban-board-column-width` |
| Rows of a menu, select or combobox | Different in each | 32 px in all of them | `--rfr-menu-item-height` |

Classes you pass for size and padding (`h-12`, `px-6`, `p-0`, `max-w-xl`) now win over ours without
`!important`.

#### Heights

Buttons and fields now follow the `--input-height` of the theme. It was in the stylesheet before, and
no component read it. In the default theme it is 40 px. Three of the other themes set 44, 36 and
32 px, so an app with one of those sees a different change.

To go back to the old sizes everywhere:

```css
:root {
  --input-height: 2.25rem; /* default 36 px, lg 40 px */

  /* sm and xs follow it too. They were 32 and 28 px. */
  --rfr-button-height-sm: 2rem;
  --rfr-button-height-xs: 1.75rem;
  --rfr-input-height-sm: 2rem;
  --rfr-select-height-sm: 2rem;
  --rfr-native-select-height-sm: 2rem;

  /* These did not have the height of an input. */
  --rfr-multi-combobox-height: 2.5rem;
  --rfr-textarea-height: 3.75rem;
  --rfr-textarea-height-sm: 2.5rem;
  --rfr-textarea-height-lg: 5rem;
}
```

For buttons alone, set `--rfr-button-height: 2.25rem` and `--rfr-button-height-lg: 2.5rem`.

### Theme colours

Some colours were too close to what is behind them. In `styles.css` and in every theme of the preset:

| Token | Before | Now |
| --- | --- | --- |
| `--success`, `--positive` (light) | `142 71% 35%` | `142 71% 31%` |
| `--info`, `--done` (light) | `217 91% 60%` | `217 91% 53%` |
| `--pending-foreground` | White | Near-black |
| `--success-foreground`, `--info-foreground`, `--positive-foreground` (dark) | White | Near-black |
| `--placeholder` | | A little more contrast |
| `--chart-2` to `--chart-5` | Up to 1.5:1 on a card in light mode, and pairs that look alike to people who see less red or green | 3:1 at least, and any two can be told apart. `mono` has five grays in another order |
| `color-scheme` | Not set | `light` or `dark`, so scrollbars and the browser's own controls follow the theme |

To keep an old value, write it after the import: `:root { --success: 142 71% 35%; }`.

New tokens hold a colour **as words or an icon** on a surface: `--primary-text`, `--destructive-text`,
`--success-text`, `--warning-text`, `--info-text` and `--pending-text`. The preset has them as
`text-success-text` and so on. A theme without them uses the fill colour, as before.

**If you read the preset's `colors.category` in code**, its shape changed: `category[1].wash` is now
`category['1-wash']`, `category[1].foreground` is `category['1-foreground']`, and `category[1].DEFAULT`
is `category['1']`. The class names did not change (`bg-category-1`, `bg-category-1-wash`). Tailwind 4
did not build them from the old shape.

### Renamed properties

The lists of tokens we export (`diffViewerTokens`, `switchTokens` …) named these before, but no
component read them. Setting an old name had no effect, and still has none.

| Before | Now |
| --- | --- |
| `--rfr-diff-bg`, `-fg`, `-border`, `-sidebar-bg` | `--rfr-diff-viewer-bg`, `-fg`, `-border`, `-sidebar-bg` |
| `--rfr-diff-add-bg`, `--rfr-diff-add-fg` | `--rfr-diff-viewer-added-bg`, `--rfr-diff-viewer-added-fg` |
| `--rfr-diff-del-bg`, `--rfr-diff-del-fg` | `--rfr-diff-viewer-deleted-bg`, `--rfr-diff-viewer-deleted-fg` |
| `--rfr-diff-statusbar`, `--rfr-diff-statusbar-fg` | `--rfr-diff-viewer-status-bar-bg`, `--rfr-diff-viewer-status-bar-fg` |
| `--rfr-markdown-bg`, `-fg`, `-border`, `-link`, `-code-bg` | `--rfr-markdown-renderer-bg`, `-fg`, `-border`, `-link`, `-code-bg` |
| `--rfr-otp-bg`, `-fg`, `-border`, `-border-filled`, `-ring` | `--rfr-otp-input-bg`, `-fg`, `-border`, `-border-filled`, `-ring` |
| `--rfr-slide-bg`, `-fg`, `-progress-bg`, `-progress-track` | `--rfr-slide-viewer-bg`, `-fg`, `-progress-bg`, `-progress-track` |
| `--rfr-slide-badge-bg` | One for each kind of slide: `--rfr-slide-viewer-badge-lesson-bg`, `-exercise-bg`, `-quiz-bg`, `-intro-bg`, `-summary-bg` |
| `--rfr-switch-thumb` | `--rfr-switch-thumb-bg` |
| `--rfr-mascot-primary`, `-secondary`, `-accent` | `--rfr-mascot-shell-bg`, `-belly-bg`, `-cheek-bg` and one for each other part |
| `--rfr-diff-header-bg`, `--rfr-code-editor-line-number` | Gone: there is no such part |

**Properties that kept their name now work.** `--rfr-button-bg`, `--rfr-card-bg` and others were in the
same lists and were ignored. If your CSS sets one, you will see it for the first time. Search your code
for `--rfr-` before you upgrade.

How the names are built is in [component-quality.md](./component-quality.md). The lists we export, such as
`buttonTokens`, hold each name with what it falls back to.

### Changed defaults

| Component | Before | Now | To go back |
| --- | --- | --- | --- |
| `DatePicker` | The browser's date field | Our own field and calendar, in the language of the page | `native` |
| `DatePicker` `onChange`, also with `native` | Midnight in UTC, the day before in the Americas | Midnight where the user is | Nothing: read the day with `getDate()`, not from `toISOString()` |
| `DiffViewer` `monacoTheme` | `'vs-dark'` | The colours of the viewer | `monacoTheme="vs-dark"` |
| `Bars`, `Circles`, `Line` | `currentColor` | The first colour for series, in the theme | `fill="currentColor"`, `stroke="currentColor"` |
| `Histogram`, `ScatterPlot` | `steelblue` | The same | `fill="steelblue"` |
| `Bars` | As wide as there is room | At most 40 px | No |
| `PieChart` | Fixed colours | The theme's colours for series | `colors={[…]}` |
| `Popover` (React) | Closed with Escape only | A press outside closes it too, the focus goes in when it opens and back when it closes | `closeOnPressOutside={false}`, `focusOnOpen={false}`, `returnFocus={false}` |
| `Tooltip` (React) | Stayed on Escape | Escape closes it | `closeOnEscape={false}` |
| `CardGrid` | No grid of its own, only an attribute with the number of `columns` | A grid with at most `columns` cards side by side, none narrower than 14 rem | Your own `className` wins; the least width is `--rfr-card-grid-min-width` |
| `Waveform` | `--accent-2` | The same, and `--primary` in a theme without it | `color` |
| `Mascot`, happy | Green of its own or the theme's `--primary` | Its own green in every theme | `--rfr-mascot-shell-bg: hsl(var(--primary))` |

### Behaviour to check

- **Fields.** `aria-invalid` alone now turns a field red.
- **`SearchBar`** (React) holds its children now, so that `SearchResults` opens right under it. They came after
  the bar before. Put anything else you passed as a child after the `SearchBar`.
- **`FlowEditor`** (React). Without `onNodeClick` and `onNodeMove` its nodes are plain boxes. They were buttons that did
  nothing, so a test that finds them with `getByRole('button')` needs one of the two callbacks. In Astro they are
  buttons unless `interactive={false}`.
- **`EditorTabs`.** The close button is beside the tab, no longer inside it. Delete closes the tab that has the focus.
- **`MobileNav`.** Its closed content is not displayed at all, so a page search does not find it.
- **`PreCallLobby`.** The ids `pcl-camera-select`, `pcl-mic-select` and `pcl-speaker-select` are gone. Find the lists by their labels.
- **`ThemeToggle`.** The rows of its menu are `menuitemradio`, not `menuitem`.
- **`RadialGauge`.** Its `<svg>` has no `width` and `height` attributes. Its size is CSS.
- **`VideoPlayer`.** A click on the picture plays and pauses when it has controls.
- **Reactions.** A reaction of a `ReactionBar` or a `ThreadView` without a callback is a picture with a name, no longer a
  button that does nothing. A `ReactionBar` leaves out a count of 0.
- **`ThreadView`.** The Reply button is there only with `onReply`, and is called "Reply to Ada". The answers open from
  their number.
- **`MessageRow`.** A finger held on a row that has actions opens a menu with all of them. With `onLongPress` it calls that, as before.
- **`EmojiPicker`** (React) has no tab for stickers without `onStickerSelect` or `stickerSets`. A picked emoji shows under Recent
  at the next change of the category or the search.
- **`AvatarGroup`.** The name of a person with a status ends in "(Online)" or "(Do Not Disturb)", where it was "(online)" or "(dnd)".
- **`ContentProtection`.** Text can be selected when copying is allowed.
- **`DropdownMenu`.** After a click no item is highlighted; the focus is on the menu. Tests that click and then press Enter need an arrow key first.
- **`FeedbackDialog`** shades the page behind it, and a press on the shade closes it. `withOverlay={false}` leaves both out.
- **Shortcuts.** The keys of a common `action`, such as `save`, are Ctrl+S on a keyboard without ⌘, where they were
  Meta+S. Write `Mod` in keys of your own for the same. A key that a menu, a dialog or an editor has already acted on
  does not trigger a shortcut of the page as well. A badge prints `Win`, where it printed `Meta` or `Cmd`.
- **`KeyboardShortcut`** is called `ShortcutListener` now. The old name still works.
- **`Command`.** Escape without an `onOpenChange` is left to the dialog around it. It was swallowed.
- **`CommandDialog`** does nothing on Enter while `loading`: the results are still those of the text before.
- **`Command`** has no edge and no shadow, as it mostly fills a dialog. Set `--rfr-command-border-width` and `--rfr-command-shadow` where it stands alone.
- **Types.** Code that builds a `CalendarAPI` or `FileUploadAPI` object by itself needs their new members. `StatCardData.value` is a number or a string.
  `LineChartSeries.data` can hold `null`, for a gap in the line. `fill` of `BarsProps`, `CirclesProps` and
  `ScatterPlotProps` can be a function.

## Flutter: from `refraction_ui` 0.52

No class was removed. With `refraction_ui_media`, take 0.2.0 beside this one.

### Images from the clipboard have their own package

`RefractionComposer` read them with `super_clipboard`, which compiles Rust. So every app needed a Rust
toolchain to build, also one that never pastes an image. That part is in `refraction_ui_clipboard` now.

| Your app | What to do |
| --- | --- |
| Sets `onImagesPasted` and runs on iOS, Android, macOS, Windows or Linux | Add the package and one line, as below. **Without them the app still builds, and pasting an image does nothing.** A debug build prints what is missing |
| Sets `onImagesPasted` and runs in a browser only | Nothing. The browser hands the composer the images |
| Does not set `onImagesPasted` | Nothing. Text is copied and pasted as before |
| Has Rust on its build machines for `refraction_ui` alone | You can take it off |

```yaml
dependencies:
  refraction_ui: ^0.53.0
  refraction_ui_clipboard: ^0.1.0
```

```dart
import 'package:refraction_ui_clipboard/refraction_ui_clipboard.dart';

void main() {
  RefractionSuperClipboard.register();
  runApp(const MyApp());
}
```

`onImagesPasted`, `onPasteError` and `clipboardReader` did not change. A composer with its own
`clipboardReader` needs no package for it.

### What looks different

| What | Before | Now | The old look |
| --- | --- | --- | --- |
| `RefractionButton` | As wide as the space it is offered | As wide as its label | `SizedBox(width: double.infinity, child: RefractionButton(…))`, or `CrossAxisAlignment.stretch` in a column |
| Fields and buttons | 36 px | 40 px, as on the web | See [the theme](#the-theme) |
| `RefractionSelect` without `size` | 50 px | 40 px, as an input | `RefractionSelectStyle(height: 50)` |
| `RefractionSelect`, `lg` | 40 px | 44 px | `RefractionSelectStyle(height: 40)` |
| Rows of a menu | Material's 40 px, on a phone 48 px | 32 px, on a phone 44 px | `RefractionMenuStyle(itemHeight: …)` |
| Dialogs | Up to the width of the window, buttons in one row | 512 px where there is room; under 640 px the buttons are one above the other, the main one first | `RefractionDialogStyle(maxWidth: …)` |
| Sheet from the top or the bottom | 40% of the screen high | As high as what is in it | `RefractionSheetStyle(height: …)` |
| `RefractionFeedbackDialog` | Cancel without an outline, a failure without a word | Cancel with an outline, `errorMessage` when sending fails | No |
| `RefractionShortcutsDialog` | 480 px high, with a Close button at its bottom | As high as its list, with a cross at its top end | `RefractionShortcutsDialogStyle(height: …)` |
| `RefractionPopover` | 250 px wide, no room around the content, in line with the start of its trigger | 288 px wide, 16 px around the content, under the middle of its trigger; the focus moves into it | `align: RefractionPlacementAlign.start`, `focusOnOpen: false`, `RefractionPopoverStyle(width: 250, padding: EdgeInsets.zero)` |
| The menu of a `RefractionSplitButton` | 220 px wide | As wide as its rows, and at least 160 px | `menuWidth: 220` |
| Outline buttons | See-through | Filled with the page's colour, as a field | `background: Colors.transparent` for that variant in a `RefractionButtonStyle` |
| Focus ring of a button | Inside its edge | 2 px outside of it | No |
| `RefractionButton` with `isLoading` | Strong colours, a thin arc of the size of its text | Dimmed, a ring of 16 px | `RefractionButtonStyle(iconSize: …)` for the ring |
| `RefractionColorChip` | 44 px high with `onEdit`, an outline that takes no room | 22 px, 1 px wider at each side | `RefractionColorChipStyle(padding: …)` |
| `RefractionSocialAuthButton` with `loading` | A spinner in the place of its words | The spinner beside them | No |
| `RefractionSocialAuthRow` in one column | Buttons as wide as their words | As wide as the row | No |
| Tooltips | `popover` with an edge | `primary` without one | `RefractionTooltipStyle(background: …, foreground: …, borderWidth: 1)` |
| `RefractionDropdownMenu` | At least 220 px wide | At least 160 px, or as wide as its trigger | `width: 220` |
| `RefractionContextMenu` | At least 200 px wide | At least 160 px | `width: 200` |
| `RefractionCommand` | 400 px high at most | A list of 300 px at most, or half the window | `maxHeight: 400` |
| `RefractionCommandDialog` | 420 px high at most | A list of 300 px at most, or half the window | `RefractionCommandStyle(dialogHeight: 420)` |
| Toasts | On top of each other, 40 px from the bottom | Stacked, 16 px from the corner | `RefractionToastStyle(margin: …)` |
| Code block | `muted` | `surfaceSubtle` | `RefractionCodeBlockStyle(background: …)` |
| Waveform | `accent` | `primary` | `color` |
| Line and bar chart | `primary` | `chart1`, the first colour for series | `lineColor`, `barColor` |
| `RefractionSidebar` and the sidebars of a `RefractionAppShell` | 280 px wide, 72 px when collapsed | 256 px and 64 px, as on the web | `width: 280, collapsedWidth: 72`; in the shell `leftSidebarWidth`, `leftSidebarCollapsedWidth` and `rightSidebarWidth` |
| `RefractionNavbar` | Its content as wide as the window | At most 1280 px | `RefractionNavbarStyle(maxWidth: double.infinity)` |
| `RefractionFooter` | 48 px of room above and below, 24 px at the sides | 32 px and 16 px, as on the web | `RefractionFooterStyle(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 48))` |
| Options of a `RefractionRadioGroup` | Weight 500, 12 px from the circle | Weight 400, 8 px | `RefractionRadioGroupStyle(textStyle: TextStyle(fontWeight: FontWeight.w500), gap: 12)` |
| Segments of a `RefractionSegmentedControl` | Side by side | 4 px apart | `RefractionSegmentedControlStyle(segmentGap: 0)` |
| Points of a `RefractionRatingScale` | Corners `radiusSm` | Corners `radiusMd` | `RefractionRatingScaleStyle(borderRadius: …)` |
| `RefractionCombobox` without words of yours | "Select an option...", "Search...", "No options found." | "Select…", "Search…", "No results." | `placeholder`, `searchPlaceholder`, `emptyText` |
| Bars of a bar chart | As wide as there is room, 8 px apart, none for a negative value | A little less than two thirds of the room, at most 40 px, a negative one below the zero line | `barSpacing: 8` for the room between them |
| `RefractionFlowEditor` | No frame | A frame with round corners | `RefractionFlowEditorStyle(borderWidth: 0, borderRadius: BorderRadius.zero)` |
| `RefractionMascot` | Floats, green in every mood | Stands still and blinks, purple in `think` and orange in `wave` | `animation: MascotAnimation.float`, `RefractionMascotStyle(shellColor: …)` |
| `SkeletonShape.rectangular` | Corners of 12 px | Square corners | `SkeletonShape.rounded`, `RefractionSkeletonStyle(borderRadius: …)` |
| Horizontal `RefractionSteps` | The text beside the circle | The text below the circle | No |
| `RefractionNumberedSteps` | 24 px between the cards, four of them as three and one | 20 px, four of them as two and two | `RefractionNumberedStepsStyle(gap: 24)`, `columns` |
| Horizontal `RefractionTimeline` | Each event 150 px wide | The events share the width, each at least 120 px | `RefractionTimelineStyle(itemWidth: 150)` for the least width |
| Vertical steps of a `RefractionWizard` | 24 px apart | 36 px | `RefractionWizardStyle(stepGap: 24)` |
| Initials of a `RefractionAvatar` of 40 px | 16 px | 14 px | `RefractionAvatarStyle(textStyle: TextStyle(fontSize: 16))` |
| `RefractionAvatarGroup` of 40 px | The avatars overlap by 12 px | By 6 px | `overlapSpacing: 12` |
| `RefractionReactionBar` | The reactions 8 px apart | 4 px, as on the web | `RefractionReactionBarStyle(gap: 8)` |
| `RefractionThreadSummary` | Faces of 20 px | 24 px, as on the web | `RefractionThreadSummaryStyle(avatarSize: 20)` |
| `RefractionEmojiPicker` | A tab for the recent emoji, a grid 256 px high | The recent ones above the smileys, 360 px high in all | `RefractionEmojiPickerStyle(height: …)` |
| `RefractionComposer` | A bare arrow to send, up to 5 lines high | An arrow on a filled disc, up to 6 lines | `RefractionComposerStyle(sendBackground: …, sendForeground: …)`, `maxLines: 5` |
| A silent `RefractionLiveLevelBars` | Empty | A row of dots | No |

Put a style in the theme to change every widget of its kind, or give it to one widget as `style`:

```dart
RefractionThemeData.minimalLight().copyWith(
  componentStyles: const [
    RefractionSelectStyle(height: 50),
    RefractionMenuStyle(itemHeight: 40),
  ],
)
```

`RefractionAnimatedText` calls the parameter `look`, and `RefractionMarkupText` calls it `markStyle`:
`style` was taken there.

### The theme

A theme has the values of the web's now. One of these gives an old value back, in `copyWith` or in a
theme of your own:

| What | Before | Now | The old look |
| --- | --- | --- | --- |
| Height of a field and a button | 36 px, `sm` 32, `lg` 44 | 40 px, `sm` 32, `lg` 44 | `controlHeightMd: 36`. Rows of a sidebar, a table or a calendar are 4 px less than a field, 32 px then |
| Corners of fields and rows | `borderRadius` | 2 px less | `radiusSm`, with the value of `borderRadius` |
| Corners of a sheet from the bottom | 3.5 times `borderRadius` | 3 times | `radiusSheet` |
| Headings | 32, 28 and 20 px, with a line height and a letter spacing for each | 36, 30 and 20 px, weight 600, lines of 1.2 | `typography: RefractionTypography(display: …, headline: …, title: …)` |
| `label` of the type scale | 13 px | 14 px | `RefractionTypography(label: …)` |
| Motion | 200 ms, `Curves.easeInOut` | 150 ms, `Curves.fastOutSlowIn` | `motionDuration`, `motionCurve` |
| The shade behind a dialog, a sheet or a drawer | Black, 54% | The theme's own dark colour, 50%, and 65% in the dark | `overlay: Colors.black` in the colours, `overlayOpacity: 0.54` |

The themes `refraction`, `luxe`, `warm`, `signal`, `pulse` and `mono` had the main colours of the web's
alone. Now they have its shadows, corners, headings, heights and status colours too. `luxe` has fields
of 44 px, round buttons and no line around a card; `signal` has fields of 32 px and 16 px of room in a
card; `mono` has fields of 36 px and no shadows; the buttons of `pulse` are round. To keep the look you had,
take the colours into a theme of your own: `RefractionThemeData(colors: RefractionColors.luxeLight,
borderRadius: 12)`.

### Colours of the ready-made palettes

- `destructive` is darker in most palettes, and `mutedForeground` and `ring` have more contrast in many.
- `primaryForeground` is near-black in `fintechLight`, `wellnessLight` and `productivityLight`. It was
  white, which could not be read on their bright primary colour.
- `muted` is lighter in `minimalDark` and `fintechDark`, where it was the colour of a card, and so is
  the `mutedForeground` of `minimalDark` on it.
- `borderSubtle` is nearer to `border` in every palette. On a dark card it could not be seen.
- `chart1` to `chart5` are other colours in most palettes, so that people who see less red or green tell
  them apart and all show on a card. In `mono` they are grays, as on the web.
- `success`, `warning`, `info`, `pending` and the colours that come from them are the web's in the six
  themes named above.

To keep an old one:

```dart
final colors = RefractionColors.fintechLight
    .copyWith(primaryForeground: const Color(0xFFFFFFFF)) as RefractionColors;
final theme = RefractionThemeData.fintechLight().copyWith(colors: colors);
```

### Code that may stop compiling

- `RefractionButtonVariant` has `soft` and `tertiary`. A `switch` over it needs them, or a default.
- `RefractionButtonSize` has `xs`, `iconSm` and `iconXs`, and `RefractionBadgeVariant` has `success`, `warning`,
  `tertiary`, `positive`, `caution` and `done`. A `switch` over them needs those, or a default.
- `RefractionFieldLayout` has `horizontal`. A `switch` over it needs it, or a default.
- `SkeletonShape` has `rounded`. A `switch` over it needs it, or a default.
- `readComposerClipboard` has no `reader`. Write `RefractionSuperClipboard.readFrom(reader)`, from
  `refraction_ui_clipboard`, in place of `readComposerClipboard(reader: reader)`. Your own calls of
  `readComposerClipboard()` give text only until `RefractionSuperClipboard.register()` was called, in a
  browser too.
- A class that implements `RefractionComposerStrings` needs `editingLabel` and `cancelEditLabel`. One that extends it does not.
- `RefractionChat` and the types that go with it are new names. If one of your own is called the same, write
  `import 'package:refraction_ui/refraction_ui.dart' hide …`.
- If your code imports `super_clipboard` or `device_info_plus` and does not have them in its own
  `pubspec.yaml`, add them there. They came with `refraction_ui`.
- These fields can now be `null`, which means "from the style or the theme": `RefractionAvatar.size` and
  `radius`, `RefractionAvatarGroup.size` and `overlapSpacing`, `RefractionContentProtection.watermarkOpacity`,
  `RefractionFileTree.indent`, `RefractionCommand.maxHeight`, `RefractionLevelBars` and `RefractionLiveLevelBars` `height`, `barWidth`
  and `gap`, `RefractionLiveDot.size`, `RefractionMascot.size`, `RefractionNumberedSteps.gap`, `RefractionRadialGauge.thickness`, `RefractionSocialAuthRow.spacing` and
  `breakpoint`, `RefractionSplitButton.menuWidth`, `RefractionReactionTray.cellSize` and `glyphSize`,
  `RefractionEmojiPicker.width` and `emojiSize`, `RefractionGifPicker.maxResultsHeight`,
  `RefractionStatGrid.gap`, `RefractionWaveform.height`, `RefractionBarChart.barSpacing`,
  `RefractionPieChartDataPoint.color`. Passing a value works as before. So can
  `RefractionCommandItem.icon`, for a command without one.

### Behaviour to check

- **No callback means disabled.** `RefractionCheckbox` and `RefractionSwitch` without `onChanged`, and the
  links of `RefractionFooter` without `onNavigate`, look disabled and take no focus.
- **Reactions.** A reaction of a `RefractionReactionBar` or a `RefractionThreadView` without a callback is a picture with a name,
  no longer a button that does nothing.
- **`RefractionChatBubble`.** A file shows the sign for a download only with `onAttachmentTap`. A size reads "1 KB", not "1.0 KB".
- **`RefractionCallControls`** wraps on a narrow screen. `Expanded` and `Spacer` cannot be its children.
- **`RefractionSegmentedControl`** without a `value` or an `initialValue` has nothing chosen. It was the first segment.
- **`RefractionSlider`.** An arrow key moves it by one `step`, or by a hundredth of its range. It was 5 or 10 percent.
- **`RefractionSelect`** without a `placeholder` says "Select an option". It was empty.
- **`RefractionSortableList`** does not call `onReorder` when a row is put back where it was.
- **`RefractionStickyNote`** with an `x` and `y` is at most 240 px wide. `RefractionStickyNoteStyle.maxWidth` changes it.
- **`RefractionVideoPlayer`.** While the controls are hidden, the first tap of a finger only shows them.
  It paused the video before.
- **`RefractionSteps`.** The title of a step is a heading of level 4 for a screen reader. `headingLevel` changes the level, and `null` leaves it out.
- **`RefractionAnimatedText`** of the type `typewriter` holds the whole text from the start, so that a word does not
  change its line. A test with `find.text` finds it at once.
- **Widget tests.** `RefractionSelect` has no `DropdownButton` inside, and `RefractionDialog` no
  `AlertDialog`. A button is a semantics node of its own. Golden pictures need an update: besides the changes
  above, letters now stand in the middle of their line, which moves text by about 1 px.
