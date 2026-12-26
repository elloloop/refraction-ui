import { useState, type CSSProperties } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  MobileNav,
  MobileNavTrigger,
  MobileNavContent,
  MobileNavLink,
} from '@refraction-ui/react-mobile-nav'
import { Bar, links, Page } from './examples'

const meta: Meta<typeof MobileNav> = {
  title: 'Navigation/MobileNav',
  component: MobileNav,
  args: {
    defaultOpen: false,
    className: 'max-w-xs',
  },
  argTypes: {
    open: { control: 'boolean' },
    defaultOpen: { control: 'boolean' },
    className: { control: 'text' },
    onOpenChange: { action: 'open changed' },
  },
}
export default meta

type Story = StoryObj<typeof MobileNav>

export const Default: Story = {
  args: {
    defaultOpen: true,
  },
  render: (args) => (
    <MobileNav {...args}>
      <MobileNavTrigger />
      <MobileNavContent>
        {links.map((l) => (
          <MobileNavLink key={l.href} href={l.href}>
            {l.label}
          </MobileNavLink>
        ))}
      </MobileNavContent>
    </MobileNav>
  ),
}

export const Controlled: Story = {
  render: (args) => {
    const [open, setOpen] = useState(false)
    return (
      <div className="w-full max-w-xs">
        <MobileNav 
          {...args} 
          open={args.open !== undefined ? args.open : open} 
          onOpenChange={(v) => {
            setOpen(v)
            args.onOpenChange?.(v)
          }}
        >
          <MobileNavTrigger />
          <MobileNavContent>
            {links.map((l) => (
              <MobileNavLink key={l.href} href={l.href} onClick={() => setOpen(false)}>
                {l.label}
              </MobileNavLink>
            ))}
          </MobileNavContent>
        </MobileNav>
        <p className="mt-4 text-sm text-muted-foreground">
          Menu is <code className="rounded-sm bg-muted px-1 font-mono text-xs">{open ? 'open' : 'closed'}</code>
        </p>
      </div>
    )
  },
}

const links5 = (
  <>
    <MobileNavLink href="#home">Home</MobileNavLink>
    <MobileNavLink href="#pricing" aria-current="page">
      Pricing, the page that is open
    </MobileNavLink>
    <MobileNavLink href="#long">
      A name that somebody gave without a thought for how narrow a phone is
    </MobileNavLink>
    <MobileNavLink href="#contact">Contact</MobileNavLink>
  </>
)

/** Open and closed; the current page, a long name, and something that is not a link. */
export const Everything: Story = {
  render: () => (
    <div className="grid items-start gap-6 md:grid-cols-3">
      <Page>
        <MobileNav defaultOpen>
          <Bar>
            <MobileNavTrigger />
          </Bar>
          <MobileNavContent>{links5}</MobileNavContent>
        </MobileNav>
      </Page>
      <Page>
        <MobileNav>
          <Bar>
            <MobileNavTrigger />
          </Bar>
          <MobileNavContent>{links5}</MobileNavContent>
        </MobileNav>
      </Page>
      <Page>
        <MobileNav defaultOpen>
          <Bar>
            <MobileNavTrigger>Menu</MobileNavTrigger>
          </Bar>
          <MobileNavContent>
            <p className="px-3 py-2 text-sm">Signed in as a guest</p>
            <MobileNavLink href="#sign-in">Sign in</MobileNavLink>
          </MobileNavContent>
        </MobileNav>
      </Page>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <Page
      style={{
        '--rfr-mobile-nav-bg': 'hsl(var(--primary))',
        '--rfr-mobile-nav-border-width': '0px',
        '--rfr-mobile-nav-padding': '0.75rem',
        '--rfr-mobile-nav-link-height': '3rem',
        '--rfr-mobile-nav-link-padding-x': '1.25rem',
        '--rfr-mobile-nav-trigger-radius': '9999px',
        '--rfr-nav-radius': '9999px',
        '--rfr-nav-font-size': '1rem',
        '--rfr-nav-fg': 'hsl(var(--primary-foreground))',
        '--rfr-nav-bg-current': 'hsl(var(--primary-foreground))',
        '--rfr-nav-fg-current': 'hsl(var(--primary))',
      } as CSSProperties}
    >
      <MobileNav defaultOpen>
        <Bar>
          <MobileNavTrigger />
        </Bar>
        <MobileNavContent>
          {links.map((l, index) => (
            <MobileNavLink key={l.href} href={l.href} aria-current={index === 1 ? 'page' : undefined}>
              {l.label}
            </MobileNavLink>
          ))}
        </MobileNavContent>
      </MobileNav>
    </Page>
  ),
}
