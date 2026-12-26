---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

DatePicker has its own field and calendar

- **Changed:** `DatePicker` opens our calendar, in the colours of the theme, instead of the browser's. A date can also be typed, in the order of the language or as `YYYY-MM-DD`. `native` keeps the field of the browser. A form still gets `YYYY-MM-DD`, or `YYYY-MM-DDTHH:mm` with `showTime`.
- **Changed:** `onChange` of the React `DatePicker` gives midnight where the user is. It gave midnight in UTC, which is the day before in the Americas. Read the day with `getDate()`, not from `toISOString()`.
- Add `locale`, `weekStartsOn` and `labels` to `DatePicker` and `Calendar`, and `defaultValue`, `onClear` and `invalidMessage` to `DatePicker`.
- Page Up and Page Down change the month of a `Calendar`, and the arrow keys walk across its edges.
