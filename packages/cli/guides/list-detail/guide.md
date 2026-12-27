---
id: list-detail
title: List and detail
kind: layout
summary: A list beside the item that is open, for reading and answering many items one after another, such as mail, support tickets, requests, applications or reports.
synonyms: [master detail, split view, two pane, three pane, inbox, triage, queue, ticket view, mail client, review queue, preview pane]
components: [resizable-layout, pane-header, search-bar, segmented-control, list-item, avatar, status-badge, icon-button, button, field, textarea, native-select, sheet, snackbar, empty-state, skeleton]
related: [data-list, record, conversation, app-frame, actions, states, small-screens]
---

## Use it when

- People open most items in a list, one after another, and act on each: answer it, approve it, close it.
- An item is read in under 2 minutes, and the next one follows at once.
- The next item is chosen by its place in the list, not by comparing columns.

## Use something else when

- People compare 3 or more facts across items, or change many at once: `data-list`.
- One item is worked on for longer, has tabs, or is reached by a link from elsewhere: `record`. It can exist beside this layout, with "Open full page" in the item's menu.
- The same people write back and forth all day: `conversation`.
- The items move through stages and people look at the stages: `board`.

## Arrangement

The screen is as high as the window (`h-dvh`, or `h-full` inside the app frame). The page never scrolls; each region scrolls by itself.

| Region | Width | Holds |
| --- | --- | --- |
| 1. List | 320 px, at least 280 | Header, search, filter, rows |
| 2. Item | The rest, at least half of what list and item share | Header, content, reply |
| 3. Details, optional | 320 px, fixed, from 1280 px | Facts and fields that do not need reading in full |

1. **List.** The `h1` with the name of the collection. Under it the count of what is left and the order: "6 to answer, longest wait first". Then search, then one `SegmentedControl` with 2 to 4 groups. Put the group people work through first.
2. **A row** is 56 px high and holds 5 things at most: avatar, who, how long they have waited, the subject on one line, and "Draft" if a reply was begun. An unread row is bold; the open row has the fill and the bar at its start.
3. **Item.** The header repeats the words of the row, so that people see they opened the right one, with "2 of 6 in To answer" under them. The subject follows in full. Lines are at most 768 px wide. Open the item at its newest message.
4. **Details.** At most 3 groups of 3 to 5 facts, label at the start and value at the end. What people need for every item belongs in region 2, not here.

Between list and item stands one divider that can be dragged. Give it a name ("Width of the list") and limits: `minSizes` and `maxSizes` in React and Flutter are percentages, so add `md:min-w-70` to the list. Keep the chosen width per person: `persistKey` in React, `onResize` in Flutter. `persistKey` reads the browser's storage in the first render, so render the layout only in the browser when the page is made on a server.

Selection:

- Start with the first item open. Nobody has to press anything to begin.
- At most one item is open. Search and filters change the list, never the open item. When it is not in the list, no row is marked.
- Put the item's id in the address (`/requests/48213`), so that Back, reload and a shared link open the same one.
- Mark an item as read after it was open for 1 second, not at once: people pass by on the way to another.
- New items do not move the rows under the pointer. Add them where the order puts them, and correct the scroll position by their height.

Keyboard:

| Key | Does |
| --- | --- |
| Arrow up, arrow down in the list | Opens the item before or after; the focus stays in the list |
| `J`, `K` outside a text field | Next and previous item, wherever the focus is |
| Enter on a row | Moves the focus into the item |
| Escape in the item | Moves the focus back to its row |
| Ctrl or ⌘ with Enter in the reply | Sends it. In Flutter, bind it with `LogicalKeyboardKey` from `services.dart` |

## Actions

- **Main action:** what finishes an item, "Send reply". One filled button, at the end of the reply, under the text.
- **The other way to finish it:** outlined, on the same line at the start: "Close request".
- **After either one:** the item leaves the group, the item below it opens, and a `Snackbar` says "Reply sent to Maya Lindqvist" with Undo for 6 seconds. Undo brings back the item, its place and the text. No dialog, no "Are you sure?".
- **Previous, next and details:** icon buttons in the item's header. Previous is disabled on the first item, next on the last.
- **Everything else** (forward, print, mark as spam): one "More actions" menu after them.
- **A reply that was begun** stays with its item when people go to another one. Never ask whether to discard it.
- An empty reply is not sent. Keep the button enabled, say "Write a reply before you send it." under the field and put the cursor there.

## States

Decide each region on its own. The header, search and filter of the list stay in every state.

| State | List | Item |
| --- | --- | --- |
| Loading | 6 grey rows, 56 px each | Grey lines for header and text |
| Next item still loading | Unchanged, the new row marked | Header from the row's own data, grey lines below |
| Empty | "You're all caught up", without a button | Blank |
| No results | 'No requests match "sofa"' and "Clear search" | The open item stays |
| Nothing open | Unchanged | "No request is open" and how to open one |
| Error | "Requests could not be loaded" and "Try again" | Blank |
| One item failed | Unchanged | The same message for this item; the list still works |
| No permission for one item | Unchanged | "You don't have access to this request" and who can give it |

## Small screens

- **Under 768 px: one column.** The list is the screen. A press opens the item over it, with "Back to requests" at the start of its header. The phone's own Back does the same.
- Keep the list in the page, hidden, so that Back finds the same scroll position, search and filter. The focus goes back to the row.
- Previous and next stay in the item's header, so nobody returns to the list between two items.
- After the last action on an item, open the next one, as on a wide screen. When none is left, go back to the list.
- An item that is selected but not on screen is not read. Do not mark it.
- **768 to 1279 px:** list and item. The details open in a `Sheet` from a button in the item's header.
- **From 1280 px:** all three. The same button hides the details, and shows that with `pressed`.

## Mistakes

- The list jumps to the top after an item is closed → the next item opens and the scroll position stays.
- "Select an item to view it" on every visit → the first item is open.
- Four columns at 1024 px, so that the text has 300 px → the details go into a sheet, and the text has 600 px or more.
- Typing in the search closes the item with a half-written reply → search changes only the list.
- On a phone, Back leads out of the section → it leads to the list, then out.
- The open row differs from the others only by a pale fill → fill and bar, and `selected`, which a screen reader says.
- An edit form in a dialog for each item → edit in the item or in the details.
- Buttons that appear on a row under the pointer → the actions are in the item, where a finger and a keyboard reach them.
