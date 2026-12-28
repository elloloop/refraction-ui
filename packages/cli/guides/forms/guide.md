---
id: forms
title: Forms
kind: rule
summary: How to lay out a form, how wide each field is, which control to use, when to validate, and when a change is saved.
synonyms: [form layout, input fields, validation, field errors, required fields, optional fields, labels, help text, auto-save, save button, unsaved changes, long form, field width, one question at a time, survey, quiz]
components: [form, field, input, textarea, select, native-select, combobox, multi-combobox, checkbox, radio, switch, segmented-control, date-picker, time-picker, password-input, otp-input, file-upload, input-group, slider, wizard, question-flow, callout, button]
related: [form-page, step-by-step, settings, sign-in, actions, states, words, page-tab-dialog]
---

## The rule

1. One column, at most 36rem (576 px) wide: `max-w-xl`. Two fields share a row only when they are one answer: city and postal code, start and end, amount and currency.
2. Each field is as wide as its answer, so the width says how much to type.
3. The label is above the field and always visible. A placeholder is an example, never the label.
4. Ask only for what the next step needs. Work out, prefill or leave out the rest.
5. An error appears after the person leaves the field, not while they type, and goes as soon as it is fixed.
6. The person never loses what they typed: not on an error, not on Back, not on a lost connection.

## How to decide

Field width, in the column:

| Answer | Width | React | Flutter `SizedBox` |
| --- | --- | --- | --- |
| Year, quantity, card code | 6rem | `w-24` | 96 |
| Postal code, amount | 9rem | `w-36` | 144 |
| Date, time, phone | 13rem | `w-52` | 208 |
| Name, email, title, address, any longer choice | The whole column | `w-full` | none |
| A paragraph | The whole column, 4 rows or more | `Textarea rows={4} maxRows={12}` | `RefractionTextarea(minLines: 4)` |

Which control:

| The answer is | Use (Flutter names add `Refraction`) |
| --- | --- |
| Yes or no, saved with the form | `Checkbox`, its label written as a statement |
| On or off, applied at once | `Switch` |
| One of 2 to 5 | `RadioGroup`, all of them in view |
| One of 6 to 15 | `Select`; in React `NativeSelect` for a form mostly filled in on phones |
| One of more than 15 | `Combobox` |
| Several of up to 7 | `Checkbox`es under one group label |
| Several of more | `MultiCombobox` |
| How to show something, 2 to 4 short words | `SegmentedControl`, not for data that is saved |
| A date, a time | `DatePicker`, `TimePicker`. In React the date can also be typed |
| An exact number | `Input inputMode="numeric"`, not `type="number"` for codes and card numbers |
| A rough amount in a range | `Slider`, with its value written beside it |
| A password, a one-time code | `PasswordInput` (Flutter `RefractionPasswordInput`), `OtpInput` |
| Files | `FileUpload` |
| A number with a unit or prefix | `InputGroup` with `InputGroupText` |

Order and grouping:

1. Put the easy, known answers first and those that need looking up last.
2. Leave 24 px between fields and 40 px between groups: `gap-6`, `gap-10`.
3. From 7 fields, group them by subject, 2 to 6 in each, with an `h2` that names the subject.
4. A field that depends on an answer appears directly under that answer, once it is given.

| Size of the form | Shape |
| --- | --- |
| 1 to 4 fields | A dialog; 5 to 8, a sheet. See `page-tab-dialog` |
| 9 to 15, or 5 to 8 with a file or long text | A page with groups, 1 submit button at the end. See `form-page` |
| More than 15, or later questions depend on earlier ones | 3 to 6 steps, one subject each. See `step-by-step` |
| Many settings that do not depend on each other | Sections that save on their own. See `settings` |
| A survey, a quiz or a sign-up asked of many people once, or questions that are data and change without a release | `QuestionFlow`, one question at a time. See below |

One question at a time or one page:

- One at a time, when answers decide what is asked next, people answer on a phone, or they would give up at the sight of all of it: `QuestionFlow` (Flutter `RefractionQuestionFlow`), 3 to 15 short questions.
- One page, when there are up to about 15 questions, people compare answers or copy them from a paper, or they fill it in every day. A definition can be shown this way with `mode="page"`.
- A normal form page, your own fields, when the form edits a record, fields belong side by side or it is part of the product's work. See `form-page`.
- Never one at a time for a settings screen, or for an expert who types the same answers all day.

