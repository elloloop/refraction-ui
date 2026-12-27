---
id: dashboard
title: Dashboard
kind: layout
summary: An overview page with key numbers against an earlier period, one chart, what needs attention and the latest records, for people who oversee work and come back to check on it.
synonyms: [overview, home page, analytics, metrics, KPI, statistics, stats page, report page, admin home, insights, summary page, control panel]
components: [app-shell, nav-item, bottom-nav, page-header, segmented-control, stat-grid, line-chart, card, table, status-badge, skeleton, empty-state, button]
related: [data-list, list-detail, conversation, board, schedule, record, first-run, product-structure, showing-data, states, small-screens]
---

## Use it when

- The reader oversees work that others do, or that runs by itself: a shop owner, a team lead, someone on call.
- They come back every day or every week with the same two questions: is it going well, and what needs me now?
- There are at least 2 full periods of data to compare. One number without another to hold it against answers nothing.

## Use something else when

A dashboard is the wrong first screen for most products. People open a product to do something, so open on the work itself, and make the dashboard one entry in the navigation, or leave it out.

- They answer messages: `conversation`. They work through items one after another: `list-detail`. They look for one record: `data-list`.
- Work moves through stages: `board`. The hour decides what is next: `schedule`.
- They have made nothing yet: `first-run`.
- The figures are about one customer, project or order: put them on its `record`.

Test: cover the numbers. If the reader would do the same thing next, the numbers are not the first screen. If only the attention list would be used, build that list and open on it.

## Arrangement

At most 1152 px wide, 24 px between the blocks. Five blocks are the limit; a sixth goes to a page of its own.

1. **Header.** "Overview" as the only `h1`. Under it, one line with the dates, the dates they are compared with, and when the figures were updated: "28 May to 24 June, compared with 30 April to 27 May. Whole days only, updated today at 06:00."
2. **Period control**, at the end of the header, above everything it changes. 3 or 4 choices: 7 days, 4 weeks, 12 weeks.
3. **Key numbers.** 3 or 4 cards in one row. Each has the label, the figure at 24 px, and the change in words: "Up 12% from £21,898". Put the number the reader answers for first.
4. **Needs attention**, a third of the width, at the end side. 3 to 5 rows, the costliest to leave first. Each says what is wrong and what follows from it: "3 orders are past their dispatch date. The oldest was promised for 22 June."
5. **One chart**, two thirds of the width, 280 px high: the first key number over the period, with the period before as a grey line. The sentence above it says what it shows: "Ahead of the period before on 21 of 28 days. Best: 20 June, £1,380." The heading line links to the full report.
6. **Latest records.** The 5 newest, full width, 4 columns at most, with "See all 474 orders" in the heading line.

Rules for the figures:

- Compare whole periods of the same length that start on the same weekday. Leave today out until it is over: half a day against a whole one always looks like a fall.
- Start with the period in which the reader can still act, mostly 4 weeks. Keep the choice in the address, so that a link and a reload show the same page.
- The period changes the key numbers, the chart, the count in "See all" and the period in every link. The attention list is the one exception: it shows what is open now, and says so under its heading.
- Colour follows the meaning, not the direction. More returns is bad news, so "Up" is red there. The word is always there too: colour alone is not read by everybody.
- When the earlier value is a count under 30, write the difference, "Up 4 from 5", not "Up 80%". With no change, write "Same as before".

## Actions

- **Main action:** open the first row of "Needs attention". The page has no filled button, because nothing is made here.
- Every attention row is one link to the place where the matter is settled: the filtered list, or the one record. When it is settled, the row goes away by itself.
- Every key number links to the page that explains it, with the same period. A number without such a page does not belong here.
- Every latest record links to its own page.
- Export, print and scheduled mail belong to the report behind the number. Do not let people rearrange the blocks: choose the right five for them.

## States

- **Loading:** navigation, header, period control and all labels are real. Grey shapes of the final height stand in for figures, chart and rows, so that nothing moves when they arrive.
- **Changing the period:** keep the old figures at half opacity until all the new ones are there, then change them together. Never show two periods at once.
- **Empty:** nothing has ever been sold. Leave out the period control and every block. Say what will show here and give the one step that leads to it: "Add a product".
- **No results:** the shop has sold before, but not in this period. Show £0 and the real change, and in place of the chart "No sales from 18 to 24 June. The last order was on 9 June."
- **Nothing needs attention:** keep the block, with one line: "Nothing needs you now." A missing block looks like a fault.
- **Error:** each block fails alone. Its cards show "–" and "Could not be loaded", never 0. The chart's place says what failed and offers "Try again". The rest stays usable.
- **No permission:** leave out the blocks and numbers the reader may not see and close the gap. If fewer than 2 blocks are left, open on another page.

## Small screens

- Under 1280 px, the attention list and the chart stand under each other at full width, the attention list first.
- Under 768 px, a bar at the bottom with at most 5 entries takes the place of the sidebar.
- Under 640 px, the period control goes under the title, and the key numbers stand 2 by 2. Do not put them in a row that scrolls sideways: the fourth one is never seen.
- The chart keeps its height and both lines, and shows fewer dates on its axis. A press shows the values of a day.
- The latest records lose the column with the time. Name, status and amount stay.

## Mistakes

- Opening a support tool on "Tickets this month" → open it on the tickets that wait for an answer.
- "474 orders" alone → "474 orders. Up 9% from 436".
- 12 numbers in equal cards → the 4 somebody acts on; the others on the report page.
- 4 small charts → one chart for the number that matters most; the others behind their key numbers.
- A pie chart, a gauge or two y axes → a line over time, with the period before in grey.
- A period control on each card → one, in the header.
- "Low stock: 4" → "The olive serving bowl is out of stock", with a link to it.
- "Welcome back!" with a picture at the top → the key numbers at the top.
- £0 when the figures did not load → "–" and "Could not be loaded".
- "Last 30 days" against the 30 days before → 4 weeks against 4 weeks, so that both have 4 weekends.
