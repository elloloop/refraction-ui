---
id: small-screens
title: Small screens
kind: rule
summary: What each part of a screen becomes on a phone, a tablet and a desktop (390, 768, 1440 px), with touch sizes and the on-screen keyboard.
synonyms: [responsive, mobile, phone, tablet, breakpoints, adaptive layout, mobile first, touch targets, tap size, bottom bar, drawer, hamburger menu, virtual keyboard, soft keyboard, safe area, notch]
components: [app-shell, bottom-nav, adaptive-tab-nav, page-header, pane-header, data-table, list-item, sheet, dialog, composer, icon-button, resizable-layout, event-calendar, kanban-board]
related: [app-frame, navigation, list-detail, page-tab-dialog, showing-data, forms, data-list, hierarchy-and-spacing]
---

## The rule

1. Design 390 px first, then 768 px and 1440 px. Every task can be finished on each; no width loses an action.
2. A phone shows one region at a time. What stands beside something on a desktop becomes a page or a sheet of its own.
3. The page never scrolls sideways. Only a board, a row of tabs and code may, each inside its own box.
4. Everything a finger presses is at least 44 by 44 px, 8 px away from the next.
5. Nothing depends on hover.

## How to decide

**The widths.** The library changes at 768 px and 1024 px (`md`, `lg`). Room for the content, page padding taken off:

| Window | Frame | Content |
| --- | --- | --- |
| 390 | No rail; bottom bar or drawer | 358 px |
| 768 | Rail with icons only, 64 px. The full rail of 256 px would leave 464 px | 656 px |
| 1440 | Full rail, 256 px | 1120 px |

`AppShell` does not narrow the rail at 768 px: call `api.collapseSidebar()` from `useAppShell()` while `state.isTablet`.

**What each region becomes.**

| Region | 390 | 768 | 1440 |
| --- | --- | --- | --- |
| Areas | 2 to 5: bottom bar. 6 or 7: drawer. Never both | Rail, icons | Rail, names |
| Page header | The main action beside the title if both fit, else below. Then a "More actions" menu | Title, up to 2 actions beside it | Title, up to 3 |
| Search and filters | Search, and one "Filters" button with a count that opens a bottom sheet | Search and 2 filters | Search and 3 filters |
| Table | List: name, one muted line, one line with status and amount | Table, up to 5 columns | Table, up to 7 |
| Numbers | One under another; the 3 that matter first | 2 in a row | 3 or 4 |
| Cards | 1 in a row | 2 | 3 or 4 |
| List beside its detail | List; a press opens the detail as a page with a Back button | List 280 to 320 px, detail the rest | List 320 px, detail the rest |
| Side panel of a page | The object's page | The object's page | 360 to 480 px |
| Side column of a record | Under the main content; status and owner move above it | Under it | 320 px beside it |
| Tabs | One row that scrolls; the chosen one in view | One row | One row |
| Form | One column, fields as wide as the page | One column, 576 px | One column, 576 px |
| Dialog | `Dialog`, 358 px wide, buttons stacked. Over 4 fields: a page | 512 px | 512 px |
| Sheet | `side="bottom"` for filters, choices and up to 4 fields, else a page | `side="right"`, 384 px | 384 px |
| Menu | Same menu | Same | Same |
| Board | One column of 280 px and the edge of the next; scrolls sideways | 2 columns | 3 or 4 |
| Calendar | `day`. A week leaves about 40 px for a day | `week` | `week` or `month` |
| Chart | Full width, 200 px high, up to 6 labels | 230 px high | 230 px or more |

**Where the main button goes on a phone (under 640 px).** Beside the title whenever the title and the button fit on one line at 390 px, otherwise below the text. A description does not count: it takes the width beside them, down to 192 px, and with less the button goes below. `PageHeader` does this by itself in both. Do not force it with a class.

**How, in React.**

- Layout: classes, `flex flex-col gap-6 lg:flex-row`. They are right before any script runs; `useAppShell().state.isMobile` is set only after the first paint, so use it for behaviour, not for looks.
- A part that sits in a pane follows its own room, not the window: `CardGrid` does it by itself; elsewhere `@container` on the parent.
- Table and list: render `ListItemGroup` in `md:hidden` and the table in `hidden md:block`, from the same data.
- Bottom bar: `AppShell.MobileNav` shows below 768 px only and keeps the content clear of itself. Any other fixed bar needs `pb-20` on the content.
- Drawer: `AppShell.Header` draws its button below 768 px. Render `AppShell.Overlay` too. `Sidebar` is `hidden` below 768 px, also inside the drawer: put `NavItem`s there, or give `Sidebar` the class `!flex`.
- `ResizableLayout` keeps its panes side by side at every width. Below 768 px render one pane, chosen by the address, with `PaneHeader leading={…Back}`.
- `LineChart` measures its room and keeps its text at 12 px. `Chart`, `Histogram` and `ScatterPlot` shrink like a picture, text too: pass the real `width`, such as 358.
- Text beside something else gets `min-w-0` and `truncate`, or the row becomes wider than the phone.

