---
id: page-tab-dialog
title: Page, tab, panel, sheet or dialog
kind: rule
summary: Where something opens, decided by what it is and how long it takes - a page, tab, side panel, sheet, dialog, popover, menu or inline.
synonyms: [modal, popup, pop-up, overlay, drawer, slide-over, side sheet, bottom sheet, flyout, dropdown, confirm, confirmation, new page or modal, edit in place, inline edit, detail view]
components: [dialog, sheet, popover, dropdown-menu, tooltip, tabs, resizable-layout, floating-panel, page-header, input, select, switch, combobox, snackbar, wizard]
related: [product-structure, navigation, list-detail, record, form-page, step-by-step, actions, forms, small-screens]
---

## The rule

- Somebody will want to link to it, reload it or come back to it: it is a page.
- It is short and belongs to the screen behind it: it opens over that screen, and closing it leads back to the same place.
- Take the smallest one that fits: inline, then popover, dialog, sheet, page.
- One thing over the page at a time. A dialog or sheet never opens another one.

## How to decide

Go down the list and stop at the first line that is true.

| # | What it is | Use |
| --- | --- | --- |
| 1 | Items of one list that people go through one after the other: applications, messages | Side panel beside the list. The item has a page too |
| 2 | An object with its own name: a customer, an order, a project | Page |
| 3 | A part of the object on screen, with its own content | A section on the object's page. A tab only when other people use it for another task, or it needs the full width and its own filters (`record`) |
| 4 | One value of what is on screen, no other value depends on it | Inline |
| 5 | Up to 10 commands for one thing | Menu |
| 6 | Up to 3 settings of the current view, or facts about one thing on screen | Popover |
| 7 | Something that goes on while the person works elsewhere: a call, an upload | Floating panel |
| 8 | A form of up to 8 fields that is filled in while reading the page behind it | Sheet |
| 9 | A question that has to be answered before anything goes on, or a form of 1 to 4 fields | Dialog |
| 10 | Everything else: more fields, more than one step, longer than 2 minutes | Page |

**What each one is and may hold.**

| Place | Component | Size | Limits | Own address | Below 768px |
| --- | --- | --- | --- | --- | --- |
| Page | `page-header` in the app's frame | The content area | One title, one main action | Always | Page |
| Tab | `tabs` | The page below the title | 2 to 6, names of 1 or 2 words, one row | Yes, one for each tab | Tabs, the row scrolls |
| Side panel | `resizable-layout` with the list | 360 to 480px | One object, read and small changes | Yes, the object's | The object's page, already below 1024px |
| Sheet | `sheet`, `side="right"` | Up to 384px wide | 8 fields, one main action | When it shows an object or a filter | `side="bottom"` for up to 4 fields, else a page |
| Dialog | `dialog` | Up to 512px wide | 4 fields, 2 buttons, no tabs, no table | No | Dialog |
| Popover | `popover` | 288px wide | 3 fields, no title bar | No | `sheet` with `side="bottom"` when it has fields |
| Menu | `dropdown-menu` | Its longest entry | 10 entries, no fields | No | Menu |
| Inline | `input`, `select`, `switch` in place | The value's own space | One value | No | Inline |
| Floating panel | `floating-panel` | A corner of the screen | One in the whole app | No | Starts with `defaultCollapsed`: only its header shows |
| Hint | `tooltip` | One line | Up to 80 characters, nothing to press, nothing that is needed | No | A finger cannot hover: write it on the screen |

**Create and edit.**

- Create with 1 to 4 fields: dialog. More, or with a file, a table or long text: a page at `/things/new` (`form-page`). Two or
  more steps: a page of its own (`step-by-step`). After saving, open the new object, or stay on the list when people add several in a row.
- Edit one value: inline, saved when the person leaves the field or presses Enter; Escape puts the old value back.
- Edit several values that belong together: the same place as for creating, with the same fields in the same order.

**Asking first.**

- It can be undone: do it at once and offer Undo in `snackbar`. No dialog.
- It cannot be undone (deleting for good, paying, sending to other people): a dialog. The title asks about the thing by name,
  the text says what happens, and the button repeats the verb: "Delete 3 invoices?", "Cancel", "Delete invoices".
- Never a dialog that only informs. Show the result on the page or in `snackbar`.

**How it opens and closes.**

- The press that opens it is on the thing it is about. Nothing opens by itself when a page loads.
- Everything over a page closes with Escape, with a Close or Cancel button, and with a press outside. When something was typed,
  each of them first asks "Leave without saving?" in the footer of the same dialog or sheet: "Keep editing", "Discard changes".
- After closing, focus and scroll position are where they were, and the list behind shows the change.
- Back on a phone, and in the browser when the thing has an address, closes it and stays on the screen behind.
- `tabs`, `sheet` and `resizable-layout` do not write the address. Keep the open tab or object in the router's address and pass
  it as `value` or `open`.
- `tabs` draws only the chosen panel. Keep typed values above the tabs, or save them, before the person changes the tab.

## Examples

| Task | Right | Wrong |
| --- | --- | --- |
| Open a customer from the list | Page `/customers/:id` | A dialog: it cannot be linked and has no room for the customer's orders |
| Rename a project | Inline on its title | A page "Edit project" with one field |
| Invite a colleague (email, role) | Dialog | A page of its own |
| Add a product with 14 fields and photos | Page `/products/new` | A dialog that scrolls |
| Check 40 applications one by one | List with a side panel, next and previous | Open, back, open, back |
| Choose a customer while making an invoice | `combobox` with "New customer" that adds fields in the form | A dialog over a dialog |
| Archive a conversation | At once, with Undo | "Are you sure?" |
| Choose the period and grouping of a chart | Popover with 2 fields | A sheet that covers the chart |
| Order details, items, history | One page with 3 sections | Three tabs that each hold a few lines |
| The 200 orders of one customer | A tab "Orders" with its own filters | An entry in the rail |

## Check

1. Every object in the screen map has a page that opens from a copied link in a new window.
2. No dialog or sheet has a button that opens another dialog or sheet.
3. Count the fields: at most 4 in a dialog, 8 in a sheet, 3 in a popover. None of them has tabs or steps.
4. At 375 by 667px the main button of each dialog and sheet can be reached, and only one part scrolls.
5. With only the keyboard: open it, use it, press Escape. Focus is back on what opened it.
6. Type in each form, then press outside: nothing typed is lost without a question.
7. Every dialog that asks for confirmation is about something that cannot be undone.
