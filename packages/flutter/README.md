# refraction_ui

[![pub package](https://img.shields.io/pub/v/refraction_ui.svg)](https://pub.dev/packages/refraction_ui)
[![pub points](https://img.shields.io/pub/points/refraction_ui)](https://pub.dev/packages/refraction_ui/score)
[![pub likes](https://img.shields.io/pub/likes/refraction_ui)](https://pub.dev/packages/refraction_ui)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![CI](https://github.com/elloloop/refraction-ui/actions/workflows/ci.yml/badge.svg)](https://github.com/elloloop/refraction-ui/actions/workflows/ci.yml)

A **headless, fully accessible, token-driven Flutter UI library**. The Flutter chapter of [Refraction UI](https://github.com/elloloop/refraction-ui) — the same primitives you use on web (React / Astro) and on mobile, sharing a single design-token model so an app can match its brand exactly across every surface.

> **Try it live**: https://elloloop.github.io/refraction-ui/flutter/
>
> The link above runs the Flutter example app compiled to Flutter Web — most components below are interactive there, with light/dark theming and a developer tools panel for poking at tokens.

```yaml
dependencies:
  refraction_ui: ^0.57.0
```

---

## Why refraction_ui

- **Headless first.** Every widget exposes the right hooks for behavior + accessibility, but visual style is driven entirely by `RefractionThemeData`. Re-skin the entire library in one place — no per-widget overrides, no global `Theme` patching.
- **One token model, every framework.** The same color/radius/typography scale powers `@refraction-ui/react`, `@refraction-ui/astro`, and this Flutter package. Mobile and web stay in lockstep without duplicated theme definitions.
- **The same letters and icons on every device.** The package brings Inter, JetBrains Mono and the line icons of the web. See [Fonts](#fonts) and [Icons](#icons).
- **Accessible by default.** Components ship with proper `Semantics`, focus traversal, and keyboard handling. Buttons announce their pressed/disabled state, inputs are labeled, dialogs trap focus, etc.
- **Pure-Dart UI, small dependency footprint.** The components are plain Flutter widgets built on a small set of well-known packages (`characters`, `flutter_markdown`/`markdown`, `flutter_svg`, `lottie`) — no heavyweight vendor SDKs, no plugins and nothing for your build machines to compile. The parts that need native code are packages of their own: [`refraction_ui_media`](https://pub.dev/packages/refraction_ui_media) for video, and [`refraction_ui_clipboard`](https://pub.dev/packages/refraction_ui_clipboard) for images from the clipboard.
- **Across Flutter platforms.** iOS, Android, web, macOS, Windows and Linux.

---

## Live demo

Every component, in both light and dark themes, with code excerpts and developer tools to inspect tokens:

**→ https://elloloop.github.io/refraction-ui/flutter/**

The live demo is built from the [`example/`](https://github.com/elloloop/refraction-ui/tree/main/packages/flutter/example) folder in the source repo and is rebuilt and redeployed on every push to `main`.

---

## Components

The library ships **127 components** (`lib/src/components/`); the most-used ones are listed below. All are token-driven and read from `RefractionTheme.of(context)`.

### Layout & navigation
| Widget | Purpose |
|---|---|
| `RefractionSidebar` | Persistent side navigation with collapsible groups. In a window under 768 wide it is drawn only inside a shell, a sheet, a dialog or a drawer |
| `RefractionNavItem` | One destination of a sidebar or a rail, with a count |
| `RefractionTabs` | Top-bar / segmented tab controller |
| `RefractionAccordion` | Disclosure list with optional `allowMultiple` |
| `RefractionBreadcrumbs` | Trail navigation with overflow handling |
| `RefractionBottomNav` | Mobile bottom navigation |
| `RefractionNavbar` | App-bar with leading/trailing slots |
| `RefractionPageHeader` | The heading of an application page, with a description and actions |
| `RefractionPaneHeader` | The bar across the top of one pane: back, avatar, title and actions |
| `RefractionActionList` | A list whose rows are each one action |
| `RefractionTaskList` | Tasks in groups that fold, to finish, open and select with the pointer or the keyboard |

### Inputs & forms
| Widget | Purpose |
|---|---|
| `RefractionInput` | Text input with label, helper, error states |
| `RefractionField` | A control with a label and a hint, which a screen reader says as its own |
| `RefractionSelect` | Single-value dropdown |
| `RefractionCheckbox` | Tri-state checkbox (true / false / null) |
| `RefractionRadioGroup` | Grouped radio buttons with keyboard nav |
| `RefractionSwatchPicker` | One colour from a few, as round swatches with arrow-key choice |
| `RefractionMultiCombobox` | Search and pick several options, shown as chips |
| `RefractionTimePicker` | Type or pick a time of day |
| `RefractionSplitButton` | A main action with a menu of related ones |
| `RefractionSwitch` | Animated on/off toggle |
| `RefractionOtpInput` | One-time code with auto-advance + paste support |
| `RefractionRichChatInput` | Multi-line input with action slots (send, attach, mic) |
| `RefractionComposer` | Chat composer: auto-grow, IME-safe Enter-to-send, mention/slash/emoji/tag trigger suggestions with atomic tokens, attachments, drafts, edit-in-place |

### Buttons & menus
| Widget | Purpose |
|---|---|
| `RefractionButton` | Variants: primary, secondary, destructive, outline, ghost, link. Sizes: sm / default / lg / icon |
| `RefractionIconButton` | A button that is only an icon, with a name and a tooltip |
| `RefractionCommandMenu` | Searchable command palette (cmd-K style) |
| `RefractionDropdownMenu` | Context menu / overflow menu |

### Feedback
| Widget | Purpose |
|---|---|
| `RefractionAlert` | Inline banner (info, success, warning, destructive) |
| `RefractionToast` | Transient notification with auto-dismiss, a status and at most one action |
| `RefractionSnackbar` | A short message with at most one action, such as Undo; waits while pointed at or focused |
| `RefractionLiveDot` | A small dot that breathes while something is live |
| `RefractionStatusBadge` | A badge with a leading dot or icon for a status in a word |
| `RefractionStepCard` / `RefractionInstructionList` | One step of a guided setup with a live status, and numbered steps |
| `RefractionLevelBars` / `RefractionLiveLevelBars` | Audio level bars, exact or following a live level |
| `RefractionTooltip` | Hover/focus tooltip |
| `RefractionSkeleton` | Pulsing placeholder for loading states |
| `RefractionSpinner` | A ring that turns while something loads |
| `RefractionProgressDisplay` | Determinate / indeterminate progress bar |
| `RefractionSlider` | Single-thumb range input, 0 to 100 in steps of 1 unless you say otherwise |

### Identity
| Widget | Purpose |
|---|---|
| `RefractionAvatar` | Image with fallback initials |
| `RefractionMediaFrame` | A box of a fixed shape for an image or a video, with a corner caption |
| `RefractionBadge` | A compact label in two sizes: a neutral, a brand or a status colour, or an outline. With `onPressed` it is a link |
| `RefractionHighlightText` | Text with the parts that match a search marked |
| `RefractionMarkupText` | Text with bold words, code and widgets in it, or a chat message with links and mentions |
| `RefractionColorChip` | A label with a colour of its own, for a speaker or a tag |
| `RefractionMessageRow` | One message of a conversation: who wrote it, when, the words, and what can be done with it |
| `RefractionThreadSummary` | The line under a message that opens its thread |
| `RefractionJumpToLatest` | A button over a list that goes back to its newest item and counts what came in |
| `RefractionPinnedBar` | The pinned messages of a conversation, one at a time |
| `RefractionReactionTray` | A few reactions to choose from, with the rest behind a button |
| `RefractionGifPicker` | A search for GIFs that the app loads from any source |
| `RefractionAdaptiveTabNav` | The main sections of an app: pills in a wide window, a tab bar at the bottom of a narrow one |
| `RefractionCollapsibleRail` | A page with a rail that can be made small and slides over the page in a narrow window |
| `RefractionIncomingCallCard` | A ringing call with accept, decline and a countdown |
| `RefractionVoiceNote` | A recorded message with play, a waveform to seek on and a speed |
| `RefractionLinkPreview` | A web page's site, title, description and picture, small or full |
| `RefractionFileCard` | A file with its kind, size, upload progress and actions |
| `RefractionFunnelChart` | The steps of a funnel with the share and the drop between them |
| `RefractionSeriesLineChart` | Several series over labelled categories, with a legend and a tooltip |
| `RefractionTable` | A table whose cells hold any widget; it wraps, then scrolls sideways |
| `RefractionHierarchyCanvas` | A tree of cards, laid out for you |
| `RefractionResizableLayout` | Panels with a line between them that is dragged to resize or close them |
| `RefractionVirtualList` | A long list that builds what is near the view and can follow its end |
| `RefractionEventCalendar` | Events by day, week or month, with new ones by drag or keyboard |
| `RefractionContextMenu` | A menu opened by right click, long press or the keyboard |
| `RefractionShortcutsDialog` | A searchable list of keyboard shortcuts |
| `RefractionCommandDialog` | A search palette with filters, groups and recent items |
| `RefractionFloatingPanel` | A small window that rests in a corner of the page |
| `RefractionImageViewer` | Images with zoom, pan and a way through a set of them |
| `RefractionListItem` / `RefractionListItemGroup` | Rows to open or choose from, with a title, a subtitle, a time and an action |
| `RefractionKeycap` / `RefractionKeyLegend` | A key as it is on a keyboard, with the signs of the platform |
| `RefractionShortcutBadge` | The keys of a shortcut, as they are called on the platform |
| `RefractionShortcutListener` | Calls back when the keys of a shortcut are pressed anywhere on the page |

### Theming
| Widget / class | Purpose |
|---|---|
| `RefractionTheme` | InheritedWidget exposing tokens to descendants |
| `RefractionThemeProvider` | Switches between a light and a dark theme, by choice or with the device |
| `RefractionThemeToggle` | Lets a person choose light, dark or what their device says |
| `RefractionThemeData` | The bag of tokens (colors, radii, text style, spacing) |
| `RefractionColors` | Semantic color palette (primary, destructive, accent, …) |

---

## Quick start

```dart
import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() => runApp(
  RefractionThemeProvider(
    light: RefractionThemeData.light(),
    dark: RefractionThemeData.dark(),
    child: const App(),
  ),
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      themeMode: RefractionThemeProvider.of(context).mode,
      // The font of your own Text widgets; components bring theirs.
      theme: ThemeData(fontFamily: RefractionFonts.sans),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: RefractionFonts.sans,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: RefractionButton(
          variant: RefractionButtonVariant.primary,
          onPressed: () => debugPrint('clicked'),
          child: const Text('Get started'),
        ),
      ),
    );
  }
}
```

That's the whole setup. Wrap once in `RefractionThemeProvider`, use widgets anywhere below. The app is light or dark as the device is, until the person chooses.

---

## Theming

Theming is the heart of `refraction_ui`. There is **one place** to configure how everything looks: the `RefractionThemeData` you pass to `RefractionTheme`. Change a token, and every widget that uses it follows. To change one kind of widget everywhere, give the theme a style for it in `componentStyles`; to change a single widget, pass that style as its `style`. The widget's own style wins over the theme's, and the theme's wins over the tokens.

### Use a built-in theme

`RefractionThemeData.light()` and `.dark()` are the `refraction` theme, the same as the web's default, token for token.

```dart
RefractionTheme(
  data: RefractionThemeData.light(),  // or .dark()
  child: child,
)
```

### Override individual tokens

```dart
RefractionTheme(
  data: RefractionThemeData.light().copyWith(
    colors: RefractionColors.light.copyWith(
      primary: const Color(0xFF6366F1),         // brand indigo
      primaryForeground: Colors.white,
    ),
    borderRadius: 12.0,
    fontFamily: 'Figtree', // a font your app declares
  ),
  child: child,
)
```

### Fonts

The package brings **Inter** for text and **JetBrains Mono** (without ligatures) for code, and
every theme uses them, so there is nothing to add to your `pubspec.yaml`. Both have weights 300
to 700; Inter also has italics. They add about 1.35 MB, which a Flutter web app downloads when it
starts. Both are under the SIL Open Font License.

Components take their font from the theme, not from Material's `ThemeData`. For the `Text` widgets
of your own app, give `ThemeData` the same font:

```dart
ThemeData(fontFamily: RefractionFonts.sans)   // RefractionFonts.mono for code
```

To use fonts of your own, declare them in your app's `pubspec.yaml` and name them in the theme:

```dart
RefractionThemeData.light().copyWith(
  fontFamily: 'Figtree',                        // all text
  typography: const RefractionTypography(
    fontDisplay: 'Fraunces',                    // headings and titles only
    fontMono: 'Fira Code',                      // code, file paths, time codes
  ),
)
```

Do this for the dark theme too, and give `ThemeData(fontFamily: …)` the same family.

### Icons

Components draw the line icons of the web, not Material icons, and you can use them too:

```dart
const RefractionIcon(RefractionIcons.search)
const RefractionIcon(RefractionIcons.close, size: 16, semanticLabel: 'Close')
const RefractionIcon(RefractionIcons.chevronRight, mirrorsInRtl: true)
```

- `RefractionIcons` holds the drawings; each is a `RefractionIconShape`.
- `RefractionIcon` draws one. Size and colour come from the surrounding `IconTheme` unless you
  give `size` or `color`, as with `Icon`. `strokeWidth` is on a 24-unit square, so it grows with
  the size.
- A screen reader passes over it unless it has a `semanticLabel`.
- It flips where text is read from right to left only with `mirrorsInRtl: true`.

Where a component takes an icon widget, any widget still works, `Icon(Icons.add)` included. In a
test, find a default icon by its shape, not by `Icons.…`:

```dart
find.byWidgetPredicate(
  (w) => w is RefractionIcon && w.shape == RefractionIcons.close,
)
```

### Switch theme at runtime

`RefractionThemeProvider` shows the light or the dark theme: what the person chose, or what their device says. Any `RefractionThemeToggle` below it changes the choice.

```dart
RefractionThemeProvider(
  light: RefractionThemeData.light(),
  dark: RefractionThemeData.dark(),
  initialMode: savedMode,    // ThemeMode.system when left out
  onModeChanged: saveMode,   // keep it for the next time
  child: Builder(
    builder: (context) => MaterialApp(
      themeMode: RefractionThemeProvider.of(context).mode,
      theme: ThemeData(fontFamily: RefractionFonts.sans),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: RefractionFonts.sans,
      ),
      home: const HomePage(),
    ),
  ),
)

// Anywhere inside:
const RefractionThemeToggle()
const RefractionThemeToggle(variant: RefractionThemeToggleVariant.dropdown)
RefractionThemeProvider.of(context).setMode(ThemeMode.dark)
```

### Mirror your web brand exactly

Because the React/Astro packages and this Flutter package consume the **same token names** (`primary`, `primaryForeground`, `destructive`, `border`, `radius-md`, …), you can keep mobile and web visually identical by exporting one source of truth (e.g. a JSON file) and feeding it into both:

```dart
// Web team's tokens.json -> these RefractionColors values
RefractionColors.light.copyWith(
  primary: Color(0xFF<from-tokens.json>),
  // …
)
```

---

## Recipes

### Form with validation

```dart
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});
  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _email = TextEditingController();
  String? _error;

  void _submit() {
    setState(() {
      _error = _email.text.contains('@') ? null : 'Enter a valid email';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionField(
          label: 'Email',
          error: _error,
          child: RefractionInput(
            controller: _email,
            placeholder: 'name@example.com',
          ),
        ),
        const SizedBox(height: 12),
        RefractionButton(
          variant: RefractionButtonVariant.primary,
          onPressed: _submit,
          child: const Text('Sign up'),
        ),
      ],
    );
  }
}
```

### Loading state with Skeleton

```dart
FutureBuilder<List<Item>>(
  future: api.fetchItems(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return Column(
        children: List.generate(5, (_) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: RefractionSkeleton(height: 56, width: double.infinity),
        )),
      );
    }
    return ItemList(items: snapshot.data!);
  },
)
```

### Toast notifications

```dart
RefractionButton(
  onPressed: () => RefractionToast.show(
    context: context,
    variant: RefractionToastVariant.success,
    title: 'Saved',
    description: 'Your changes are live.',
    actionLabel: 'View',
    onAction: _openChanges,
  ),
  child: const Text('Save'),
)
```

### Command palette (cmd-K)

```dart
RefractionCommandMenu(
  groups: [
    RefractionCommandGroup(
      items: [
        RefractionCommandItem(
          label: 'New file',
          icon: const RefractionIcon(RefractionIcons.plus),
          onSelected: _newFile,
        ),
        RefractionCommandItem(
          label: 'Open project',
          icon: const RefractionIcon(RefractionIcons.folder),
          onSelected: _open,
        ),
      ],
    ),
  ],
)
```

More recipes — including a complete family-calendar app and a pregnancy tracker built entirely with `refraction_ui` widgets — live under [`example/lib/apps/`](https://github.com/elloloop/refraction-ui/tree/main/packages/flutter/example/lib/apps).

---

### A composer for a coding agent

```dart
RefractionComposer(
  prefixModes: const [
    ComposerPrefixMode(id: 'shell', symbol: '!', label: 'Shell command'),
  ],
  history: const [ComposerHistoryEntry(text: 'Explain the failing test')],
  collapsePastes: const ComposerPasteCollapse(),
  onSubmit: (message) => send(message.plainText, mode: message.prefixMode),
)
```

`!` in an empty message switches the mode on, and Backspace in the empty field leaves it.
ArrowUp and ArrowDown go through the messages sent before, and Ctrl+R searches them. A long
paste shows as one short piece and is sent in full. A `ComposerCandidate.hint` shows behind its
command until somebody types there. With your own `RefractionComposerController`, give these to
the controller.

### Clipboard images in Flutter composers

Set `onImagesPasted` to stage PNG/JPEG clipboard items in your application's
existing attachment workflow. Each `ComposerClipboardImage` has `name`,
`contentType`, and `bytes`; add the upload's chip through `controller.addAttachment`
and update its status/progress as usual. Image paste never submits automatically.
Use `onPasteError` for diagnostics; the composer also shows `pasteFailedNotice`.
The Flutter gallery Composer example and isolated input harness demonstrate the
public callback. See [COMPOSER_TESTING.md](COMPOSER_TESTING.md#opt-in-clipboard-images)
for platform boundaries, reader injection, privacy and limits.

In a browser that is all. On iOS, Android, macOS, Windows and Linux, Flutter's own clipboard
has plain text only, so also add
[`refraction_ui_clipboard`](https://pub.dev/packages/refraction_ui_clipboard) and register it
before `runApp`:

```dart
void main() {
  RefractionSuperClipboard.register();
  runApp(const MyApp());
}
```

It compiles native code, and its README says what your build machines need for that. Without
it, text is pasted as before. Pasting an image then does nothing, and a debug build prints what
is missing. To use another reader, extend `RefractionRichClipboard` and set
`RefractionRichClipboard.instance`.

## Command line

The package comes with the `refraction` command, the same one the web packages have. It knows the
version your app resolved, so what it prints matches what you can import:

```bash
dart run refraction_ui:refraction doctor                 # is the app set up: the package, the theme, the imports
dart run refraction_ui:refraction search "pick a date"   # find a widget by what it is for
dart run refraction_ui:refraction show date-picker       # its import, every parameter, its enums and an example
dart run refraction_ui:refraction tokens primary         # a colour's values, and how code reads it
dart run refraction_ui:refraction check --since main     # imports that fail, Material widgets and fixed colours
dart run refraction_ui:refraction update                 # what a newer version changes for the widgets you use
dart run refraction_ui:refraction create my_app          # a new app that uses Refraction
dart run refraction_ui:refraction theme build            # one theme file as Dart, and as CSS for the web
```

### One theme for Flutter and the web

Write the theme once, in `refraction.theme.json`, and let `theme build` write the Dart and the CSS:

```json
{
  "output": { "dart": "lib/theme.g.dart", "css": "../web/src/theme.css" },
  "themes": {
    "brand": {
      "light": { "background": "#fffdf8", "primary": "#0f766e", "radius": "0.75rem" },
      "dark": { "background": "#10201e" },
      "extra": { "light": { "calendar-work": "#aa3300" }, "dark": { "calendar-work": "#ff9966" } }
    }
  }
}
```

```dart
import 'theme.g.dart';

RefractionTheme(data: dark ? brandDark : brandLight, child: child)
```

What you leave out is worked out once and written into both files, so the app and the site have the same
colours. `extra` is for colours of your own: `brandLightExtra.calendarWork`. `theme import app.css` makes the
file from the CSS of a site, and `theme build --check` fails in CI when a written file is out of date. The
command lists what has no setting in Flutter, such as `hover-effect`, and the fonts your app has to bring.

### About the command

It needs Node.js 22 or newer on the machine. It follows fixed rules: it uses no AI model and sends
nothing about your project anywhere. `doctor` and `update` ask pub.dev for the latest version;
`doctor --offline` does not. `help` lists every command, and each takes `--json`.

`check` reports a Material or Cupertino widget only when your version of the package has a widget
for it, a colour written as `Color(0xFF…)` or `Colors.red` in place of `context.refractionColors`,
and an import of a file under `package:refraction_ui/src/`. For a deliberate exception, put
`// refraction-ignore-next-line raw-color` on the line above, and say why. Settings go in
`pubspec.yaml`:

```yaml
refraction:
  check:
    ignore: [lib/generated]
    off: [raw-color]
```

`dart run refraction_ui:refraction skills add` teaches the coding agents in a project to use the
command. Drawing a widget to a picture (`preview`) is for the React package so far; `screen <url>`
photographs an app that runs on the web.

## Compatibility

| Requirement | Version |
|---|---|
| Dart SDK | `^3.10.1` |
| Flutter | `>= 3.44.0` |
| Platforms | iOS, Android, Web, macOS, Windows, Linux |

Null-safety is on.

---

## Sister packages (one design system, every framework)

| Package | Framework | npm / pub |
|---|---|---|
| **`refraction_ui`** (this) | **Flutter** | [pub.dev/packages/refraction_ui](https://pub.dev/packages/refraction_ui) |
| `refraction_ui_media` | Flutter, video | [pub.dev/packages/refraction_ui_media](https://pub.dev/packages/refraction_ui_media) |
| `refraction_ui_clipboard` | Flutter, images from the clipboard | [pub.dev/packages/refraction_ui_clipboard](https://pub.dev/packages/refraction_ui_clipboard) |
| `@refraction-ui/react` | React | [npm](https://npmjs.com/package/@refraction-ui/react) |
| `@refraction-ui/astro` | Astro | [npm](https://npmjs.com/package/@refraction-ui/astro) |

Mix freely — the design tokens are shared, so a Next.js admin and a Flutter mobile app speak the same visual language.

---

## Project links

- **Live demo**: https://elloloop.github.io/refraction-ui/flutter/
- **Source repository**: https://github.com/elloloop/refraction-ui (this Flutter package lives at `packages/flutter/`)
- **Documentation site**: https://elloloop.github.io/refraction-ui
- **Issues / feature requests**: https://github.com/elloloop/refraction-ui/issues
- **Changelog**: see `CHANGELOG.md`

---

## Contributing

PRs welcome. Run the package's tests with:

```sh
cd packages/flutter
flutter test
dart analyze
```

The repo's full CI (lint + unit tests + visual regression) runs on every PR via `.github/workflows/ci.yml` and `.github/workflows/test-matrix.yml`.

---

## Emoji, stickers & attribution

`RefractionEmojiPicker` ships the **complete Unicode emoji set (~1,870
glyphs)** as a single generated dataset (`lib/src/data/emoji_dataset.g.dart`,
produced by `tool/generate_emoji_data.dart`) — the same source the composer's
`:shortcode:` resolver consumes, so a picker tap and a `:code:` always agree.

By default the picker renders emoji with the **bundled, platform-uniform
[Twemoji](https://github.com/jdecked/twemoji) set** (SVG, ~8 MB under
`assets/twemoji/`) so emoji look identical on every OS and version — instead of
the host platform's native glyphs, which differ. Rendering goes through a
single `EmojiRenderer` seam, so you can swap it:

```dart
RefractionEmojiPicker(
  // Uniform Twemoji is the default; force native OS glyphs like this:
  emojiRenderer: defaultEmojiRenderer,
  // ...or supply your own (Noto / Fluent / your asset set).
)
```

`RefractionEmojiText` draws the platform's own emoji, as the web does, unless you set
`emojiArtwork: true` or give it an `emojiRenderer`.

Keyboard and pasted Unicode in `RefractionComposer` use the same complete-grapheme
artwork by default. The original text layout and UTF-16 offsets remain intact;
selection, undo, clipboard and IME continue through the native editor. Unsupported
whole sequences and text-presentation variants stay native. Pass
`emojiRenderer: defaultEmojiRenderer` for native glyph rendering, or pass
`emojiRenderer: refractionAnimatedEmojiRenderer` for bundled Noto animation with
Twemoji fallback and a still frame under reduced motion.

`refractionUnicodeEmojiRuns(text)` returns supported whole graphemes and original
ranges. `refractionEmojiTextSpans(text, size: ..., renderer: ...)` is for display
only: hosts must copy their canonical message string, because display WidgetSpans
are placeholders in selectable paragraphs. Never use these spans in an editor.

A small **starter sticker pack** (`refractionStarterStickers()`) ships too —
eight static SVG stickers plus one Lottie-animated sticker — proving both the
static and animated render paths. Hosts add their own packs via
`RefractionEmojiPicker(stickers: ...)`.

> **Twemoji is licensed under [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/).**
> Copyright 2020 Twitter, Inc and other contributors. See [`NOTICE`](NOTICE).
> If you switch the renderer away from Twemoji, that attribution requirement no
> longer applies to your build.

Jumbo emoji-only chat messages (`RefractionChatBubble` with
`emojiArtwork: true`) animate with bundled
**[Noto Animated Emoji](https://googlefonts.github.io/noto-emoji-animation/)**
Lottie files (`assets/emoji_animated/`, listed in `tool/animated_emoji.txt`,
fetched by `dart run tool/fetch_animated_emoji.dart`). Glyphs without a Noto
animation stay static.

> **"Noto Animated Emoji" by Google is licensed under
> [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)** (unmodified).
> Apps that display these animations must carry this credit in their own
> attribution/licence screen. See [`NOTICE`](NOTICE).

## License

MIT © [elloloop](https://github.com/elloloop). See [`LICENSE`](LICENSE).
