---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

Bugs found while looking at every component on its page

- `FeedbackDialog` has a Cancel button. Without an Escape key, as on a phone, there was no way out of it. What was written stays.
- The `EditorTabs` for Astro work: a press or the arrow keys, Home and End choose a tab, and the close button or Delete closes it. The events are `rfr-editor-tabs-select` and `rfr-editor-tabs-close`.
- The first React `DiffViewer` of a page no longer stays at "Loading editor…", and two columns fit a window of 560 px. Neither viewer shows "+0" beside lines that were only taken away.
- `Chat` starts at its newest message and stays there while new ones arrive, without a script.
- `DataTable` shows the arrow of a column that can be sorted on touch screens too. It waited for a pointer.
- The line of `EventCalendar` at the time it is now can be seen in dark themes: it follows `--destructive-text`. An event between others leaves its time out where only a piece of it would fit.
- `Sheet` in React keeps Tab inside while it is open and gives the focus back to its trigger.
- `ResizableLayout` brings the sizes kept under `persistKey` back after hydration.
- The arrow keys and Enter work in the results of a `SearchBar`, and it calls your own `onKeyDown`.
- `RadioGroup` in React sends its choice with a form: `name` did nothing before. `aria-label` and `id` reach the group.
- `Payment` that is `disabled` cannot be changed with the keyboard either. `RatingScale` for Astro reacts to a press and to the keyboard. `OtpInput` with letters no longer calls its boxes digits.
- `StatusIndicator` for Astro shows what is put inside it. `Switch` and `Checkbox` change once while Space is held down. `TaskList` reports one change for one press, so a range can be chosen with Shift.
- `TableOfContents` follows the reader inside a box that scrolls.
- The Reply button of `ThreadView` in React calls `onReply`. A `Tooltip` for Astro that the pointer opened closes with Escape, unless `closeOnEscape` is `false`. `VersionSelector` has a name for screen readers.
- `Waveform` draws its full height: `intensity` was applied twice. The rings of `VoicePill` follow the voice smoothly.
- Your own words in a `LiveTranscript` can be told apart in dark themes.
- `CommandInput` reports a line break typed with Enter, and what is pasted into it loses its formatting.
