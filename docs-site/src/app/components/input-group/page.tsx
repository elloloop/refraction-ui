import { InputGroupExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const inputGroupProps = [
  {
    name: 'orientation',
    type: "'horizontal' | 'vertical'",
    default: "'horizontal'",
    description: 'A row or a column. Give `InputGroupAddon` and `InputGroupButton` in it the same one.',
  },
  { name: 'aria-label', type: 'string', description: 'Name of the group, for one with more than one input.' },
  { name: 'className', type: 'string', description: 'Classes for the `<div>`, which takes its other attributes too.' },
]

const partProps = [
  { name: 'InputGroupText', type: '<span>', description: 'Words that read on into the input, such as `$` or `https://`.' },
  { name: 'InputGroupAddon', type: '<div>', description: 'A part with a fill of its own, for an icon, a unit or a checkbox.' },
  { name: 'InputGroupButton', type: '<button>', description: 'A button. It sends no form unless you set `type="submit"`.' },
]

const usageCode = `import { Input, InputGroup, InputGroupAddon, InputGroupText } from '@refraction-ui/react'

export function Price() {
  return (
    <div>
      <label htmlFor="price">Price</label>
      <InputGroup>
        <InputGroupText>$</InputGroupText>
        <Input id="price" inputMode="decimal" defaultValue="24.00" />
        <InputGroupAddon>per person</InputGroupAddon>
      </InputGroup>
    </div>
  )
}`

const astroCode = `---
import { Input, InputGroup, InputGroupAddon, InputGroupText } from '@refraction-ui/astro'
---

<label for="price">Price</label>
<InputGroup>
  <InputGroupText>$</InputGroupText>
  <Input id="price" inputmode="decimal" value="24.00" />
  <InputGroupAddon>per person</InputGroupAddon>
</InputGroup>`

const buttonCode = `<InputGroup>
  <Input aria-label="Email" type="email" placeholder="you@example.com" />
  <InputGroupButton type="submit">Subscribe</InputGroupButton>
</InputGroup>`

const brandCode = `/* Once for the whole app, or on any element around some input groups. */
:root {
  --rfr-input-group-radius: 999px;
  --rfr-input-group-border: hsl(var(--foreground));
  --rfr-input-group-shadow: none;
  --rfr-input-group-addon-bg: transparent;
  --rfr-input-group-button-bg: hsl(var(--primary));
  --rfr-input-group-button-fg: hsl(var(--primary-foreground));
}`

export default function InputGroupPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Input Group</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          An input with words, an icon or a button joined to it, in one frame. It shows what belongs in the field, such as
          a currency, a unit or the rest of an address.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Words and icons</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>InputGroupText</code> reads on into the input. <code className={code}>InputGroupAddon</code> is a part with a fill of its own.
        </p>
        <InputGroupExamples section="addons" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a button</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>InputGroupButton</code> is as high as the input. A button with only an icon needs an <code className={code}>aria-label</code>.
        </p>
        <InputGroupExamples section="buttons" />
        <CodeBlock code={buttonCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          The whole frame takes the state of the input in it: right, wrong or switched off.
        </p>
        <InputGroupExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One above the other</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>orientation=&quot;vertical&quot;</code> the parts are stacked. Give buttons and addons in it the same
          orientation.
        </p>
        <InputGroupExamples section="vertical" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The group draws the outline, the corners and the focus ring, so an input inside gives up its own. They are
          custom properties, and each one left out follows the theme; <code className={code}>inputGroupTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">InputGroup props</h2>
        <PropsTable props={inputGroupProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Parts</h2>
        <PropsTable props={partProps} />
      </section>
    </div>
  )
}
