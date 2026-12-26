import type * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Navbar } from '@refraction-ui/react-navbar'
import { NavbarExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Navigation/Navbar' }
export default meta

export const Basic = { render: () => <NavbarExamples section="basic" /> }
export const Icons = { render: () => <NavbarExamples section="icons" /> }

const links = [
  { label: 'Home', href: '/' },
  { label: 'Docs', href: '/docs' },
  { label: 'Components', href: '/components' },
  { label: 'Blog', href: '/blog' },
]
const icon = (path: string) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.75" strokeLinecap="round" strokeLinejoin="round">
    <path d={path} />
  </svg>
)
const linksWithIcons = [
  { label: 'Home', href: '/', icon: icon('m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z') },
  { label: 'Docs', href: '/docs', icon: icon('M12 7v14M3 4h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5v14h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3H3z') },
  { label: 'Messages', href: '/messages', icon: icon('M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z') },
]
const logo = <span className="text-sm font-semibold">Acme</span>
const frame = 'overflow-hidden rounded-[var(--radius)] border border-border'
const variants = ['solid', 'blur', 'gradient', 'transparent'] as const

export const Variants = {
  render: () => (
    <div className="flex w-full flex-col gap-6">
      {variants.map((variant) => (
        <div key={variant} className="space-y-2">
          <span className="text-xs font-medium capitalize text-muted-foreground">{variant}</span>
          <div className={frame}>
            <Navbar variant={variant} links={links} currentPath="/docs" logo={logo} />
          </div>
        </div>
      ))}
    </div>
  ),
}

/** Drawn as on a phone in every window. */
export const Compact = {
  render: () => (
    <div className={`${frame} h-72 max-w-sm`}>
      <Navbar forceMobileLayout links={linksWithIcons} currentPath="/docs" logo={logo} actions={<Button size="sm">Book</Button>} />
    </div>
  ),
}

/** Each variant over text that scrolls behind it; with and without a logo and actions, and with icons. */
export const Everything = {
  render: () => (
    <div className="grid gap-6">
      {variants.map((variant) => (
        <div key={variant} className={`${frame} relative`}>
          <Navbar
            variant={variant}
            links={links}
            currentPath="/components"
            logo={logo}
            actions={
              <>
                <Button size="sm" variant="ghost">
                  Sign in
                </Button>
                <Button size="sm">Get started</Button>
              </>
            }
          />
          <p className="px-4 py-3 text-sm text-muted-foreground">The {variant} bar, and the page below it.</p>
        </div>
      ))}
      <div className={frame}>
        <Navbar variant="solid" links={links} currentPath="/" />
      </div>
      <div className={frame}>
        <Navbar variant="solid" links={linksWithIcons} currentPath="/docs" logo={logo} />
      </div>
      <div className={frame}>
        <Navbar variant="solid" links={links} currentPath="/nowhere" logo={logo} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className={frame}
      style={{
        '--rfr-navbar-bg': 'hsl(var(--primary))',
        '--rfr-navbar-border-width': '0px',
        '--rfr-navbar-height': '4.5rem',
        '--rfr-navbar-padding-x': '1.5rem',
        '--rfr-navbar-link-gap': '0.5rem',
        '--rfr-navbar-link-padding-x': '1rem',
        '--rfr-nav-radius': '9999px',
        '--rfr-nav-fg': 'hsl(var(--primary-foreground))',
        '--rfr-nav-fg-hover': 'hsl(var(--primary))',
        '--rfr-nav-bg-hover': 'hsl(var(--primary-foreground))',
        '--rfr-nav-bg-current': 'hsl(var(--primary-foreground))',
        '--rfr-nav-fg-current': 'hsl(var(--primary))',
        '--rfr-nav-ring': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <Navbar
        variant="solid"
        links={links}
        currentPath="/docs"
        logo={<span className="text-base font-semibold text-primary-foreground">Acme</span>}
      />
    </div>
  ),
}
