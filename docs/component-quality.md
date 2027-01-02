# What a component has to be

Three things, in this order:

1. **It has no visible faults.** Not a pixel off, no text that is hard to read, nothing cut or
   overlapping: in every theme, light and dark, at every size and in every state.
2. **A brand can make it its own, to the pixel.** Fill, text, outline, corners, size, padding, type,
   shadow, motion: each can be set without a fork and without fighting our classes.
3. **It follows the same tokens as every other component.** Change a theme token once and
   everything moves with it.

Button is the worked example of each: `packages/button/src/button.styles.ts`,
`docs-site/src/app/components/button/`, `packages/flutter/lib/src/components/button.dart`,
`packages/flutter/test/button_test.dart`.

## Web

A class reads the component's own custom property and falls back to the theme's token:

```ts
'bg-[var(--rfr-switch-track-bg-on,hsl(var(--primary)))]'
'rounded-[var(--rfr-card-radius,var(--card-radius,var(--radius)))]'
'text-[length:var(--rfr-badge-font-size,var(--font-size-xs,0.75rem))]'
```

- Names: `--rfr-<component>[-<part>][-<variant>]-<property>[-<state or size>]`. Properties: `bg`, `fg`,
  `border`, `border-width`, `radius`, `ring`, `shadow`, `height`, `width`, `size`, `padding-x`, `padding-y`,
  `gap`, `font-size`, `font-weight`, `duration`. The default variant and size have no suffix.
- Every one is in the component's `TokenContract` with the same fallback and a description, and every
  one declared is read. Expose what a brand would set; plain layout (`flex`, `min-w-0`) stays a class.
- Write class names out in full: Tailwind finds them by reading the source.
- Text needs its kind in brackets, `text-[color:…]` and `text-[length:…]`; so do `border-[color:…]`,
  `border-[length:…]`.
- Focus is an outline, `focus-visible:[outline:2px_solid_var(--rfr-x-ring,hsl(var(--ring)))]` with an
  `outline-offset`. Shadows are `[box-shadow:var(--rfr-x-shadow,var(--shadow-sm))]`: a theme may set a
  shadow to `none`, which breaks Tailwind's `shadow-*` and `ring-*` on the same element.
- Theme tokens to fall back to: colours in `packages/tailwind-config/src/colors.ts`; `--radius`,
  `--button-radius`, `--card-radius`, `--badge-radius`, `--avatar-radius`, `--radius-pill`, `--radius-sheet`;
  `--input-height`, `--card-padding`; `--font-size-*`; `--shadow-*`, `--card-shadow`, `--button-shadow`,
  `--dropdown-shadow`, `--dialog-shadow`; `--border-width`, `--disabled-opacity`, `--transition-duration`.
  Buttons use the button's radius, surfaces the card's, fields `calc(var(--radius) - 2px)`.
- A status colour as words or an icon on a surface is `--success-text` (and `destructive`, `warning`,
  `info`, `pending`, `primary`), never the fill colour. On its own fill it is `--success-foreground`.
- A component that draws a button, badge, input or avatar uses ours.
- Motion stops under `prefers-reduced-motion`.

## Flutter

- `Refraction<Name>Style extends RefractionComponentStyle<…>`: optional fields, a `merge`, and a `style`
  parameter on the widget. The widget's `style` beats the theme's `componentStyles`, which beats the
  tokens. Widgets that share a file may share a style.
- Colours from `theme.colors` (`successText`, `successForeground`, … as on the web), text from
  `resolvedTypography` roles, corners from `radiusSm/Md/Lg/Pill/Sheet` and `buttonRadius`, `badgeRadius`,
  `avatarRadius`, room from `spacing*` and `cardPadding`, shadows from `cardShadow`, `dropdownShadow`,
  `dialogShadow` and `buttonShadow`, heights from `controlHeight*`, focus from `focusRingWidth`,
  `motionDuration`, `motionCurve`, `disabledOpacity`.
- `lib/src/internal/theme_measures.dart` has two more. `lineWidth` is for a line that has to be there, of a
  field or a panel on the page: at least 1, as `max(1px, var(--border-width))` is on the web. The edge of a card
  or a dialog is `borderWidth`, which a theme may set to 0. `rowHeight` is for what stands in a row with others
  of its kind, such as a place in a sidebar: 4 less than a field.
- Existing constructor parameters keep working and win over the style.
- `MediaQuery.disableAnimationsOf(context)` stops motion.
- A test calls `expectReadableInEveryTheme` (`test/theme_sweep.dart`) with every variant and state, and
  one proves that style, theme style and tokens are used in that order.

