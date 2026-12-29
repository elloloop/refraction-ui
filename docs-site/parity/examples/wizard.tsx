import * as React from 'react'
import { Wizard } from '@refraction-ui/react-wizard'
import type { Examples } from '../main'

const steps = [
  { id: 'account', label: 'Account' },
  { id: 'profile', label: 'Profile' },
  { id: 'preferences', label: 'Preferences', optional: true },
  { id: 'review', label: 'Review' },
]

const long = [
  { id: '1', label: 'Your account' },
  { id: '2', label: 'The people you work with' },
  { id: '3', label: 'What you want to be told about', optional: true },
  { id: '4', label: 'Payment' },
  { id: '5', label: 'Address for the invoice' },
  { id: '6', label: 'Review and send' },
]

const content = (index: number) => <p>Tell us about step {index + 1}.</p>
const nothing = () => {}

const examples: Examples = {
  vertical: () => (
    <Wizard steps={steps} onComplete={nothing}>
      {content}
    </Wizard>
  ),
  horizontal: () => (
    <Wizard steps={steps} orientation="horizontal" defaultStep={2}>
      {content}
    </Wizard>
  ),
  last: () => (
    <Wizard steps={steps} defaultStep={3} onComplete={nothing}>
      {content}
    </Wizard>
  ),
  'open-finished': () => (
    <Wizard steps={steps} defaultStep={2} openFinishedSteps>
      {content}
    </Wizard>
  ),
  loading: () => (
    <Wizard steps={steps} defaultStep={2} loading loadingLabel="Sending…">
      {content}
    </Wizard>
  ),
  long: () => (
    <Wizard steps={long} orientation="horizontal" defaultStep={4}>
      {content}
    </Wizard>
  ),
  'long-vertical': () => (
    <Wizard steps={long} defaultStep={2} nextLabel="Save and go on" backLabel="Go back" skipLabel="Not now">
      {content}
    </Wizard>
  ),
  rtl: () => (
    <div dir="rtl">
      <Wizard steps={steps} defaultStep={1}>
        {content}
      </Wizard>
    </div>
  ),
}
export default examples
