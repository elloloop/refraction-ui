import { Wizard } from '@refraction-ui/react-wizard'

const steps = [
  { id: 'account', label: 'Account' },
  { id: 'team', label: 'Team', optional: true },
  { id: 'review', label: 'Review' },
]

export const opens = <Wizard steps={steps} defaultStep={2} openFinishedSteps orientation="horizontal" />

export const busy = (
  <Wizard
    steps={steps}
    defaultStep={2}
    openFinishedSteps
    loading
    loadingLabel="Sending…"
    optionalLabel="If you like"
    progressLabel="Your order"
  />
)
