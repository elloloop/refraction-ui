import * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { CookieConsent, useCookieConsent, type CookieConsentProps } from '@refraction-ui/react-cookie-consent'

const meta: Meta<typeof CookieConsent> = {
  title: 'Feedback/CookieConsent',
  component: CookieConsent,
  argTypes: {
    policyUrl: { control: 'text' },
  },
  args: {
    policyUrl: '#',
  },
}

export default meta

type Story = StoryObj<typeof CookieConsent>

/** A small page of its own, so that the banner sits at its edge and not at the window's. It forgets the choice. */
function Page({
  height,
  width,
  settings = false,
  style,
  ...banner
}: Omit<CookieConsentProps, 'consent'> & { height: string; width?: string; settings?: boolean; style?: React.CSSProperties }) {
  const page = React.useRef<HTMLDivElement>(null)
  const consent = useCookieConsent({ storage: undefined })
  React.useEffect(() => {
    if (!settings) return
    const customize = [...page.current!.querySelectorAll('button')].find((button) => button.textContent === 'Customize')
    customize?.click()
    consent.setPreference('analytics', true)
  }, [])
  return (
    <div
      ref={page}
      style={{ height, width, ...style }}
      className="relative overflow-hidden rounded-lg border border-border bg-background [transform:translateZ(0)]"
    >
      <CookieConsent consent={consent} policyUrl="#" {...banner} />
    </div>
  )
}

export const Default: Story = {
  render: (args) => <Page {...args} height="13rem" />,
}

/** The banner at either edge, its settings, and both on a phone. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-4">
      <Page
        height="13rem"
        position="top"
        title="Your privacy"
        description="Some cookies keep you signed in. Others help us learn which pages are useful."
        policyLabel="Read our policy"
      />
      <Page height="28rem" settings />
      <div className="flex gap-4">
        <Page height="34rem" width="24rem" />
        <Page height="34rem" width="24rem" settings />
      </div>
    </div>
  ),
}

/** A brand's own banner, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <Page
      height="22rem"
      style={{
        '--rfr-cookie-consent-bg': 'hsl(var(--foreground))',
        '--rfr-cookie-consent-fg': 'hsl(var(--background))',
        '--rfr-cookie-consent-description-fg': 'hsl(var(--background))',
        '--rfr-cookie-consent-link-fg': 'hsl(var(--background))',
        '--rfr-cookie-consent-border-width': '0px',
        '--rfr-cookie-consent-radius': '1.75rem',
        '--rfr-cookie-consent-width': '26rem',
        '--rfr-cookie-consent-inset': '1.5rem',
        '--rfr-cookie-consent-padding': '1.75rem',
        '--rfr-cookie-consent-title-font-weight': '700',
        '--rfr-cookie-consent-icon-bg': 'hsl(var(--background) / 0.05)',
        '--rfr-button-radius': 'var(--radius-pill)',
        '--rfr-button-height': '2.75rem',
        '--rfr-button-bg': 'hsl(var(--background))',
        '--rfr-button-bg-hover': 'hsl(var(--background) / 0.9)',
        '--rfr-button-fg': 'hsl(var(--foreground))',
        '--rfr-button-outline-bg': 'transparent',
        '--rfr-button-outline-fg': 'hsl(var(--background))',
        '--rfr-button-ghost-bg-hover': 'hsl(var(--background) / 0.15)',
        '--rfr-button-ghost-fg-hover': 'hsl(var(--background))',
      } as React.CSSProperties}
    />
  ),
}
