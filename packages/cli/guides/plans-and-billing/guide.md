---
id: plans-and-billing
title: Plans and billing
kind: layout
summary: The billing page of a signed-in product, with the current plan, usage against limits, the next charge, changing plan or seats, the card, invoices and cancelling.
synonyms: [billing, subscription, pricing plans, upgrade, downgrade, change plan, compare plans, seats, usage limits, quota, payment method, credit card, invoices, receipts, failed payment, past due, trial, cancel subscription]
components: [app-shell, page-header, card, button, progress-display, segmented-control, pricing-card, dialog, callout, table, badge, field, input, icon-button, empty-state, skeleton]
related: [app-frame, settings, landing-page, data-list, actions, states, words, showing-data, page-tab-dialog]
---

## Use it when

- People pay for the product per seat, month or year, and look after that themselves.
- They come with one of five questions: what do we pay, are we near a limit, how do we change plan, where is the invoice, how do we stop.
- The product has a free plan or a trial that can become a paid one.

## Use something else when

- The visitor is not signed in and compares prices: `landing-page`. It sells; this page answers.
- The page holds the name, members or notifications of the workspace: `settings`. Billing is one entry in the workspace settings, not a tab inside another page.
- The invoices are the product's own objects, to filter, send and chase: `data-list`.
- Somebody buys goods with an address and a delivery: `step-by-step`.

## Arrangement

The code is the main area. It goes inside `app-frame`, at most 1024 px wide, with 32 px between sections. From top to bottom:

1. **Header.** "Plan and billing", then one line with the name of the workspace that pays, the currency, and whether tax is included.
2. **Message.** One `Callout`, only when a payment failed or something was just changed. Nothing else is announced here: no offers.
3. **Current plan and next charge.** Two cards, 3 to 2 in width from 768 px.
   - Current plan: name, seats, price per seat, renewal date, and a change that is waiting, with "Undo this change".
   - Next charge: the amount (24 px), the date, what it is for, and the last 4 digits and expiry of the card.
4. **Usage.** One meter per limit of the plan: "64 GB of 100 GB", a bar, and what is left. Seats first, with "Change seats". From 80% the bar turns to the warning colour and the text says "Nearly full: 3 projects left". Taken seats are no warning. A limit that does not exist has no bar.
5. **Invoices.** Newest first: date and number, what it was for, amount, status, download. Show 12 and add "Show older" when there are more.
6. **Cancel plan.** The last section, always there, in normal text size: the end date, what happens then, and the button.

**Change plan** is a page of its own, with its own address and a link back to "Plan and billing" above the title:

1. Monthly or yearly, as a `SegmentedControl`, with the saving in words: "A year costs as much as 10 months."
2. One card per plan, smallest first, 3 side by side from 768 px. Each says the price per seat, the total for the seats they have now, and the limits in the same order. The current plan has a "Your plan" badge.

**The dialog before every change that costs or removes something:**

| Line | Example |
| --- | --- |
| Today, and why | "$48.00", "The difference in price until 1 March 2027" |
| From the next renewal | "From 1 March 2027: $192.00 a month" |
| Paid with | "Card ending in 4242" |
| What changes, with their own numbers | "You use 64 GB and Basic includes 20 GB. Every file stays and can be opened." |

More (a larger plan, seats, a year) starts now and costs the difference for the days left. Less starts at the renewal and costs $0.00 today. The server works out the amount, and what the dialog shows is what is charged.

## Actions

- **Main action:** "Change plan" in the plan card, "Choose a plan" in a trial, "Resume plan" after cancelling, "Change card" in the message when a payment failed. One at a time.
- **Outlined, in the card they belong to:** "Change card", "Change seats", "Undo this change", "Cancel plan".
- **On the plan page** every button is outlined, since it is a choice between equals: "Switch to Basic", "Keep Team", "Switch to Business".
- **The button that confirms says the amount or the date:** "Pay $48.00 and switch", "Switch on 1 March 2027", "Remove 1 seat on 1 March 2027". The dialog stays open with the button on `loading` until the server answers.
- **Afterwards** a message at the top says what was charged and to which card, and takes the focus.
- **Card:** the payment provider's own form goes in the dialog, in the provider's frame. No card number is typed into, or kept by, your page.
- **Seats:** minus, a number field, plus. The lowest number is the members who use a seat now; under it, say so and point to Members.
- **Cancelling** takes two presses: "Cancel plan", then "Cancel plan" in a dialog beside "Keep Team". The dialog says until when everything works, what happens to files, and that nothing more is charged. It is not red: it can be undone until the end date. A question about the reason comes after, by email, and can be ignored.

## States

- **Loading:** the title, the section headings and the columns of the invoices are real. Grey shapes stand for the plan, the amount, the meters and 6 invoices. No button until its data is there.
- **Empty** is a trial that has never paid: the day it ends, that nothing is charged by itself, and "Choose a plan". There is no card, no cancel section, and "No invoices yet". The first plan is paid in the dialog that shows its cost.
- **Error, a payment failed:** a red message on top with the amount, which card was declined, the day of the next try, and the day and the thing that stops if nobody pays. "Change card" and "Try this card again". Changing plan and seats waits until the invoice is paid, and text beside the disabled button says so. Cancelling does not wait.
- **Error, something did not load:** only in its own place. "Invoices could not be loaded", with "Try again"; plan and card stay usable. Never show $0.00 or "No invoices yet" for a request that failed.
- **No results:** does not apply, there is no search here.
- **No permission:** members who do not manage billing see the plan and the usage without buttons, amounts or invoices, and "Only owners can change the plan", with the owners' names.

In the code, `state="error"` shows both errors at once.

## Small screens

Under 768 px:

- The two cards stand one below the other, the current plan first. So do the plans, smallest first. Under 672 px the meters do too.
- Invoices keep three columns: date with number and purpose under it, amount with status under it, and a download icon that answers to a press in 44 × 44 px. The table never scrolls sideways. In a phone app the icon opens the invoice, and from there it can be shared.
- In a dialog the buttons stack, with the confirming one on top. The amount stays in its label.

## Mistakes

- "Upgrade now" opens a payment at once → a dialog that says "$48.00 today, $192.00 a month from 1 March 2027" first.
- "Prorated charges may apply" → the amount, and "The difference in price until 1 March 2027".
- A button that says "Confirm" → "Pay $48.00 and switch".
- "Contact us to cancel", or a grey 12 px link → a "Cancel plan" button in the last section.
- "Are you sure? You will lose everything!", an offer, then a survey → one dialog with the end date and what happens to the files.
- "No thanks, I like paying more" → "Keep Team".
- "Most popular" on the plan you want to sell → "Your plan" on the one they have.
- "Payment error (card_declined)" → "The bank declined the card ending in 4242 for $96.00. We try it again on 18 February 2027."
- A smaller plan refused until files are deleted → allow it, and say which limit stops new uploads.
- "88%" alone → "22 of 25" and "3 projects left".
