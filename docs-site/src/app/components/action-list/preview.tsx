import { ActionList, ActionListItem } from '@refraction-ui/react-action-list'

/** What the components page shows for ActionList. */
export default function Preview() {
  return (
    <div className="w-full max-w-72 rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <ActionList aria-label="Reports">
        <ActionListItem density="compact" title="Quarterly report" description="Revenue by region" trailing="2h ago" />
        <ActionListItem density="compact" title="Annual summary" description="Growth since last year" trailing="Tue" />
        <ActionListItem density="compact" title="Retention" description="By month of sign-up" trailing="3 May" />
      </ActionList>
    </div>
  )
}