Labels and help:

1. A label is 1 to 4 words, a noun, with no colon: "Billing email".
2. If most fields are required, write "(optional)" in the label of the others. If most are optional, write "(required)". Never a bare asterisk. No component adds this for you.
3. Help goes under the field and is there before the person types: `FormDescription`, or `hint` on `Field`. It says the format, the limit or why you ask, in at most 2 lines. Never put it in a placeholder or a tooltip.
4. Set `type`, `name` and `autoComplete` on every field about the person: `email`, `name`, `tel`, `street-address`, `new-password`, `one-time-code`. In Flutter: `keyboardType` and `autofillHints`.

When validation runs:

| Moment | Do |
| --- | --- |
| While typing in a field with no error | Nothing. Exception: rules met by a new password, and a count of characters left |
| Leaving a field | Check it. In a dialog wait for submit, or pressing Cancel shows an error first |
| Typing in a field with an error | Check on every change, and remove the error as soon as it is right |
| Submit in a dialog, a sheet, a step or a page with up to 8 fields | Check everything, show every error, move focus to the first field that is wrong |
| Submit on a longer page | Check everything, show every error, and list them in a summary above the first group. Move focus to the summary. See `form-page` |
| The server refuses one field | Show it under that field: `form.setError('email', { message })` |
| The server refuses the whole form | A `Callout variant="destructive"` directly above the submit button; all values stay. `RefractionForm` prints what `onSubmit` throws, so throw an `Exception` in words for people |

React: `useForm({ mode: 'onTouched' })` checks on leaving, then on every change, and moves focus to the first wrong field on submit; pass `shouldFocusError: false` when a summary takes the focus. In a dialog leave `mode` out. Flutter: `RefractionForm(autovalidateMode: AutovalidateMode.onUnfocus)`; move focus to the first error yourself.

When it is saved:

| What is edited | Save | Show |
| --- | --- | --- |
| A new thing, or anything with a price or a message to people | One button that names it: "Send invoice" | `loading`, then the new thing's page |
| An existing record | "Save changes", with "Cancel" | "Changes saved", and the form stays |
| One switch or choice in settings | At once, no button | The control itself. On failure put it back and say why |
| A group of text settings | A button for each section | "Saved" beside the button |
| A document, a note, a canvas | By itself, 1 second after the last change | "Saving…", then "Saved" in the header |

Never mix saving at once and a Save button inside one section.

Unsaved changes: with a Save button, ask before leaving only if something changed (`formState.isDirty`). The dialog says "Leave without saving?", with "Keep editing" (`outline`) and "Discard changes" (`destructive`). In a browser add `beforeunload` for closing the tab; in Flutter use `PopScope(canPop: !dirty)`. A form that takes over 5 minutes keeps a draft instead.

## Examples

React; `Form` parts come from `@refraction-ui/react/form` and set the ids, `aria-describedby` and `aria-invalid`:

```tsx
<FormField control={form.control} name="email" render={({ field }) => (
  <FormItem>
    <FormLabel>Billing email</FormLabel>
    <FormControl><Input type="email" autoComplete="email" {...field} /></FormControl>
    <FormDescription>Invoices are sent here.</FormDescription>
    <FormMessage />
  </FormItem>
)} />
```

Flutter; the inputs are not form fields themselves, so wrap each in `FormField`:

```dart
FormField<String>(
  validator: (value) => (value ?? '').contains('@') ? null : 'Enter an email address, like ana@example.com',
  builder: (field) => RefractionField(
    label: 'Billing email',
    hint: 'Invoices are sent here.',
    error: field.errorText,
    child: RefractionInput(
      onChanged: (value) { field.didChange(value); if (field.hasError) field.validate(); },
    ),
  ),
)
```

- Wrong: "Invalid input". Right: "Enter a date after 1 March 2027".
- Wrong: a switch that needs "Save". Right: a `Checkbox`, or a `Switch` that applies at once.

## Check

- Fill in the form with the keyboard only: Tab follows the order on screen, and Enter in a one-line field submits.
- Submit it empty: every required field says what to enter, and focus is in the first one, or on the summary of a longer page.
- Make the server fail: all values are still there, and the button works again.
- Change a field and leave: you are asked. Change nothing and leave: you are not.
- At 390 px wide only the parts of one answer share a row.
