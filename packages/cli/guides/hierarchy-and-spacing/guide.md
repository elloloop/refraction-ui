---
id: hierarchy-and-spacing
title: Hierarchy and spacing
kind: rule
summary: Which text size, gap, width, density, border, card and colour to use, in this library's own classes and tokens.
synonyms: [visual hierarchy, typography, type scale, font sizes, whitespace, padding, margins, gaps, layout grid, density, compact, alignment, cards or sections, borders, dividers, emphasis, colour use, color, content width, max width]
components: [page-header, card, card-grid, stat-grid, separator, badge, button, app-shell]
related: [actions, showing-data, small-screens, words, dashboard, record, landing-page]
---

## The rule

1. Each view has one page title, one main action, and at most one other thing that stands out: a number, a chart or a message that needs an answer.
2. Show rank with size first, then weight, then `text-muted-foreground`. Colour is for meaning, not for rank.
3. The gap between two groups is at least 1.5 times the gap inside a group.
4. Start with space. Add a line if space is not enough, and a card only when the table below says so.
5. Use only the steps below. No `text-[15px]`, no `gap-[18px]`, no `#e5e7eb`.

## How to decide

**Text.** At most 4 sizes on a screen and 2 weights, 400 and 600; 500 is for labels, buttons and list titles.

| What it is | Web | px | Flutter `theme.resolvedTypography` |
| --- | --- | --- | --- |
| Page title, once | `PageHeader title` | 20, 600 | `title`, by `RefractionPageHeader` |
| Section heading in a page | `<h2 className="text-base font-semibold">` | 16, 600 | `body` with weight 600 and size 16 |
| Heading of a group in a section | `<h3 className="text-sm font-semibold">` | 14, 600 | `label` with weight 600 |
| Text, fields, table cells | `text-sm` | 14 | `body` |
| Reading text: article, help, long message | `text-base leading-relaxed` | 16 | `body` with size 16 |
| Description under a title | `text-sm text-muted-foreground` | 14 | `body` in `mutedForeground` |
| Time, count, hint, table header | `text-xs text-muted-foreground` | 12 | `caption` |
| Number in a dashboard card | `StatGrid variant="card"` | 24 | `headline` (28) |
| Landing page headline, `SectionHead` title | `text-5xl` or `text-4xl`, `SectionHead` | 48 to 30 | `display` (32) |

`CardTitle` is 20 px, as large as the page title. For cards inside a page set `--rfr-card-title-font-size: var(--font-size-base)` once in the app's stylesheet, after the theme. Nothing is smaller than 12 px.

**Space.** The step follows from how close two things belong:

| Between | Web | px | Flutter |
| --- | --- | --- | --- |
| Title and its description, label and value | `gap-1` | 4 | `spacingXs` |
| Icon and text, two buttons | `gap-2` | 8 | `spacingSm` |
| Search, filters and the table; two cards; heading and its content | `gap-4` | 16 | `spacingLg` |
| Page header and content; two fields; two blocks of one section | `gap-6` | 24 | `spacingXl` |
| Two sections of an app page, two groups of fields | `gap-10` | 40 | `spacingXl + spacingLg` |
| Two sections of a landing page | `PageShell.Section` | 48 above and below | 48 |

Put the gap on the parent (`flex flex-col gap-6`, Flutter `Column(spacing: …)`), not margins on the children.

**Page padding.** `AppShell.Content` and `PageShell.Section` already have it: 16 px at the sides, 24 px from 640 px, 32 px from 1024 px. Add none of your own. In Flutter pad the content by `theme.gutter` (16) under 640 px and `theme.spacingXl` (24) above.

**Width.** Put it on one `div` inside `AppShell.Content`: `mx-auto w-full` and one of these. In Flutter: `Align` with `ConstrainedBox`.

