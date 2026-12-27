---
id: words
title: Words on the screen
kind: rule
summary: How to write labels, buttons, headings, errors, empty text, numbers and dates, with the formulas to fill in.
synonyms: [ux writing, microcopy, copy, content style, button text, error messages, empty state text, sentence case, capitals, number format, date format, tone, terminology]
components: [button, icon-button, page-header, field, form, empty-state, callout, dialog, snackbar, toast, data-table, wizard, date-picker, combobox]
related: [actions, states, forms, navigation, showing-data, product-structure]
---

## The rule

1. Use the words the people who use the product say. If they say "invoice", nothing on the screen says "billing document" or "record".
2. One thing has one name everywhere: in the navigation, the page title, the button, the message, the URL and the help.
3. Capital letter for the first word and for names only: "Create new project", not "Create New Project". Never whole words in capitals, menu headings included.
4. Say it in the fewest words that are still exact, with the important word in the first two.
5. The screen speaks to the person as "you". The product does not say "I", and "we" only when a team of people really does something.

## How to decide

Which formula:

| Text | Formula | Longest | Example |
| --- | --- | --- | --- |
| Button | Verb + object | 3 words | "Create invoice" |
| Button in a dialog whose title names the object | The same verb as the title | 3 words | "Archive project?" has "Archive project" |
| Row in a menu | Verb, and the object only if it is not the row's own | 3 words | "Rename", "Copy link" |
| Label of an `IconButton` | Verb + object, for its tooltip and screen readers | 4 words | "Close details" |
| Place in the navigation | Plural noun | 2 words | "Invoices" |
| Page title | The same noun as the navigation; for one thing, its name | 1 line | "Invoices", "Invoice 1042" |
| Section heading | Noun | 4 words | "Payment details" |
| Description under a title | What the person can do here, only if the title does not say it | 1 sentence | "Everyone in the workspace can see these." |
| Field label | Noun, no colon | 4 words | "Billing email" |
| Checkbox or switch label | What is true when it is on | 8 words | "Email me when an invoice is paid" |
| Help under a field | Format, limit or reason | 2 lines | "Shown on every invoice." |
| Error under a field | What to enter | 1 line | "Enter an amount above 0" |
| Error of a region or page | What did not happen, then what to do | 2 sentences | "The file was not uploaded. Choose one under 10 MB." |
| Empty region | "No … yet", then what will be here | 2 sentences | "No invoices yet. The ones you send appear here." |
| Message after an action | Object + what happened | 5 words | "Invoice sent" |
| Dialog that confirms | Question with verb, object and name; then what is lost | 2 sentences | "Delete Spring campaign? Its 14 drafts are deleted too." |

Full stops: in sentences, and in any text of 2 sentences. None after a title, label, button, table cell or one-line message.

Which verb:

| Meaning | Say | Not |
| --- | --- | --- |
| Make a new thing here | Create, or New + noun on a page's main button | Submit, OK |
| Put an existing thing into a group | Add | Create |
| Take it out of the group; it still exists | Remove | Delete |
| End it for good | Delete | Remove, Trash |
| Put it away; it can come back | Archive | Delete, Hide |
| Keep the edits | Save changes | Submit, Update, Done |
| Leave without keeping the edits | Cancel. After typing: Discard changes | Close, Back |
| Put away something that was only read | Close | Cancel, OK |
| Go on in steps; the last step | Next; the verb of the whole task | Continue in one place and Next in another; Complete |
| Enter and leave an account | Sign in, Sign out, Create account | Login as a verb, Log off |

Errors:

1. Say what did not happen, in the words of the button: "Send invoice" fails as "The invoice was not sent."
2. Say the reason only if you know it and it helps: "This email is already used."
3. End with what to do. If there is nothing to do, say what happens next.
4. Never blame ("You entered an invalid…"), joke, say "Oops", or show a code, an exception or "Something went wrong" alone.
5. Say what is safe: "Your text is still here."

Numbers:

| Value | Write | How |
| --- | --- | --- |
| Up to 9,999 | In full, with separators: 1,284 | `new Intl.NumberFormat(locale)` |
| Larger, on a card or a chart | Short, 1 decimal: 12.9K, 3.4M; the full number in a tooltip | `notation: 'compact', maximumFractionDigits: 1` |
| Any size, in a table | In full, `numeric: true` on the `DataTable` column | |
| Money | Currency always; the same decimals in one column | `style: 'currency'` |
| Share | Whole percent; 1 decimal below 10% | `style: 'percent'` |
| A count | The number and its noun, in the right plural: "1 file", "2 files" | `Intl.PluralRules`. Never "file(s)" |
| Nothing | 0 when it was counted; "–" when it is unknown or does not apply | |

Dates and times, always in the person's own time zone unless the text names another:

| When | In a feed, an inbox or a sentence | In a table, a record, a bill, a log; leave the time out if nobody needs it |
| --- | --- | --- |
| Under 1 minute | "Just now" | 25 Mar 2027, 14:05 |
| Under 1 hour | "12 min ago" | 25 Mar 2027, 14:05 |
| Today | "14:05" | 25 Mar 2027, 14:05 |
| Yesterday | "Yesterday" | 24 Mar 2027, 09:30 |
| Under 7 days, past or coming | "Tuesday" | 22 Mar 2027, 11:00 |
| This year | "12 Feb" | 12 Feb 2027, 16:40 |
| Another year | "12 Feb 2026" | 12 Feb 2026, 16:40 |

Never write a month as a number: 03/04 is two different days. Use `Intl.DateTimeFormat(locale, { dateStyle: 'medium' })`; in Flutter `DateFormat.yMMMd(locale)` from `intl`. Put the exact time in a tooltip on a relative one. Give `DatePicker` the same `locale`.

Punctuation: "…" at the end of a label only when more is asked before anything happens ("Export…"), and while something runs ("Saving…"). No exclamation marks. "and", not "&", except in names.

Library texts to replace, because they cannot know your words:

| Component | Default | Pass |
| --- | --- | --- |
| `DataTable`, `RefractionDataTable` | "No data available" | `emptyMessage` |
| `Wizard`, `RefractionWizard` | "Complete" on the last step | `completeLabel`: "Create workspace" |
| `RefractionCombobox` | "No options found." | `emptyText`: "No clients match" |
| `ComboboxEmpty` | "No results." | Its children |
| `RefractionDialog.show` without `actions` | "Close" | `actions`, if there is anything to decide |

## Examples

- Wrong: "Submit". Right: "Send invoice".
- Wrong: "Are you sure you want to proceed?" Right: "Remove Ana from this project?"
- Wrong: "Error: validation failed for field due_date". Right: "Choose a due date after today".
- Wrong: "Welcome to your dashboard! Here you can see everything." Right: the page title "Overview", and the numbers.
- Wrong: "Clients" in the navigation, "Customers" as the title, "Add account" on the button. Right: "Clients", "Clients", "New client".
- Wrong: "Disable notifications" as a switch label, so that on means off. Right: "Notifications".

## Check

- Read only the buttons of the screen aloud: each says what will happen without the text around it.
- List every noun for the product's main things; each thing has one name.
- Search the text for "please", "successfully", "simply", "Oops", "invalid", "Submit", "Click here", "(s)" and "!", and rewrite each.
- Make every text 40% longer, as a translation would: no button wraps and no label is cut.
- Build no sentence from pieces: a translator gets the whole sentence with its places for values.
