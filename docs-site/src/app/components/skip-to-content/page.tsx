import { SkipToContentExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const skipToContentProps = [
  {
    name: 'targetId',
    type: 'string',
    default: "'main-content'",
    description: 'The `id` of the element to go to, without the `#`.',
  },
  {
    name: 'children',
    type: 'React.ReactNode',
    default: "'Skip to main content'",
    description: 'What the link says.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const usageCode = `import { SkipToContent } from '@refraction-ui/react'

export function Layout({ children }: { children: React.ReactNode }) {
  return (
    <>
      <SkipToContent targetId="main-content" />
      <nav>{/* ... */}</nav>
      <main id="main-content" tabIndex={-1}>
        {children}
      </main>
    </>
  )
}`

const astroUsageCode = `---
import { SkipToContent } from '@refraction-ui/astro'
---

<SkipToContent targetId="main-content" />
<nav><!-- ... --></nav>
<main id="main-content" tabindex="-1">
  <slot />
</main>`

const brandCode = `:root {
  --rfr-skip-to-content-bg: hsl(var(--primary));
  --rfr-skip-to-content-fg: hsl(var(--primary-foreground));
  --rfr-skip-to-content-radius: 9999px;
  --rfr-skip-to-content-offset: 0.5rem;
}`

export default function SkipToContentPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Skip to Content</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The first link of a page. It takes a person who uses the keyboard past the navigation, straight to the content.
          Nobody sees it until it has the focus.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          The link as it looks once it has the focus, in the corner of a small page.
        </p>
        <SkipToContentExamples section="default" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Try it</h2>
        <p className="text-sm text-muted-foreground">
          This one is hidden, as it is on your page. The target has{' '}
          <code className="text-xs bg-muted px-1 rounded">tabIndex={'{-1}'}</code>, so the focus goes there too, and the next
          press of Tab goes on from there.
        </p>
        <SkipToContentExamples section="try" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Another target and label</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">targetId</code> names any part of the page, and what is inside the
          link says where it goes.
        </p>
        <SkipToContentExamples section="custom-target" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The look of the link and its distance from the corner are custom properties. Each one left out follows
          the theme; <code className="text-xs bg-muted px-1 rounded">skipToContentTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <p className="text-sm text-muted-foreground">
          Accepts all native <code className="text-xs bg-muted px-1 rounded">&lt;a&gt;</code> attributes in addition to the props below.
        </p>
        <PropsTable props={skipToContentProps} />
      </section>
    </div>
  )
}
