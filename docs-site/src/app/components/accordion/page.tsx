import { AccordionExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'
import { FrameworkTabs } from '@/components/framework-tabs'

const accordionProps = [
  {
    name: 'type',
    type: "'single' | 'multiple'",
    default: "'single'",
    description: 'Whether one item can be open at a time, or any number.',
  },
  {
    name: 'defaultValue',
    type: 'string | string[]',
    description: 'The item open from the start, or a list of them with `type="multiple"`.',
  },
  {
    name: 'collapsible',
    type: 'boolean',
    default: 'true',
    description: 'With `type="single"`: whether a click on the open item closes it again. With `false`, one item stays open until another is.',
  },
  {
    name: 'headingLevel',
    type: 'number',
    default: '3',
    description: 'The level of the headings, from 1 to 6. One more than the heading above the accordion.',
  },
  {
    name: 'value',
    type: 'string | string[]',
    description: 'The open item, or items, when your own state decides. Use it with `onValueChange`. React only.',
  },
  {
    name: 'onValueChange',
    type: '(value: string | string[]) => void',
    description: 'Called with the open item, or items, after each change. In Astro, listen for the `change` event instead.',
  },
]

const itemProps = [
  {
    name: 'value',
    type: 'string',
    description: 'Required. Names the item in `defaultValue`, `value` and `onValueChange`.',
  },
]

const triggerProps = [
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'The item keeps its place and cannot be opened or closed.',
  },
]

/** The same in React and Astro. */
const multipleCode = `<Accordion type="multiple" defaultValue={['email', 'phone']}>
  <AccordionItem value="email">
    <AccordionTrigger>Email</AccordionTrigger>
    <AccordionContent>A summary every Monday, and nothing in between.</AccordionContent>
  </AccordionItem>
  <AccordionItem value="phone">
    <AccordionTrigger>Phone</AccordionTrigger>
    <AccordionContent>Mentions and direct messages, from 9 am to 6 pm.</AccordionContent>
  </AccordionItem>
  <AccordionItem value="sms">
    <AccordionTrigger disabled>Text messages</AccordionTrigger>
    <AccordionContent>Part of the Team plan.</AccordionContent>
  </AccordionItem>
</Accordion>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-accordion-gap: 0.5rem;
  --rfr-accordion-border: transparent;
  --rfr-accordion-item-bg: hsl(var(--primary-soft));
  --rfr-accordion-item-radius: 1rem;
  --rfr-accordion-trigger-radius: 1rem;
  --rfr-accordion-trigger-padding-x: 1rem;
}`

export default function AccordionPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Accordion</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Headings in a list, each of which opens the text below it. For questions and answers, settings and anything
          else that few people read in full.
        </p>
      </div>

      <FrameworkTabs />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Preview</h2>
        <AccordionExamples section="single" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock
          frameworks={{
            react: `import { Accordion, AccordionItem, AccordionTrigger, AccordionContent } from '@refraction-ui/react'

export function Questions() {
  return (
    <Accordion>
      <AccordionItem value="item-1">
        <AccordionTrigger>Can I cancel at any time?</AccordionTrigger>
        <AccordionContent>Yes. Nothing is charged after that.</AccordionContent>
      </AccordionItem>
      <AccordionItem value="item-2">
        <AccordionTrigger>Where is my data kept?</AccordionTrigger>
        <AccordionContent>In the region you choose for the workspace.</AccordionContent>
      </AccordionItem>
    </Accordion>
  )
}`,
            astro: `---
import { Accordion, AccordionItem, AccordionTrigger, AccordionContent } from '@refraction-ui/astro'
---

<Accordion defaultValue="item-1" id="questions">
  <AccordionItem value="item-1">
    <AccordionTrigger>Can I cancel at any time?</AccordionTrigger>
    <AccordionContent>Yes. Nothing is charged after that.</AccordionContent>
  </AccordionItem>
  <AccordionItem value="item-2">
    <AccordionTrigger>Where is my data kept?</AccordionTrigger>
    <AccordionContent>In the region you choose for the workspace.</AccordionContent>
  </AccordionItem>
</Accordion>

<script>
  // The open item, or a list of them when there may be several.
  document.querySelector('#questions')?.addEventListener('change', (event) => {
    console.log((event as CustomEvent).detail.value)
  })
</script>`,
          }}
        />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Several open at once</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">type=&quot;multiple&quot;</code> each item opens and closes
          on its own. A disabled one stays in the list and cannot be opened.
        </p>
        <AccordionExamples section="multiple" />
        <CodeBlock frameworks={{ react: multipleCode, astro: multipleCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one element. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">accordionTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">Accordion</h3>
        <PropsTable props={accordionProps} />
        <h3 className="text-sm font-semibold text-foreground">AccordionItem</h3>
        <PropsTable props={itemProps} />
        <h3 className="text-sm font-semibold text-foreground">AccordionTrigger</h3>
        <PropsTable props={triggerProps} />
      </section>
    </div>
  )
}