## The same on both sides

React and Flutter have the same components, parts, options, values, defaults and style settings.
`node scripts/sync-check.mjs [name]` compares the catalogues that the two builds leave in `cli/`, and CI fails
on what differs.

The themes have the same names and values too. Their source is `packages/tailwind-config/src/themes`.
`pnpm tokens` writes it to `packages/tailwind-config/theme-tokens.json` and to the Dart themes in
`packages/flutter/lib/src/theme/web_themes.g.dart`; `node scripts/theme-tokens.mjs --check` fails when those
are not current. The tests `theme-tokens.test.ts` and `theme_tokens_test.dart` hold the presets, the
stylesheet and the Flutter themes against that one list. So change a value in the source, run the script,
and leave the generated files alone.

An app's own theme goes the same way: `refraction theme build` writes one theme file as CSS and as Dart. Its
code is `packages/cli/src/theme`, and `scripts/theme-tokens.mjs` uses the same `values.ts`. A new colour needs a
rule in `tokens.ts` for when a theme leaves it out; a test fails until it has one. After a change, run the
command in `packages/flutter/test/fixtures/custom_theme`, where `custom_theme_test.dart` compares the two files.

To add an option:

1. Give it one name on both sides, with the same values and the same default. Only what a platform has a habit
   for is called what it is called there: `onValueChange` and `onChanged`, `defaultValue` and `initialValue`,
   `disabled` and `enabled`, `children` and `child`. The habits are the tables in
   `packages/cli/src/catalog/counterparts.ts`. A new line there is for a habit of the platform, never for two
   words that came about by accident.
2. Each `--rfr-<component>-*` property has its field in `Refraction<Name>Style`: `-bg` is `background`,
   `-bg-hover` is `hoverBackground`, `-title-font-size` is in `titleStyle`.
3. If one side already has the option under another word, add the better word to the other side and keep the
   old one working, marked `@deprecated` or `@Deprecated` with what to use instead. The check leaves out
   what is deprecated.
4. Build both catalogues and run the check:

   ```sh
   pnpm turbo run build --filter=@refraction-ui/react
   (cd packages/flutter && flutter pub get) && node packages/flutter/tool/embed_cli.mjs
   node scripts/sync-check.mjs <name>
   ```

A difference is accepted when the other platform cannot have the thing or has no use for it: `ThemeScript`
sets the theme before the first paint of a page that a server has drawn, and no server draws a Flutter app.
That it is not built yet is no reason. Accepted ones are in
`packages/cli/src/catalog/accepted-differences.json`, each with its component, the option as the check prints
it (none for the whole component), and one sentence that says why. `refraction show` prints that sentence
when the other side has no such component. An entry that no longer applies fails the check, so take it off when
the gap closes.

The check does not see the type of an option (text on one side and any content on the other), functions that
are no component, how something looks or behaves, and Astro.

## Its page

- `docs-site/src/app/components/<name>/<Name>.stories.tsx` has a story `Everything` (every variant, size and
  state, with overlays open, long text, empty and full) and `Branded` (another look from custom
  properties alone).
- `preview.tsx` beside it, default export `Preview`, is what the components page shows for it: the real
  component with believable content, at its best, still when nobody touches it. It gets about 320 × 200
  px, and fits 260 px. No portal, no network, nothing that takes focus or plays sound by itself.

## Proof

```sh
node scripts/token-check.mjs <name>              # nothing that no token controls
node scripts/component-sheet.mjs <name> --out <folder>   # every story in every theme, measured and drawn
cd packages/<name> && npx vitest run --config ../../vitest.sources.ts    # same for react-<name>
cd packages/flutter && flutter test test/<name>_test.dart
node scripts/sync-check.mjs <name>               # the same in React and Flutter, after both builds
```

All report nothing wrong, and then somebody **looks at the pictures**, light and dark: a tool does not see
that an icon sits one pixel low.

