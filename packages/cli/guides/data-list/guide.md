---
id: data-list
title: Data list
kind: layout
summary: A table of one kind of object that people search, filter, sort, select and act on in bulk, such as orders, invoices, customers or users.
synonyms: [data table, table view, index page, list page, admin table, resource list, grid view, manage records, bulk actions]
components: [page-header, button, search-bar, native-select, table, checkbox, status-badge, dropdown-menu, icon-button, pagination, sheet, dialog, field, input, empty-state, skeleton, snackbar]
related: [list-detail, record, search, board, dashboard, actions, states, showing-data, small-screens]
---

## Use it when

- The page holds one kind of object: orders, invoices, customers, users, files.
- People compare the same 3 to 6 facts across many objects, or look for one among 20 or more.
- People do the same thing to several objects at once: approve, export, assign.

## Use something else when

- People open one object after another and read each one: `list-detail`.
- Objects move through 3 to 6 stages and the stage is what people look at: `board`.
- One search covers several kinds of object: `search`.
- The date and the hour decide the place of each object: `schedule`.
- The question is "how are we doing", not "which one": `dashboard`.

## Arrangement

From top to bottom, 16 px between the parts. The page is at most 1280 px wide.

1. **Page header.** The plural name of the object as the only `h1`, then the count of the whole collection in the muted colour: "Purchase orders 24". The main action is at the end of the same line.
2. **Toolbar.** Search first, 288 px wide, then at most 3 filters, 176 px each. Search looks in every text column on show, and its placeholder names them: "Search number, item or supplier".
3. **Applied filters.** One removable chip per filter, written "Status: Late", then "Clear filters". The row is there only while a filter is on.
4. **Table.** One line border around it. Columns in this order:
   - Checkbox, 40 px.
   - The object's name. It is a link to the object's own page (`record`) and the only link in the row. A second muted line may hold its number or description.
   - What it belongs to, such as the supplier or the customer.
   - Status, as a word with a coloured dot.
   - Dates, short: "14 Apr". Add the year only when it is not this year.
   - Amounts, end-aligned, tabular figures, the same number of decimals in every row.
   - Row menu, 40 px.
5. **Paging.** "1–10 of 24" at the start, the page buttons at the end. Use 10, 25 or 50 rows a page. With one page, leave the buttons out and keep the text.
6. **Bulk bar.** Only while something is selected. It sticks 16 px above the bottom edge of the window, so no row moves when it appears.

Show at most 7 columns, checkbox and menu not counted. Everything else belongs on the object's own page.

Sorting: the header's text is the button, and an arrow marks the one sorted column. The first press uses the direction people want: names A to Z, amounts highest first, due dates soonest first. The next press reverses it. Start with the newest object first. Break ties by the object's number, so that rows never swap places between two visits.

Any change of search, filter or sort goes back to page 1. Keep search, filters, sort and page in the address, so that Back and a shared link show the same rows.

## Actions

- **Main action:** make a new object. "New order", not "Add" or "Create new". It is the only filled button on the page. With 4 fields or fewer it opens a dialog; with more it opens a `form-page`.
- **On one row:** in the row menu, the most used first, the destructive one last after a line. Leave out an action that does not apply to the row; do not show it disabled.
- **On several rows:** in the bulk bar, outlined, at most 3. An action says how many of the selected objects it applies to, "Approve 2", and is left out at 0.
- **Selecting:** the header checkbox takes the rows of this page. "Select all 24" in the bulk bar takes every match on every page. The selection stays while paging and is cleared when search or filters change, so nobody acts on rows they cannot see.
- **After an action:** say what happened and how many: "2 orders approved". If it can be reversed, do it at once and offer Undo for 6 seconds. If it cannot, ask first in a dialog that names the object or the count.
- **After making one:** clear search and filters, sort newest first, go to page 1. The new row is then the first one.

## States

- **Loading, first time:** the header, toolbar and column headings are real; the rows are 8 grey rows of the final height. Leave the count out. Search and filters are disabled.
- **Loading, later:** keep the old rows on screen at half opacity until the new ones arrive. Do not go back to grey rows.
- **Empty:** the collection has nothing in it yet. Leave out toolbar, table and paging. Say what the object is for in one sentence and show the main action there, and only there: the header has no button in this state.
- **No results:** the collection has objects, but none match. Keep the toolbar and the chips where they are. Repeat what was searched, 'No orders match "oak"', and offer "Clear search and filters". Never show the main action here: the object may exist.
- **Error:** in the place of the table. Say what failed and offer "Try again", which loads again without a page reload. Search and filters keep their values.
- **No permission to see the list:** a full-page message that says who can give access. Leave the page out of the navigation as well.
- **No permission to change:** the list without the main action, the checkboxes and the row menu. Do not show them disabled.

## Small screens

Under 768 px:

- Each row becomes a compact item of 3 lines: name and row menu; the muted second fact; status, date and amount. The column headings are gone, so a date gets its word: "Due 14 Apr". The item never scrolls sideways.
- Search keeps its place and shares its line with one "Filters" button that shows how many are on. It opens a sheet from the bottom with the filters, the sort order as a select, and a "Show 9 orders" button that closes it. Changes apply at once.
- The chips stay on the page, so that a filter is visible with the sheet closed.
- The checkbox and the row menu answer to a press in 44 × 44 px.
- Going to another page scrolls to the first row.

From 768 to 1023 px, long names wrap to a second line. If the table still does not fit, take out the column that people compare least.

## Mistakes

- "No data" for both an empty collection and a search without a match → two messages: one with "New order", one with "Clear search and filters".
- Filters that show only inside their menus → a chip for each one, with a button that removes it.
- Edit, Duplicate, Download and Delete as four icons on each row → one row menu.
- The bulk bar pushes the table down, and the second click lands on another row → the bar floats above the bottom edge.
- "Delete" acts on 24 objects while 10 are visible and nobody said so → "24 selected" in the bar and "Delete 24 orders?" in the dialog.
- A red row for a late order → a status that says "Late" with a red dot. Colour alone is not read by everybody.
- Amounts as "€1.2k" beside "€840.5" → "€1,200.00" and "€840.50", end-aligned.
- On a phone, a table that scrolls sideways to reach the status → the 3-line item.
- Each letter typed in the search box moves the page back to the top or empties the box → only the rows change.
