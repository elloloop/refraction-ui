import { RadioExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const radioGroupProps = [
  {
    name: 'value',
    type: 'string',
    description: 'The chosen option, when you keep it yourself. In Astro, the option chosen at first.',
  },
  {
    name: 'defaultValue',
    type: 'string',
    description: 'The option chosen at first, when the group keeps it. React only.',
  },
  {
    name: 'onValueChange',
    type: '(value: string) => void',
    description: 'Called with the new choice. In Astro, listen for `change` on the group and read `event.detail.value`.',
  },
  {
    name: 'name',
    type: 'string',
    description: 'The name a form sends the choice under.',
  },
  {
    name: 'orientation',
    type: "'vertical' | 'horizontal'",
    default: "'vertical'",
    description: 'Options one below the other, or side by side.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Turns every option off.',
  },
  {
    name: 'aria-labelledby',
    type: 'string',
    description: 'The id of the question above the group, which names it for screen readers. Without words on the page, use `aria-label`. A `Field` around the group does it by itself in React.',
  },
  {
    name: 'aria-describedby',
    type: 'string',
    description: 'The id of a hint or an error, read out after the name.',
  },
  {
    name: 'aria-invalid',
    type: 'boolean',
    description: 'Outlines the circles as wrong and says so to screen readers. Put the reason below the group and point `aria-describedby` at it.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the group.',
  },
]

const radioItemProps = [
  {
    name: 'value',
    type: 'string',
    description: 'What choosing this option stands for. No two are the same.',
  },
  {
    name: 'children',
    type: 'React.ReactNode',
    description: 'The text beside the circle. In Astro, the content of the tag.',
  },
  {
    name: 'description',
    type: 'React.ReactNode',
    description: 'Muted words below the text. In Astro a string, or a slot of this name.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Turns this option off.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the option.',
  },
]

const usageCode = `import { RadioGroup, RadioItem } from '@refraction-ui/react'

export function Delivery() {
  return (
    <RadioGroup aria-label="Delivery" name="delivery" defaultValue="standard">
      <RadioItem value="standard">Standard, 5 to 7 working days</RadioItem>
      <RadioItem value="express">Express, 2 to 3 working days</RadioItem>
      <RadioItem value="overnight">Overnight, the next working day</RadioItem>
    </RadioGroup>
  )
}`

const astroCode = `---
import { RadioGroup, RadioItem } from '@refraction-ui/astro'
---

<RadioGroup id="delivery" aria-label="Delivery" name="delivery" value="standard">
  <RadioItem value="standard">Standard, 5 to 7 working days</RadioItem>
  <RadioItem value="express">Express, 2 to 3 working days</RadioItem>
  <RadioItem value="overnight">Overnight, the next working day</RadioItem>
</RadioGroup>

<p id="chosen">standard</p>

<script>
  document.getElementById('delivery')?.addEventListener('change', (event) => {
    document.getElementById('chosen')!.textContent = (event as CustomEvent).detail.value
  })
</script>`

const descriptionCode = `<RadioItem value="team" description="The 12 people in Design can edit it.">
  Your team
</RadioItem>`

const controlledCode = `const [often, setOften] = useState('weekly')

<RadioGroup aria-label="Send me a summary" value={often} onValueChange={setOften}>
  <RadioItem value="daily">Every day</RadioItem>
  <RadioItem value="weekly">Every week</RadioItem>
  <RadioItem value="monthly">Every month</RadioItem>
</RadioGroup>`

const invalidCode = `import { Field, RadioGroup, RadioItem } from '@refraction-ui/react'

<Field label="Delivery" error="Choose how it should reach you." required>
  <RadioGroup name="delivery">
    <RadioItem value="standard">Standard, 5 to 7 working days</RadioItem>
    <RadioItem value="express">Express, 2 to 3 working days</RadioItem>
  </RadioGroup>
</Field>`

const invalidAstroCode = `---
import { Field, RadioGroup, RadioItem } from '@refraction-ui/astro'
---

<Field label="Delivery" htmlFor="delivery" error="Choose how it should reach you." required>
  <RadioGroup
    id="delivery"
    name="delivery"
    aria-labelledby="delivery-label"
    aria-describedby="delivery-error"
    aria-invalid="true"
    aria-required="true"
  >
    <RadioItem value="standard">Standard, 5 to 7 working days</RadioItem>
    <RadioItem value="express">Express, 2 to 3 working days</RadioItem>
  </RadioGroup>
</Field>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-radio-size: 1.25rem;
  --rfr-radio-dot-size: 0.625rem;
  --rfr-radio-border: hsl(var(--foreground));
  --rfr-radio-bg-checked: hsl(var(--foreground));
  --rfr-radio-dot-bg: hsl(var(--background));
  --rfr-radio-gap: 0.75rem;
}`

export default function RadioPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Radio</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A few options, all in sight, of which a person chooses one. For a long list use a select, and for more than
          one choice use checkboxes.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          The text belongs to its circle, so a press on either chooses it. Tab goes to the chosen option, and the arrow
          keys, Home and End move the choice.
        </p>
        <RadioExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a description</h2>
        <p className="text-sm text-muted-foreground">
          Put it in <code className="text-xs bg-muted px-1 rounded">description</code>. The circle stays beside the
          first line, and a press on the words chooses the option too.
        </p>
        <RadioExamples section="descriptions" />
        <CodeBlock code={descriptionCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Side by side</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">orientation=&quot;horizontal&quot;</code> for a few short
          options.
        </p>
        <RadioExamples section="horizontal" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Knowing the choice</h2>
        <p className="text-sm text-muted-foreground">
          Keep the choice yourself with <code className="text-xs bg-muted px-1 rounded">value</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">onValueChange</code>, and show what follows from it.
        </p>
        <RadioExamples section="controlled" />
        <CodeBlock code={controlledCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">
          Put <code className="text-xs bg-muted px-1 rounded">disabled</code> on one option, or on the whole group.
        </p>
        <RadioExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Invalid</h2>
        <p className="text-sm text-muted-foreground">
          Put the group in a field and give that the error: it names the group, says below it what is missing, and
          outlines the circles. Without a field, set{' '}
          <code className="text-xs bg-muted px-1 rounded">aria-invalid</code> on the group.
        </p>
        <RadioExamples section="invalid" />
        <CodeBlock frameworks={{ react: invalidCode, astro: invalidAstroCode }} />
      </section>

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Circle, dot, outline, text and the room between them are custom properties. What you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">radioTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">RadioGroup props</h2>
        <PropsTable props={radioGroupProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">RadioItem props</h2>
        <PropsTable props={radioItemProps} />
      </section>
    </div>
  )
}
