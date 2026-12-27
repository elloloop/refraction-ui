---
id: form-page
title: Form page
kind: layout
summary: A page for creating or editing one object with 5 to 15 fields in one column, with validation, a save bar and a warning before unsaved changes are lost.
synonyms: [edit page, create page, new item page, edit form, long form, data entry, save bar, unsaved changes, error summary, form layout]
components: [page-header, breadcrumbs, field, input, input-group, textarea, native-select, date-picker, time-picker, radio, checkbox, callout, button, card, dialog, skeleton, badge, empty-state]
related: [forms, record, step-by-step, settings, page-tab-dialog, actions, states, words, small-screens]
---

## Use it when

- People create or edit one object, such as a workshop, a product or a job advert.
- The form has 9 to 15 fields, or 5 to 8 with long text, a file or a preview among them.
- One press of one button saves all of it.

## Use something else when

- The form has 4 fields or fewer: a dialog over the page people are on. See `page-tab-dialog`.
- There are more than 15 fields, or the answer to one part decides what the next part asks: `step-by-step`.
- People mostly read the object and change one fact now and then: `record`, edited in place.
- The values are preferences of a person or a workspace: `settings`.
- The form asks for an email address and a password: `sign-in`.

## Arrangement

From top to bottom. The form column is at most 576 px (`max-w-xl`) and starts where the page title starts.

1. **Breadcrumbs.** The list, the object, "Edit". When creating: the list, "New workshop".
2. **Page header.** The `h1` says the task: "Edit workshop" or "New workshop". The line under it names the object and any fact that limits the edit: "First bowls on the wheel. 5 people have booked." No buttons here.
3. **Error summary.** Only after a refused save, 40 px above the first group. It holds the number of fields to fix and one link per field.
4. **Groups of fields.** 2 to 4 groups with 2 to 5 fields each, 40 px apart, each under an `h2`. Space and the heading separate them; no lines and no cards. Order: what it is, when and where, how many and how much. Put what most people leave alone last.
5. **Fields.** One under another, 24 px apart, label above, hint below. Two fields share a row only when they are parts of one answer: start time and length.
6. **Save bar.** Main button, Cancel, then one line of status, aligned with the fields. From 768 px it stays at the bottom edge of the window with a 1 px line above it.

Give each field the width of its answer:

| Answer | Width |
| --- | --- |
| Quantity, up to 4 digits | 96 px (`w-24`) |
| Amount of money, time, length of time | 144 px (`w-36`) |
| Date | 208 px (`w-52`) |
| Name, address, choice from a list | the whole column |
| Paragraph | the whole column, 4 rows, grows to 12 |

**Summary beside the form**, optional, from 1024 px: 320 px wide, 48 px from the column, in a subtle card that stays in view while the form scrolls. Use it only for what follows from the answers: a preview, a total, a date worked out. It holds no field and no button. Below 1024 px it comes after the last group.

The `forms` guide decides which control fits which answer.

## Actions

- **Main action:** "Save changes" when editing, "Create workshop" when creating. It is the only filled button and it submits the form, so Enter in a one-line field does the same.
- **Cancel** follows it, outlined, and goes back to where people came from.
- **Never disable the main button** because a field is empty or wrong. Pressing it is how people find out what is missing.
- **Delete, duplicate and publish** do not belong here. They are actions on the object's page (`record`).
- **Leaving with unsaved changes** opens a dialog: "Leave without saving?", then "Keep editing" (outlined, takes the focus) and "Discard changes" (destructive). Ask on Cancel, on every link in the page, and with the browser's own warning (`beforeunload`) when the tab closes. With nothing changed, leave at once.

Checking and saving:

1. Check a field when people leave it. While it shows an error, check it again on every change, so the error goes the moment the value is right.
2. On submit check everything. With any error, save nothing, put the error under each field, show the error summary and move the focus to it. Do this for one error too.
3. In the summary, a link moves the focus to its field. A fixed field stays in the list, marked "Fixed", so the page does not move while people work through it.
4. If the server refuses a value, show it the same way, with the reason and a way out: "Courtyard is taken at that time. Choose another room or date."
5. After a save, stay on the page and say "Changes saved at 2:05 PM" in the bar. After creating, go to the new object's page.

## States

- **Loading:** real breadcrumbs, title, headings and labels. A grey block of the final size stands for each field: 40 px high, 96 px for 4 rows of text. No save bar yet. Tell screen readers "Loading the workshop".
- **Empty (creating):** the same form with nothing filled in except defaults that are right for most people. Do not mark a field as wrong before people have left it.
- **Saving:** the main button shows its spinner, the status says "Saving…", and the fields keep their values.
- **Saved:** the status says when. It goes back to "1 unsaved change" on the next edit.
- **Save failed:** keep every value. Above the buttons: "The changes were not saved. Check your connection and try again." The main button now says "Try again".
- **Could not load:** the message and "Try again" take the place of the form. Never show empty fields for an object that exists: saving them would erase it.
- **No permission:** show the object's page without an Edit button. Do not show a form full of disabled fields.
- **No results** does not apply.

## Small screens

- Below 768 px the column is as wide as the page with 16 px at each side. Quantities, amounts and dates keep their own width.
- The save bar is not fixed there. It is the end of the form, after the summary, because a bar over the page hides the field above the keyboard.
- Start time and length stay on one row: 144 px each fit in 358 px.
- Buttons, radio options and the links of the error summary are at least 44 px high to the touch.
- Scroll a focused field at least 96 px clear of the bottom edge from 768 px, so the save bar never covers it.

## Mistakes

- Two columns of unrelated fields → one column. People skip fields in the second one.
- Every field as wide as the column → a 96 px field for the number of places. The width tells people how much to enter.
- "Invalid input" → "Enter how many places there are".
- A toast for a refused save → the summary above the form and an error under each field. A toast is gone before people have found the second field.
- A greyed out Save button with no reason → an active button that lists what is missing.
- Clearing the form after a failed save → every value stays, and "Try again".
- A dialog on every Cancel → only when something has changed.
- Each group in its own card with its own Save button → one form, one button. If the groups are saved on their own, it is `settings`.
