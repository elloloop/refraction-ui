import { CardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const cardProps = [
  { name: 'variant', type: "'default' | 'subtle' | 'tertiary'", default: "'default'", description: 'The tone: raised from the page, flat, or tinted in the second accent.' },
  { name: 'padding', type: "'none' | 'default' | 'compact'", default: "'none'", description: 'Built-in inner padding: the card padding of the theme, or two thirds of it. Leave as none when composing CardHeader/CardContent/CardFooter, which carry their own.' },
  { name: 'CardTitle as', type: "'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'", default: "'h3'", description: 'Heading level of CardTitle, to fit the page outline.' },
  { name: 'CardTitle size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Text size of CardTitle, whatever its heading level.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes for the card container.' },
  { name: 'children', type: 'ReactNode', description: 'CardHeader, CardContent, CardFooter compound components.' },
  { name: 'asChild', type: 'boolean', default: 'false', description: 'Gives the look to the one element inside, such as an `<a>` for a card that is a link, instead of a `<div>`.' },
]

const usageCode = `import {
  Button,
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from '@refraction-ui/react'

export function InviteCard() {
  return (
    <Card>
      <CardHeader>
        <CardTitle>Invite your team</CardTitle>
        <CardDescription>People you invite can see and edit every board.</CardDescription>
      </CardHeader>
      <CardContent>
        <p className="text-sm">3 of 10 seats are left. An invitation stays valid for 7 days.</p>
      </CardContent>
      <CardFooter>
        <Button size="sm">Send invitations</Button>
        <Button size="sm" variant="ghost">Not now</Button>
      </CardFooter>
    </Card>
  )
}

// A card that is a link:
//   <Card asChild padding="default"><a href="/billing">…</a></Card>`

const astroCode = `---
import {
  Button,
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
  cardVariants,
} from '@refraction-ui/astro'
---

<Card>
  <CardHeader>
    <CardTitle>Invite your team</CardTitle>
    <CardDescription>People you invite can see and edit every board.</CardDescription>
  </CardHeader>
  <CardContent>
    <p class="text-sm">3 of 10 seats are left. An invitation stays valid for 7 days.</p>
  </CardContent>
  <CardFooter>
    <Button size="sm">Send invitations</Button>
    <Button size="sm" variant="ghost">Not now</Button>
  </CardFooter>
</Card>

<!-- A card that is a link -->
<a href="/billing" class={cardVariants({ padding: 'default' })}>
  <CardTitle size="sm">Billing</CardTitle>
  <CardDescription>Your plan, the cards you pay with and past invoices.</CardDescription>
</a>`

const brandCode = `/* On :root for every card, or on one element for the cards inside it. */
:root {
  --rfr-card-radius: 0px;
  --rfr-card-border: hsl(var(--foreground));
  --rfr-card-border-width: 2px;
  --rfr-card-shadow: 6px 6px 0 hsl(var(--foreground));
  --rfr-card-padding: 1.25rem;
  --rfr-card-title-font-size: 1.125rem;
  --rfr-card-title-font-weight: 800;
}

/* cardTokens, exported beside Card, lists every property and its fallback. */`

export default function CardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Card</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A container with header, content, and footer sections. Compound component with CardTitle and CardDescription.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Examples</h2>
        <p className="text-sm text-muted-foreground">Two cards, each with a header, content and a footer.</p>
        <CardExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Tones</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">subtle</code> lies flat, for content that matters less;{' '}
          <code className="text-xs bg-muted px-1 rounded">tertiary</code> is tinted in the second accent of the theme.
        </p>
        <CardExamples section="tones" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A card that is a link</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">asChild</code> the card becomes your own link or
          button. Only then does it answer to the pointer and show a focus ring.
        </p>
        <CardExamples section="link" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every color, corner, line, shadow, size and room of a card is a custom property. What you do not
          set follows the theme.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={cardProps} />
      </section>
    </div>
  )
}
