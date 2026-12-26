import Link from 'next/link'
import { CarouselExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const slidesProps = [
  {
    name: 'type',
    type: "'slides'",
    description: 'Pages that slide from side to side. Without it the carousel is a list of panels: see the end of this page.',
  },
  {
    name: 'children',
    type: 'ReactNode',
    description: 'Each child is one page, as wide as the carousel. The highest one gives all of them their height.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'What a screen reader calls the carousel.',
  },
  {
    name: 'defaultPage',
    type: 'number',
    default: '0',
    description: 'The page that is shown first, from 0.',
  },
  {
    name: 'page',
    type: 'number',
    description: 'The page that is shown, from 0. Change it to move there; that does not call `onPageChange`. React only.',
  },
  {
    name: 'onPageChange',
    type: '(page: number) => void',
    description: 'Called with the page that a reader, or the time, moved it to. In Astro the carousel sends a `change` event with `detail.page`.',
  },
  {
    name: 'showArrows',
    type: 'boolean',
    default: 'true',
    description: 'Whether there are buttons at the sides.',
  },
  {
    name: 'showIndicators',
    type: 'boolean',
    default: 'true',
    description: 'Whether there is a dot for each page.',
  },
  {
    name: 'indicatorAlignment',
    type: "'top-start' | 'top-center' | 'top-end' | 'bottom-start' | 'bottom-center' | 'bottom-end'",
    default: "'bottom-center'",
    description: 'Where the dots stand.',
  },
  {
    name: 'autoPlay',
    type: 'boolean',
    default: 'false',
    description: 'Moves on by itself. It waits while the pointer is over it or the focus in it, and stays still for someone who asked for less motion.',
  },
  {
    name: 'autoPlayInterval',
    type: 'number',
    default: '4000',
    description: 'The time between two of those moves, in milliseconds.',
  },
  {
    name: 'previousLabel',
    type: 'string',
    default: "'Previous'",
    description: 'Name of the button to the page before.',
  },
  {
    name: 'nextLabel',
    type: 'string',
    default: "'Next'",
    description: 'Name of the button to the page after.',
  },
  {
    name: 'pageLabel',
    type: '(page: number) => string',
    default: "'Page 1'",
    description: 'What a screen reader calls a page, counted from 1. In Astro it is a text with `{page}` in it for the number.',
  },
]

const panelsProps = [
  {
    name: 'type',
    type: "'single' | 'multiple'",
    default: "'single'",
    description: '`single` keeps one panel open at a time; `multiple` lets any number be open.',
  },
  {
    name: 'collapsible',
    type: 'boolean',
    default: 'true',
    description: 'With `single`: whether the open panel can be closed again.',
  },
  {
    name: 'defaultValue',
    type: 'string | string[]',
    description: 'Uncontrolled initial open item(s). Use a string for `single`, an array for `multiple`.',
  },
  {
    name: 'value',
    type: 'string | string[]',
    description: 'Controlled open item(s). Pair with `onValueChange`.',
  },
  {
    name: 'onValueChange',
    type: '(value: string | string[]) => void',
    description: 'Called whenever the open item(s) change.',
  },
]

const itemProps = [
  {
    name: 'CarouselItem.value',
    type: 'string',
    description: 'Required unique identifier used to track the item’s open state.',
  },
  {
    name: 'CarouselTrigger',
    type: 'button',
    description: 'Clickable header that toggles its parent item, with an arrow that turns. An `onClick` of your own runs first; `event.preventDefault()` in it keeps the item as it is.',
  },
  {
    name: 'CarouselContent',
    type: 'div',
    description: 'Collapsible body shown only when the item is open (hidden via the `hidden` attribute otherwise).',
  },
]

const usageCode = `import { Carousel } from '@refraction-ui/react'

export function Tour() {
  return (
    <Carousel type="slides" aria-label="Tour" onPageChange={(page) => console.log(page)}>
      <img src="/harbour.jpg" alt="Boats in the harbour at dawn" />
      <img src="/market.jpg" alt="Stalls of the fish market" />
      <img src="/lighthouse.jpg" alt="The lighthouse from the east pier" />
    </Carousel>
  )
}`

const astroUsageCode = `---
import { Carousel } from '@refraction-ui/astro'
---

<!-- Each element in it is a page. -->
<Carousel type="slides" aria-label="Tour" id="tour">
  <img src="/harbour.jpg" alt="Boats in the harbour at dawn" />
  <img src="/market.jpg" alt="Stalls of the fish market" />
  <img src="/lighthouse.jpg" alt="The lighthouse from the east pier" />
</Carousel>

<script>
  document.getElementById('tour').addEventListener('change', (event) => {
    console.log(event.detail.page)
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-carousel-arrow-radius: var(--radius);
  --rfr-carousel-arrow-inset: 0.75rem;
  --rfr-carousel-indicator-size: 0.375rem;
  --rfr-carousel-indicator-bg-active: hsl(var(--foreground));
  --rfr-carousel-indicators-bg: transparent;
}`

export default function CarouselPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Carousel</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Pages side by side, one at a time. Swipe them, or turn them with the buttons, the dots and the arrow keys.
          Whatever is on the second page is seen by fewer people, so put nothing there that everyone needs.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Slides</h2>
        <p className="text-sm text-muted-foreground">
          Each child is a page, as wide as the carousel. With fewer than two there are no buttons and no dots.
        </p>
        <CarouselExamples section="slides" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">By itself</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">autoPlay</code> it moves on every few seconds. It waits
          while the pointer is over it or the focus in it, and stays still for someone who asked for less motion. Leave
          the dots there, so that a reader can go back.
        </p>
        <CarouselExamples section="autoplay" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The buttons, the dots and the room around them are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">carouselTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={slidesProps} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Panels</h2>
        <p className="text-sm text-muted-foreground">
          Without <code className="text-xs bg-muted px-1 rounded">type=&quot;slides&quot;</code> a carousel is a
          list of questions that open and close in place, as it has always been. An{' '}
          <Link href="/components/accordion" className="text-primary underline underline-offset-4">accordion</Link> is the
          same with a better name: use that one for new pages.
        </p>
        <CarouselExamples section="single" />
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">type=&quot;multiple&quot;</code> to let several panels stay open at once.
        </p>
        <CarouselExamples section="multiple" />
        <PropsTable props={panelsProps} />
        <p className="text-sm text-muted-foreground">Sub-components</p>
        <PropsTable props={itemProps} />
      </section>
    </div>
  )
}
