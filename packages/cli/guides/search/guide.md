---
id: search
title: Search
kind: layout
summary: Search results across several kinds of object, such as projects, documents, messages and people, with counts, filters, sorting and highlighted matches.
synonyms: [search results, search page, global search, results page, find, full-text search, faceted search, advanced search, site search, recent searches, no results]
components: [input-group, input, icon-button, keycap, segmented-control, native-select, highlight-text, sheet, radio, checkbox, badge, avatar, list-item, empty-state, skeleton, button, command-dialog]
related: [data-list, navigation, list-detail, states, small-screens, words]
---

## Use it when

- One search covers 2 or more kinds of object: projects, documents, messages, people.
- People remember words from inside a thing, not its name. The match can be in a comment or on page 9.
- People go through several results before they find the right one, or send somebody the search itself.

## Use something else when

- There is one kind of object. Put a search field above its table: `data-list`.
- People go through one collection and read every object in it: `list-detail`.
- The question is where search belongs in the frame of the product: `navigation`.
- People know the name and want to be there at once. That is a command palette, `command-dialog`. A product with this screen usually has both:

| | Command palette | This screen |
| --- | --- | --- |
| Opens | Over any screen, with ⌘K or Ctrl+K or the search button in the top bar | As a page with its own address |
| Looks in | Names of objects and areas, and commands | Names and everything written inside |
| Shows | At most 8 rows, no filters | Every match, with kinds, filters and sorting |
| Ends in | One press of Enter: the object is open or the command has run | Results that people compare |

The last row of the palette is always "Search everything for “harbour”". It opens this screen with the words already in the field. Both show the same recent searches.

## Arrangement

The page is at most 1152 px wide, the results at most 768 px. From the top:

1. **Search field.** In a header 64 px high that stays while the page scrolls. The field is 44 px high with text of 16 px, and it always holds the words that were searched. The placeholder names the kinds: "Search projects, documents, messages, people". A button at its end empties it.
2. **Title and count.** The `h1` repeats the words: "Results for “harbour”". Under it "13 results", or "2 of 13 results" when a kind or a filter holds some back. The count is a `role="status"`, so that it is also read aloud.
3. **Kinds.** One row: "All 13, Projects 2, Documents 5, Messages 4, People 2". Always in this order. The counts follow the words and the filters. A kind with 0 stays in its place and is disabled. With more than 6 kinds, show the 5 that people use most and put the others in the filters.
4. **Sort.** At the end of the row of kinds: "Best match", "Newest first", "Name, A to Z". Every search starts with "Best match".
5. **Results.** One ranked list with all kinds mixed. Show 20, then "Show 20 more".
6. **Filters.** A column of 224 px at the start side, at most 4 groups that apply to every kind: when it changed, who it is from, whether it is archived. Filters of one kind only, such as the status of a project, appear once that kind is chosen.

**One result** says what it is and why it is here:

- A mark of 40 px: an icon for the kind, or the initials of a person.
- The name, 16 px. It is a link, and the whole row answers to a press.
- Two lines of the text around the match, 14 px. The server cuts it so that the match is in the first 80 characters. If the match is in a part people would not expect, name it: "Comment: The harbour master wants the crane moved".
- The facts in one line of 12 px: "Document · Harbour Street library · Ada Ferreira · Yesterday".

Mark every matched word in the name and in the text with `highlight-text`: a light fill behind the word, the word itself in the colour of normal text. Each word of the query counts by itself, in any order: "plan cost" finds "Stage 2 cost plan".

**Ranking.** A match in the name counts 3 times one in the text. With the same score, the newest comes first.

**Address.** Keep the words, the kind, the filters and the sort in it. Back from a result shows the same list at the same place, and a copied link shows somebody else the same search.

## Actions

- **Main action:** open a result. There is no filled button on the page.
- **Search as people type**, 200 ms after the last key. Enter does not start a new search. It puts the search in the recent ones and moves the focus from the field to the results.
- **Keyboard:** "/" goes to the field. Down and Up go from the field through the results and back. Enter opens one.
- **Filters and sort** work at once, without "Apply". "Clear filters" is there only while a filter is on, and leaves the words alone.
- **A search is recent** once somebody pressed Enter or opened a result, not after each letter. Keep the last 5. Each has a button that removes it, and one button clears them all.
- Leave rename, share and delete to the page of the object.

## States

- **Before typing:** the field has the focus. Show the recent searches, each one press away, then the 3 things opened last. Leave out kinds, filters and sort. Somebody new reads "Searches you run show up here."
- **Loading, first time:** the field, the title and the kinds stay, without counts. The status says "Searching…". Show 6 grey rows of the final height, and only after 300 ms.
- **Loading, later:** keep the old results until the new ones are there. Drop an answer that arrives after a newer one.
- **No results:** repeat the words, then offer the way that does find something. Take the first that applies:
  1. A filter or a kind holds them back: "“harbour” has 13 results without them." and "Clear filters", or "Show all kinds".
  2. Only the archive has them: "Include archived".
  3. A word is spelled wrong, or one word fewer finds something: at most 3 buttons with their counts, "harbour 13 results".
  4. Nothing comes close: "Check the spelling, or use fewer words." and "Clear search".
- **Error:** in the place of the list, "Results could not be loaded" and "Try again". The words and the filters stay as they are.
- **No permission:** leave out what somebody may not open and do not count it. "3 results hidden" already tells them that it exists. Say it in general, only when nothing is found: "Things you cannot open are not listed here."

## Small screens

- **Under 1024 px** the column of filters becomes one "Filters" button with the number that are on. It shares a line with the sort.
- **Under 768 px** it opens a sheet from the bottom, from 768 px one from the side. The rows in it are 44 px high. The button at its end says what is behind it, "Show 8 results", and only closes the sheet.
- The kinds, the "Filters" button and the sort are 44 px high. The kinds stay in one row that scrolls sideways, and the last one in view is cut off so that people see there are more.
- The name of the product leaves the header under 1024 px, the picture of the person under 640 px. The field then takes the whole width.
- Enter on the phone's keyboard says "Search" (`enterKeyHint="search"`) and puts the keyboard away.
- The text in the field stays 16 px. Below that, a phone zooms in.

## Mistakes

- The field is empty after a search → it holds the words, ready to be changed.
- Three results under each kind, each group with "See all" → one ranked list. The best result is first, whatever kind it is.
- The first 200 characters of a document as its text → the sentence with the match.
- "No results found" while a filter is on → "“harbour” has 13 results without them." with "Clear filters".
- Kinds disappear at 0, and the row jumps with every letter → they keep their place and are disabled.
- Counts that do not follow the filters: "Documents 5", then a list of 2 → the number on a kind is what a press on it shows.
- "h", "ha" and "har" among the recent searches → only searches that ended in Enter or in an opened result.
- Rows made of buttons → links, so that a result opens in a new tab while the list stays.
- Filters in the command palette → the palette finds one thing by name; "Search everything for …" leads here.
- Clearing the filters also empties the field → two buttons, each for one thing.
