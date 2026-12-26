import { ActionList, ActionListItem } from '@refraction-ui/react-action-list'

/** Rows that lead to a page, one that cannot be opened, and markup in every line. */
export const links = (
  <ActionList aria-label="Reports">
    <ActionListItem title="Quarterly report" href="/reports/q3" target="_blank" rel="noreferrer" trailing="2h ago" />
    <ActionListItem title="Annual summary" href="/reports/annual" disabled />
    <ActionListItem
      title={<em>Retention</em>}
      description={<strong>By month of sign-up</strong>}
      meta={<code>r-31</code>}
      trailing={<time dateTime="2026-05-03">3 May</time>}
    />
  </ActionList>
)
