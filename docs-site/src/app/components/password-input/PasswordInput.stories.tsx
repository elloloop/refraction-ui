import type * as React from 'react'
import { PasswordInput } from '@refraction-ui/react-password-input'
import { PasswordInputExamples } from './examples'

const meta = { title: 'Inputs/PasswordInput' }
export default meta

const longText = 'a-very-long-pass-phrase-that-runs-under-the-eye-if-nothing-keeps-it-away'

/** Every size in every state. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <div key={size} className="grid grid-cols-4 gap-4">
          <PasswordInput size={size} aria-label="Empty" placeholder="Password" />
          <PasswordInput size={size} aria-label="Filled" defaultValue="correct horse" />
          <PasswordInput size={size} aria-label="Long placeholder" placeholder={longText} />
          <PasswordInput size={size} aria-label="Long value" defaultValue={longText} />
          <PasswordInput size={size} aria-label="Valid" validationState="valid" defaultValue={longText} />
          <PasswordInput size={size} aria-label="Invalid" validationState="invalid" defaultValue="short" />
          <PasswordInput size={size} aria-label="With an icon" leadingIcon={<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect width="18" height="11" x="3" y="11" rx="2" /><path d="M7 11V7a5 5 0 0 1 10 0v4" /></svg>} validationState="valid" defaultValue={longText} />
          <PasswordInput size={size} aria-label="Read-only" readOnly value="read-only" />
          <PasswordInput size={size} aria-label="Disabled" disabled defaultValue="disabled" />
        </div>
      ))}
    </div>
  ),
}

/** A brand's own password input, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-80"
      style={{
        '--rfr-input-radius': '999px',
        '--rfr-input-height': '3rem',
        '--rfr-input-padding-x': '1.25rem',
        '--rfr-input-shadow': 'none',
        '--rfr-password-input-toggle-fg': 'hsl(var(--foreground))',
        '--rfr-password-input-toggle-radius': '999px',
      } as React.CSSProperties}
    >
      <PasswordInput aria-label="Password" validationState="valid" defaultValue="correct horse" />
    </div>
  ),
}

export const Basic = {
  render: () => <PasswordInputExamples section="basic" />,
}
export const Validation = {
  render: () => <PasswordInputExamples section="validation" />,
}
export const Reveal = {
  render: () => <PasswordInputExamples section="reveal" />,
}