**How, in Flutter.**

- `LayoutBuilder` for a part, `MediaQuery.sizeOf(context).width` for the frame. Compare with 768 and 1024.
- `RefractionAppShell` turns `leftSidebar` into a drawer below `mobileBreakpoint` (768). It draws no button: put a `RefractionIconButton` in the header that calls `RefractionAppShell.of(context)?.toggleLeftSidebar()`, with the `context` of a widget inside the shell.
- `RefractionBottomNav` goes in `footer`, only below 768. `RefractionAdaptiveTabNav.isDocked(context)` says where its bar belongs.
- `RefractionStatGrid` goes to one column below 600 px of its own room, `RefractionCardGrid` by `minCardWidth`.
- Wrap the page in `SafeArea`. Sheets and bars of the library already keep clear of the notch and the home bar.

**Touch sizes.**

| Control | As it is | For a finger |
| --- | --- | --- |
| React `Button`, `Input`, `Select` | 40 px | In the app's stylesheet, after the theme: `@media (pointer: coarse) { :root { --input-height: 2.75rem } }` |
| React `IconButton`, single `Button` | 40 px | `minTapTarget={44}`; `touchTarget` |
| Flutter button, field | 36 px | `controlHeightMd: 44` in the theme on phones, or `RefractionButtonSize.lg` |
| Flutter `RefractionIconButton` | 44 px | Nothing |
| `Checkbox`, `Switch` | 16 and 20 px high | The whole row is the label: `<label className="flex min-h-11 items-center gap-3">` |
| `Tabs`, `SegmentedControl`, `Pagination` | 32 and 36 px | `--rfr-tabs-trigger-height`, `--rfr-segmented-control-item-height` and `--rfr-pagination-height: 2.75rem` in the same place |
| `ListItem` | 56 px, compact 44 | Nothing |
| `ReactionBar` | 28 px, pressed on 44 | Nothing |

**The keyboard on the screen** takes about 40% of a phone's height.

1. Text in a field under 16 px makes Safari on iPhone zoom in, and fields here have 14 px. In the same `@media` block set `--rfr-input-font-size`, `--rfr-textarea-font-size`, `--rfr-native-select-font-size`, `--rfr-search-bar-font-size` and `--rfr-composer-font-size` to `1rem`.
2. Say which keyboard: `type="email"`, `type="tel"`, `inputMode="decimal"`, `autoComplete`; in Flutter `keyboardType`.
3. The main button stays reachable: at the end of the form in the page's scroll, never in a bar fixed to the bottom. Hide a bottom bar while a field has focus.
4. A web `Dialog` is centred on the whole window, so its lower part lies under the keyboard. When it has a field, pin it to the top on phones: `<DialogContent className="max-md:!top-4 max-md:!translate-y-0">`. `interactive-widget=resizes-content` in the viewport tag solves it in Chrome, not in Safari.
5. In Flutter, sheets and dialogs move above the keyboard by themselves. Put content that may be taller in a `SingleChildScrollView`, and leave `resizeToAvoidBottomInset` of `Scaffold` on.
6. `Composer` sends with Enter when there is a real keyboard and makes a new line on touch. Keep its send button visible.

## Examples

- Wrong: the desktop table at 390 px, scrolled sideways to reach the status. Right: a list with name, supplier, and "Late · 14 Apr · €1,200.00".
- Wrong: bottom bar and menu button on the same phone screen. Right: one of them, by the number of areas.
- Wrong: Edit appears when the pointer is on the row. Right: a "More actions" button that is always there.
- Wrong: "Please use a computer for this page." Right: the same task on 3 short pages.
- Wrong: a side sheet with 7 fields at 390 px. Right: the form as a page, with Back and "Save changes" under the last field.

## Check

- `refraction screen <url> --size 390x844`, then `768x1024` and `1440x900`. Also `--device phone`, which has touch, so that the rules for a finger apply.
- `refraction layout <url> --device phone --flat` ends each line in `@x,y WxH`: for every control x + W is at most 390 and H at least 44. A control enlarged by `touchTarget` or `minTapTarget` still shows its drawn size.
- In the browser's console at 390 px: `document.documentElement.scrollWidth <= innerWidth` is `true`. Try 320 px as well; a desktop at 400% zoom is that narrow.
- Do the first daily task with a thumb on a real phone, with the keyboard open: the field in focus and the main button can both be reached.
- Turn the phone sideways (844 by 390): dialogs scroll inside, and their buttons can be reached.
- Compare the list of actions at 390 and 1440 px: they are the same.
