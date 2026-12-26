import type * as React from 'react'
import { Wizard, type WizardStep } from '@refraction-ui/react-wizard'
import { WizardExamples } from './examples'

const meta = { title: 'Navigation/Wizard' }
export default meta

export const Basic = { render: () => <WizardExamples section="basic" /> }
export const Horizontal = {
  render: () => <WizardExamples section="horizontal" />,
}
export const Controlled = {
  render: () => <WizardExamples section="controlled" />,
}

const STEPS: WizardStep[] = [
  { id: 'goal', label: 'Goal' },
  { id: 'region', label: 'Region' },
  { id: 'team', label: 'Your team', optional: true },
  { id: 'account', label: 'Account' },
]

const content = (index: number) => (
  <div className="space-y-1.5">
    <h3 className="text-base font-semibold">{['What brings you here?', 'Where are you based?', 'Who works with you?', 'Create your account'][index]}</h3>
    <p className="text-sm text-muted-foreground">You can change this later in the settings.</p>
  </div>
)

/** Every step as the current one, both ways, long labels, and places too narrow for steps and content side by side. */
export const Everything = {
  render: () => (
    <div className="space-y-12">
      <div className="grid gap-10 sm:grid-cols-2">
        <Wizard steps={STEPS}>{content}</Wizard>
        <Wizard steps={STEPS} defaultStep={2}>{content}</Wizard>
      </div>
      <Wizard steps={STEPS} defaultStep={2} orientation="horizontal">{content}</Wizard>
      <Wizard steps={STEPS} defaultStep={3} orientation="horizontal">{content}</Wizard>
      <div className="grid gap-10 sm:grid-cols-2">
        <Wizard steps={STEPS} defaultStep={3} openFinishedSteps>{content}</Wizard>
        <Wizard steps={STEPS} defaultStep={3} openFinishedSteps loading loadingLabel="Sending…">{content}</Wizard>
        <Wizard steps={STEPS} defaultStep={2} openFinishedSteps orientation="horizontal">{content}</Wizard>
        <Wizard steps={STEPS} defaultStep={2} loading orientation="horizontal">{content}</Wizard>
      </div>
      <div className="grid gap-10 sm:grid-cols-[1fr_20rem]">
        <Wizard
          steps={[
            { id: 'address', label: 'Confirm the address at which the parcel should arrive', optional: true },
            { id: 'pay', label: 'Pay' },
          ]}
        >
          {content}
        </Wizard>
        <div className="space-y-10">
          <Wizard steps={STEPS} defaultStep={3}>{content}</Wizard>
          <Wizard steps={STEPS} defaultStep={2} orientation="horizontal">{content}</Wizard>
        </div>
      </div>
    </div>
  ),
}

/** A brand's own wizard, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid gap-10 sm:grid-cols-2"
      style={{
        '--rfr-wizard-indicator-size': '1.75rem',
        '--rfr-wizard-indicator-radius': '6px',
        '--rfr-wizard-indicator-border-width': '0px',
        '--rfr-wizard-indicator-font-size': '0.75rem',
        '--rfr-wizard-indicator-bg': 'hsl(var(--muted))',
        '--rfr-wizard-indicator-bg-current': 'hsl(var(--foreground))',
        '--rfr-wizard-indicator-fg-current': 'hsl(var(--background))',
        '--rfr-wizard-indicator-bg-complete': 'hsl(var(--muted))',
        '--rfr-wizard-indicator-bg-complete-hover': 'hsl(var(--accent))',
        '--rfr-wizard-indicator-fg-complete': 'hsl(var(--success-text))',
        '--rfr-wizard-ring': 'hsl(var(--foreground))',
        '--rfr-wizard-connector-width': '1px',
        '--rfr-wizard-connector-bg-complete': 'hsl(var(--success-text))',
        '--rfr-wizard-step-gap': '1.75rem',
        '--rfr-button-radius': '6px',
        '--rfr-button-bg': 'hsl(var(--foreground))',
        '--rfr-button-fg': 'hsl(var(--background))',
        '--rfr-button-bg-hover': 'hsl(var(--foreground)/0.85)',
      } as React.CSSProperties}
    >
      <Wizard steps={STEPS} defaultStep={1} openFinishedSteps>{content}</Wizard>
      <Wizard steps={STEPS} defaultStep={1} openFinishedSteps orientation="horizontal">{content}</Wizard>
    </div>
  ),
}
