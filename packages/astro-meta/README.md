# @refraction-ui/astro

Refraction UI components for Astro, in one package.

```bash
npm install @refraction-ui/astro
```

```astro
---
import { Button } from '@refraction-ui/astro'
import '@refraction-ui/astro/styles.css'
---

<Button>Save</Button>
```

`styles.css` holds the default theme. Leave it out if you define the tokens yourself, or redeclare a
variable after it to change one.

## Fonts

`styles.css` brings **Inter** for text and **JetBrains Mono** (without ligatures) for code, and
names them in `--font-sans`, `--font-heading` and `--font-mono`. The files are in the package, so
nothing is loaded from another host. Both have weights 300 to 700; Inter also has italics. A page
downloads only the scripts and styles it shows: 64 KB for a page in English, 40 KB more for code
and 68 KB more for italics. Both are under the SIL Open Font License.

Text takes the font of the page. If your setup does not give the page one (Tailwind with the
Refraction preset does), add:

```css
body { font-family: var(--font-sans); }
```

To use fonts of your own, load them and redeclare the variables after the import:

```css
:root {
  --font-sans: 'Figtree', sans-serif;
  --font-heading: 'Figtree', sans-serif;
  --font-mono: 'Fira Code', monospace;
}
```

If you define your own tokens and leave `styles.css` out, the fonts alone are
`import '@refraction-ui/astro/fonts.css'`.

## Command line

The package comes with a `refraction` command. It knows the version you have installed, so what it
prints matches what you can import:

```bash
npx refraction doctor                          # why is something not styled, and how to fix it
npx refraction search "pick a date"            # find a component by what it is for
npx refraction show date-picker                # its import, props, types and an example
npx refraction check --since main              # wrong imports, plain controls and fixed colours
npx refraction init                            # set up Tailwind and the theme in this app
npx refraction theme import app.css            # make a theme file from the CSS you have
npx refraction theme build                     # write that theme as CSS, and as Dart for a Flutter app
```

A theme file, `refraction.theme.json`, holds your theme once for the web and for Flutter. A few values are
enough, and the rest is worked out from them, the same on both sides:

```json
{
  "output": { "css": "src/theme.css", "dart": "../app/lib/theme.g.dart" },
  "themes": {
    "brand": {
      "light": { "background": "#fffdf8", "primary": "#0f766e", "radius": "0.75rem" },
      "dark": { "background": "#10201e" },
      "extra": { "light": { "calendar-work": "#aa3300" }, "dark": { "calendar-work": "#ff9966" } }
    }
  }
}
```

Every token can be set by its CSS name without the dashes. Import the CSS after `styles.css`. The first
theme is that of the whole page, and each other one is a class, such as `theme-ocean`. `extra` is for
colours of your own. In CI, `npx refraction theme build --check` fails when a written file is out of date.

It follows fixed rules: it uses no AI model and sends nothing about your project anywhere. `doctor`
and `update` ask npm for the latest version; `doctor --offline` does not. `npx refraction help` lists
every command, and each takes `--json`.
