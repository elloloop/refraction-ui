# Combobox field review captures

The docs site's Combobox page from the Next.js dev server (Playwright): Chromium at 1280×720 (1x) and WebKit with the iPhone 14 profile (3x). `before-*` is the merge base on `main`; `after-*` is this branch.

- `before-desktop.png` / `before-phone.png`: the first example, opened by a click on its trigger. The list lands at the end of the document, as wide as the page, and the page jumps to its bottom, away from the trigger. The "1 Issue" marker is the dev server's.
- `after-desktop.png` / `after-phone.png`: the same example after the same click. The list opens 4px from its trigger, as wide as the trigger, and the page does not move. On the phone there is more room above, so it opens there.
- `after-field-open.png`: the new field, clicked: it is empty, shows its placeholder, and lists every topic with a count on the right.
- `after-field-typed.png` / `after-field-typed-phone.png`: "ar" typed into the field, with the matching letters marked.
- `after-field-chosen.png`: Arrow Down and Enter chose "Architecture". The list is closed and the label is selected, so typing starts a new search.
- `after-field-empty.png`: nothing matches "zz".
- `after-field-above-dark.png`: near the bottom of the viewport the list opens above, with the selected topic highlighted. Dark theme.
