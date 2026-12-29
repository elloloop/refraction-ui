---
id: states
title: Loading, empty and error states
kind: rule
summary: What a screen shows while loading, when it is empty, when nothing matches, when something failed, when offline and when access is missing.
synonyms: [loading state, skeleton, spinner, empty state, zero state, blank slate, no results, error state, error page, retry, offline, no permission, access denied, "403", "404", partial data]
components: [skeleton, empty-state, callout, button, progress-display, status-badge, data-table, table, card, snackbar, toast]
related: [actions, words, first-run, data-list, dashboard, search, showing-data]
---

## The rule

1. Every region that shows data has these states designed before it ships: loading, empty, no results, error, ready. Add offline, no permission and partial where they can happen.
2. The page title and the navigation stay in every state, and the filters in all but the first-use empty one. Only the region that holds the data changes.
3. A state takes the size of the content it stands in for, so nothing below it moves when the content arrives.
4. Data that is already on the screen stays there while it is refreshed, and when the refresh fails.
5. Every state that is not "ready" says what is going on and offers one thing to do, except loading.

## How to decide

Which state, first match wins. Decide it for each region (a table, a card) on its own:

| Test | State |
| --- | --- |
| The server says this person may not see it | No permission |
| The request failed and there is no earlier data | Error |
| The request failed and there is earlier data | Ready, with a message above the data |
| There is no answer yet and no earlier data | Loading |
| There is no answer yet and there is earlier data | Ready, refreshing |
| The answer lacks a part, or is cut at a limit | Partial |
| The answer has 0 items and a search or filter is on | No results |
| The answer has 0 items | Empty |
| Anything else | Ready |

Test for the error before the empty list: a failed request that reads "No invoices yet" is a lie.

How long it takes decides what loading shows:

| Time | Show |
| --- | --- |
| Under 300 ms | Nothing. Hold the space, and start a 300 ms timer |
| 300 ms to 10 s, a region with a known shape | `Skeleton` in that shape. Once shown, keep it at least 500 ms |
| 300 ms to 10 s, started by a button | `loading` on that `Button`, Flutter `isLoading`. No skeleton |
| 300 ms to 10 s, after a sort, filter or page change | The old rows at half opacity until the new ones come |
| 300 ms to 10 s, a refresh nobody asked for | The old data as it is, and `StatusBadge pulsing label="Updating"` beside the title |
| Over 10 s, the amount is known | `ProgressBar value max`, Flutter `RefractionProgressDisplay(value: 12, max: 40)` (`max` is 100 unless given), with "12 of 40 files" |
| Over 10 s, the amount is not known | The same `StatusBadge` with a sentence saying what happens and that the person may leave |

The library has no spinner to put in the middle of a page. Use a skeleton.

Skeletons, by region:

| Region | Placeholder |
| --- | --- |
| Table | The real header row, then 8 `TableRow`s with one `Skeleton shape="text"` per cell, 40% to 80% of its column. `DataTable` has no loading prop, so render `Table` with the same column widths |
| List | 6 rows of the real row height: a circle for the avatar and 2 lines |
| Card or number | The real card and its title; a skeleton the height of the number or chart |
| Text | `SkeletonText lines={3}` |
| Form or record | The real labels, with a skeleton the height of each field (2.5rem) |

A skeleton is hidden from screen readers. Give the region `aria-busy="true"` and a visually hidden `role="status"` that says "Loading invoices". In Flutter, wrap it in `Semantics(liveRegion: true, label: 'Loading invoices')`.

What each state says and offers. A state that fills the region uses `EmptyState` / `RefractionEmptyState`. Its `tone` colours only the icon, so pass `icon` with it:

| State | Title | Description | Actions |
| --- | --- | --- | --- |
| Empty, first use | "No invoices yet" | What will appear here and what it is good for, 1 sentence | The main action, `default`, and only here, not in the page header too; if it helps, "Import" as `outline` |
| Empty because the work is done | "You're all caught up" | When something new will show up. `tone="success"` | None |
| No results | "No invoices match 'acme'" | "Check the spelling or remove a filter." | "Clear filters", `outline`. Never "New invoice" as the main one |
| Error | "Invoices could not be loaded" | What to do: "Check your connection and try again." `tone="danger"` | "Try again", `outline` |
| Not found | "This invoice does not exist" | "It may have been deleted, or the link is wrong." | "Go to invoices" |
| No permission | "You don't have access to Billing" | Who can give it: "Ask an owner of this workspace." Give names if you may | "Request access" if that exists, else "Go back" |

The states that keep the content on screen use one line above it:

| State | Component | Text and action |
| --- | --- | --- |
| Refresh failed | React `Callout variant="warning"`; Flutter `RefractionAlert(variant: warning, action: …)` | "Could not refresh. Showing data from 10:42." "Try again" |
| Offline | The same | "You're offline. Changes are saved on this device and sent when you're back." Say this only if it is true; otherwise "You can read but not save." |
| One card of many failed | The error state inside that card only | "Revenue could not be loaded." "Try again" for that card |
| Partial, the list was cut | A line of text under the list | "Showing the first 500 of 3,200. Narrow the filter to see the rest." |

React's `Callout` has no slot for an action: put a `Button size="sm" variant="outline"` inside it. Flutter's `RefractionCallout` takes no action; `RefractionAlert` does.

Where it goes in a table: React `DataTable` takes the state as `emptyMessage={<EmptyState … />}`. In Flutter `emptyMessage` is a `String`, so show `RefractionEmptyState` in place of the table, under the same filters.

"Try again" repeats the failed request only. It never reloads the page or clears the filters or what was typed. After 3 failures in a row, add a link to the status page or to support, if there is one.

An error or empty state that replaces loading is read out only if you say so: pass `role="status"` for empty and no results, `role="alert"` for errors. In Flutter, wrap it in `Semantics(liveRegion: true)`.

## Examples

```tsx
{status === 'error' ? (
  <EmptyState role="alert" tone="danger" title="Invoices could not be loaded"
    description="Check your connection and try again."
    actions={<Button variant="outline" onClick={retry}>Try again</Button>} />
) : invoices.length === 0 && hasFilters ? (
  <EmptyState role="status" title="No invoices match these filters"
    actions={<Button variant="outline" onClick={clearFilters}>Clear filters</Button>} />
) : ( … )}
```

- Wrong: "No data available". Right: "No invoices yet", with "New invoice".
- Wrong: the whole page turns into a spinner when the sort changes. Right: the rows stay at half opacity until the new ones come.
- Wrong: "Error 500: request failed". Right: "Invoices could not be loaded", with "Try again". Put a code people can quote to support in small text below.
- Wrong: one failed card blanks a dashboard of 6. Right: 5 cards work, and one says so.
- Wrong: 3 grey bars stand in for a table of 10 rows, and the page jumps. Right: 8 rows of the real height.

## Check

- Open the screen with a slow connection, with no data, with a filter that matches nothing, with the server failing, and as someone without access. Each shows its own words.
- Record the top of the element under the region before and after loading: it moves 0 px for the skeleton's rows.
- No state shows a library default text: "No data available", "No results.", "No options found."
- With a screen reader, loading, its end and an error are each said once.
- Every "Try again" was pressed after the server came back, and the content appeared.
