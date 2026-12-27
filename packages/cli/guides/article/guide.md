---
id: article
title: Article
kind: layout
summary: A page for long reading, such as documentation, a help article, a guide, a policy or a blog post, with section navigation, a table of contents and search.
synonyms: [documentation, docs page, help article, help center, knowledge base, blog post, guide, manual, wiki page, reading page, policy]
components: [breadcrumbs, button, callout, code-block, command-dialog, empty-state, field, link-card, markdown-renderer, sheet, sidebar, skeleton, skip-to-content, table-of-contents, textarea]
related: [navigation, search, small-screens, hierarchy-and-spacing, states, words]
---

## Use it when

- People come to read for more than a minute: documentation, help, a policy, release notes, a blog post.
- The text has three or more headings, and readers jump to one of them.
- There are several such pages and readers move between them.
- For a single page with no siblings, such as a privacy policy, leave out the section navigation and previous and next. Keep the rest.

## Use something else when

- The page is facts about one thing, such as a customer or an order: `record`.
- The page persuades somebody to sign up: `landing-page`.
- Readers write in the same place they read: `workspace`.
- The reader has to do the steps on the page itself, with fields to fill in: `step-by-step`.
- Readers mostly look through a list and open an item briefly: `list-detail`.

## Arrangement

The page scrolls as a whole. Don't put the article in a scrolling box: links to headings, printing and find in page then stop working well.

1. **The article**, in the middle, at most 36rem (576 px) wide with 16 px text. That is 60 to 75 characters per line. Don't use `65ch`: `ch` is the width of a zero, and 65 of them hold about 85 letters.
2. **Top of the article**: breadcrumbs, the one `h1`, two or three lines on what the reader will be able to do, then the date of the last change and the reading time.
3. **Section navigation**, left, 256 px. Every article of this part of the docs, in groups of 3 to 7 with a title each. The current one is marked. It stays in place while the article scrolls, and scrolls by itself when it is taller than the window.
4. **On this page**, right, 224 px, from 1280 px up. The `h2` and `h3` headings of the article, no deeper. It marks the last heading that has passed the top fifth of the window, in both scroll directions, and the last entry at the end of the page.
5. **Header**, 56 px, always on screen: name of the docs at the left, search at the right with its shortcut. Give every heading a `scroll-margin-top` of 80 px, so a link to it doesn't end under the header.
6. **End of the article**: "Was this page helpful?", then previous and next with the real titles of those articles.

Rhythm inside the article, with 16 px text on a line height of 1.625:

| Part | Size | Room above | Room below |
| --- | --- | --- | --- |
| `h1` | 36 px (30 px on a phone) | 12 px under the breadcrumbs | 16 px |
| `h2` | 24 px | 48 px | 24 px |
| `h3` | 20 px | 32 px | 12 px |
| Paragraph, list | 16 px | 20 px | 20 px |
| Code, callout, figure, table | 14 px | 24 to 32 px | 24 to 32 px |

- A heading has at least twice as much room above as below, so it belongs to what follows.
- Two or three paragraphs, then something else: a list, code, a figure. Don't write four paragraphs in a row.
- **Code** has a header with its file name or "Terminal" and a Copy button. Keep lines under 64 characters; longer ones scroll inside the block.
- **Callouts**: at most one per section and three per article. `warning` for what breaks or loses something, `info` for what saves time. Put the consequence in its title.
- **Figures** have a caption that says what to see in them, and a text alternative that says the same as the picture.
- In React, put `proseVariants()` on the article. It sets this rhythm. Put `not-prose` on components inside it.

## Actions

- The main action is reading on. No button in the header or beside the title has the primary colour.
- "Was this page helpful?" has two equal outline buttons, Yes and No. Yes says thanks at once. No asks one question, "What was missing or wrong?", in the same place, and the answer is optional.
- Copy is on each code block. Its label changes to "Copied" for 2 seconds.
- "Edit this page" or "Report a mistake" is a text link after the article, not a button in the header.
- `Mod+K` opens the search from anywhere on the page. Search the headings of this article as well as the titles of the others.

## States

- **Loading**: the header, the navigation and the title stay, because the navigation already knows them. Skeleton lines stand where the text will be. Leave out "On this page" until there are headings.
- **No article at this address**: "We can't find that page" as the `h1`, one sentence with the likely reason, a search button, and links to the 3 most read articles. Keep the navigation. Send status 404.
- **No results in search**: repeat the words that were typed and suggest fewer or other words.
- **Error**: the title and the navigation stay. In place of the text: what failed, and "Try again".
- **No permission**: say which plan or role can read it, with one button to sign in or to ask. Don't show an empty page or pretend that the page doesn't exist, unless its title is secret.

## Small screens

- Under 1280 px "On this page" folds into a button of that name in the header. It opens a sheet from the bottom, and choosing an entry closes the sheet.
- Under 1024 px the section navigation folds into a menu button at the left of the header. It opens a sheet from the left with the same groups.
- The header stays at one row of 56 px. Don't add a second row that sticks: on a phone it takes 1 of 14 lines away from the text.
- Text stays 16 px, with 16 px of room at each side. That gives about 45 characters per line on a phone, which is fine.
- Code and wide tables scroll sideways inside their own box. The page never does.
- Entries in both sheets are at least 44 px high. Previous and next are one above the other.

## Mistakes

- Text as wide as the window, 120 characters per line → 36rem at most; the room left over stays empty.
- `h2`, then `h4` because it looks better → keep the levels in order, and change the size.
- Headings such as "Overview" and "Details" → say what the reader gets: "Verify the signature".
- Contents with every `h4`, 30 entries → `h2` and `h3` only. With more than 12 entries, split the article.
- Contents that still mark a section after the reader scrolled back above it → mark by position, not by which heading came into view last.
- Links called "Previous" and "Next" only → add the titles of the articles.
- "Was this page helpful?" as a dialog that opens while somebody reads → a line at the end of the article.
- A code sample as a picture → text that can be copied and found.
- "Page not found" with only a link to the home page → search and the nearest articles.
