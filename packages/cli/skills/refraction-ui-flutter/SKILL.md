---
name: refraction-ui-flutter
description: Build and change Flutter interfaces with Refraction UI, using its `refraction` command to find widgets, read their real parameters and check the result. Use when adding or changing a screen, form, dialog, table, menu or any other interface in a Flutter app that depends on `refraction_ui`.
---

# Building with Refraction UI in Flutter

The `refraction` command comes with the installed `refraction_ui` package, so what it prints is
true for the version this project uses. Trust it over memory and over the website, which shows
the latest version. Run it inside the app's own folder:
`dart run refraction_ui:refraction …`. It needs Node.js 22 or newer on the machine.
Nothing it does uses a model, so it costs only what you read. Every command takes `--json`, which
is longer: use it in scripts, not to read.

## Before you write interface code

1. Find the widget by what it is for: `refraction search "pick a date"`.
2. Read it: `refraction show date-picker`. It prints the import line, every parameter with its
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
- Every Refraction widget looks for a `RefractionTheme` above it. The app wraps itself in one
  where it calls `runApp`.

## Before you say it is done

1. `refraction check --since <base branch>` reports only the lines you changed. Fix every error,
   and every warning that is yours. For a deliberate exception, put this on the line above:
   `// refraction-ignore-next-line raw-control` and say why in the same comment.
2. `flutter analyze` and the tests still decide whether the code is right: `refraction check`
   only finds what they cannot, such as a Material widget where Refraction has one.
3. When the app runs on the web, look at it: `refraction screen localhost:8080` in light and
   `--theme dark`, and `--device phone`. Open the pictures.

## When something is wrong

- A missing theme, or an import that fails: `refraction doctor` says why and how to fix it.
- Before updating the package: `refraction update` lists what the newer version changes in the
  widgets this project uses, and the new widgets that replace code written here.
- `refraction describe` lists which widgets and types this project uses, and in how many files.
