import { CollapsibleExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const collapsibleProps = [
  { name: 'defaultOpen', type: 'boolean', default: 'false', description: 'Whether it starts open. In Astro this is `open`.' },
  { name: 'open', type: 'boolean', description: 'Whether it is open, when your own state decides. Change it in `onOpenChange`.' },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the trigger is pressed. In Astro the collapsible sends a `toggle` event with `detail.open`.',
  },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'The trigger fades and cannot be pressed.' },
  { name: 'className', type: 'string', description: 'Classes for the element around both parts.' },
]

const partProps = [
  {
    name: 'CollapsibleTrigger',
    type: 'ButtonHTMLAttributes<HTMLButtonElement>',
    description: 'The button. It brings its focus ring and nothing else, so that it can be a header, a link or a row. With `disabled` it is disabled on its own.',
  },
  {
    name: 'CollapsibleContent',
    type: 'HTMLAttributes<HTMLDivElement>',
    description: 'What opens and closes. Put your padding on an element inside it, so that it can close to nothing. Closed, it stays on the page, hidden, and keeps what was done in it.',
  },
]

const usageCode = `import { ChevronDown } from 'lucide-react'
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@refraction-ui/react'

export function ShippingAddress() {
  return (
    <Collapsible defaultOpen className="rounded-lg border bg-card">
      <CollapsibleTrigger className="group flex w-full items-center justify-between px-4 py-3 text-sm font-medium">
        Shipping address
        <ChevronDown className="size-4 transition-[rotate] group-data-[state=open]:rotate-180" />
      </CollapsibleTrigger>
      <CollapsibleContent>
        <p className="px-4 pb-4 text-sm text-muted-foreground">221 Harbour Street</p>
      </CollapsibleContent>
    </Collapsible>
  )
}`

const astroCode = `---
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@refraction-ui/astro'
---

<Collapsible open class="rounded-lg border bg-card">
  <CollapsibleTrigger class="group flex w-full items-center justify-between px-4 py-3 text-sm font-medium">
    Shipping address
    <svg
      class="size-4 transition-[rotate] group-data-[state=open]:rotate-180"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      aria-hidden="true"
    >
      <path d="m6 9 6 6 6-6" />
    </svg>
  </CollapsibleTrigger>
  <CollapsibleContent>
    <p class="px-4 pb-4 text-sm text-muted-foreground">221 Harbour Street</p>
  </CollapsibleContent>
</Collapsible>`

const ownStateCode = `const [open, setOpen] = useState(false)

<Collapsible open={open} onOpenChange={setOpen}>
  <OrderLines lines={lines.slice(0, 2)} />
  <CollapsibleContent>
    <OrderLines lines={lines.slice(2)} />
  </CollapsibleContent>
  <CollapsibleTrigger className="text-sm font-medium">
    {open ? 'Show fewer' : 'Show 3 more items'}
  </CollapsibleTrigger>
</Collapsible>`

const brandCode = `/* On :root for every collapsible, or on any element around one. */
:root {
  --rfr-collapsible-ring: hsl(var(--info));
  --rfr-collapsible-duration: 250ms;
  --rfr-collapsible-trigger-radius: 1rem;
  --rfr-collapsible-trigger-bg-hover: hsl(var(--accent));
}`

export default function CollapsiblePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Collapsible</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A button that opens and closes what belongs to it. It brings the behaviour and the motion, and takes the look
          from you. For a list of questions where one closes the other, take the Accordion.
        </p>
      </div>
      <section className="space-y-4">
        <CollapsibleExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Show more</h2>
        <p className="text-sm text-muted-foreground">
          The trigger may stand anywhere inside. Keep <code className="text-xs bg-muted px-1 rounded-sm">open</code> in
          your own state when the words on it depend on it.
        </p>
        <CollapsibleExamples section="more" />
        <CodeBlock code={ownStateCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The focus ring, the fill under the pointer, the time it takes and the fade of a disabled trigger are custom properties; everything else is
          the look of what you put in it. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">collapsibleTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={collapsibleProps} />
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">Its parts</h3>
        <PropsTable props={partProps} />
      </section>
    </div>
  )
}
