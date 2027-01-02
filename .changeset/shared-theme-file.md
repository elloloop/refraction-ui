---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

`refraction theme build` writes one theme file as CSS for the web and as Dart for Flutter, with the same value for every colour. A few values are enough: the rest is worked out. `--check` fails in CI when a written file is out of date. `refraction theme import` makes the theme file from the CSS you have, with all its themes.
