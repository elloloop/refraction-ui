---
name: refraction-ui
description: Build and change interfaces with Refraction UI, using its `refraction` command to pick a screen layout, find components, read their real props, draw them and check the result. Use when adding or changing a screen, form, dialog, table, menu, button or any other interface in a project that depends on @refraction-ui/react or @refraction-ui/astro, when choosing colours or theme tokens, when a Refraction component looks wrong or has no styles, or when updating Refraction.
---

# Building with Refraction UI

The `refraction` command comes with the installed package, so what it prints is true for the
version this project uses. Trust it over memory and over the website, which shows the latest
version. Run it inside the app's own folder with the project's package manager:
`pnpm refraction …`, `yarn refraction …`, `bunx refraction …` or `npx refraction …`.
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
3. Find the component by what it is for: `refraction search "pick a date"`.
4. Read it: `refraction show date-picker`. It prints the import line, every prop with its type
   and default, the types those props need, and an example. Use no prop that is not listed.
   For the same screen in Flutter, the line `In Flutter:` names the widget.
5. If you are choosing between two, look at them: `refraction preview date-picker --theme dark`
   writes a PNG and prints its path. Open the file. Add `--example <name>` for one example, or
   `--props '{"variant":"outline"}' --text Save` for exactly the one you plan to use. `preview`
   is in the React package only.

## While you write

- Import from `@refraction-ui/react` (or `/theme`, `/form`) or `@refraction-ui/astro`. Names such
  as `@refraction-ui/react-button` are not published.
- Use a component before an HTML control. Write a plain `<button>`, `<input>`, `<select>`,
  `<textarea>` or `<dialog>` only when `refraction search` has nothing that fits.
- Colours come from tokens: `bg-card`, `text-muted-foreground`, `border-border`. `refraction tokens`
  lists them and `refraction tokens primary` shows values. A hex value or `bg-gray-100` ignores the theme and breaks dark mode.
- When there is a `refraction.theme.json`, the theme is changed there and never in the files it writes:
  edit it and run `refraction theme build`. `refraction theme import app.css` makes one from existing CSS, for
  a product that also has a Flutter app.
- `styles.css` brings Inter and JetBrains Mono. Do not load them again; for other fonts set
  `--font-sans`, `--font-heading` and `--font-mono`.
- Do not restyle a component to imitate one of its own variants. Look for the variant first.

## Before you say it is done

1. Go through "Mistakes" in the layout you started from and "Check" in the rules it names, such as
   `refraction guide actions` and `refraction guide states`.
2. `refraction check --since <base branch>` reports only the lines you changed. Fix every error,
   and every warning that is yours. For a deliberate exception, put this on the line above:
   `// refraction-ignore-next-line raw-control` and say why in the same comment.
3. Look at the running app: `refraction screen localhost:3000/settings` in light and
   `--theme dark`, and `--device phone`. Open the pictures. `--click "Open menu"` reaches what is
   behind a button. The command also prints errors the page reported.
4. `refraction review localhost:3000/settings`, and again with `--device phone`, says where the
   arrangement breaks the rules, such as two main actions or targets too small for a finger. Each
   finding names its guide. Fix every error, and every warning that is yours.
5. `refraction layout localhost:3000/settings` prints roles and names. A button or field without
   a name is a bug: people who use a screen reader cannot tell what it does.

## When something is wrong

- No styles, wrong colours, or an import that fails: `refraction doctor` says why and how to fix it.
  It also names a token that a component you use reads and your theme does not give a value it
  can read.
- A note that the installed version "came without a catalogue": the names are that version's own,
  so an import that `check` accepts exists. The props shown are a newer version's, so run the type
  check after you use one.
- Setting up a project: `refraction init`.
- Updating: `refraction update` lists what changes for the components this project uses, and which
  of the project's own components the newer version now has. It edits nothing and prints the
  command to run.

## When there is no component

Build it from Refraction's parts and tokens in the project's own components folder. Do not copy a
component out of the library, and do not give yours a name the library already uses.
