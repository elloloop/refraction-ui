---
id: board
title: Board
kind: layout
summary: Work that moves through 3 to 6 stages, one column per stage and one card per piece of work, so people see what comes next and where it is stuck.
synonyms: [kanban, kanban board, task board, pipeline, stages, columns, cards, swimlanes, work in progress limit, wip limit, drag and drop, sales pipeline, workflow board]
components: [kanban-board, page-header, button, icon-button, input, native-select, segmented-control, dropdown-menu, sheet, field, textarea, badge, avatar, empty-state, skeleton, snackbar]
related: [data-list, list-detail, record, schedule, app-frame, actions, states, words, small-screens]
---

## Use it when

- Every piece of work goes through the same 3 to 6 stages, in the same order.
- The question is "what do I take next?" or "where does work pile up?".
- About 100 pieces of work or fewer are open at a time.
- Moving a card to the next stage is the most common action.

## Use something else when

A table (`data-list`) is better when one of these is true:

- People compare amounts, dates or owners across many items, or sort by more than one of them.
- More than about 100 items are open, or a stage regularly holds more than 20.
- People change 3 or more items at once.
- There are only 2 stages, such as open and done, or items skip about freely. That is a status column.

Do not offer the table only as a second view of a board nobody uses. Pick the one that answers the question people have.

Other cases:

- The day or hour decides what happens next: `schedule`.
- People read each item for a minute before they decide: `list-detail`.
- An item has more than about 8 fields, a history or its own link: open `record` instead of the side sheet.

## Arrangement

From top to bottom. The page is exactly as high as the window and never scrolls sideways.

1. **Page header.** The plural name of the work as the only `h1`: "Repairs". The main action is at the end of the same line.
2. **Filters.** Search first, 288 px wide, then at most 3 selects: who, when, kind. While one is on, show "4 of 10 repairs" and "Clear filters" after them.
3. **Board.** It takes all the height that is left. Columns are 280 to 352 px wide with 12 px between them. When they do not fit, the board scrolls sideways inside itself. Let the last visible column be cut off, so people see that there is more.

A column, from top to bottom:

- **Name and count.** One word that says where the work is: "Waiting", "Repair". While filtered, the count is the number of matches.
- **One line for the limit.** "Limit 3. Room for 1 more.", "Full: 3 of 3. Finish one first." It counts all cards, not only the matches. A stage without a limit has a line as well, such as "Start with the top card.", so that the cards of all columns start level.
- **Cards,** 8 px apart, the next one to take on top. They scroll under the name; the name and the line stay.
- **"Add repair",** at the end of the cards.

Set a limit where a person or a tool is the bottleneck: 3 repair stands, limit 3. The first and the last stage have none. A limit warns and does not forbid: the 4th card goes in, the column gets a red line, and its text says "Over: 4 of 3. Finish one first."

A card holds only what helps to choose the next one, at most 5 facts:

- What needs doing, in up to 2 lines. This is the card's name.
- What or whom it is for, in one muted line.
- What stops it, as a quiet badge with a dot (`StatusBadge`): "Waiting for a part". Only while something does. A solid badge would be louder than the card's name.
- The day it is due and how long it takes: "Due today", "45 min". A late one says "Late" in words, not only in red.
- Who does it, as an avatar with a name for screen readers.

Leave out numbers, dates of creation, descriptions, and the stage itself: the column says it.

The last column must empty itself. Take cards off when the work is handed over, or after 7 days, and say so in its line.

## Actions

- **Main action:** "New repair", in the page header. It opens the form of the first stage.
- **Adding in a column:** a form in place of the button, with one field, the name. Enter adds the card and leaves the form open for the next one. Escape closes it. Everything else is filled in on the opened card.
- **Opening a card:** a press anywhere on it opens a sheet at the end side, 384 px wide, with every field. Each change is saved at once. After closing, the focus is on the card again.
- **Moving, three ways to the same result:**
  - By drag, with a mouse. A line shows where the card will land, between which two cards.
  - By the card's menu: "Move to" with every stage, then "Move up" and "Move down". This is the way that works by touch and with a screen reader, so it is always visible, not only under the pointer.
  - By keys on a focused card: Shift with left or right for the stage, Shift with up or down for the place. The Flutter screen leaves these out; there the menu is the way by keyboard.
- **After a move:** the message "Moved to Test" with Undo for 6 seconds. Over a limit it adds "4 of 3, over the limit". The focus stays on the moved card. By menu or keys the card lands on top of the stage, where people see it.
- Never ask for confirmation of a move. Undo is enough.

`KanbanBoard` draws fixed columns without moving, adding or limits. Compose `KanbanColumn` and `KanbanCard`, as the code of this layout does.

## States

- **Loading:** the header is real, the filters are disabled. Each column has its final width and 1 to 3 grey cards.
- **Empty column:** it keeps its full width and takes drops anywhere. One line in an outlined box says what belongs there: "Move a finished repair here."
- **Empty board:** no filters and no columns. Say how the board works in one sentence and show the main action there, and only there.
- **No results:** the filters stay; in place of the columns "No repairs match" and "Clear filters". If only some columns have no match, each of those says "No match in this stage."
- **Error:** in place of the board, what failed and "Try again". A move that was not saved goes back to where it was, and a message says so.
- **No permission to change:** the same board without the main action, the add buttons, the menus and dragging. The sheet shows text, not fields.
- **No permission to see it:** a full-page message that says who can give access.

## Small screens

Under 768 px:

- One stage at a time, as wide as the screen. A segmented control above it names every stage with its count: "Waiting 5". With more than 4 stages, or names longer than 8 letters, use a select.
- Start on the stage where the person's own work is, or on the first one.
- Cards move by their menu. Dragging would fight with scrolling, so do not offer it.
- After a move, stay on the stage: the card leaves, the counts change, and the message says where it went.
- Search takes a full line, the selects share the next one.
- The menu button answers to a press in 44 × 44 px.

From 768 to 1279 px, 2 to 4 columns are visible and the board scrolls sideways.

## Mistakes

- The whole page scrolls sideways, and the header and filters leave the screen → only the board scrolls.
- Dragging is the only way to move a card → the same move in the card's menu and on the keys.
- 9 columns, one for every state somebody may ask about → at most 6. "Waiting for a part" is a badge on the card.
- A card with 12 fields, 3 of them empty → at most 5 facts; the rest is in the sheet.
- An empty column shrinks to a strip and people cannot drop on it → full width, with an outlined box.
- The limit is only a red number → "Full: 3 of 3. Finish one first."
- A filter lowers the count and the column looks as if it had room → the limit line keeps counting all cards.
- "Done" grows to 400 cards and the board gets slow → cards leave after 7 days and stay findable in a `data-list`.
- A dialog to add a card asks for 8 fields → one field in the column, the rest later.
- A dropped card jumps to the end of the column → it lands where the line was.
