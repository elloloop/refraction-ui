import { FieldExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const fieldProps = [
  {
    name: 'label',
    type: 'React.ReactNode',
    description: 'The visible label. It is also the control’s accessible name.',
  },
  {
    name: 'children',
    type: 'React.ReactNode | ((control: FieldControlProps) => React.ReactNode)',
    description:
      'The control. A single element gets an id (its own, or a generated one) and is described by the hint or the error. Pass a function for a control nested inside a wrapper: it receives `{ id, aria-describedby, aria-invalid, aria-required }` to spread onto the control.',
  },
  {
    name: 'hint',
    type: 'React.ReactNode',
    description: 'Helper copy under the control. Its id is `<control id>-hint`.',
  },
  {
    name: 'error',
    type: 'React.ReactNode',
    description:
      'What is wrong with the value. It takes the place of the hint, marks the control as invalid and is read out when it appears. Its id is `<control id>-error`. `false` and `\'\'` are no error.',
  },
  {
    name: 'required',
    type: 'boolean',
    default: 'false',
    description:
      'Marks the label with an asterisk and sets `aria-required` on the control. It checks nothing: that is up to the form.',
  },
  {
    name: 'optional',
    type: 'boolean',
    default: 'false',
    description: 'Says after the label that the field may stay empty. A `required` field never says so.',
  },
  {
    name: 'optionalLabel',
    type: 'string',
    default: "'(optional)'",
    description: 'The words `optional` shows, for another language.',
  },
  {
    name: 'htmlFor',
    type: 'string',
    description:
      'The id of the control the label names, when the control is not the direct child. The child is then left untouched. Required in Astro, where a group such as a radio group also takes `aria-labelledby="<id>-label"`.',
  },
  {
    name: 'layout',
    type: "'stacked' | 'inline' | 'horizontal'",
    default: "'stacked'",
    description:
      '`stacked` puts the label above the control; `inline` puts it after a checkbox or switch; `horizontal` puts the label and the hint at the start of a row and the control at its end. A control that finds no room there goes below the words.',
  },
  {
    name: 'labelTone',
    type: "'default' | 'eyebrow'",
    default: "'default'",
    description: 'A regular form label, or a small uppercase eyebrow for dense filter rows and toolbars.',
  },
  {
    name: 'grow',
    type: 'boolean',
    default: 'false',
    description: 'Grow to fill spare room in a wrapping flex row.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the root element.',
  },
]

const usageCode = `import { useState } from 'react'
import { Button, Checkbox, Field, Input, Switch } from '@refraction-ui/react'

export function Settings() {
  const [digest, setDigest] = useState(true)
  const [archived, setArchived] = useState(false)
  const [visible, setVisible] = useState(false)
  const [email, setEmail] = useState('')
  const [error, setError] = useState('')

  return (
    <>
      {/* The error takes the place of the hint, tied to the control. */}
      <Field label="Email" required hint="We only use it to send sign-in links." error={error}>
        <Input
          type="email"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
          onBlur={() => setError(email ? '' : 'Enter your email.')}
        />
      </Field>

      <Field label="Phone" optional>
        <Input type="tel" />
      </Field>

      <Field label="Show archived projects" layout="inline">
        <Checkbox checked={archived} onCheckedChange={setArchived} />
      </Field>

      {/* A row of a settings list. */}
      <Field label="Weekly digest" hint="Every Monday morning." layout="horizontal">
        <Switch checked={digest} onCheckedChange={setDigest} />
      </Field>

      {/* A control inside a wrapper: spread the props onto it. */}
      <Field label="Password" hint="At least 12 characters.">
        {(control) => (
          <div className="flex gap-2">
            <Input type={visible ? 'text' : 'password'} {...control} />
            <Button variant="outline" onClick={() => setVisible(!visible)}>
              {visible ? 'Hide' : 'Show'}
            </Button>
          </div>
        )}
      </Field>
    </>
  )
}`

const astroUsageCode =
  "---\nimport { Field, Input } from '@refraction-ui/astro'\n---\n\n<!-- In Astro you give the input its id, and name the hint after it. -->\n<Field label=\"Email\" htmlFor=\"email\" hint=\"We only use it to send sign-in links.\">\n  <Input id=\"email\" type=\"email\" aria-describedby=\"email-hint\" />\n</Field>\n\n<!-- With an error, name that instead. -->\n<Field label=\"Password\" htmlFor=\"password\" required error=\"Use 12 characters or more.\">\n  <Input id=\"password\" type=\"password\" required aria-invalid=\"true\" aria-describedby=\"password-error\" />\n</Field>"

const brandCode = `/* Once for the whole app, or on any element around some fields. */
:root {
  --rfr-field-label-font-size: 1rem;
  --rfr-field-label-font-weight: 700;
  --rfr-field-hint-fg: hsl(var(--foreground));
  --rfr-field-required-fg: hsl(var(--foreground));
  --rfr-field-gap: 0.625rem;
}`

export default function FieldPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Field</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A labelled form control with a hint or an error. It works with any
          control and any form library, or none: the label names the control by
          id and the words under it describe it, so a control with its own
          buttons keeps a clean accessible name. For forms bound to react-hook-form, use the
          Form component instead.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Stacked</h2>
        <p className="text-sm text-muted-foreground">
          The label sits above the control. The hint below it becomes the
          control’s description, read after its name.
        </p>
        <FieldExamples section="stacked" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Errors, required and optional</h2>
        <p className="text-sm text-muted-foreground">
          Give <code className="text-xs bg-muted px-1 rounded-sm">error</code> what is
          wrong, and it takes the place of the hint, so nothing below it moves. The
          control turns invalid, and a screen reader says the error with it. Mark the
          rarer kind of field:{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">required</code> adds an
          asterisk, <code className="text-xs bg-muted px-1 rounded-sm">optional</code>{' '}
          the word. Correct the address and the hint comes back.
        </p>
        <FieldExamples section="error" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Inline</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">layout=&quot;inline&quot;</code>{' '}
          the label follows a checkbox or switch, and clicking it toggles the
          control. A hint lines up under the label.
        </p>
        <FieldExamples section="inline" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A list of settings</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">layout=&quot;horizontal&quot;</code>{' '}
          puts the label and the hint at the start of a row and the control at its
          end. Where the field itself is narrow, a control that no longer fits beside
          the words goes below them; a switch still fits on a phone.
        </p>
        <FieldExamples section="horizontal" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Filter row</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">labelTone=&quot;eyebrow&quot;</code>{' '}
          gives a compact caption for dense rows, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">grow</code> lets one field
          take the spare room as the row wraps.
        </p>
        <FieldExamples section="row" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Nested control</h2>
        <p className="text-sm text-muted-foreground">
          When the control sits inside a wrapper, pass a function as the child
          and spread what it receives onto the control. Alternatively pass{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">htmlFor</code> with the
          control’s id and set its{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">aria-describedby</code>{' '}
          to <code className="text-xs bg-muted px-1 rounded-sm">&lt;id&gt;-hint</code>,
          or to <code className="text-xs bg-muted px-1 rounded-sm">&lt;id&gt;-error</code>{' '}
          while there is an error.
        </p>
        <FieldExamples section="nested" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, size and gap follows the theme until you set its custom property. The export{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">fieldTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={fieldProps} />
      </section>
    </div>
  )
}
