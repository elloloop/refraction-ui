import { PasswordInputExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const passwordInputProps = [
  { name: 'validationState', type: "'valid' | 'invalid'", description: 'Colours the outline. `valid` adds a check; `invalid` also sets `aria-invalid`.' },
  { name: 'leadingIcon', type: 'ReactNode', description: 'An icon before the text, such as a lock. In Astro this is the slot leadingIcon.' },
  { name: 'revealLabel', type: 'string', default: "'Show password'", description: 'What the eye is called while the password is hidden.' },
  { name: 'hideLabel', type: 'string', default: "'Hide password'", description: 'What the eye is called while the password is shown.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Height and text size, as on Input.' },
  { name: 'minLength', type: 'number', description: 'The least number of characters, which the browser checks when the form is sent. Every other attribute of an input works too.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Turns the field off, and the eye with it.' },
  { name: 'readOnly', type: 'boolean', default: 'false', description: 'The password cannot be changed. The eye still works, so a saved one can be looked at.' },
  { name: 'placeholder', type: 'string', description: 'Placeholder text.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes applied to the input.' },
]

const usageCode = `import { PasswordInput } from '@refraction-ui/react'

export function NewPassword() {
  return (
    <div className="space-y-1.5">
      <label htmlFor="new-password" className="text-sm font-medium">New password</label>
      <PasswordInput
        id="new-password"
        name="password"
        autoComplete="new-password"
        placeholder="Enter password"
        minLength={12}
        aria-describedby="new-password-hint"
      />
      <p id="new-password-hint" className="text-xs text-muted-foreground">
        At least 12 characters.
      </p>
    </div>
  )
}`

const astroUsageCode = `---
import { PasswordInput } from '@refraction-ui/astro'
---

<div class="space-y-1.5">
  <label for="new-password" class="text-sm font-medium">New password</label>
  <PasswordInput
    id="new-password"
    name="password"
    autocomplete="new-password"
    placeholder="Enter password"
    minlength={12}
    aria-describedby="new-password-hint"
  />
  <p id="new-password-hint" class="text-xs text-muted-foreground">
    At least 12 characters.
  </p>
</div>`

const brandCode = `/* Once for the whole app, or on any element around some password inputs. */
:root {
  /* The field is an input. */
  --rfr-input-radius: var(--radius-pill);
  --rfr-input-height: 3rem;
  --rfr-input-padding-x: 1.25rem;

  /* The eye. */
  --rfr-password-input-toggle-fg: hsl(var(--foreground));
  --rfr-password-input-toggle-radius: var(--radius-pill);
}`

export default function PasswordInputPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Password Input</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A password field with an eye that shows what was typed and hides it again. In every other way it is
          an input, and takes the same props.
        </p>
      </div>

      {/* Live Example — first */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">Press the eye to see the password, and again to hide it.</p>
        <PasswordInputExamples section="basic" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      {/* Code */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      {/* Validation */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With validation</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">validationState</code> colours the outline and adds a
          check when the password is good. Say in words what is wrong, below the field.
        </p>
        <PasswordInputExamples section="validation" />
      </section>

      {/* Reveal toggle */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own words for the eye</h2>
        <p className="text-sm text-muted-foreground">
          A screen reader says &quot;Show password&quot; or &quot;Hide password&quot;. Set{' '}
          <code className="text-xs bg-muted px-1 rounded">revealLabel</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">hideLabel</code> for another secret or another language.
        </p>
        <PasswordInputExamples section="reveal" />
      </section>

      {/* Sizes */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes and disabled</h2>
        <p className="text-sm text-muted-foreground">
          The three sizes of Input, one with an icon before the text, one that is only read, whose eye still
          works, and one that is switched off.
        </p>
        <PasswordInputExamples section="sizes" />
      </section>

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The field follows the custom properties of Input; the eye has its own, which{' '}
          <code className="text-xs bg-muted px-1 rounded">passwordInputTokens</code> lists.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      {/* Props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={passwordInputProps} />
      </section>
    </div>
  )
}
