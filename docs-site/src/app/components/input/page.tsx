import { InputExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const inputProps = [
  {
    name: 'type',
    type: 'string',
    default: "'text'",
    description: 'What is typed: `email`, `password`, `number`, `tel`, `url`, `search` or any other type of an `<input>`.',
  },
  {
    name: 'size',
    type: "'sm' | 'default' | 'lg'",
    default: "'default'",
    description:
      'Height and text size. On a touch screen the text is never under 16 pixels, or a phone would zoom in; `--input-touch-font-size` sets another least size.',
  },
  {
    name: 'leadingIcon',
    type: 'React.ReactNode',
    description: 'An icon in front of the text. In Astro it is the slot `leadingIcon`.',
  },
  {
    name: 'trailingIcon',
    type: 'React.ReactNode',
    description: 'An icon at the end, after the check mark of a valid input. In Astro it is the slot `trailingIcon`. A button there belongs in an `InputGroup`.',
  },
  {
    name: 'validationState',
    type: "'valid' | 'invalid'",
    description: 'Colors the outline and tells screen readers. `valid` adds a check mark.',
  },
  { name: 'aria-invalid', type: 'boolean', description: 'Looks the same as `invalid`, and wins over `validationState`.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Cannot be used at all.' },
  { name: 'readOnly', type: 'boolean', default: 'false', description: 'Can be selected and copied, not changed. In Astro `readonly`.' },
  { name: 'required', type: 'boolean', default: 'false', description: 'The form is not sent while it is empty. Looks no different.' },
  { name: 'className', type: 'string', description: 'Classes for the `<input>`, which takes its other attributes too.' },
]

const usageCode = `import { Input } from '@refraction-ui/react'

export function BillingEmail({ error }: { error?: string }) {
  return (
    <div>
      <label htmlFor="billing" className="mb-1.5 block text-sm font-medium">
        Billing email
      </label>
      <Input
        id="billing"
        name="billing"
        type="email"
        placeholder="ada@example.com"
        validationState={error ? 'invalid' : undefined}
        aria-describedby={error ? 'billing-error' : undefined}
      />
      {error && (
        <p id="billing-error" className="mt-1.5 text-xs text-destructive-text">
          {error}
        </p>
      )}
    </div>
  )
}`

const astroCode = `---
import { Input } from '@refraction-ui/astro'
---

<label for="billing" class="mb-1.5 block text-sm font-medium">Billing email</label>
<Input id="billing" name="billing" type="email" placeholder="ada@example.com" />

<label for="search" class="mb-1.5 mt-5 block text-sm font-medium">Search</label>
<Input id="search" type="search">
  <svg slot="leadingIcon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
    <circle cx="11" cy="11" r="7" />
    <path d="m20 20-4-4" />
  </svg>
</Input>`

const brandCode = `/* Once for the whole app, or on any element around some inputs. */
:root {
  --rfr-input-radius: 0;
  --rfr-input-height: 3rem;
  --rfr-input-padding-x: 1rem;
  --rfr-input-border: hsl(var(--foreground));
  --rfr-input-border-hover: hsl(var(--primary));
  --rfr-input-ring: hsl(var(--primary));
  --rfr-input-shadow: none;
}`

export default function InputPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Input</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One line of text that people type: a name, an email address, a number. It shows when the text is right or wrong,
          and can have an icon on either side.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In a form</h2>
        <p className="text-sm text-muted-foreground">
          Put a name above it and any help or error right below it.
        </p>
        <InputExamples section="form" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          Small is for toolbars, large for a field that stands alone. An icon goes in <code className={code}>leadingIcon</code> or{' '}
          <code className={code}>trailingIcon</code>.
        </p>
        <InputExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Types</h2>
        <p className="text-sm text-muted-foreground">
          The type gives a phone the right keyboard and lets the browser fill in and check what is typed.
        </p>
        <InputExamples section="types" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled and read-only</h2>
        <p className="text-sm text-muted-foreground">
          Text that is only there to be read keeps its full color. A disabled input is faded.
        </p>
        <InputExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, height, type and shadow are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>inputTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={inputProps} />
      </section>
    </div>
  )
}
