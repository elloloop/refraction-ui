import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { AppShell, AuthShell, PageShell } from '@refraction-ui/react-app-shell'
import { Button } from '@refraction-ui/react-button'
import { AppShellDemo, AppShellDetailsDemo, phone } from './examples'

const meta: Meta<typeof AppShell> = {
  title: 'Navigation/AppShell',
  component: AppShell,
}
export default meta
type Story = StoryObj<typeof AppShell>

export const Default: Story = {
  render: () => <AppShellDemo />,
}

const frame = 'overflow-hidden rounded-lg border border-border [transform:translateZ(0)]'

const FOOTER = [
  { title: 'Product', links: ['Features', 'Pricing'] },
  { title: 'Company', links: ['About', 'Careers'] },
  { title: 'Help', links: ['Docs', 'Contact'] },
  { title: 'Legal', links: ['Privacy', 'Terms'] },
]

function MarketingPage() {
  return (
    <div className={frame}>
      <PageShell>
        <PageShell.Nav className="justify-between">
          <span className="text-sm font-semibold">Acme</span>
          <Button size="sm">Get started</Button>
        </PageShell.Nav>
        <PageShell.Section>
          <h2 className="text-2xl font-bold tracking-tight">A page for everybody</h2>
          <p className="mt-2 text-sm text-muted-foreground">Sections share one width and one rhythm.</p>
        </PageShell.Section>
        <PageShell.Section background="muted">
          <p className="text-sm">A muted section</p>
        </PageShell.Section>
        <PageShell.Section background="primary">
          <p className="text-sm">A primary section</p>
        </PageShell.Section>
        <PageShell.Footer>
          {FOOTER.map(({ title, links }) => (
            <div key={title} className="space-y-2 text-sm">
              <p className="font-semibold">{title}</p>
              {links.map((link) => (
                <p key={link} className="text-muted-foreground">
                  {link}
                </p>
              ))}
            </div>
          ))}
        </PageShell.Footer>
      </PageShell>
    </div>
  )
}

function SignInPage({ position }: { position?: 'center' | 'left' }) {
  return (
    <div className={frame}>
      <AuthShell className="min-h-80" config={{ position }}>
        <AuthShell.Card>
          <h2 className="text-lg font-semibold">Sign in</h2>
          <p className="mt-1 text-sm text-muted-foreground">We send a code to your address.</p>
          <Button className="mt-6 w-full">Continue</Button>
        </AuthShell.Card>
      </AuthShell>
    </div>
  )
}

/** The shell of an app on a computer and on a phone, closed and open, then that of a page and of a sign-in. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-8">
      <AppShellDemo config={{ sidebarPosition: 'right' }} className="h-80" />
      <div className="flex flex-wrap gap-8">
        <AppShellDemo config={phone} mobileNav className="h-[30rem] w-80" />
        <AppShellDemo config={phone} mobileNav open className="h-[30rem] w-80" />
      </div>
      <AppShellDetailsDemo />
      <MarketingPage />
      <SignInPage />
      <SignInPage position="left" />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="grid gap-8"
      style={{
        '--rfr-app-shell-sidebar-bg': 'hsl(var(--primary))',
        '--rfr-app-shell-sidebar-fg': 'hsl(var(--primary-foreground))',
        '--rfr-app-shell-sidebar-border': 'transparent',
        '--rfr-app-shell-header-border': 'transparent',
        '--rfr-app-shell-gutter-sm': '1rem',
        '--rfr-app-shell-gutter-lg': '1rem',
        '--rfr-app-shell-content-padding-y': '0.5rem',
        '--rfr-app-shell-auth-bg': 'hsl(var(--primary))',
        '--rfr-app-shell-auth-card-radius': '1.5rem',
        '--rfr-app-shell-auth-card-padding': '2rem',
        '--rfr-app-shell-auth-card-border': 'transparent',
        '--rfr-nav-radius': '9999px',
        '--rfr-nav-fg': 'hsl(var(--primary-foreground))',
        '--rfr-nav-bg-current': 'hsl(var(--primary-foreground))',
        '--rfr-nav-fg-current': 'hsl(var(--primary))',
        '--rfr-nav-item-indicator-width': '0px',
      } as React.CSSProperties}
    >
      <AppShellDemo className="h-80" />
      <SignInPage />
    </div>
  ),
}
