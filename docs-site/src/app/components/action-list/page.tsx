import { ActionListExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const itemProps = [
  {
    name: 'title',
    type: 'React.ReactNode',
    description: 'What the row opens. The only prop a row must have.',
  },
  {
    name: 'description',
    type: 'React.ReactNode',
    description: 'A line below the title.',
  },
  {
    name: 'meta',
    type: 'React.ReactNode',
    description: 'A smaller line below that, for an owner, a tag or an id.',
  },
  {
    name: 'trailing',
    type: 'React.ReactNode',
    description: 'At the end of the row: a date, a size or a count.',
  },
  {
    name: 'density',
    type: "'default' | 'compact'",
    default: "'default'",
    description: 'How much room is above and below the text.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Keeps the row in the list, dimmed, and lets nobody choose it.',
  },
  {
    name: 'onClick',
    type: 'React.MouseEventHandler<HTMLButtonElement>',
    description: 'Runs on a click, Enter or Space. This and every other prop of a `button` go to the row itself, and so does the `ref`.',
  },
  {
    name: 'href',
    type: 'string',
    description: 'Where the row leads. It is then a link, which opens in a new tab like any other. While `disabled` it leads nowhere.',
  },
  { name: 'target / rel', type: 'string', description: 'The same as on an `<a>`, for a row with `href`.' },
  {
    name: 'renderLink',
    type: '(props) => React.ReactElement',
    description: 'Draws the link in place of `<a>`, such as the one of a router. It gets all the props of the link. React only.',
  },
]

const listProps = [
  {
    name: 'aria-label',
    type: 'string',
    description: 'Names the list when no heading above it does. Every other prop of a `ul` is passed on too.',
  },
]

const usageCode = `import { ActionList, ActionListItem } from '@refraction-ui/react'

export function Reports({ reports, open }) {
  return (
    <ActionList aria-label="Reports">
      {reports.map((report) => (
        <ActionListItem
          key={report.id}
          title={report.name}
          description={report.summary}
          meta={report.team}
          trailing={report.updated}
          onClick={() => open(report.id)}
        />
      ))}
    </ActionList>
  )
}`

const astroUsageCode = `---
import { ActionList, ActionListItem } from '@refraction-ui/astro'
---

<ActionList aria-label="Reports">
  <ActionListItem
    title="Quarterly report"
    description="Revenue by region"
    meta="Finance"
    trailing="Updated 2h ago"
  />
</ActionList>`

const linkCode = `<ActionList aria-label="Reports">
  <ActionListItem title="Quarterly report" href="/reports/q3" />
  <ActionListItem
    title="Annual summary"
    href="/reports/annual"
    renderLink={(props) => <Link {...props} />}
  />
</ActionList>`

const astroLinkCode = `<ActionList aria-label="Reports">
  <ActionListItem title="Quarterly report" href="/reports/q3" />
  <ActionListItem href="/reports/annual">
    <strong slot="title">Annual summary</strong>
  </ActionListItem>
</ActionList>`

const brandCode = `/* Once for the whole app, or on any element around some lists. */
:root {
  --rfr-action-list-padding-y: 1rem;
  --rfr-action-list-font-size: 1rem;
  --rfr-action-list-font-weight: 500;
  --rfr-action-list-bg-hover: hsl(var(--accent));
  --rfr-action-list-radius: 1.25rem;
}`

export default function ActionListPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Action List</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A vertical list whose rows are each one action — open, select, go to. Every row is a native button or link, so it is reachable with Tab and activated with the keyboard, unlike a clickable table row.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">A title, two lines below it and a date at the end. Only the title is required.</p>
        <ActionListExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Links</h2>
        <p className="text-sm text-muted-foreground">
          A row that leads to a page is a link with <code className="text-xs bg-muted px-1 rounded-sm">href</code>: it can be
          opened in a new tab, and its address can be copied.
        </p>
        <ActionListExamples section="links" />
        <CodeBlock frameworks={{ react: linkCode, astro: astroLinkCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Compact density</h2>
        <p className="text-sm text-muted-foreground">Tighter rows for dense panels and sidebars.</p>
        <ActionListExamples section="compact" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled rows</h2>
        <p className="text-sm text-muted-foreground">A disabled row stays visible but cannot be activated.</p>
        <ActionListExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Rows, lines, room and type are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">actionListTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">ActionListItem</h3>
        <PropsTable props={itemProps} />
        <h3 className="text-sm font-semibold text-foreground">ActionList</h3>
        <PropsTable props={listProps} />
      </section>
    </div>
  )
}
