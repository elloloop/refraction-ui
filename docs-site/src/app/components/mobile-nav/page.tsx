import { MobileNavExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const mobileNavProps = [
  {
    name: 'open',
    type: 'boolean',
    description: 'Controlled open state. Pair with `onOpenChange`.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the open state should change: the button, a chosen link or the Escape key.',
  },
  {
    name: 'defaultOpen',
    type: 'boolean',
    default: 'false',
    description: 'Initial open state for uncontrolled usage.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes applied to the root `<nav>`.',
  },
]

const usageCode = `import {
  MobileNav,
  MobileNavTrigger,
  MobileNavContent,
  MobileNavLink,
} from '@refraction-ui/react'

export function SiteNav() {
  return (
    <MobileNav>
      <MobileNavTrigger />
      <MobileNavContent>
        <MobileNavLink href="/" aria-current="page">Home</MobileNavLink>
        <MobileNavLink href="/classes">Classes</MobileNavLink>
        <MobileNavLink href="/shop">Shop</MobileNavLink>
        <MobileNavLink href="/visit">Visit</MobileNavLink>
      </MobileNavContent>
    </MobileNav>
  )
}`

const astroCode = `---
import {
  MobileNav,
  MobileNavTrigger,
  MobileNavContent,
  MobileNavLink,
} from '@refraction-ui/astro'
---

<MobileNav>
  <MobileNavTrigger />
  <MobileNavContent>
    <MobileNavLink href="/" aria-current="page">Home</MobileNavLink>
    <MobileNavLink href="/classes">Classes</MobileNavLink>
    <MobileNavLink href="/shop">Shop</MobileNavLink>
    <MobileNavLink href="/visit">Visit</MobileNavLink>
  </MobileNavContent>
</MobileNav>`

const brandCode = `:root {
  --rfr-mobile-nav-bg: hsl(var(--card));
  --rfr-mobile-nav-link-height: 3rem;
  --rfr-mobile-nav-trigger-radius: 9999px;
  --rfr-nav-bg-current: hsl(var(--primary));
  --rfr-nav-fg-current: hsl(var(--primary-foreground));
}`

export default function MobileNavPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Mobile Nav</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A menu button and the panel of links it opens, for the top of a page on a phone.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Compose <code className="text-xs bg-muted px-1 rounded-sm">MobileNavTrigger</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">MobileNavContent</code>, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">MobileNavLink</code> inside the root{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">MobileNav</code>. Mark the link to the current page with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">aria-current=&quot;page&quot;</code>. A chosen link closes
          the menu.
        </p>
        <MobileNavExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Controlled</h2>
        <p className="text-sm text-muted-foreground">
          Drive the open state yourself with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">open</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onOpenChange</code>, for example to dim the page while the
          menu is open.
        </p>
        <MobileNavExamples section="controlled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colours, sizes and links of the panel, and the button that opens it, are custom properties. The ones that start with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-nav-</code> are shared with every other navigation. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">mobileNavTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <p className="text-sm text-muted-foreground">
          Props for the root <code className="text-xs bg-muted px-1 rounded-sm">MobileNav</code>. The compound
          parts (<code className="text-xs bg-muted px-1 rounded-sm">MobileNavTrigger</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">MobileNavContent</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">MobileNavLink</code>) accept their native element
          attributes.
        </p>
        <PropsTable props={mobileNavProps} />
      </section>
    </div>
  )
}
