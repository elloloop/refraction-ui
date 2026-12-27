---
id: record
title: Record page
kind: layout
summary: The page of one object, such as a customer, an order or a project, with its name, status, main action, key facts, related objects and history.
synonyms: [detail page, details page, object page, item page, profile page, customer page, order page, project page, ticket page, entity page, show page, single view, 360 view, inline editing, activity log]
components: [breadcrumbs, page-header, status-badge, button, icon-button, dropdown-menu, card, table, timeline, avatar, input, native-select, textarea, field, tabs, skeleton, empty-state, snackbar, dialog]
related: [data-list, list-detail, form-page, app-frame, page-tab-dialog, actions, states, forms, hierarchy-and-spacing, small-screens]
---

## Use it when

- The object has a name or a number, and people say "open that one": a customer, an order, a project, a repair.
- People come to find out where it stands and to move it one step on.
- Somebody will send a link to it. Every object gets its own address: `/orders/10482`.

## Use something else when

- People go through many objects one after the other: `list-detail`. Its panel shows the same facts, and each object still has this page.
- Most of the page is fields that are filled in together: `form-page`.
- The object is something people work in for an hour, such as a document or a drawing: `workspace`.
- The object is a text to read from top to bottom: `article`.
- It is about the whole business, not one object: `dashboard`.

## Arrangement

In the content area of `app-frame`, at most 1152 px wide (`max-w-6xl`), 24 px between regions. In this order:

1. **Where it sits.** `Breadcrumbs`: the list it belongs to, as a link, then its own name: "Orders / Order 10482". The way the person came is not part of it.
2. **Header.** The name is the only `h1`, 24 px. Under it one line: the status as a `StatusBadge`, what it belongs to as a link, and one date. Actions at the end of the row.
3. **Key facts.** 3 to 5 facts in one row, 4 in most cases, between two lines: label 12 px and muted, value 14 px under it. Choose the ones people ask about on the phone: when, who, how much. A fact that decides nothing goes to the side column.
4. **Main section.** What the object is made of: the items of an order, the tasks of a project, the orders of a customer. It takes the room that is left, at least 600 px.
5. **Side column.** 320 px, at the end. First the other facts, at most 8, then the people, then 3 to 5 related objects as links with one muted line each: "Invoice 20931, Sent May 4, 2026".
6. **Activity.** Under the main section, newest first: who did what, when, and for a changed fact its old and new value. A field for a note comes before it. Show 20 entries, then "Show earlier".

Every fact has one place. The status is in the header and nowhere else. Only a sum may appear twice, as a key fact and under the numbers it adds up.

**Tabs or one page.** Start with one page. Move a section into a tab when one of these is true:

- Other people use it for another task: the accountant opens Payments, the driver opens Route.
- It needs the full width and its own search or filters, such as 200 orders of one customer.

Then use 2 to 6 tabs under the key facts. The first is "Overview" and holds what most visits need. Header and key facts stay the same in all of them, and each tab has its own address: `/customers/dana-whitlock/orders`. A tab with fewer than 5 lines goes back into the page. "Details" and "More" are not names of a task.

**Changing one fact.** Edit where the value stands, with no edit mode for the page:

1. The value is a button named "Edit Ship by: May 8, 2026". A pencil shows on hover and focus, and always where there is no mouse.
2. A press puts a field of the same height in its place, with the keyboard in it. "Save" and "Cancel" float under it, so nothing on the page moves. A choice may open as a menu and a date as a calendar instead; picking one saves.
3. Enter or leaving the field saves. Escape puts the old value back. After Enter or Escape the keyboard is on the value again.
4. A wrong value keeps the field open and says what to enter: "Choose May 4, 2026 or a later date."
5. An empty fact offers what to do: "Add a reference". Not "N/A", not a dash.
6. A fact that cannot be changed here has no pencil and is no button.
7. When saving fails, the field stays open with what was typed and the reason under it.

Facts that depend on each other, such as the lines of an address, are changed together: a dialog for up to 4 fields, a `form-page` for more.

## Actions

- **Main action:** the next step of this object, and it changes with the status: "Mark as packed", then "Mark as shipped". It is the only filled button on the page. When there is no next step there is no button. "Edit" is not the main action.
- **Second action:** at most one, `outline`, before the main one.
- **Everything else:** one "More actions" menu before the main action: copy the link, print, duplicate, then a line, then the destructive one. Leave out what cannot be done in this status.
- **A section's own actions** are in that section: "Add note" at the note, "Add items" at the items. Use `outline` or `ghost`.
- **A step that can be taken back** happens at once: the badge changes, the history has a new entry, and a `Snackbar` offers Undo until the next change.
- **A step that cannot** asks first, by name: "Cancel order 10482?" with "Keep order" and "Cancel order". A button that only says "Cancel" would be read both ways here.

## States

- **Loading:** breadcrumbs, headings and labels are real; the values are skeletons of the same height. The name comes from the list the person came from. Without it, show a skeleton in the `h1`.
- **Empty section:** only that section says so and offers the way to fill it: "No items yet", "Add items". While that is the next step of a new object, it is the filled button, and the header has none.
- **Error:** the breadcrumbs stay, so there is a way back. In place of the facts: "This order could not be loaded" and "Try again". If only one section failed, only that section says it.
- **Not found:** "This order does not exist", that it may have been deleted, and a link to the list.
- **No permission to see it:** who can give access. Show neither the name nor any fact.
- **No permission to change it:** the same page without the main action, the pencils and the note field.
- **Ended** (shipped, canceled, archived): the same page, read-only, with the status in the header. History and notes stay.
- **Changed by somebody else** while it is open: show the new value and add the entry. If the person is editing that fact, keep what they typed and say who changed it.

"No results" does not apply, except in a tab with its own filters.

## Small screens

- Measure the room the page has, not the window: a menu beside it takes 240 px. The side column stands beside the main section from 1024 px of room.
- From 768 to 1023 px the side column goes under the main section, its groups next to each other.
- Under 768 px there is one column: header, key facts in 2 columns, main section, side column, activity. The history comes last because it has no end.
- The header's buttons go under the name, main action included. Show the rest of the menu's actions in the same menu, not as more buttons.
- A table keeps its name and amount columns. The others become a second line under the name: "GLV-M-100 · 12 × $9.50".
- Values that can be changed are 44 px high, and the pencil is always visible.

## Mistakes

- An "Edit" button that turns the page into a form of 30 fields → each fact is changed where it stands.
- Tabs "Overview", "Details", "Info", "Other" → one page, or tabs named by task: "Orders", "Payments".
- Every column of the database in two columns of grey labels → 3 to 5 key facts, up to 8 others, the rest left out.
- "Status: To pack" in the header, in the facts and in the side column → one badge under the name.
- A disabled "Mark as shipped" on an order that has shipped → no button.
- Five buttons in the header: Edit, Print, Copy, Duplicate, Delete → the next step, and one menu.
- "Order updated" in the history → "Nora Lindqvist changed ship by. From May 8, 2026 to May 11, 2026".
- The title "Order details" → the name of the object: "Order 10482".
- A related invoice opens in a dialog → a link to the page of that invoice.
- "Are you sure?" before "Mark as packed" → do it, and offer Undo.
