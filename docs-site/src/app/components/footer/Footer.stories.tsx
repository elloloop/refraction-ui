import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Footer } from '@refraction-ui/react-footer'
import { columns, iconLinks, socialLinks } from './examples'

const meta: Meta<typeof Footer> = {
  title: 'Layout/Footer',
  component: Footer,
  parameters: {
    layout: 'fullscreen',
  },
  args: {
    copyright: '© 2026 Acme. All rights reserved.',
    columns,
    socialLinks,
  },
  argTypes: {
  },
}

export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = {
  render: (args) => <Footer {...args} />,
}

/** Many columns, two columns, the last row alone, the default text, icons, and a phone's width. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-10">
      <Footer
        copyright="© 2026 Acme. All rights reserved."
        columns={columns}
        socialLinks={socialLinks}
      />
      <Footer year={2026} columns={columns.slice(0, 2)} />
      <Footer copyright="© 2026 Acme" socialLinks={socialLinks} />
      <Footer year={2026} socialLinks={iconLinks} />
      <div className="w-[20rem]">
        <Footer
          copyright="© 2026 Acme. All rights reserved."
          columns={columns}
          socialLinks={[...socialLinks, { label: 'Mastodon', href: 'https://joinmastodon.org' }]}
        />
      </div>
    </div>
  ),
}

/** A brand's own footer, by nothing but custom properties. */
export const Branded: Story = {
  render: () => (
    <Footer
      copyright="© 2026 Acme"
      columns={columns}
      socialLinks={iconLinks}
      style={
        {
          '--rfr-footer-bg': 'hsl(var(--foreground))',
          '--rfr-footer-border': 'hsl(var(--background) / 0.25)',
          '--rfr-footer-title-fg': 'hsl(var(--background))',
          '--rfr-footer-fg': 'hsl(var(--background) / 0.8)',
          '--rfr-footer-fg-hover': 'hsl(var(--background))',
          '--rfr-footer-ring': 'hsl(var(--background))',
          '--rfr-footer-font-size': 'var(--font-size-base, 1rem)',
          '--rfr-footer-width': '48rem',
          '--rfr-footer-padding-y': '3rem',
          '--rfr-footer-gap': '3rem',
        } as React.CSSProperties
      }
    />
  ),
}
