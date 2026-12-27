---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

Screen layouts and design rules in the `refraction` command

- Add `refraction guide`, which lists layouts for the common kinds of screen, such as a dashboard, a list with details, settings and sign-in, and rules for arranging a product. `refraction guide list-detail` prints one: when to use it, how to arrange it, its states, small screens and common mistakes, and then the code of the whole screen to start from. `--no-code` leaves the code out, and `--json` is for scripts.
- In the Astro package the code of a layout is the React screen, to show the arrangement, and the command says which components Astro does not have.
- `refraction search` finds guides too, by the names people give a screen, in a list of their own after the components.
- The skill that `refraction skills add` installs starts with where a screen sits and which layout it has, and ends with a check against the rules.
- Add `refraction map`, which checks the plan of a product before its screens are written: areas, screens, what people come to do and how many steps it takes. The format is in `refraction guide product-structure`.
- Add `refraction review <url>`, which looks at a running screen and says where its arrangement breaks the rules: two main actions, a skipped heading level, crowded or uneven spacing, lines too long to read, targets too small for a finger. Each finding names the guide that explains it.
