import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { BottomNav } from '@refraction-ui/react-bottom-nav'
import { inFrame, Phone, tabs } from './examples'

const meta: Meta<typeof BottomNav> = {
  title: 'Navigation/BottomNav',
  component: BottomNav,
  argTypes: {
    currentPath: { control: 'text' },
  },
}
export default meta
type Story = StoryObj<typeof BottomNav>

export const Default: Story = {
  args: { currentPath: '/', tabs },
  render: (args) => (
    <Phone>
      <BottomNav {...args} style={inFrame} />
    </Phone>
  ),
}

/** With icons, without, icons only, five long names, and on a page no tab leads to. */
export const Everything: Story = {
  render: () => (
    <div className="grid items-start gap-6 md:grid-cols-2">
      <Phone>
        <BottomNav aria-label="Icons" tabs={tabs} currentPath="/" style={inFrame} />
      </Phone>
      <Phone>
        <BottomNav
          aria-label="Names only"
          tabs={tabs.map(({ label, href }) => ({ label, href }))}
          currentPath="/search"
          style={inFrame}
        />
      </Phone>
      <Phone>
        <BottomNav
          aria-label="Long names"
          tabs={[
            ...tabs,
            { label: 'Notifications and more', href: '/notifications', icon: tabs[2].icon },
          ]}
          currentPath="/notifications"
          style={inFrame}
        />
      </Phone>
      <Phone>
        <BottomNav aria-label="Icons only" tabs={tabs} currentPath="/inbox" showLabels={false} style={inFrame} />
      </Phone>
      <Phone>
        <BottomNav aria-label="None is current" tabs={tabs} currentPath="/nowhere" style={inFrame} />
      </Phone>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <Phone
      style={{
        '--rfr-bottom-nav-bg': 'hsl(var(--primary))',
        '--rfr-bottom-nav-border-width': '0px',
        '--rfr-bottom-nav-padding': '0.625rem',
        '--rfr-bottom-nav-tab-height': '3.5rem',
        '--rfr-bottom-nav-icon-size': '1.5rem',
        '--rfr-nav-radius': '1rem',
        '--rfr-nav-fg': 'hsl(var(--primary-foreground))',
        '--rfr-nav-bg-hover': 'hsl(var(--primary-foreground)/0.12)',
        '--rfr-nav-fg-hover': 'hsl(var(--primary-foreground))',
        '--rfr-nav-bg-current': 'hsl(var(--primary-foreground))',
        '--rfr-nav-fg-current': 'hsl(var(--primary))',
      } as React.CSSProperties}
    >
      <BottomNav tabs={tabs} currentPath="/inbox" style={inFrame} />
    </Phone>
  ),
}
