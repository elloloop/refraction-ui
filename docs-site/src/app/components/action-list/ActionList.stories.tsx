import type * as React from 'react'
import { ActionList, ActionListItem } from '@refraction-ui/react-action-list'
import { ActionListExamples } from './examples'

const meta = { title: 'Data Display/ActionList' }
export default meta

export const Basic = { render: () => <ActionListExamples section="basic" /> }
export const Links = { render: () => <ActionListExamples section="links" /> }
export const Compact = { render: () => <ActionListExamples section="compact" /> }
export const Disabled = { render: () => <ActionListExamples section="disabled" /> }

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card'
const long =
  'A title that somebody typed without a thought for the width of the column it would once be shown in'

/** Both densities with every column, a disabled row and text too long for its line. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-4 md:grid-cols-2">
      {(['default', 'compact'] as const).map((density) => (
        <div key={density} className={card}>
          <ActionList aria-label={`Rows, ${density}`}>
            <ActionListItem density={density} title="Only a title" />
            <ActionListItem density={density} title="With a description" description="Revenue by region" />
            <ActionListItem
              density={density}
              title="With all of it"
              description="Revenue by region"
              meta="Finance"
              trailing="2.4 MB"
            />
            <ActionListItem density={density} title={long} description={`${long}. ${long}.`} trailing="Yesterday" />
            <ActionListItem density={density} title="Cannot be opened" description="On paid plans" trailing="8 MB" disabled />
          </ActionList>
        </div>
      ))}
      <ActionList aria-label="Without a card">
        <ActionListItem title="Without a card" trailing="12" />
        <ActionListItem title="Second row" trailing="4" />
      </ActionList>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-md"
      style={{
        '--rfr-action-list-bg': 'hsl(var(--primary-soft))',
        '--rfr-action-list-bg-hover': 'hsl(var(--accent))',
        '--rfr-action-list-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-action-list-description-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-action-list-trailing-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-action-list-border': 'hsl(var(--background))',
        '--rfr-action-list-border-width': '4px',
        '--rfr-action-list-radius': '1.25rem',
        '--rfr-action-list-padding-x': '1.5rem',
        '--rfr-action-list-padding-y': '1rem',
        '--rfr-action-list-font-size': '1rem',
        '--rfr-action-list-font-weight': '500',
      } as React.CSSProperties}
    >
      <ActionList aria-label="Reports">
        <ActionListItem title="Quarterly report" description="Revenue by region" trailing="2.4 MB" />
        <ActionListItem title="Annual summary" description="Growth since last year" trailing="1.1 MB" />
        <ActionListItem title="Retention" description="By month of sign-up" trailing="860 KB" />
      </ActionList>
    </div>
  ),
}
