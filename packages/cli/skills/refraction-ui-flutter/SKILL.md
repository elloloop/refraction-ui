---
name: refraction-ui-flutter
description: Build and change Flutter interfaces with Refraction UI, using its `refraction` command to pick a screen layout, find widgets, read their real parameters and check the result. Use when adding or changing a screen, form, dialog, table, menu or any other interface in a Flutter app that depends on `refraction_ui`.
---

# Building with Refraction UI in Flutter

The `refraction` command comes with the installed `refraction_ui` package, so what it prints is
true for the version this project uses. Trust it over memory and over the website, which shows
the latest version. Run it inside the app's own folder:
`dart run refraction_ui:refraction …`. It needs Node.js 22 or newer on the machine.
Nothing it does uses a model, so it costs only what you read. Every command takes `--json`, which
is longer: use it in scripts, not to read.

## Before you write interface code

1. Decide where the screen sits: `refraction guide product-structure` for the areas and screens of
   the product, `refraction guide navigation` for how people reach them.
   For more than one screen, write the plan down first as that guide shows and run `refraction map`
   on it: it finds screens nobody can reach and tasks that take too many steps.
2. Pick a layout: `refraction guide` lists them, and `refraction guide list-detail` prints one with
   the code of the whole screen. Start from that code, keep its arrangement and put in your own
   data and words. `--no-code` prints the guide alone, for a screen that is there already.
3. Find the widget by what it is for: `refraction search "pick a date"`.
4. Read it: `refraction show date-picker`. It prints the import line, every parameter with its
   type and default, the enums and classes those parameters need, and an example. Use no
   parameter that is not listed. A parameter marked `?` may be left out. For the same screen in
   React, the line `In React:` names the component.

## While you write

- Import `package:refraction_ui/refraction_ui.dart`. A file under `package:refraction_ui/src/`
  may move in any release.
- Use a Refraction widget before a Material or Cupertino one. Write an `ElevatedButton`, a
  `TextField`, a `Switch` or an `AlertDialog` only when `refraction search` has nothing that fits.
- Colours come from the theme: `context.refractionColors.primary`. `refraction tokens` lists
  them and `refraction tokens primary` shows values. `Color(0xFF…)` and `Colors.grey` ignore the
  theme and break dark mode.
- When there is a `refraction.theme.json`, the theme is changed there and never in the files it writes:
  edit it and run `refraction theme build`. `refraction theme import app.css` makes one from the CSS of the
  web app, so that both look the same.
- Icons: `RefractionIcon(RefractionIcons.search)`, the line icons the components draw themselves.
- Inter and JetBrains Mono come with the package and every theme uses them. For your own `Text`
  widgets set `ThemeData(fontFamily: RefractionFonts.sans)`; do not add a font package for them.
- Every Refraction widget looks for a `RefractionTheme` above it. The app wraps itself in one
  where it calls `runApp`.

## Before you say it is done

1. Go through "Mistakes" in the layout you started from and "Check" in the rules it names, such as
   `refraction guide actions` and `refraction guide states`.
2. `refraction check --since <base branch>` reports only the lines you changed. Fix every error,
   and every warning that is yours. For a deliberate exception, put this on the line above:
   `// refraction-ignore-next-line raw-control` and say why in the same comment.
3. `flutter analyze` and the tests still decide whether the code is right: `refraction check`
   only finds what they cannot, such as a Material widget where Refraction has one.
4. When the app runs on the web, look at it: `refraction screen localhost:8080` in light and
   `--theme dark`, and `--device phone`. Open the pictures.

## When something is wrong

- A missing theme, or an import that fails: `refraction doctor` says why and how to fix it.
- Before updating the package: `refraction update` lists what the newer version changes in the
  widgets this project uses, and the new widgets that replace code written here.
- `refraction describe` lists which widgets and types this project uses, and in how many files.
