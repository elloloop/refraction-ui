import { FooterExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const footerProps = [
  { name: 'copyright', type: 'string', description: 'Text at the start of the last row. Left out, it is “© 2026 All rights reserved.” with the year of today.' },
  { name: 'columns', type: 'FooterColumn[]', description: 'Columns of links: each a `title` and `links`, and a link a `label` and an `href`.' },
  { name: 'socialLinks', type: 'FooterSocialLink[]', description: 'Links at the end of the last row: a `label`, an `href` and an optional `icon`, shown in place of the label.' },
  { name: 'year', type: 'number', description: 'Year in the default copyright text, the current one if left out. Pass it so that server and client agree around New Year.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { Footer } from '@refraction-ui/react'

export function SiteFooter() {
  return (
    <Footer
      copyright="© 2026 Acme"
      columns={[
        {
          title: 'Product',
          links: [
            { label: 'Features', href: '/features' },
            { label: 'Pricing', href: '/pricing' },
          ],
        },
        { title: 'Company', links: [{ label: 'About', href: '/about' }] },
      ]}
      socialLinks={[{ label: 'GitHub', href: 'https://github.com' }]}
    />
  )
}`

const astroCode = `---
import { Footer } from '@refraction-ui/astro'
---

<Footer
  copyright="© 2026 Acme"
  columns={[
    {
      title: 'Product',
      links: [
        { label: 'Features', href: '/features' },
        { label: 'Pricing', href: '/pricing' },
      ],
    },
    { title: 'Company', links: [{ label: 'About', href: '/about' }] },
  ]}
  socialLinks={[{ label: 'GitHub', href: 'https://github.com' }]}
/>`

const brandCode = `:root {
  --rfr-footer-bg: hsl(222 47% 11%);
  --rfr-footer-fg: hsl(215 20% 70%);
  --rfr-footer-fg-hover: hsl(0 0% 100%);
  --rfr-footer-title-fg: hsl(0 0% 100%);
  --rfr-footer-border: hsl(217 33% 22%);
}`

export default function FooterPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Footer</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The end of a site: links in columns, then a last row with the copyright and social links.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Link columns</h2>
        <p className="text-sm text-muted-foreground">
          Columns stand side by side as long as there is room, and wrap into two on a phone.
        </p>
        <FooterExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The last row alone</h2>
        <p className="text-sm text-muted-foreground">
          Leave out the columns for a small site. A social link shows its{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">icon</code> if it has one, and screen readers say its label.
        </p>
        <FooterExamples section="icons" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one footer. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">footerTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={footerProps} />
      </section>
    </div>
  )
}
