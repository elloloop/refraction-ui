import { PageHeaderExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const props = [
  {
    name: "title",
    type: "React.ReactNode",
    description: "The page title. Required.",
  },
  {
    name: "kicker",
    type: "React.ReactNode",
    description: "Optional eyebrow above the title.",
  },
  {
    name: "description",
    type: "React.ReactNode",
    description: "Optional supporting copy under the title.",
  },
  {
    name: "actions",
    type: "React.ReactNode",
    description: "Optional actions (buttons, menus) on the trailing edge.",
  },
  {
    name: "as",
    type: "'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'",
    default: "'h1'",
    description: "Heading element for the title.",
  },
  {
    name: "fullWidthActions",
    type: "boolean",
    default: "false",
    description: "In a window narrower than 640 px the actions stand below the text and fill its width.",
  },
  {
    name: "className",
    type: "string",
    description: "Additional CSS classes for the `header`.",
  },
]

const usageCode = `import { Button, PageHeader } from '@refraction-ui/react'

export function MembersPage() {
  return (
    <PageHeader
      kicker="Settings"
      title="Members"
      description="Invite people and choose what they can change."
      actions={
        <>
          <Button variant="outline" size="sm">Export</Button>
          <Button size="sm">Invite member</Button>
        </>
      }
    />
  )
}`

const astroUsageCode = `---
import { Button, PageHeader } from '@refraction-ui/astro'
---

<PageHeader
  kicker="Settings"
  title="Members"
  description="Invite people and choose what they can change."
>
  <Button slot="actions" variant="outline" size="sm">Export</Button>
  <Button slot="actions" size="sm">Invite member</Button>
</PageHeader>`

const brandCode = `:root {
  --rfr-page-header-title-font-size: 1.5rem;
  --rfr-page-header-title-font-weight: 700;
  --rfr-page-header-kicker-fg: hsl(var(--primary-text));
  --rfr-page-header-text-gap: 0.5rem;
}`

export default function PageHeaderPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Page Header</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The heading cluster at the top of an application page: an optional kicker above an app-sized title, an optional description, and a trailing row of actions. For centred marketing headings use Section Head.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With actions</h2>
        <p className="text-sm text-muted-foreground">Actions sit on the trailing edge and wrap under the title on narrow screens.</p>
        <PageHeaderExamples section="with-actions" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Without actions</h2>
        <p className="text-sm text-muted-foreground">Only the title is needed. A kicker says where the page belongs, a description what it is for.</p>
        <PageHeaderExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Actions on a phone</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">fullWidthActions</code> the actions fill a line of their own in a
          window narrower than 640 px, in reach of the thumb.
        </p>
        <PageHeaderExamples section="full-width" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Heading level</h2>
        <p className="text-sm text-muted-foreground">
          The title is an <code className="text-xs bg-muted px-1 rounded">h1</code>. Inside another page set{' '}
          <code className="text-xs bg-muted px-1 rounded">as</code> to{' '}
          <code className="text-xs bg-muted px-1 rounded">h2</code> or{' '}
          <code className="text-xs bg-muted px-1 rounded">h3</code>: it looks the same, and the outline of the page stays right.
        </p>
        <PageHeaderExamples section="heading-level" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Text sizes, weights, colours and the room between the parts are custom properties. Each one left out
          follows the theme; <code className="text-xs bg-muted px-1 rounded-sm">pageHeaderTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={props} />
      </section>
    </div>
  )
}
