import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { InstallPrompt } from '@refraction-ui/react-install-prompt'
import { ShownInstallPrompt } from './examples'

const meta: Meta<typeof InstallPrompt> = {
  title: 'Feedback/InstallPrompt',
  component: InstallPrompt,
  argTypes: {
    message: { control: 'text' },
    installLabel: { control: 'text' },
    dismissLabel: { control: 'text' },
  },
}
export default meta

type Story = StoryObj<typeof InstallPrompt>

/** A small page of its own, so that the banner sits at its bottom and not at the window's. */
function Page({ className = '', children }: { className?: string; children: React.ReactNode }) {
  return (
    <div className={`relative overflow-hidden rounded-lg border border-border bg-background [transform:translateZ(0)] ${className}`}>
      {children}
    </div>
  )
}

export const Default: Story = {
  render: (args) => (
    <Page className="h-40">
      <ShownInstallPrompt {...args} />
    </Page>
  ),
}

/** On a wide page and a phone, with labels of its own, and with text that wraps. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-4">
      <Page className="h-28">
        <ShownInstallPrompt message="Install Northwind for faster access and offline reading" installLabel="Get the app" dismissLabel="Not now" />
      </Page>
      <div className="flex gap-4">
        <Page className="h-36 w-[22.5rem]">
          <ShownInstallPrompt />
        </Page>
        <Page className="h-36 w-80">
          <ShownInstallPrompt message="Get the app" />
        </Page>
      </div>
    </div>
  ),
}

/** A brand's own banner, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <Page className="h-32">
      <ShownInstallPrompt
        message="Install Northwind for faster access and offline reading"
        dismissLabel="Not now"
        style={{
          '--rfr-install-prompt-bg': 'hsl(var(--foreground))',
          '--rfr-install-prompt-fg': 'hsl(var(--background))',
          '--rfr-install-prompt-border-width': '0px',
          '--rfr-install-prompt-shadow': 'none',
          '--rfr-install-prompt-width': '44rem',
          '--rfr-install-prompt-padding-y': '1.25rem',
          '--rfr-install-prompt-font-size': '1rem',
          '--rfr-install-prompt-font-weight': '600',
          '--rfr-button-radius': 'var(--radius-pill)',
          '--rfr-button-bg': 'hsl(var(--background))',
          '--rfr-button-bg-hover': 'hsl(var(--background) / 0.9)',
          '--rfr-button-fg': 'hsl(var(--foreground))',
          '--rfr-button-ghost-bg-hover': 'hsl(var(--background) / 0.15)',
          '--rfr-button-ghost-fg-hover': 'hsl(var(--background))',
        } as React.CSSProperties}
      />
    </Page>
  ),
}
