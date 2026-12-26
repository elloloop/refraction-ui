---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

One size, one focus outline and one look for all controls

Pages look different after this upgrade. What changed, and the property or prop that brings each old look back, is in https://github.com/elloloop/refraction-ui/blob/main/docs/upgrading.md.

- **Changed:** `Button`, `IconButton`, `Input`, `Select`, `NativeSelect`, `Combobox`, `DatePicker`, `InputGroup`, `SearchBar` and the other fields take their height from the theme's `--input-height`. That is 40 px in the default theme, and 44 px for `lg`. They were 36 and 40 px in every theme. `:root { --input-height: 2.25rem }` brings the old size back.
- **Changed:** `Input`, `Select` and `Textarea` are filled with the page colour instead of being see-through, and `aria-invalid` alone shows a field as invalid.
- **Changed:** Filled buttons are flat. `--button-shadow: var(--shadow-sm)` brings their shadow back. Corners follow `--button-radius` of the theme.
- **Changed:** Keyboard focus is an outline of 2 px with a gap to the control, in place of Tailwind's ring. Its colour is `--ring`.
- **Changed:** `Dialog`, `Sheet`, `Toast`, `CookieConsent` and `InstallPrompt` are filled with `--popover`, like menus, and the page behind a dialog or sheet is 50% black instead of 80%.
- **Changed:** Rows of menus, selects, comboboxes and command lists have one height, one highlight and one set of properties, `--rfr-menu-*`.
- **Changed:** Card titles are 20 px instead of 24 px. The `subtle` and `tertiary` cards are flat. `LinkCard` looks like a card.
- **Changed:** `CardGrid` is a grid by itself: at most `columns` cards side by side, fewer where they would get too narrow. `Steps` draws a line between two steps. `StatGrid` shows larger values, and its labels as you write them.
- **Changed:** `Mascot` has its own green in the happy mood instead of the theme's `--primary`.
- Classes you pass for size and padding, such as `h-12`, `px-6` or `p-0`, win over ours without `!important`.
- Long labels, narrow screens and right-to-left pages no longer break the layout of controls and cards.
