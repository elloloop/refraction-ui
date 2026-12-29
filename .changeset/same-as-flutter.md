---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

Components are compared with their Flutter versions and brought to the same look and behaviour.
What you may have to change:

- Tooltips: a press hides them, and only keyboard focus shows them.
- Tabs choose the first enabled tab without `defaultValue`.
- Navbar, BottomNav and Sidebar mark no entry without `currentPath`: pass it.
- The static BottomNav also shows on wide screens.
- Toaster is a region only while it holds toasts: look it up after the first one.
- On phones the Navbar actions come before the menu button, also in the Tab order.
- Resizable panes without sizes share the room, and `defaultSizes` of the wrong length is ignored.
- The install prompt is a `region`, not a `banner`, and cookie consent titles are `h2`.

What else you may notice:

- Long words wrap in buttons and command rows.
- Turned-off parts show the not-allowed cursor, and links open with Enter only.
- StatGrid columns follow the width of the grid, and SortableList calls `onReorder` once per drop.
- The search placeholder is `Search...`, a field hides an error or hint of spaces only, and the OTP
  input refuses spaces.
- PaymentButton takes `loading`, and a press while loading reaches no listener.
- A long Navbar logo is cut off with an ellipsis, and collapsed Sidebar entries and footer icon
  links show tooltips.
- A tooltip stays while the pointer is on it.
- The combobox list keeps 8px from the sides of the window, and a long option is one line.
- CodeBlockContent and Terminal are tab stops only while they scroll.
- New: `tabs` on SegmentedControl, the `SheetBody` part of Sheet, and `tabsVariants`.
