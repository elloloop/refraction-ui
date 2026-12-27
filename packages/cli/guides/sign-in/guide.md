---
id: sign-in
title: Sign in
kind: layout
summary: Sign in, create an account, enter a code from an email and reset a forgotten password, as one set of screens in a single narrow column.
synonyms: [login, log in, sign up, signup, register, registration, authentication, auth screen, forgot password, reset password, password reset, magic code, one-time code, otp, email verification, two-factor, social login, single sign-on, passkey]
components: [app-shell, social-auth-button, separator, field, input, password-input, otp-input, button, callout]
related: [first-run, forms, words, states, actions, small-screens, settings]
---

## Use it when

- A person has to say who they are before they see anything of their own.
- You need any of these views: sign in, create an account, enter a code from an email, forgotten password. Build all four from this one layout, so that people recognise the place when they move between them.

## Use something else when

- The person has just created the account and now names a workspace or invites a team: `first-run`.
- A signed-in person changes their password, email or second factor: `settings`.
- You want more about the person than an email and a password: ask later, in `first-run` or `form-page`.
- A visitor should first learn what the product is: `landing-page`, with "Sign in" as a link in its header.

## Arrangement

One column, 384 px wide (`max-w-sm`), in the middle of the window, on `AuthShell` with one `AuthShell.Card`. No navigation, no picture beside it. Everything starts at the same left edge, 20 px apart, so that the whole view fits a window 768 px high.

1. **Product mark and name**, 28 px high. It is not a heading.
2. **Heading**, the only `h1`, 24 px: "Sign in to Larkmere". Under it one sentence that says what comes after: "Spring launch plan opens right after."
3. **Providers**: 1 to 3 `SocialAuthButton size="lg"`, one under another, the one this person used last on top with `lastUsed`. Then `Separator label="or"`. Leave both out if you have no provider.
4. **Fields**: `Field` with `Input` or `PasswordInput`, `size="lg"`: 44 px high, and 16 px text, below which a phone zooms in.
5. **Refusal**, only after one: a `Callout variant="destructive"` directly above the main button.
6. **Main button**, `size="lg"`, as wide as the column.
7. **Way to the neighbouring view**, last, one line: "New to Larkmere? Create an account".

What each view holds between its heading and its last line:

| View, with its own address | Fields | Main button | Then |
| --- | --- | --- | --- |
| `/sign-in` | Providers, email, password | Sign in | The page they asked for |
| `/create-account` | Providers, email, password with the hint "At least 12 characters" | Create account | Code |
| `/forgot-password` | Email | Send code | Code, then new password |
| Code | `OtpInput length={6} size="lg"` | Continue | See below |
| New password | Password | Save and sign in | The page they asked for |

`autoComplete` decides whether a password manager and the phone can help:

| Field | Value |
| --- | --- |
| Email on sign in and forgotten password | `username`; with passkeys `username webauthn` |
| Password on sign in | `current-password` |
| Email on create account | `email` |
| Any password being chosen | `new-password` |
| Email in the new password view, a `hidden` input | `username`, so that the right saved entry is updated |
| Code | `one-time-code`, which `OtpInput` sets on its first box |

Email inputs also take `type="email"`, `name="email"`, `autoCapitalize="none"` and `spellCheck={false}`. In Flutter `RefractionOtpInput` asks for the code by itself; give `RefractionInput` a `keyboardType` of `TextInputType.emailAddress` and `autofillHints` of `AutofillHints.email`, and `RefractionPasswordInput` `AutofillHints.password` or, for a new one, `AutofillHints.newPassword`.

Where the person lands:

1. Signing in opens the page they asked for, else the home page. Replace the address, so that Back does not return to the form.
2. Follow a return address only if it is a path on your own site. Anything else goes to the home page.
3. A new account opens `first-run`. A new password signs them in here, signs out every other device, and opens the page they asked for.
4. Somebody who is already signed in never sees these views: send them on at once.

## Actions

- **Main**: the button that sends the form, the only primary one. Enter in any field presses it. The code view also sends itself at the sixth digit.
- "Email me a code" is `ghost`, under the main button. It uses the address already typed.
- "Forgot password?" is a link under the password field, not beside its label, so that Tab goes from email to password. It keeps the address too.
- "Send a new code" is a `link` button in the code view, disabled while it counts down in its own label: "Send a new code in 0:30". Wait 30 seconds, then 60, then 300. Keep the same limits on the server, for each address.
- "Change email" in the code view goes back one view with the address still filled in.

## States

- **Loading**: the views have nothing to load. After a press the button shows `loading` and "Signing in…", the fields are `readOnly`, and the other buttons are disabled.
- **Field error**, on submit: "Enter your email address", in place of the hint. Move focus to the first wrong field. The error goes with the next character typed.
- **Refused**: "The email or password is not right." Keep the email, empty the password, put the focus in it.
- **Wrong code**: empty the boxes, focus the first, and say "That code is not right. Use the newest email, or send a new code." A code works for 10 minutes and 5 tries, and a new one ends the one before.
- **Too many tries**: "Too many tries. Wait 15 minutes, or reset your password." Show it for unknown addresses as well.
- **Service down**: "You could not be signed in. This is on our side; try again in a minute." Keep both fields filled.
- **Empty, no results, no permission** do not apply. A person without access to the page they asked for is signed in first, and that page says so.

No answer tells whether an address has an account:

| Moment | An account exists | No account |
| --- | --- | --- |
| Sign in fails | "The email or password is not right." | The same, after the same time |
| Code or reset asked for | "If ana@example.com has an account, a 6-digit code is on its way." An email is sent | The same words. No email |
| A wrong code is entered | "That code is not right." | The same words, for every code |
| Create account | "A 6-digit code is on its way to ana@example.com." The email says they have an account, and the code signs them in | The same words. The code creates the account |

## Small screens

- Below 640 px the card loses its border, shadow, fill and padding: 358 px of the 390 are content. The column starts at the top, so the keyboard covers less of it.
- Links in a line of text are 44 px high there, 24 px above.
- Six boxes of `OtpInput size="lg"` are 324 px wide and fit. Eight do not: use a plain `Input` with `inputMode="numeric"` and `autoComplete="one-time-code"`.
- Do not focus a field when the first view opens, because the keyboard would hide the providers. Do focus the first field of every view after it.

## Mistakes

- "No account with this email" → "The email or password is not right."
- "Invalid credentials" → the same sentence: it says what to check.
- A second field "Repeat password" → one `PasswordInput`, which can show what was typed.
- Six separate inputs that refuse a pasted code → `OtpInput`, which spreads it over the boxes.
- A "Send again" that can be pressed at once, five times → a button that counts down, and one valid code.
- Always landing on the home page → the page they asked for.
- Email on one page and password on the next, with nothing decided in between → both on one page. Split them only if the address decides the way in, such as a company's single sign-on, and keep a `hidden` `username` input beside the password.
- A primary "Create account" next to a primary "Sign in" → one main button for each view, and a link to the other.
