import * as React from 'react'
import { Labelled, OtpInputExamples } from './examples'

const meta = { title: 'Inputs/OtpInput' }
export default meta

/** Every size, then every state, with letters and in a column too narrow for the boxes. */
export const Everything = {
  render: () => (
    <div className="grid max-w-3xl items-start gap-x-10 gap-y-6 sm:grid-cols-2">
      <Labelled label="Small" size="sm" defaultValue="604" />
      <Labelled label="Large" size="lg" defaultValue="604" />
      <Labelled label="Empty" />
      <Labelled label="Filled" defaultValue="604318" />
      <Labelled label="Code from the email" defaultValue="604318" error="This code has expired. Ask for a new one." />
      <Labelled label="Checking the code" defaultValue="604319" disabled />
      <Labelled label="Voucher" type="text" defaultValue="K7QW" length={5} />
      <div className="w-48">
        <Labelled label="Narrow" defaultValue="6043" />
      </div>
    </div>
  ),
}

/** Everything a brand can set: boxes without an outline on a fill, taller than wide, close together. */
export const Branded = {
  render: () => (
    <div
      className="grid max-w-3xl items-start gap-x-10 gap-y-6 sm:grid-cols-2"
      style={{
        '--rfr-otp-input-bg': 'hsl(var(--muted))',
        '--rfr-otp-input-border': 'transparent',
        '--rfr-otp-input-border-filled': 'transparent',
        '--rfr-otp-input-ring': 'hsl(var(--foreground))',
        '--rfr-otp-input-shadow': 'none',
        '--rfr-otp-input-radius': '0.875rem',
        '--rfr-otp-input-height': '3.5rem',
        '--rfr-otp-input-width': '2.75rem',
        '--rfr-otp-input-gap': '0.375rem',
        '--rfr-otp-input-font-family': 'inherit',
        '--rfr-otp-input-font-size': 'var(--font-size-xl,1.25rem)',
        '--rfr-otp-input-font-weight': '600',
      } as React.CSSProperties}
    >
      <Labelled label="Code from your authenticator app" defaultValue="604" />
      <Labelled label="Code from the email" defaultValue="604318" error="This code has expired. Ask for a new one." />
    </div>
  ),
}

export const Lengths = {
  render: () => <OtpInputExamples section="lengths" />,
}
export const Types = { render: () => <OtpInputExamples section="types" /> }
export const States = { render: () => <OtpInputExamples section="states" /> }
