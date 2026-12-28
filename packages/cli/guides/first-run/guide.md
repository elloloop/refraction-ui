---
id: first-run
title: First run
kind: layout
summary: The first minutes in a new account, with the product itself on screen, a short set-up list that marks itself done, sample data or an import, and invitations.
synonyms: [onboarding, getting started, welcome screen, setup checklist, set-up guide, new account, empty account, product tour, walkthrough, sample data, demo data, import data, invite teammates, permission prompt, activation]
components: [adaptive-tab-nav, page-header, card, progress-display, button, empty-state, list-item, status-badge, avatar, dialog, field, input, textarea, callout, snackbar, skeleton]
related: [sign-in, step-by-step, app-frame, settings, states, actions, page-tab-dialog, words]
---

## Use it when

- A person has just made an account and it holds nothing yet.
- The product is worth something only after 3 to 5 things are done: a first object made, data brought in, people invited.
- A finished set-up differs from one team to the next, so the tasks can be done in any order or left out.

## Use something else when

- The person is not signed in yet, or has to prove an email address: `sign-in`.
- The product can show nothing at all before some answers are given, such as a tax return: `step-by-step`. Come back here after its last step.
- One area is empty in an account that is in use: the empty state in `states`, without the list.
- The person was invited to an account that already has data: `app-frame` with that data. Give them only the tasks that are theirs, such as notifications.

## Arrangement

The first screen is the product's own first area, with its real title, navigation and address. There is no welcome page to get past.

1. **Header and navigation**, the same as on every later day. All areas can be opened from the first second.
2. **Set-up list**, above the content of the first area only, at most 768 px wide.
   - A heading that names the account: "Set up Northside Repairs". Beside it "1 of 4 done" and "Hide". Under it a progress bar.
   - 3 to 5 tasks, one row each: a mark, a title that starts with a verb, one sentence on what it brings, one button.
   - The first task is the one that shows what the product is for. Each takes under 2 minutes and opens the real dialog or page, the same one that is used later.
   - Tasks have no fixed order. None is locked behind another.
3. **The area itself**, empty and useful: what will be here in one sentence, the main action, and a way to look around with samples. Once it holds something, give its list a heading ("All jobs") and the same left and right edges as the set-up list.
4. **Every other area** has an empty state of its own, with the action that fills it. Somebody who never opens the list still finds everything.

**A task marks itself done.** Work it out from the data: "Create your first job" is done when the account has a job, wherever it was made. Nobody ticks a box. If the job is deleted, the task is open again. `Checklist` is for boxes that people tick, so build the rows from an `ol` and `Button`.

**Before entry, ask for 2 things at most:** an email address to sign in with, and the account's name if other people will see it. For the rest:

| What you want to know | Get it |
| --- | --- |
| Language, time zone, currency, date format | From the device. Show them in `settings` |
| Name and picture | From the sign-in provider, or when the first invitation goes out |
| Phone number, address, card | When a feature needs it, with the reason beside the field |
| Role, team size, "How did you hear about us?" | Not here. Ask in an email after the first week |

**No product tour.** Bubbles that point at buttons cover the screen they explain, come before the person needs them, cannot be found again later, and point at nothing after the next redesign. Use the words of the empty state, a hint under a field, and this list. If a button needs a bubble, rename the button.

**Samples and import.**

- Offer samples where the person would otherwise see nothing: "Show sample jobs". Use 3 believable ones, in different statuses, with "Sample" on each.
- Samples never count: not for a task, a total, a report, an email or a bill. Other people do not see them. One button removes all of them, with Undo.
- Import by pasting rows first, a file second. Before anything is saved say what was read: "3 customers found". The button repeats the number: "Import 3 customers". Undo takes back the whole import.

**Invitations.** One field for several addresses, one sentence on what these people will see, one button. Ask for a role only if there are 3 or more. Never read the address book and never send without "Send invitations".

**Permissions.** The browser and the phone ask only once, and a "Block" is hard to take back.

1. Never ask when the app opens. Ask when the person turns on the thing that needs it.
2. First a dialog of your own: what they get, how often, and that the browser asks next. Buttons: "Not now" and "Turn on notifications".
3. Only the second button calls the system. "Not now" leaves the task open and costs nothing.
4. Blocked: say so in the same dialog, say where to change it, and offer another way, such as email.

## Actions

- **Main action:** make the first object. While the area is empty it is the only filled button, in the empty state. Afterwards it is in the page header, with the same words: "New job".
- **Tasks:** `outline` buttons, all the same, at the end of the row. A done row has a check and no button.
- **Hide:** a `ghost` button on the list. The list goes at once, with Undo. From then on the header has "Finish set-up, 3 left" on every page. It brings the list back.
- **All done:** one line in place of the list, "Northside Repairs is set up", and "Close". After that the list and its button are gone for good.
- Save on the server that the list is hidden or closed, for each person. Never bring it back by yourself.

## States

- **Empty:** the first second. 0 tasks done, no samples loaded without asking, nothing open on top of the page.
- **Ready:** the first object is there. Its row is checked, the count and the bar have moved, and the main action is in the page header.
- **Loading:** title and navigation are real. Grey rows of the final height stand in for the list and the area. Leave the count out: "0 of 4" is wrong until you know.
- **Error:** "Jobs could not be loaded" and "Try again", in place of both. Never show the empty area or 0 tasks done after a failed request.
- **No permission:** leave out a task the person's role does not allow, and count without it. If fewer than 2 are left, leave out the list.
- **No results** does not apply: there is nothing to search yet.

## Small screens

- Under 768 px the areas are in the bar at the bottom, and the header keeps the account's name and "Finish set-up".
- Under 640 px only the next open task shows its sentence. The others are a title and a button, so that the list is under 400 px high.
- The empty area comes under the list. Never put the list in a sheet or a bubble over the page.
- Dialogs are 16 px from the top edge, so that the keyboard does not cover their buttons.

## Mistakes

- 5 screens with "Welcome" and "Next" before the product → the product, with the list on it.
- "Take the tour (1 of 9)" → an empty state that says what goes here and has the button for it.
- "Tell us about your company" with 8 required fields → the email address and the account's name.
- "Complete your profile" and "Watch the video" as tasks → only things that make the product work: "Create your first job".
- A box the person ticks, or a task that is done because its page was opened → done when the data says so.
- The browser asks for notifications on the first page → a dialog that says why, after the person pressed "Turn on".
- Closing the list with × and no way to get it back → "Hide", Undo, and "Finish set-up" in the header.
- 40 sample jobs that look real and are in the first report → 3, each marked "Sample", counted nowhere.
- Confetti and "Congratulations!" for each task → the check, and one line when all are done.
