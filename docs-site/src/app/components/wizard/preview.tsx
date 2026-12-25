import type * as React from 'react'
import { Wizard } from '@refraction-ui/react-wizard'

/** What the components page shows for Wizard. */
export default function Preview() {
  return (
    <div className="w-full max-w-72 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground">
      <Wizard
        orientation="horizontal"
        style={{ '--rfr-wizard-gap': '0.875rem', '--rfr-wizard-footer-margin': '0.75rem', '--rfr-wizard-step-min-width': '4.5rem', '--rfr-button-height': '2rem' } as React.CSSProperties}
        steps={[
          { id: 'plan', label: 'Plan' },
          { id: 'team', label: 'Team' },
          { id: 'pay', label: 'Pay' },
        ]}
        defaultStep={1}
      >
        <p className="text-sm text-muted-foreground">Who works with you?</p>
      </Wizard>
    </div>
  )
}
