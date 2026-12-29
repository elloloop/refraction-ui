---
id: actions
title: Actions and buttons
kind: rule
summary: Which action is the main one on a screen, where each button goes, which variant it gets, and when to undo, confirm, disable or hide.
synonyms: [buttons, call to action, cta, primary button, toolbar, row actions, bulk actions, delete confirmation, undo, destructive action, disabled button, overflow menu]
components: [button, icon-button, split-button, dropdown-menu, context-menu, dialog, snackbar, toast, tooltip, page-header, pane-header, data-table, list-item, checkbox, callout]
related: [page-tab-dialog, states, forms, words, data-list, record, small-screens]
---

## The rule

1. A screen has one main action: the thing most people came to do. It is the only primary `Button`. A `Button` without a `variant` is primary, so give every other one a variant. An open dialog or sheet is its own screen and has its own.
2. A pane of a split view may have a main action only if the page header has none.
3. An action sits next to what it changes: page actions in the page header, form actions under the last field, row actions in the row.
4. If a step can be undone, do it at once and offer Undo. Ask first only when it cannot be undone.
5. Every action answers within 100 ms: the thing changes, or the button shows `loading`.

## How to decide

Which variant (the names are the same in React `variant="…"` and Flutter `RefractionButtonVariant.…`; React's `default` is Flutter's `primary`):

| The action is | Use | How many |
| --- | --- | --- |
| The main action of the screen, dialog or form | `default` | 1 |
| A real alternative to it: Cancel, Export, Preview | `outline` | 0 to 2 |
| Useful now and then: Filter, Copy link | `ghost`, or `IconButton` | 0 to 3 |
| Anything after that | Rows of one `DropdownMenu` opened by `IconButton label="More actions"` | the rest |
| The button that carries out a deletion, inside its confirming dialog | `destructive` | 1 |
| The button that only opens that dialog | `outline` on a settings page, a menu row elsewhere | |
| A place to go to, not something to do | A link. In React `<Button asChild variant="link"><a href>` | |
| The main action with 1 to 3 close variations: Send, Send later | `SplitButton` / `RefractionSplitButton` | 1 |

Where it sits:

| Belongs to | Place | Order |
| --- | --- | --- |
| The page | `actions` of `PageHeader` / `RefractionPageHeader` | Main action last, at the outer edge |
| One pane | `actions` of `PaneHeader` / `RefractionPaneHeader` | Icon buttons, "More actions" last |
| A form on a page | Under the last field, aligned with the fields' start edge | Main action first, then Cancel |
| A dialog | `DialogFooter`; Flutter `actions` | Cancel first, main action last. On phones `DialogFooter` stacks them, main on top |
| One settings section | The section's own foot | Main action only |
| One row | The row's trailing edge | See below |
| A list that is empty on first use | `actions` of `EmptyState` | Main action first, and not in the page header as well |

Row actions:

1. The thing's name is the link that opens it. `onRowClick` (`DataTable`) or `onTap` (`ListItem`) may let the whole row do the same. Don't add an "Open" button.
2. Show at most 2 actions in the row, as ghost `IconButton`s, and only those used on most visits.
3. Put the rest in a "More actions" menu at the end of the row. Keep that button visible: a control that appears only on hover cannot be found by touch.
4. A `ContextMenu` may repeat these actions. It may never be the only way to one.
5. In a React row with `onRowClick`, wrap the cell's controls in an element with `onClick={(event) => event.stopPropagation()}`, or pressing them, or a row of their menu, also opens the row.
6. Flutter's `RefractionDataTable` takes no widgets in cells. Use `RefractionTable` when rows have buttons or checkboxes.

Bulk actions: add them when people do the same thing to 3 or more rows in one visit.

1. Put a `Checkbox` in the first column and in its header. In React the header one takes `checked="indeterminate"` when some rows are chosen.
2. While rows are chosen, show a bar that sticks 16 px above the bottom edge: "3 selected", up to 3 `outline` buttons, "Clear". No row moves when it appears.
3. The header checkbox chooses the rows on this page. Offer "Select all 248" as a separate button in the bar.
4. After the action, clear the selection and say the count: "3 invoices archived".

Destructive actions, first match wins:

| Situation | Do |
| --- | --- |
| It can be put back (archive, remove from a list, move to trash) | Do it at once, then `Snackbar` with `actionLabel="Undo"`, 6 seconds, the default |
| It cannot be put back and touches other people, money, or more than 100 things | Confirm in a dialog where the person types the thing's name |
| It cannot be put back, anything else | Confirm in a dialog |

A confirming dialog: `DialogContent role="alertdialog"`; the title asks with the name ("Delete Spring campaign?"); the text says what is lost and for whom; the buttons are "Cancel" (`outline`) and the verb with its object ("Delete campaign", `destructive`). Keep it open with `loading` until the server answers, and show a failure inside it. In Flutter: `RefractionDialog.show<bool>(…, barrierDismissible: false)`; Escape still closes it, which counts as "Cancel", unless you also pass `closeOnEscape: false`.

A deletion in a menu goes last, after a separator. In Flutter use `RefractionContextMenuItem(destructive: true)`, which `RefractionDropdownMenu` also accepts. React's `DropdownMenuItem` has no destructive variant, so its label says it; `ContextMenuItem` takes `variant="destructive"`.

Disabled or hidden:

| Why it can't be used now | Do |
| --- | --- |
| This person's role never allows it | Hide it |
| It makes no sense for this thing, such as paying a paid invoice | Hide it |
| Their plan does not include it | Show it; pressing it says which plan does |
| The form is incomplete | Keep it enabled; pressing it shows what is missing |
| It needs a selection first | Hide it until there is one |
| Something else has to happen first | Disable it and write the reason as text beside it |
| It is running | `loading` / `isLoading` |

A disabled `Button` cannot get keyboard focus, so a `Tooltip` alone never explains it to everybody.

Feedback after an action, first match wins:

| Result | Show |
| --- | --- |
| It failed | A message where the action was, with "Try again": `Callout variant="destructive"`, Flutter `RefractionAlert`. Never only a toast |
| It takes over 10 seconds | Let the person leave, and show progress where the result will appear |
| It can be undone | `Snackbar` with Undo |
| The change is visible on the screen | Nothing more |
| The change is not visible (link copied, email sent) | `toast(message, { variant: 'success' })`, Flutter `RefractionToast.show` |

## Examples

- Wrong: "New invoice", "Import" and "Export" all primary. Right: "New invoice" `default`, "Import" `outline`, Export in "More actions".
- Wrong: "Are you sure?" with "Yes" and "No". Right: "Delete 3 files?" with "Cancel" and "Delete files".
- Wrong: a dialog before archiving. Right: archive, then "Conversation archived" with "Undo".
- Wrong: Save stays grey and nothing says why. Right: Save is enabled; pressing it marks the 2 empty fields and moves focus to the first.
- Wrong: a red "Delete" button in each of 40 rows. Right: "Delete" last in each row's menu.
- Wrong: `<Button>Save</Button>` in a form, which does nothing: `type` is `button` by default. Right: `<Button type="submit">Save changes</Button>`.

## Check

- Count the primary buttons on the screen with every dialog closed: 1, or 0 on a screen that is only for reading.
- Every `IconButton` has a `label` with a verb, and controls used by touch are 44 by 44 px: `minTapTarget` on `IconButton`, `touchTarget` on `Button`.
- Every `destructive` button is inside a dialog that names what is deleted.
- Each action was tried failing: the message stays on screen, and the person's input is still there.
- Every action in a context menu can also be reached another way.
- No button's label changes meaning between the button, the dialog title and the message after it: "Archive", "Archived".
