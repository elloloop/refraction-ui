import { EmptyStateExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const emptyStateProps = [
  {
    name: 'title',
    type: 'ReactNode',
    description: 'What there is to say, in a few words. In Astro a string, or a slot of this name.',
  },
  {
    name: 'as',
    type: "'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'",
    default: "'h3'",
    description: 'Heading level of the title, to fit the page outline. The look stays the same.',
  },
  {
    name: 'description',
    type: 'ReactNode',
    description: 'A sentence under the title. In Astro a string, or a slot of this name.',
  },
  {
    name: 'icon',
    type: 'ReactNode',
    description: 'An icon, drawn in a round chip above the title. An `svg` without a `width` or a size of its own is 24 pixels wide. A screen reader skips it. In Astro a slot.',
  },
  {
    name: 'actions',
    type: 'ReactNode',
    description: 'The buttons under the text. In Astro a slot.',
  },
  {
    name: 'tone',
    type: "'neutral' | 'success' | 'warning' | 'danger'",
    default: "'neutral'",
    description: 'The color of the icon and its chip.',
  },
  {
    name: 'bordered',
    type: 'boolean',
    default: 'false',
    description: 'Puts it on a card of its own. `ConfirmationCard` starts with `true`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'More classes for the element around it all. In Astro this is `class`.',
  },
]

const usageCode = `import { Button, EmptyState } from '@refraction-ui/react'
import { InboxIcon } from './icons'

export function NoMessages({ onWrite }: { onWrite: () => void }) {
  return (
    <EmptyState
      icon={<InboxIcon />}
      title="No messages yet"
      description="When somebody writes to you, it will show up here."
      actions={<Button onClick={onWrite}>Write a message</Button>}
    />
  )
}`

const astroCode = `---
import { Button, EmptyState } from '@refraction-ui/astro'
import InboxIcon from '../icons/InboxIcon.astro'
---

<EmptyState
  title="No messages yet"
  description="When somebody writes to you, it will show up here."
>
  <InboxIcon slot="icon" />
  <Button slot="actions">Write a message</Button>
</EmptyState>`

const confirmationCode = `import { ConfirmationCard } from '@refraction-ui/react'
import { MailIcon } from './icons'

export function LinkSent({ email }: { email: string }) {
  return (
    <ConfirmationCard
      icon={<MailIcon />}
      tone="success"
      title="Check your email"
      description={<>We sent a sign-in link to <strong>{email}</strong>.</>}
    />
  )
}`

const confirmationAstroCode = `---
import { EmptyState } from '@refraction-ui/astro'
import MailIcon from '../icons/MailIcon.astro'

const { email } = Astro.props
---

<EmptyState bordered tone="success" title="Check your email">
  <MailIcon slot="icon" />
  <Fragment slot="description">We sent a sign-in link to <strong>{email}</strong>.</Fragment>
</EmptyState>`

const headingCode = `<EmptyState
  as="h1"
  title="Page not found"
  description="It may have moved, or never been here."
/>`

const brandCode = `/* On :root for every empty state, or on any element around one. */
:root {
  --rfr-empty-state-padding-y: 3.5rem;
  --rfr-empty-state-icon-size: 4.5rem;
  --rfr-empty-state-icon-radius: 1.25rem;
  --rfr-empty-state-glyph-size: 2.25rem;
  --rfr-empty-state-icon-bg: hsl(var(--primary-soft));
  --rfr-empty-state-icon-fg: hsl(var(--primary-soft-foreground));
  --rfr-empty-state-title-font-size: 1.5rem;
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function EmptyStatePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Empty State</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          What stands where a list has nothing in it: why it is empty, and what to do about it. It also
          confirms that something was done.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <EmptyStateExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Nothing found</h2>
        <p className="text-sm text-muted-foreground">
          Repeat what was looked for, and offer the way back.
        </p>
        <EmptyStateExamples section="search" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Tones</h2>
        <p className="text-sm text-muted-foreground">
          <Code>tone</Code> colors the icon. The words have to say the same: not everyone sees the color.
        </p>
        <EmptyStateExamples section="tones" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Confirmation</h2>
        <p className="text-sm text-muted-foreground">
          With <Code>bordered</Code> it is a card of its own. In React, <Code>ConfirmationCard</Code> is the
          same with that already set.
        </p>
        <EmptyStateExamples section="confirmation" />
        <CodeBlock frameworks={{ react: confirmationCode, astro: confirmationAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Heading level</h2>
        <p className="text-sm text-muted-foreground">
          The title is an <Code>h3</Code>. With <Code>as</Code> it takes the level that comes next on the
          page: <Code>h1</Code> where there is nothing else on it, <Code>h2</Code> right under the title of the
          page.
        </p>
        <CodeBlock code={headingCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one element. Each one left out
          follows the theme; <Code>emptyStateTokens</Code> lists them all. <Code>icon-size</Code> is the chip
          and <Code>glyph-size</Code> the icon in it, where the icon has no size of its own.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={emptyStateProps} />
      </section>
    </div>
  )
}
