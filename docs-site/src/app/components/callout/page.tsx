import { CalloutExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const calloutProps = [
  {
    name: 'variant',
    type: "'default' | 'destructive' | 'success' | 'warning' | 'info'",
    default: "'default'",
    description:
      'Visual tone of the callout. `destructive` also sets `role="alert"` for assistive tech; the others get no landmark role unless you name the callout with `aria-label`/`aria-labelledby` (then `role="region"`). An explicit `role` always wins: `role="alert"` has any other variant said when it appears.',
  },
  {
    name: 'icon',
    type: 'ReactNode',
    default: 'the icon of the variant',
    description:
      'Drawn in place of the icon that every variant but `default` has. `false` leaves it out: then say the status in the words, because color alone does not tell it to everyone.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the root element.',
  },
  {
    name: 'asChild',
    type: 'boolean',
    default: 'false',
    description: 'Gives the look to the element inside, such as a `<section>`, instead of a `<div>`. That element then holds everything, the icon too.',
  },
]

const subComponentProps = [
  {
    name: 'CalloutIcon',
    type: 'div',
    description: 'Wrapper for a leading icon of your own, which takes the place of the one of the variant. Centers it on the first line of text and keeps its size.',
  },
  {
    name: 'CalloutContent',
    type: 'div',
    description: 'Flex-1 wrapper grouping the title and description beside the icon.',
  },
  {
    name: 'CalloutTitle',
    type: 'h5',
    description: 'Styled heading for the callout. `as`, from `h1` to `h6`, is the level that fits the page. It looks the same.',
  },
  {
    name: 'CalloutDescription',
    type: 'div',
    description: 'Styled body text for the callout.',
  },
  {
    name: 'CalloutAction',
    type: 'div',
    description: 'What can be done about it: a button or a link, after the `CalloutContent`. It stands at the end of the row, and goes below the text where both do not fit.',
  },
]

const usageCode = `import {
  Callout,
  CalloutContent,
  CalloutTitle,
  CalloutDescription,
} from '@refraction-ui/react'

export function MyComponent() {
  return (
    <Callout variant="info">
      <CalloutContent>
        <CalloutTitle as="h2">Scheduled maintenance</CalloutTitle>
        <CalloutDescription>
          The dashboard will be briefly unavailable on Sunday.
        </CalloutDescription>
      </CalloutContent>
    </Callout>
  )
}

// Your own icon, or none:
//   <Callout variant="info" icon={<Calendar />}>…</Callout>
//   <Callout variant="info" icon={false}>…</Callout>
// Render as your own element: <Callout asChild><section>…</section></Callout>`

const astroCode = `---
import {
  Callout,
  CalloutContent,
  CalloutTitle,
  CalloutDescription,
} from '@refraction-ui/astro'
---

<Callout variant="info">
  <CalloutContent>
    <CalloutTitle as="h2">Scheduled maintenance</CalloutTitle>
    <CalloutDescription>
      The dashboard will be briefly unavailable on Sunday.
    </CalloutDescription>
  </CalloutContent>
</Callout>

<!-- Your own icon: put an <svg slot="icon"> in the callout. None: icon={false}. -->`

const actionCode = `<Callout variant="warning">
  <CalloutContent>
    <CalloutTitle>Your trial ends in 3 days</CalloutTitle>
    <CalloutDescription>Choose a plan to keep your projects.</CalloutDescription>
  </CalloutContent>
  <CalloutAction>
    <Button size="sm" onClick={choosePlan}>Choose a plan</Button>
  </CalloutAction>
</Callout>`

const astroActionCode = `<Callout variant="warning">
  <CalloutContent>
    <CalloutTitle>Your trial ends in 3 days</CalloutTitle>
    <CalloutDescription>Choose a plan to keep your projects.</CalloutDescription>
  </CalloutContent>
  <CalloutAction>
    <Button size="sm" id="choose-plan">Choose a plan</Button>
  </CalloutAction>
</Callout>`

const brandCode = `/* Once for the whole app, or on any element around some callouts. */
:root {
  --rfr-callout-radius: 0;
  --rfr-callout-padding-x: 1.5rem;
  --rfr-callout-title-font-weight: 700;
  --rfr-callout-info-bg: hsl(var(--primary-soft));
  --rfr-callout-info-fg: hsl(var(--primary-soft-foreground));
  --rfr-callout-info-border: transparent;
}`

export default function CalloutPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Callout</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A bordered message block for surfacing contextual information, tips, and warnings.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">
          Five tones for different intents. Each status has an icon of its own, so it is recognized without color. The{' '}
          <code className="text-xs bg-muted px-1 rounded">destructive</code> variant is announced as an alert.
        </p>
        <CalloutExamples section="variants" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Composition</h2>
        <p className="text-sm text-muted-foreground">
          Compose a title, a description and an icon of your own with the provided
          sub-components for a richer layout.
        </p>
        <CalloutExamples section="composition" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With an action</h2>
        <p className="text-sm text-muted-foreground">
          A <code className="text-xs bg-muted px-1 rounded-sm">CalloutAction</code> after the text holds a button or a
          link, or two. Where the callout is too narrow for both, it goes below the text.
        </p>
        <CalloutExamples section="action" />
        <CodeBlock frameworks={{ react: actionCode, astro: astroActionCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors of each tone, outline, corners, room and type are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">calloutTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={calloutProps} />
        <p className="text-sm text-muted-foreground">
          Sub-components — each forwards all native props of the element noted below.
        </p>
        <PropsTable props={subComponentProps} />
      </section>
    </div>
  )
}
