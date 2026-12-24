---
"@refraction-ui/react": minor
---

Combobox: a field to type in, and a list that opens where it belongs.

- `ComboboxField` replaces `ComboboxTrigger` and `ComboboxInput` with one field. It shows the selected label, empties for typing when it is focused or clicked, and brings the label back when it is left without a choice.
- `ComboboxMatch` marks the letters of an option that match what is typed. `useComboboxQuery` gives any part of the combobox the typed text.
- `ComboboxContent` opens next to its trigger or field, in both `portal` modes, instead of at the end of the page. It goes above when there is no room below, stays inside the viewport, follows the page and never moves its layout. New props: `align` and `sideOffset`.
- The highlighted option scrolls into view inside the list, and opening the list highlights the selected option.
- A pointer at rest over the list no longer takes the highlight from the arrow keys in Safari.
- The selected label stays after the list closes when the items are composed by hand, `ComboboxList` without children lists `options`, and server-rendered ids match in the browser.
