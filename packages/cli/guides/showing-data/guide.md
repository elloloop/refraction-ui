---
id: showing-data
title: Showing data
kind: rule
summary: Whether data is a number, table, list, cards, board, calendar or chart, by the question people ask and how many there are.
synonyms: [data visualization, chart type, which chart, table or list, table or cards, columns, sorting, filtering, pagination, infinite scroll, load more, bar chart, line chart, pie chart, kpi, metrics, number formatting]
components: [table, data-table, list-item, card-grid, kanban-board, event-calendar, timeline, stat-grid, charts, funnel-chart, radial-gauge, progress-display, pagination, virtual-list, search-bar]
related: [data-list, dashboard, board, schedule, search, states, small-screens, hierarchy-and-spacing]
---

## The rule

1. Write down the question the person has when they open the view: "Which orders are late?". The question picks the form, not the shape of the data.
2. If the answer is one number or one sentence, show that. A chart needs at least 5 values, a table at least 2 columns that are compared.
3. The answer is visible without a click, a hover or a sideways scroll.
4. The same data has one main form. Offer a second (table and board, list and map) only when two daily tasks ask different questions of it.

## How to decide

**The form.** First match wins:

| The question | Form | React | Flutter |
| --- | --- | --- | --- |
| How much, how many, now? | 1 to 6 numbers | `StatGrid`, in a dashboard `variant="card" layout="label-first"` | `RefractionStatGrid` |
| How far along, how full? | One bar or gauge | `ProgressBar`, `RadialGauge` | `RefractionProgressDisplay`, `RefractionRadialGauge` |
| When is it, and what else is then? | Calendar | `EventCalendar` | `RefractionEventCalendar` |
| What stage is each one at, and what moves next? 3 to 6 stages | Board | `KanbanBoard` | `RefractionKanbanBoard` |
| What happened to this one thing, in order? | Timeline | `Timeline` | `RefractionTimeline` |
| How does it change, where is the peak? | Chart | See below | See below |
| Which ones differ in amount, date or status? 3 facts or more each | Table | `DataTable`; `Table` for own sorting or controls | `RefractionTable` |
| Which one do I open next? A name and 1 or 2 facts each | List | `ListItemGroup` with `ListItem` | `RefractionListItemGroup` |
| Which one do I recognise by its picture? | Cards | `CardGrid` with `Card` | `RefractionCardGrid` |
| Anything else | Table | | |

Cards without a picture are a list that takes 4 times the room. Use the list.

**By count.**

| Items | Finding | Paging |
| --- | --- | --- |
| 1 to 10 | Nothing | None. No column sorting under 5 rows |
| 11 to 50 | One search field, `SearchBar` | None |
| 51 to 500 | Search and up to 3 filters in view, sortable columns | `Pagination`, 25 rows a page |
| Over 500 | The same, and the server searches, sorts and cuts | `Pagination`; show the total |
| A feed read from the newest, any count | Search | "Show more" adds 25; over 200 mounted rows `VirtualList` |

Do not load more by scrolling when people come back to a row or when anything stands below the list. Keep search, filters, sort and page in the address, so that Back and a copied link restore them. A changed filter or sort goes to page 1. Say the result: "23 of 480 orders".

**Columns.**

1. First the name people know the thing by; it links to the record. Last the row menu. Between them: what decides, then dates, then the rest.
2. At most 7 at 1440 px and 5 at 768 px, checkbox and row menu not counted. On a phone the table becomes a list: `small-screens`. Drop a column that is the same in 9 of 10 rows; put it on the record.
3. The unit goes in the header: "Amount, EUR". An id, a creation date and an author are not columns unless people search by them.
4. Text at the start. Amounts and counts at the end, with the same number of decimals, `numeric: true` in React (it also aligns them) and `numeric: true, align: RefractionTableAlign.end` in Flutter. A status is a `StatusBadge` at the start.
5. One date form in a column: "12 Mar", with the year only when it is not this year. "3 hours ago" only for the last 24 hours, with the full time in a `title`.
6. A missing value is "–" in `text-muted-foreground`, never 0 and never blank.

