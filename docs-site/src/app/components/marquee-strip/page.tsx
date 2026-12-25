import { MarqueeStripExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const marqueeStripProps = [
  {
    name: 'label',
    type: 'string',
    description: 'A small heading before the items. A strip that scrolls does not show it.',
  },
  {
    name: 'items',
    type: 'string[]',
    description: 'The words to show, in order.',
  },
  {
    name: 'scroll',
    type: 'boolean',
    default: 'false',
    description:
      'Moves the items from one end to the other, over and over. They stop under the pointer, and stand still for someone who asked for less motion.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the container.',
  },
]

const usageCode = `import { MarqueeStrip } from '@refraction-ui/react'

// Stands still, with a label
export function Stockists() {
  return (
    <MarqueeStrip
      label="Poured at"
      items={['Harbour Kitchen', 'Café Lumen', 'The Long Table']}
    />
  )
}

// Moves
export function Cities() {
  return (
    <MarqueeStrip
      scroll
      items={['Lisbon', 'Copenhagen', 'Kyoto', 'Montréal', 'Cape Town']}
    />
  )
}`

const astroUsageCode = `---
import { MarqueeStrip } from '@refraction-ui/astro'
---

<MarqueeStrip label="Poured at" items={['Harbour Kitchen', 'Café Lumen', 'The Long Table']} />
<MarqueeStrip scroll items={['Lisbon', 'Copenhagen', 'Kyoto', 'Montréal', 'Cape Town']} />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-marquee-strip-bg: hsl(var(--primary));
  --rfr-marquee-strip-fg: hsl(var(--primary-foreground));
  --rfr-marquee-strip-gap: 2.5rem;
  --rfr-marquee-strip-duration: 20s;
}`

export default function MarqueeStripPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Marquee Strip</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A band across the page with a row of names or topics, which stands still or moves
          slowly from one end to the other.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Static strip</h2>
        <p className="text-sm text-muted-foreground">
          The items follow the label, and go on to the next line where they do not fit.
        </p>
        <MarqueeStripExamples section="static" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Scrolling</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded">scroll</code> to
          keep the items moving. They stop under the pointer, and wrap like a
          static strip for someone who asked for less motion. Screen readers
          read them once.
        </p>
        <MarqueeStripExamples section="scrolling" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Many items</h2>
        <p className="text-sm text-muted-foreground">
          A long list wraps, so nothing is cut off or hidden.
        </p>
        <MarqueeStripExamples section="concept-tags" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The band, the text, the room and the pace are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">marqueeStripTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={marqueeStripProps} />
      </section>
    </div>
  )
}
