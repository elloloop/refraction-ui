import { LinkCardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const linkCardProps = [
  { name: 'href', type: 'string', description: 'Where the card leads.' },
  {
    name: 'asChild',
    type: 'boolean',
    default: 'false',
    description: 'Gives the look of the card to its one child, for example the `Link` of a router. React only.',
  },
  { name: 'className', type: 'string', description: 'Your classes win over the look of the card. In Astro write `class`.' },
  {
    name: '...props',
    type: 'React.AnchorHTMLAttributes<HTMLAnchorElement>',
    description: 'Everything else a link takes, such as `target`, `rel` and `onClick`.',
  },
]

const usageCode = `import { LinkCard } from '@refraction-ui/react'

export function GettingStarted() {
  return (
    <LinkCard href="/start">
      <span className="block font-semibold">Getting started</span>
      <span className="mt-1 block text-sm text-muted-foreground">
        Install, sign in and make your first project.
      </span>
    </LinkCard>
  )
}`

const astroUsageCode = `---
import { LinkCard } from '@refraction-ui/astro'
---

<LinkCard href="/start">
  <span class="block font-semibold">Getting started</span>
  <span class="mt-1 block text-sm text-muted-foreground">
    Install, sign in and make your first project.
  </span>
</LinkCard>`

const routerCode = `import Link from 'next/link'
import { LinkCard } from '@refraction-ui/react'

<LinkCard asChild>
  <Link href="/start">Getting started</Link>
</LinkCard>`

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const brandCode = `/* On :root for every link card, or on one element for the cards inside it. */
:root {
  --rfr-link-card-radius: 0px;
  --rfr-link-card-border: hsl(var(--foreground));
  --rfr-link-card-border-width: 0px 0px 0px 4px;
  --rfr-link-card-bg: hsl(var(--secondary));
  --rfr-link-card-shadow: none;
  --rfr-link-card-padding: 1rem 1.25rem;
}`

export default function LinkCardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Link Card</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A card that is one link. All of it can be clicked, and it lifts a little under the pointer.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Where to go next</h2>
        <p className="text-sm text-muted-foreground">
          Put anything in it that is not a link or a button itself: an icon, a title, a line of text.
        </p>
        <LinkCardExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Words only</h2>
        <p className="text-sm text-muted-foreground">
          In a <code className={code}>CardGrid</code> all cards of a row are as tall as the tallest.
        </p>
        <LinkCardExamples section="list" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a router</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>asChild</code> gives the look to the link of your router, so pages change without a
          reload.
        </p>
        <CodeBlock code={routerCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, corners, outline, shadow and room inside are custom properties. What you leave out follows the
          theme; <code className={code}>linkCardTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={linkCardProps} />
      </section>
    </div>
  )
}
