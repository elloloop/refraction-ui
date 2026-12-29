import Link from 'next/link'
import { NavbarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const navbarProps = [
  { name: 'links', type: 'NavbarLink[]', default: '[]', description: 'The links, each with a `label`, an `href` and, if you like, an `icon`. In Astro the icon is text, such as an emoji.' },
  { name: 'currentPath', type: 'string', description: 'The path of the page. The link it lies within is the current one and gets `aria-current="page"`. Without it no link is current.' },
  { name: 'variant', type: "'solid' | 'blur' | 'gradient' | 'transparent'", default: "'blur'", description: 'How much of the page shows through the bar.' },
  { name: 'logo', type: 'ReactNode', description: 'Before the links. A slot of the same name in Astro.' },
  { name: 'actions', type: 'ReactNode', description: 'After the links, such as buttons. A slot of the same name in Astro.' },
  { name: 'forceMobileLayout', type: 'boolean', default: 'false', description: 'Draws the bar as on a phone however wide the window is, for one inside a narrow part of a page.' },
  { name: 'hideMenu', type: 'boolean', default: 'false', description: 'Leaves out the menu that holds the links on a phone, for a page with a Mobile Nav of its own.' },
  { name: 'menuLabel', type: 'string', default: "'Menu'", description: 'Name of the button that opens that menu, for a screen reader.' },
  { name: 'aria-label', type: 'string', default: "'Main navigation'", description: 'Name of the navigation in the bar, for a screen reader.' },
  { name: 'renderLink', type: '(props) => ReactElement', description: 'Draws a link in place of `<a>`, such as the one of your router. It gets all the props of the link, its content among them. React only.' },
  { name: 'className', type: 'string', description: 'Classes for the `<header>`. `class` in Astro.' },
]

const usageCode = `import { Button, Navbar } from '@refraction-ui/react'

const links = [
  { label: 'Trips', href: '/trips' },
  { label: 'Guides', href: '/guides' },
  { label: 'Prices', href: '/prices' },
  { label: 'Journal', href: '/journal' },
]

export function SiteHeader({ path }: { path: string }) {
  return (
    <Navbar
      links={links}
      currentPath={path}
      logo={<a href="/">Northwind</a>}
      actions={<Button size="sm">Book</Button>}
    />
  )
}`

const astroCode = `---
import { Button, Navbar } from '@refraction-ui/astro'

const links = [
  { label: 'Trips', href: '/trips' },
  { label: 'Guides', href: '/guides' },
  { label: 'Prices', href: '/prices' },
  { label: 'Journal', href: '/journal' },
]
---

<Navbar links={links} currentPath={Astro.url.pathname}>
  <a slot="logo" href="/">Northwind</a>
  <Button slot="actions" size="sm">Book</Button>
</Navbar>`

const linkCode = `import Link from 'next/link'

<Navbar links={links} currentPath={path} renderLink={(props) => <Link {...props} />} />`

const brandCode = `.site-header {
  --rfr-navbar-height: 4.5rem;
  --rfr-navbar-bg: hsl(var(--primary));
  --rfr-nav-radius: 9999px;
  --rfr-nav-fg: hsl(var(--primary-foreground));
  --rfr-nav-bg-hover: hsl(var(--primary-foreground));
  --rfr-nav-fg-hover: hsl(var(--primary));
  --rfr-nav-bg-current: hsl(var(--primary-foreground));
  --rfr-nav-fg-current: hsl(var(--primary));
  --rfr-nav-ring: hsl(var(--primary-foreground));
  /* The logo takes the text colour around it. */
  color: hsl(var(--primary-foreground));
}`

export default function NavbarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Navbar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The bar at the top of a site: a logo, the main links and room for a button or two. It stays in view while
          the page scrolls below it.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Choose a link and the page changes; scroll, and it passes below the bar. The current link comes from{' '}
          <code className={code}>currentPath</code>.
        </p>
        <NavbarExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">
          How much of the page shows through, over the same picture. <code className={code}>transparent</code> has no
          fill of its own; over a picture, set <code className={code}>--rfr-nav-fg</code> to a colour that can be read on it.
        </p>
        <NavbarExamples section="variants" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Icons</h2>
        <p className="text-sm text-muted-foreground">
          A link with an <code className={code}>icon</code> draws it before the label. It is hidden from screen readers,
          which read the label.
        </p>
        <NavbarExamples section="icons" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On a phone</h2>
        <p className="text-sm text-muted-foreground">
          In a window narrower than 768 px the links move into a menu below the bar, and a button at its end opens it.
          Escape, a press beside it and a chosen link close it. A page with a{' '}
          <Link href="/components/mobile-nav" className="font-medium text-foreground underline underline-offset-4">Mobile Nav</Link>{' '}
          of its own sets <code className={code}>hideMenu</code>. A bar inside a narrow part of a page looks the same in
          every window with <code className={code}>forceMobileLayout</code>.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With your router</h2>
        <p className="text-sm text-muted-foreground">
          Links are plain <code className={code}>{'<a>'}</code> elements. <code className={code}>renderLink</code> draws
          the link of your router with the same look.
        </p>
        <CodeBlock code={linkCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The fill, the sizes and the links of the bar are custom properties. The ones that start with{' '}
          <code className={code}>--rfr-nav-</code> are shared with every other navigation, so set them on the bar and not on the whole page. Each one left out follows the theme;{' '}
          <code className={code}>navbarTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={navbarProps} />
      </section>
    </div>
  )
}