| Content | Class | px |
| --- | --- | --- |
| Board, calendar, editor, map | none | all there is |
| Table, dashboard, card grid | `max-w-7xl` | 1280 |
| Record with a side column | `max-w-6xl` | 1152 |
| Settings page | `max-w-3xl` | 768 |
| Fields of a form | `max-w-xl` | 576 |
| Text to read | `max-w-prose` | 65 characters |

**Card or plain section.** First match wins:

| Test | Use |
| --- | --- |
| It would be inside a card | No card. `Separator` or `gap-6` |
| It is the only block, or everything on the page would be a card | Plain section |
| It is a table, a list, a form or text | Plain section: heading, `gap-4`, content |
| One of 2 or more equal things people compare or open | `Card`; `asChild` around a link if all of it opens |
| A measure or chart that is read on its own | `Card` with `CardTitle` |
| A note, summary or code beside the main content | `Card variant="subtle"`, Flutter a `RefractionCardStyle(background: colors.surfaceSubtle)` |
| Anything else | Plain section |

**Line or space.** First match wins, and one boundary gets one of them, never a line, a shadow and a fill together:

| Boundary | Use |
| --- | --- |
| A part that scrolls alone or stays put: sidebar, bar, side panel | 1 px `border-border` |
| Rows people read across | 1 px `border-border-subtle`, which `Table` and `DataTable` draw themselves |
| Two settings in one section | `Separator` |
| Two groups or sections | Space and a heading |
| Something that floats: menu, dialog, sheet | The component's own shadow. No shadow on anything else |

**Density.** One density for a screen. Compact when both are true: it is used with a mouse for over an hour a day, and more than 20 rows are on it. Compact is `Table density="compact"`, `ListItem density="compact"`, `Card padding="compact"`, `Button size="sm"`. If the whole product is like that, set `--input-height: 2rem` and `--card-padding: 1rem` in the theme instead.

**Alignment.** Title, toolbar, headings, fields and text share one start edge. Text aligns at the start, numbers in columns at the end. Centre only an empty state, a sign-in form, the first screen of a set-up and a landing page headline.

**Colour.** Most of a screen is `background`, `foreground`, `muted-foreground` and `border`.

| Colour | Only for |
| --- | --- |
| `bg-primary` | The one main action, and a checked control. `text-primary-text` for links |
| `bg-primary-soft` | The thing that is selected or current |
| `text-success-text`, `text-warning-text`, `text-destructive-text`, `text-info-text` | A status, with a word beside it. The plain names (`bg-success`) are fills and too pale for text |
| `bg-category-1-wash text-category-1-foreground` to `8` | Telling tags or people apart. No meaning |
| `chart-1` to `chart-5` | Series in a chart, in this order |

## Examples

- Wrong: title, table and filters each in a card, in a grey page. Right: `PageHeader`, then the filters and the table on `bg-background`, 24 px apart.
- Wrong: 6 dashboard numbers in 6 colours. Right: all in `foreground`; the late one has `tone: 'negative'` and the words "8 over the limit".
- Wrong: every section 24 px apart and every field 24 px apart, so nothing groups. Right: 24 px in a section, 40 px between sections.
- Right, the frame of most app pages:

```tsx
<AppShell.Content>
  <div className="mx-auto flex w-full max-w-7xl flex-col gap-6">
    <PageHeader title="Orders" description="Everything sold in the last 90 days" actions={<Button>New order</Button>} />
    <section className="flex flex-col gap-4">…filters and table…</section>
  </div>
</AppShell.Content>
```

## Check

- `refraction check --since main` finds no `raw-color`. Search the change for `text-[`, `gap-[`, `p-[` and `m-[`: each is a step from the tables instead.
- Count on `refraction screen <url>`: filled primary buttons 1, text sizes at most 4, cards inside cards 0.
- Blur the picture until no text can be read. The title, the main action and one block still stand out, and nothing else.
- Turn the picture grey: every status can still be told by its word or icon.
- Repeat with `--theme dark`: in the light theme a card is told from the page by its border alone, in the dark one by its fill too.
