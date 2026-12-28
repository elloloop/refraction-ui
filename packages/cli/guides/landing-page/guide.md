---
id: landing-page
title: Landing page
kind: layout
summary: The public page of a product, which says what it is and for whom, shows it working, gives the price and gets a visitor to start.
synonyms: [marketing page, home page, homepage, product page, sales page, launch page, website, public site, hero section, call to action, features section, pricing section, faq, waitlist, sign-up page]
components: [navbar, section-head, field, input, button, badge, progress-display, timeline, table, numbered-steps, segmented-control, pricing-card, accordion, footer]
related: [plans-and-billing, sign-in, first-run, article, actions, words, hierarchy-and-spacing, small-screens]
---

## Use it when

- The reader has never used the product and is not signed in.
- They arrive from a search, a link or a recommendation, and decide in under a minute whether to stay.
- There is one thing you want them to do: start, book, join a list, or download.

## Use something else when

- The reader has an account and compares plans or pays: `plans-and-billing`.
- They have an account and want to get in: `sign-in`.
- They have just signed up and the product is still empty: `first-run`.
- They want to learn how something works: `article`.
- The page is the first screen inside the product: `dashboard`.

## Arrangement

One column of sections, at most 1104 px wide, with one left edge from the bar to the footer. Everything is left-aligned. In order of importance, which is also the order on the page:

1. **Bar**, 56 px. Name, at most 4 links to sections of this page, "Sign in", the main action.
2. **What it is and for whom**, as the only `h1`: 60 px on 1024 px and up, 40 px on a phone, at most 8 words. Under or beside it, one sentence of 18 px on what it does, then the form of the main action.
3. **The product itself**, directly under the form. Its top edge is in the first screen, both at 1440 × 900 and at 390 × 844. Let the visitor use a small part of it with sample data. When that can't be done, show one real screen at a size at which its text can be read.
4. **Reasons**, three or fewer. Each is a row: the claim and two sentences at the left (4 of 11 parts), its proof at the right (7 of 11).
5. **How it works**, in three steps: what they do first, what they do every day, what they get.
6. **Price**, with the numbers. One card per plan, at most three: what it costs, for how long, the limits in the same order.
7. **Questions**, 4 to 6, the first one open. Take them from what people ask before they buy: control, devices, moving data out, stopping.
8. **The main action again**, with the same form and a heading that names the next thing they would do with the product.
9. **Footer**: the same links, a contact address, privacy and terms.

Between sections there are 96 px above and below, 64 px under 1024 px. A hairline or a quiet background separates two sections, never both a line and a card. The demo is the only thing on the page with a shadow. Running text, such as an answer under Questions, is at most 80 characters a line.

Proof is something the reader can check on this page:

| Claim | Proof |
| --- | --- |
| Members stop asking when | The four stages of one piece, each with its day and time |
| Kilns go in full | The same week twice, 4 firings against 2, and the sum it saves |
| Fees add themselves up | One bill, line by line, that adds up |

Work the sums out in code from the same data as the demo, so that two numbers on the page can't disagree. Customer names, logos, ratings and quotes are proof only when they are real and you may use them. Without them, leave the section out. Nobody misses it.

Colour stands for one thing. In the sample it says whose piece it is, in the kiln and on the rack. Headings have the text colour.

## Actions

- **One main action**, in the same words everywhere: the bar, the top, the free plan, the end. "Start free" is what happens. "Get started" and "Learn more" are not.
- Ask for the least that starts it. Here that is one email address. Name, company and password come later, in `first-run`.
- **One filled button per screen.** While the form is on the first screen, the same action in the bar is `outline`. "Sign in" is `ghost`.
- Under the field, one line answers the next worry: "Free for one kiln. No card needed."
- The button in the bar and those on the plans lead to the form, put the cursor in its field, and keep the chosen plan: the line under the field changes to "Studio plan: 30 days free, then £18 a month."
- Large customers get a line of text with an address, not a third card called "Contact us".
- A button in the demo changes the demo and nothing else. It never opens the sign-up.

## States

The page is sent whole, so **loading**, **empty**, **no results** and **no permission** don't apply. Don't add skeletons or a splash screen. The form has these states:

- **Not an address**: say so under the field on submit, not while typing: "Enter an email address, such as you@studio.example." The cursor goes back to the field, and the message goes away with the next letter.
- **Sending**: the button is `loading`, and the email stays where it can be read. A second press does nothing.
- **Error**: what did not happen, why, and what is still there: "Your studio was not created, because our server did not answer. Your email is still here. Try again." The button says "Try again". Only the form that was used shows it.
- **Sent**: a confirmation takes the place of both forms: "Check your email", the address it went to, how long the link works, and "Use another email". Move the focus to it, or make it a live region, so a screen reader says it. No new page.

## Small screens

- Under 1024 px every pair of columns becomes one: the words first, then their proof.
- Under 768 px the links in the bar go away, because the page is in that order anyway and the footer has them too. The name, "Sign in" and the main action stay in one row at 390 px.
- 16 px of room at each side, 24 px from 640 px.
- Field and button are one above the other under 640 px, both the full width, 44 px high.
- In the demo the picture comes first and the controls under it. Everything pressed is at least 44 px high.
- Plans are one above the other, the smallest first. Don't make them swipe.

## Mistakes

- "Reimagine the way you create" → what it is and for whom: "The firing plan for shared pottery studios".
- A headline with a gradient, a badge above it and two buttons under it → one headline in the text colour, one form.
- Six cards, each with an icon, two words and a sentence → three reasons, each with something the reader can check.
- "Trusted by 10,000 teams" with grey logos that are not customers → leave it out.
- A tilted picture of the product, too small to read → the product at its real size, or a part of it that works.
- "Save hours every week" → a sum: "2 firings fewer, at 62 kWh each and 27p per kWh: £33.48 saved that week."
- "Pricing: contact us" for a product people buy themselves → the price.
- "Start free", "Get started" and "Try it now" for the same thing → one name for one action.
- Sections that fade in while the reader scrolls → they are there. Only what the visitor changes moves, and with reduced motion not even that.
- A chat window, a cookie banner and a newsletter box over the first screen → ask for nothing before they have read what it is.