A value that has to be literal (another company's logo) has `token-check: allow <why>` on its line or
the one above.

## Fields

What a person types into or picks from looks like `packages/input/src/input.styles.ts`: text, select,
combobox, date and time. Each uses its own names (`--rfr-select-*`) with these fallbacks, and does not read
`--rfr-input-*`. `x` below is the component.

| | Class |
| --- | --- |
| Height | `h-[var(--rfr-x-height,var(--input-height,2.5rem))]`; `sm` is `calc(var(--input-height,2.5rem)-0.5rem)`, `lg` is `calc(var(--input-height,2.5rem)+0.25rem)`. One that grows has the same as its `min-h` |
| Corners | `rounded-[var(--rfr-x-radius,calc(var(--radius)-2px))]` |
| Outline | `border-solid border-[length:var(--rfr-x-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-x-border,hsl(var(--input)))]` |
| Under the pointer | `enabled:hover:border-[color:var(--rfr-x-border-hover,hsl(var(--foreground)/0.25))]`; the fill stays. One that can be read-only or invalid: `hover:[&:enabled:not([data-readonly],[aria-invalid=true])]:border-[…]` |
| Fill, text | `bg-[var(--rfr-x-bg,hsl(var(--background)))] text-[color:var(--rfr-x-fg,hsl(var(--foreground)))]` |
| Shadow | `[box-shadow:var(--rfr-x-shadow,var(--shadow-sm))]` |
| Room, type | `px-[var(--rfr-x-padding-x,0.75rem)]` in every size; `--font-size-xs` / `-sm` / `-base` for `sm` / default / `lg` |
| On a touch screen | `touchTextClass` from `@refraction-ui/shared` on the control itself: text of at least 16px (`--input-touch-font-size`), under which a phone zooms the page. One with its own size also has `[--typed-text-size:var(--rfr-x-font-size,…)]`. `packages/astro-meta/__tests__/touch-text.test.tsx` checks every control |
| Placeholder, nothing picked | `text-[color:var(--rfr-x-placeholder,hsl(var(--placeholder,var(--muted-foreground))))]` |
| Icons | 16px, `padding-x` from the edge, 8px from the text, `hsl(var(--muted-foreground))` |
| Focus, or its list is open | `focus-visible:[outline:2px_solid_var(--rfr-x-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px]`: the ring lies over the outline and nothing moves |
| Invalid | `aria-[invalid=true]:border-[color:var(--rfr-x-border-invalid,hsl(var(--destructive-text,var(--destructive))))]`, and the focus ring in the same colour. The attribute alone is enough |
| Read-only | `hsl(var(--muted))` as fill, at full strength, no shadow, the same outline under the pointer, placeholder in `--muted-foreground` |
| Disabled | `disabled:cursor-not-allowed disabled:opacity-[var(--rfr-x-disabled-opacity,var(--disabled-opacity,0.5))]`, icons too; nothing changes under the pointer |
| Motion | `transition-[color,background-color,border-color] motion-reduce:transition-none` |

- `cn` does not settle conflicts: the outline and ring of a state are a variant beside the neutral ones, not
  a second class on top. `aria-[…]` and `enabled:hover:` need no such care.
- Too long a value ends in `…` (`text-ellipsis`, or `truncate` on a button's text).
- The words under a field are `--font-size-xs`, 6px below it: `--muted-foreground`, or `--destructive-text`
  for an error.
- Flutter: `controlHeightMd` high (`Sm`, `Lg`), `radiusSm`, `lineWidth` in `colors.input`, fill
  `colors.background`, `spacingMd` left and right, `body` text. Focus is `focusRingWidth` in `colors.ring`,
  painted over the outline in a `foregroundDecoration` that is always there, if only empty: one that comes
  and goes builds the text field anew and it loses the keyboard. Invalid is `colors.destructiveText`. What
  is typed into sits in `lib/src/internal/field_frame.dart`, which does all of this.

## Menus

Dropdown and context menu, command palette, and the lists of select and combobox are one design. They
read the same `--rfr-menu-*`, so a brand sets one property and all of them change; set on one element
it changes that menu alone. No component has its own name for these. A component's `TokenContract`
lists its own (`--rfr-select-…` for the trigger, for instance) and those of the menu it writes itself.

`packages/dropdown-menu/src/dropdown-menu.styles.ts` holds the tokens (`menuTokens`) and the classes
(`menuSurfaceClass`, `menuRowClass`, `menuRowActiveClass` and so on). A package depends on it and takes
the classes from there; it does not write them out.

- **Surface**: popover colours, an edge of `--border-width`, the card's corners, `--dropdown-shadow`,
  4 px of room around the rows, at least 10 rem wide, 4 px from its trigger. It never leaves the
  window: it flips or scrolls. It fades and grows in once, quickly, and not under reduced motion.
- **Row**: at least 2 rem high, 8 px left and right, `--font-size-sm` on a 20 px line, 8 px between
  icon, text and shortcut. Its corners are the surface's less the room around it, so they are concentric.
- **Active row**: one at a time, filled with `accent`, text and icon in `accent-foreground`. Pointer and
  keyboard move the same highlight, so there is no separate `hover:` fill. A row that takes the real
  focus also has the ring for the keyboard, drawn inside.
- **Icons**: 16 px, `muted-foreground`, in the row's own colour while it is active.
- **Match** (the letters a search found): weight 600 in the row's own colour, no fill, as the active row
  is the one that is filled; in a muted second line, the colour of the first. The row sets it for
  HighlightText from `--rfr-menu-match-bg`, `-fg` and `-font-weight` (Flutter: `matchStyle`).
- **Chosen** (select, checkbox and radio rows): a 16 px check or an 8 px dot, not a second fill.
- **Destructive**: `--destructive-text`, and 8% of the same colour behind it while active. It must read
  on that tint too.
- **Disabled**: `--disabled-opacity`, no highlight.
- **Heading**: `--font-size-xs`, weight 500, `muted-foreground`, as written, never in capitals.
- **Separator**: 1 px of `border` from edge to edge, 4 px above and below.
- **Shortcut**: at the end, `--font-size-xs`, `muted-foreground`, in the row's own colour while it is
  active, no added letter spacing.
- **Nothing found**: one centred line in `muted-foreground`, 1.5 rem above and below.

In Flutter `RefractionMenuStyle` (`components/dropdown_menu.dart`) is the counterpart of `--rfr-menu-*`
for all of them, and `internal/menu_look.dart` resolves it and draws the surface and the row. On phones
a row is 44 px high.

## Navigation

A link, row or tab that leads to another place looks the same wherever it is: sidebar, nav item, navbar,
mobile nav, bottom nav, adaptive tab nav. All read the same `--rfr-nav-*`, so a brand sets one property and
every one of them changes. A component has its own names for its size and its surface only, and its
`TokenContract` lists the `--rfr-nav-*` next to them (`navTokens`). `packages/nav-item/src/nav-item.styles.ts`
holds the classes: `navEntryClass`, `navEntryIdleClass` and `navEntryCurrentClass`.

| | Class |
| --- | --- |
| Corners | `rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))]` |
| Text | `text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))]`; `--font-size-xs` under an icon |
| At rest | `text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-nav-font-weight,500)]`, no fill |
| Under the pointer | `hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-nav-fg-hover,hsl(var(--foreground)))]` |
| Pressed | `active:bg-[var(--rfr-nav-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]` |
| Current | `bg-[var(--rfr-nav-bg-current,hsl(var(--accent)))] text-[color:var(--rfr-nav-fg-current,hsl(var(--accent-foreground)))] [font-weight:var(--rfr-nav-font-weight-current,600)]` |
| Focus | `focus-visible:[outline:var(--rfr-nav-ring-width,2px)_solid_var(--rfr-nav-ring,hsl(var(--ring)))] focus-visible:[outline-offset:calc(var(--rfr-nav-ring-width,2px)*-1)]` |
| Motion | `transition-[color,background-color] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none` |

- Rest, hover and pressed are one variant and current is the other: current does not answer the pointer, and
  `cn` settles no conflict. Hover is always the weaker of the two, so nobody takes it for the place they are at.
- Current is told by fill, weight and `aria-current="page"`, never by a colour alone. A rail or a row in a
  list may add a bar at its start.
- Nothing moves. The ring lies inside, where no bar cuts it off, and an entry in a row reserves the width of
  its heavier text.
- Icons are 20px (`--rfr-nav-icon-size`) and take the colour of the text. A component's own size falls back to
  that one: `var(--rfr-bottom-nav-icon-size,var(--rfr-nav-icon-size,1.25rem))`. A count is our Badge, at the end.
- At least 44px high where a finger presses it, 36px in a bar for the pointer. The whole entry is the target.
- On a surface with colours of its own the fallback is that surface's: a sidebar has
  `var(--rfr-nav-bg-current,hsl(var(--sidebar-accent,var(--accent))))`.
- What the entries sit in is a `<nav>` with a name.
- Tabs switch a view in place and are not navigation: they look like a segmented control.
- A link in a footer or in running text is a text link, not an entry: `muted-foreground` at rest, `foreground`
  under the pointer and in focus, the ring 2px outside, never a fill.
- Flutter: `RefractionNavStyle` (`components/nav_item.dart`) is the counterpart of `--rfr-nav-*` for all of
  them, and `internal/nav_look.dart` resolves it and draws the entry, with the same numbers: 14px text, small
  corners, 20px icons, the ring inside. A name under an icon has 12px, which the text size for every entry does
  not change.

## Charts

Charts, line chart, funnel, gauge and whatever else draws data. Each has its own names (`--rfr-line-chart-*`)
with these fallbacks. The worked example is `packages/line-chart/src/line-chart.styles.ts`.

| | Class |
| --- | --- |
| Axis text | `fill-[var(--rfr-x-axis-fg,hsl(var(--muted-foreground)))] text-[length:var(--rfr-x-axis-font-size,var(--font-size-xs,0.75rem))] tabular-nums` |
| Grid | `[stroke:var(--rfr-x-grid-border,hsl(var(--border-subtle,var(--border))))]`, `--border-width` thick, solid, `[shape-rendering:crispEdges]` |
| Zero line | as the grid, in `hsl(var(--muted-foreground)/0.35)` |
| Crosshair | as the grid, in `hsl(var(--muted-foreground)/0.6)` |
| Line | 2px, round joins |
| Point | at least 8px across, with a 2px ring in `hsl(var(--card))`, the colour of what is behind it |
| Tooltip | popover colours, an edge of `--border-width` in `border`, `calc(var(--radius)-2px)`, `--dropdown-shadow`, `--font-size-xs` |

- **Series colours** are the theme's `--chart-1` to `--chart-5`, in that order and round again. There is no
  `--rfr-*` for them: a brand sets `--chart-1` on the chart or around it, a caller passes a colour. A chart of
  one series takes the first. Text is never in the colour of a series: a swatch beside it is.
- **A theme's five** are each 3:1 on its card, light and dark, and any two are told apart by people with
  protanopia or deuteranopia too: 8 apart for them and 15 for everybody else (OKLab, times 100). Hue alone
  does not do that, lightness has to differ. `colorblind.test.ts` in `tailwind-config` and
  `chart_colors_test.dart` measure every theme, and hold Flutter to the values of the web.
- **One measure** that is no series (the bar of a funnel, the arc of a gauge) is `primary` or `foreground`, and
  a status colour only where it says a status, with words beside it.
- **Axis text** keeps its size when the chart shrinks (`fitChart` in `@refraction-ui/charts` draws a chart again
  at the width it has, one to one): labels are left out until none meet, and the last one stays. Ticks are round numbers, few of them. No line along the values axis, only the gridlines.
- **Grid** runs across the values, never along them, and lies under the data.
- **Bars** stand on the zero line, square there and rounded at the far end by at most 4px, no wider than 40px.
  Negative ones hang from it. Two fills that touch, bars or slices, have 2px between them. A gap that the caller
  sets is never wider than a bar.
- **Area** is a wash of the colour of its line, 0.16 strong, that fades out towards zero from both sides
  (`areaFade` in `@refraction-ui/shared`). Under one point there is none.
- **A colour of its own** for one bar, point or slice comes from the caller; a mark without one keeps that of the
  chart. The swatch in the tooltip has the colour of the mark.
- **Gaps**: a value that is missing breaks the line, and one with none beside it is a point.
- **Legend** under the chart: a swatch, 6px, the name in `muted-foreground` at `--font-size-xs`. Two series and
  more always have one; one series that the title names can go without.
- **Tooltip** sits beside the crosshair on the side with more room, never over the points and never past the
  edge of the chart. The label comes first, then a row for each series: swatch, name in
  `muted-foreground`, value at the end in `tabular-nums` and weight 500. The keyboard opens the same one.
  Escape and a touch elsewhere close it, and an arrow key with Alt, Ctrl or Command is left to the browser.
- **Big numbers** have proportional figures, numbers under one another have `tabular-nums`.
- **Nothing to show** keeps the chart's size: the lines of the grid without numbers, or a disc in `muted` for a
  pie and a ring of it for a pie with a hole. A value of zero is not nothing: it has its axis.
- The drawing has `role="img"` and a name. What only the pointer shows, a screen reader gets as text: the values
  are the `<desc>` of the drawing.
- Flutter: `chart1` to `chart5`, `borderSubtle`, `mutedForeground`, `caption` text, `spacingSm` between label
  and plot. `RefractionChartsStyle` (`components/charts.dart`) and `RefractionSeriesLineChartStyle`
  (`components/series_line_chart.dart`) are the counterparts, and `internal/chart_look.dart` holds what both
  draw alike.
