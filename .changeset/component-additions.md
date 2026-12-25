---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

Small additions to files, payments and pages

- `FileUpload` can be controlled with `files` and `onFilesChange`, and offers to send a failed file again with `onRetry`. Add `FileInput`, the plain field for a file.
- `ThreadView` reports a press on an attachment with `onAttachmentClick`. `Callout` takes an `icon`, `Footer` a `year` and `FunnelChart` a `gainedLabel`.
- **Changed for TypeScript:** `CalendarAPI` and `FileUploadAPI` have new members, which matters only where you build such an object yourself. `StatCardData.value` is a number or a string.
- `Textarea` grows with its text up to `maxRows` rows and then scrolls; `maxRows` did nothing before. A browser without `field-sizing` keeps `rows`.
- `@refraction-ui/react` exports `DEFAULT_DATE_PICKER_LABELS`, `DatePickerLabels` and `DatePickerInvalidReason`.
- `CardTitle` takes a `size` in React too: `sm`, `default` or `lg`, whatever its heading level.
- `Bars`, `Line` and `Circles` take a `yDomain`, to end the axis on a round number and to draw several series on one scale.
- `Checkbox` runs your own `onClick` and `onKeyDown` first and then changes, unless you call `preventDefault()`; before, they took the place of the change.
- `Checklist` in Astro ticks its items, counts them, and tells of it with an `rfr-checklist-change` event. Before, it only showed them.
- Tab indents in `CodeEditor` in React, as it does in Astro. Shift and Tab, or Escape and then Tab, moves the focus on.
- The popover of `StandaloneCommandInput` in React closes when the page is pressed or focused elsewhere, and `renderPopover` is given `replace(text)`, which puts a choice in place of the word at the caret.
- Cancelling an edit in `RefractionComposer` brings the draft back also when another message was edited in between.
- `FileUpload` says "Images, PDF" for `accept="image/*,.pdf"` instead of showing the value. `formatAccept` does the same for your own text.
- `createBreadcrumbsFromPath` turns an encoded path such as `caf%C3%A9` into readable words.
- `Badge` with a status and an `href` stays a link in React.
- An icon-only `Button` that is loading shows its spinner alone.
- `@refraction-ui/astro` exports `resolveWeekStart`.
