# Upgrading

What changes for an app that takes a new release, and how to keep the old look where you want it.
The newest step comes first.

- [Web](#web-from-react-034-astro-028-or-the-tailwind-preset-04)
- [Flutter](#flutter-from-refraction_ui-052)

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
| `Input`, `Select`, `Textarea` | See-through | Filled with `--background` | `--rfr-input-bg`, `--rfr-select-bg`, `--rfr-textarea-bg`: `transparent` |
| Filled buttons | A small shadow | Flat | `--button-shadow: var(--shadow-sm)` |
| Keyboard focus | A ring of 1 or 2 px in Tailwind's ring | An outline of 2 px, on most components with a gap of 2 px | Colour only: `--ring`, or `--rfr-button-ring`, `--rfr-input-ring` and so on |
| Dialog and sheet | Filled with `--background`, page behind at 80% black | Filled with `--popover`, page behind at 50% black | `--rfr-dialog-bg: hsl(var(--background))`, `--rfr-dialog-overlay-bg: rgb(0 0 0 / 0.8)`; the same with `--rfr-sheet-…` |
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
- **`EditorTabs`.** The close button is beside the tab, no longer inside it. Delete closes the tab that has the focus.
- **`MobileNav`.** Its closed content is not displayed at all, so a page search does not find it.
- **`PreCallLobby`.** The ids `pcl-camera-select`, `pcl-mic-select` and `pcl-speaker-select` are gone. Find the lists by their labels.
- **`ThemeToggle`.** The rows of its menu are `menuitemradio`, not `menuitem`.
- **`RadialGauge`.** Its `<svg>` has no `width` and `height` attributes. Its size is CSS.
- **`VideoPlayer`.** A click on the picture plays and pauses when it has controls.
- **`ContentProtection`.** Text can be selected when copying is allowed.
- **`Command`** has no edge and no shadow, as it mostly fills a dialog. Set `--rfr-command-border-width` and `--rfr-command-shadow` where it stands alone.
- **Types.** Code that builds a `CalendarAPI` or `FileUploadAPI` object by itself needs their new members. `StatCardData.value` is a number or a string.

## Flutter: from `refraction_ui` 0.52

No class and no parameter was removed. `refraction_ui_media` 0.1 needs its next release beside this one.

### What looks different

| What | Before | Now | The old look |
| --- | --- | --- | --- |
| `RefractionButton` | As wide as the space it is offered | As wide as its label | `SizedBox(width: double.infinity, child: RefractionButton(…))`, or `CrossAxisAlignment.stretch` in a column |
| `RefractionSelect` without `size` | 50 px | 36 px, as an input | `RefractionSelectStyle(height: 50)` |
| `RefractionSelect`, `lg` | 40 px | 44 px | `RefractionSelectStyle(height: 40)` |
| Rows of a menu | Material's 40 px, on a phone 48 px | 32 px, on a phone 44 px | `RefractionMenuStyle(itemHeight: …)` |
| Dialogs | Up to the width of the window, title 18 px | 280 to 512 px, title 20 px | `RefractionDialogStyle(maxWidth: …, titleStyle: …)` |
| Label of a `RefractionField` | 14 px | 13 px, the `label` role of the type scale | `RefractionFieldStyle(labelStyle: TextStyle(fontSize: 14))` |
| Toasts | On top of each other, 40 px from the bottom | Stacked, 16 px from the corner | `RefractionToastStyle(margin: …)` |
| Code block | `muted` | `surfaceSubtle` | `RefractionCodeBlockStyle(background: …)` |
| Waveform | `accent` | `primary` | `color` |
| Line and bar chart | `primary` | `chart1`, the first colour for series | `lineColor`, `barColor` |
| Bars of a bar chart | As wide as there is room, none for a negative value | At most 40 px, a negative one below the zero line | No |

Heights did not change to 40 px here. They come from `controlHeightSm`, `controlHeightMd` and
`controlHeightLg` of `RefractionThemeData`: 32, 36 and 44 px.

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

### Colours of the ready-made palettes

- `destructive` is darker in most palettes, and `mutedForeground` and `ring` have more contrast in many.
- `primaryForeground` is near-black in `fintechLight`, `wellnessLight` and `productivityLight`. It was
  white, which could not be read on their bright primary colour.
- `muted` is lighter in `minimalDark` and `fintechDark`, where it was the colour of a card, and so is
  the `mutedForeground` of `minimalDark` on it.
- `borderSubtle` is nearer to `border` in every palette. On a dark card it could not be seen.
- `chart1` to `chart5` are other colours in most palettes, so that people who see less red or green tell
  them apart and all show on a card. In `mono` they are grays, as on the web.

To keep an old one:

```dart
final colors = RefractionColors.fintechLight
    .copyWith(primaryForeground: const Color(0xFFFFFFFF)) as RefractionColors;
final theme = RefractionThemeData.fintechLight().copyWith(colors: colors);
```

### Code that may stop compiling

- `RefractionButtonVariant` has `soft` and `tertiary`. A `switch` over it needs them, or a default.
- `RefractionFieldLayout` has `horizontal`. A `switch` over it needs it, or a default.
- These fields can now be `null`, which means "from the style or the theme": `RefractionAvatar.size` and
  `radius`, `RefractionAvatarGroup.size` and `overlapSpacing`, `RefractionContentProtection.watermarkOpacity`,
  `RefractionFileTree.indent`, `RefractionLevelBars` and `RefractionLiveLevelBars` `height`, `barWidth`
  and `gap`, `RefractionLiveDot.size`, `RefractionRadialGauge.thickness`, `RefractionSocialAuthRow.spacing`,
  `RefractionStatGrid.gap`, `RefractionWaveform.height`. Passing a number works as before.

### Behaviour to check

- **No callback means disabled.** `RefractionCheckbox` and `RefractionSwitch` without `onChanged`, and the
  links of `RefractionFooter` without `onNavigate`, look disabled and take no focus.
- **`RefractionCallControls`** wraps on a narrow screen. `Expanded` and `Spacer` cannot be its children.
- **`RefractionSortableList`** does not call `onReorder` when a row is put back where it was.
- **`RefractionStickyNote`** with an `x` and `y` is at most 240 px wide. `RefractionStickyNoteStyle.maxWidth` changes it.
- **`RefractionVideoPlayer`.** While the controls are hidden, the first tap of a finger only shows them.
  It paused the video before.
- **Widget tests.** `RefractionSelect` has no `DropdownButton` inside, and `RefractionDialog` no
  `AlertDialog`. A button is a semantics node of its own. Golden pictures need an update: besides the changes
  above, letters now stand in the middle of their line, which moves text by about 1 px.