**Sort.** One column at a time, its direction shown. The order before anyone touches it:

| The list is | Order |
| --- | --- |
| Work to do | Most urgent first: overdue, then the nearest date |
| Things that happened | Newest first |
| Things picked by name | A to Z |
| Amounts compared | Largest first |

React's `DataTable` compares text. Give it whole numbers (cents, not 1.5) and ISO dates from `accessor`, and format in `cell`. It gets negative numbers and `Date` objects wrong: for those, and when the server sorts, leave `accessor` out, keep `sortable`, write `cell`, and hand it sorted `data` from `onSort`. Flutter's `RefractionDataTable` sorts "10" before "9" and shows text only: use it for text, `RefractionTable` for the rest.

**Which chart.** Give every chart a title that says what it measures and for when, and a name for screen readers.

| The question | Chart | React | Flutter |
| --- | --- | --- | --- |
| How did it change over time? 5 points or more, up to 4 lines | Line | `LineChart series labels ariaLabel` | `RefractionSeriesLineChart` |
| Which named thing has most? | Table, largest first, a `ProgressBar` in each row | `Table` | `RefractionTable` |
| How much in each of up to 12 short steps, such as months? | Bars from zero | `Chart` with `Bars` | `RefractionBarChart` |
| What share of the whole? 2 to 5 parts that make 100% | Pie, with names and percentages in a list beside it | `PieChart` | The table above |
| Where do people drop out of a sequence? | Funnel | `FunnelChart` | `RefractionFunnelChart` |
| How are the values spread? 30 values or more | Histogram | `Histogram` | None |
| Do two measures go together? 20 points or more | Scatter | `ScatterPlot` | None |
| Is it inside its limits? | Gauge with `zones` | `RadialGauge` | `RefractionRadialGauge` |
| Two or more series in each category | Table; bars are not grouped or stacked here | `Table` | `RefractionTable` |

- `Bars` and `RefractionBarChart` draw no names or values. Write them as text under the bars, or use the table. `RefractionBarChart` leaves out values below zero.
- Two measures with different units are two charts under each other, never two scales in one.
- More than 4 lines: show the 3 largest and "Other", or let the person choose.
- Colours are `chart-1` to `chart-5` in order, and a series keeps its colour in every chart of the page. Green and red only for good and bad, with the word.
- Below the title say the answer: "Up 12% on February". In a `StatGrid` it is the item's `description`.

## Examples

- Wrong: a pie of 9 countries. Right: a table of countries, largest first, with a bar and the percentage in each row.
- Wrong: a chart with one bar for "Orders today: 42". Right: the number 42, below it "6 more than last Friday".
- Wrong: 200 customers as cards with initials. Right: a table with name, city, last order and total.
- Wrong: 14 columns and a sideways scroll. Right: name, status, due, amount, owner; the rest on the record.
- Right, a table that sorts correctly:

```tsx
const columns = [
  { id: 'customer', header: 'Customer', accessor: (o: Order) => o.customer, sortable: true },
  { id: 'due', header: 'Due', accessor: (o: Order) => o.dueIso, cell: (o: Order) => formatDate(o.dueIso), sortable: true },
  { id: 'amount', header: 'Amount, EUR', numeric: true, accessor: (o: Order) => o.cents, cell: (o: Order) => formatMoney(o.cents), sortable: true },
]
```

## Check

- Ask the question of rule 1 while looking at `refraction screen <url>`. The answer is found in 5 seconds without a click.
- Press each sortable header twice and read the first 3 rows: amounts with 1, 2 and 3 digits and dates across a year end are in order.
- Count columns, lines and slices against the limits: 7, 4 and 5.
- Try 0, 1, 26 and 10,000 rows, a name of 60 characters and a missing value.
- Open the address in a new window: the same search, filters, sort and page are there.
- Turn the picture grey: every series can still be told by its place in the legend or its label.
