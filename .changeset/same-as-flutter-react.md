---
'@refraction-ui/react': minor
---

- A numeric size of the live dot is pixels, not `rem`: multiply an old value by 16.
- Ctrl or Command with Enter no longer sends in the composer: Enter alone does.
- Space runs `onTap` of a message row, and its toolbar lies inside the top of the row.
- A button with `asChild` and `disabled` no longer follows its link or calls `onClick`; nor does a
  disabled LinkCard.
- The composer's default placeholder is `Message` (also Astro), and its menu lists every match.
- FloatingPanel's announcer no longer has `role="status"`, and the rows of a closing TaskGroup are
  inert until they leave.
- The composer takes `suggestionsHeading` and CommandDialog `listLabel`.
- Live captions with position `absolute` stand at the bottom.
- LanguageSelector and VersionSelector with a `value` only call `onValueChange` when somebody picks:
  pass the value back, or use `defaultValue`.
- The panel of a closed Collapsible stays in the page, hidden.
- FloatingPanel is 18rem wide unless a class sets a width.
- VirtualList is a tab stop only while it scrolls, and takes Home and End.
