import type * as React from 'react'
import {
  SocialAuthButton,
  SocialAuthRow,
  type SocialProvider,
} from '@refraction-ui/react-social-auth-button'
import { SocialAuthButtonExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Utilities/SocialAuthButton' }
export default meta

export const Basic = { render: () => <SocialAuthButtonExamples section="basic" /> }
export const States = {
  render: () => <SocialAuthButtonExamples section="states" />,
}
export const LastUsed = {
  render: () => <SocialAuthButtonExamples section="last-used" />,
}
export const Row = { render: () => <SocialAuthButtonExamples section="row" /> }

const providers: SocialProvider[] = ['google', 'github', 'microsoft', 'apple']

/** Every provider in every state and size, and a row. */
export const Everything = {
  render: () => (
    <div className="max-w-5xl space-y-6">
      {providers.map((provider) => (
        <div key={provider} className="grid grid-cols-4 items-center gap-4">
          <SocialAuthButton provider={provider} />
          <SocialAuthButton provider={provider} lastUsed />
          <SocialAuthButton provider={provider} loading />
          <SocialAuthButton provider={provider} disabled />
        </div>
      ))}
      <div className="grid grid-cols-4 items-center gap-4">
        <SocialAuthButton provider="google" size="xs" lastUsed />
        <SocialAuthButton provider="google" size="sm" lastUsed />
        <SocialAuthButton provider="google" lastUsed loading />
        <SocialAuthButton provider="google" size="lg" lastUsed />
      </div>
      <SocialAuthRow className="max-w-lg">
        <SocialAuthButton provider="google" lastUsed />
        <SocialAuthButton provider="github" lastUsed />
        <SocialAuthButton provider="microsoft" />
        <SocialAuthButton provider="apple" />
      </SocialAuthRow>
    </div>
  ),
}

/** Tall, round and filled, with a quiet badge, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-xl"
      style={
        {
          '--rfr-button-height': '3rem',
          '--rfr-button-radius': '9999px',
          '--rfr-button-outline-bg': 'hsl(var(--muted))',
          '--rfr-button-border': 'transparent',
          '--rfr-button-font-size': '1rem',
          '--rfr-social-auth-button-icon-size': '1.375rem',
          '--rfr-social-auth-button-gap': '0.75rem',
          '--rfr-social-auth-button-row-gap': '1rem',
          '--rfr-social-auth-button-badge-bg': 'hsl(var(--foreground))',
          '--rfr-social-auth-button-badge-fg': 'hsl(var(--background))',
          '--rfr-social-auth-button-badge-radius': '4px',
        } as React.CSSProperties
      }
    >
      <SocialAuthRow>
        <SocialAuthButton provider="google" lastUsed />
        <SocialAuthButton provider="apple" />
      </SocialAuthRow>
    </div>
  ),
}
