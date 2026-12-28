---
id: step-by-step
title: Step by step
kind: layout
summary: A task of 3 to 6 steps that depend on each other, one question a step, with progress, a way back, a review before the final act and a finished screen.
synonyms: [wizard, stepper, multi-step form, multi step form, guided flow, checkout, application form, booking flow, return an order, progress steps, review and submit, confirmation page, save and resume, one question at a time, typeform, survey, questionnaire, quiz]
components: [steps, progress-display, button, field, checkbox, radio, input, native-select, textarea, callout, skeleton, wizard, question-flow]
related: [form-page, forms, first-run, page-tab-dialog, actions, states, words, small-screens]
---

## Use it when

- An earlier answer changes a later question. In a return, the items and the reason decide what can be offered.
- The task has 3 to 6 such steps and ends in one act that is hard to take back: book, pay, send, apply.
- Most people do it once or a few times a year, so they do not know what is asked next.

## Use something else when

A single form is better in most cases. People see how much is asked, fill it in any order and compare the answers.

- 15 fields or fewer, and no answer changes a later question: `form-page`.
- The same people do it every day, such as entering orders: `form-page`, with every field on one screen.
- 1 to 4 fields: a dialog. See `page-tab-dialog`.
- The tasks can be done in any order, or left out: the set-up list in `first-run`.
- One value of something that exists is changed: `record` or `settings`, never the whole flow again.
- More than 6 steps: drop what you can find out yourself, then join steps about the same subject.

- A survey, a quiz or an onboarding with one short question a screen, where nothing is hard to take back: `QuestionFlow` (Flutter `RefractionQuestionFlow`). It takes the questions, their branching and endings as JSON, asks one at a time with the keyboard, and hands your functions drafts and the result. It has no list of steps and no review.

## Arrangement

From top to bottom. The page is at most 912 px wide.

1. **Top bar**, 56 px. The task and its object, "Return items · Order 40718", and "Save and exit" at the end. Leave out the product's navigation: it offers ways to lose the task.
2. **Progress.** From 1024 px, the list of steps at the start, 224 px wide and 64 px from the form. Each step has a number and a name of 1 or 2 words. A finished step has a check and its answer in a few words: "Reason, Does not suit me".
3. **The question.** The only `h1`, and it is the question itself: "What is the reason for the return?" Under it one sentence that helps to answer it.
4. **One group of fields**, at most 576 px wide: one choice, or up to 5 fields about one subject. A field that depends on the choice appears under it in the same step.
5. **Buttons**, under a 1 px line after the last field.

Order the steps so that each one narrows the next. Ask first what may end the task: if nothing can be returned, say so before the first question.

**The review** is always the last step. It has one row for each step, with the name, the full answer in the words people chose, and "Change". Under the rows is what follows from the answers: "2 items $106.00, return postage −$4.50, you get back $101.50". It asks nothing new.

**The finished screen** takes the place of the steps:

- What happened, as the `h1`: "Your return is booked". Then the number to quote and where the confirmation went.
- One main button for the next thing to do, "Open the return label", and one outlined way back, "Back to your orders".
- "What happens next": 2 to 4 numbered lines with who does what and by when.
- How to change or cancel it, and until when.

Build it with `Wizard` when the list, the step and the buttons are all it needs: `step` and `onStepChange` keep the step in the address, `openFinishedSteps` lets people press a finished step, `loading` shows the last button at work and `completeLabel` names the act. Build it with `Steps` and your own form when a finished step also shows its answer, or when the main button changes to "Save and review", as in this example.

## Actions

- **Main action:** "Continue" at the end of the row, the only filled button. Enter in a one-line field does the same. On the review it names the act, "Book the return", never "Submit" or "Finish".
- **Back:** outlined, at the start of the row. It keeps every answer, checks nothing, and is not there on the first step. This row differs from a `form-page`, because here the two buttons point in two directions.
- **Never disable "Continue".** Pressing it shows what is missing.
- **Save and exit:** a `ghost` button in the top bar on every step. Save the draft after every answer as well, so a closed tab loses nothing.
- **Finished steps** in the list open when pressed. Steps that come later do not.
- **Change** on the review opens that step with its answers. The main button is then "Save and review" and goes straight back, unless the change opened another question.

Moving between steps:

1. Check only this step, and only on "Continue". Put the message under the field and the focus in the first field that is wrong. Clear the message as soon as the answer changes.
2. On a new step scroll to the top and move the focus to the `h1`, so a screen reader reads the question.
3. Give each step its own address, `?step=reason`. The browser's or the phone's Back then goes one step back. An address of a step that is not reached yet opens the first open one.
4. If a change makes a later answer impossible, clear that answer only and say why in its step: "We only send a replacement for a damaged or wrong item, so please choose again."
5. The finished screen replaces the steps in the history. Back must not lead to a second booking.

## States

- **Loading:** the real top bar, then grey blocks in the shape of the step. Open the saved step when there is a draft, not the first one.
- **Empty:** there is nothing to do the task with. Say why, with the date or the rule, and offer the nearest thing that is possible: "Report a broken item". Show no steps.
- **Saved:** after "Save and exit". Say the step, that nothing is booked yet, where to find it again and until when. The main button is "Continue your return".
- **Working:** the last button shows its spinner. Back, Change and the list are disabled until the answer comes, and a second press sends nothing.
- **The act failed:** stay on the review with every answer. Above the buttons: "We couldn't book the return. Nothing was sent and your answers are saved." The main button says "Try again". If you do not know whether it went through, find out before you say so.
- **Could not open:** "We couldn't open your return" and "Try again", in place of the step. Never start an empty flow when a draft may exist.
- **No permission:** say it before the first step, with who can do it. Never at the end.
- **No results** does not apply.

## Small screens

- Below 1024 px the list becomes one line above the question, "Step 2 of 5 · Reason", with a 4 px bar under it. Do not squeeze 5 circles into 358 px.
- Below 640 px "Continue" takes the room beside "Back". Both are at least 44 px high.
- The buttons come after the last field and scroll with the page. A bar fixed to the bottom hides the field above the keyboard.
- Each choice is a row across the whole width, at least 44 px high, and all of it can be pressed.

## Mistakes

- A form of 8 unrelated fields cut into 4 steps → one page. Steps do not make a form shorter.
- "Step 2" as the heading → "What is the reason for the return?"
- "40% complete" → "Step 2 of 5 · Reason".
- Back empties the step, or asks for the missing fields first → every answer is still there, and nothing is checked.
- An error on the review about step 1 → each step is checked when people leave it.
- "Submit" on the last step, with no summary → a review, then "Book the return".
- "Success!" and a link to the home page → the return number, the label, and what happens by when.
- "Are you sure you want to leave?" → the draft is saved, and the screen says where to find it.
- An offer the answers rule out, refused at the end → it is not among the choices.
- The number of steps grows while people answer → count the steps everybody sees, and put extra questions inside one of them.
