import { FormExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const formProps = [
  {
    name: 'Form',
    type: 'FormProvider',
    description:
      'Shares the form with the parts inside it. Spread the result of `useForm()` into it. It draws no element, so put your own `<form>` inside.',
  },
  {
    name: 'FormField',
    type: 'ControllerProps',
    description:
      'Connects one value to its control. Takes `control`, `name`, `rules` and a `render` function that gets the `field` to spread on the control.',
  },
  {
    name: 'FormItem',
    type: 'HTMLAttributes<HTMLDivElement> & { required?: boolean; optional?: boolean; optionalLabel?: string }',
    description:
      'Stacks the parts of one field and gives them the id they share. `required` puts an asterisk after the label and tells a screen reader; `optional` says after it that the field may stay empty, in the words of `optionalLabel`.',
  },
  {
    name: 'FormLabel',
    type: 'LabelHTMLAttributes<HTMLLabelElement>',
    description: 'The label, tied to the control. `--rfr-form-label-fg-invalid` gives it a colour of its own while the value is not valid.',
  },
  {
    name: 'FormControl',
    type: 'HTMLAttributes<HTMLElement>',
    description:
      'Wraps exactly one control and sets its `id`, `aria-describedby`, `aria-invalid` and `aria-required`. It names the description and the message only while they are there. Adds no element.',
  },
  {
    name: 'FormDescription',
    type: 'HTMLAttributes<HTMLParagraphElement>',
    description: 'Help under the control, read out with it.',
  },
  {
    name: 'FormMessage',
    type: 'HTMLAttributes<HTMLParagraphElement>',
    description: 'The error of the field, or its children while there is none. Draws nothing when both are empty.',
  },
  {
    name: 'FormError',
    type: 'HTMLAttributes<HTMLDivElement>',
    description:
      'What went wrong with the whole form: the message of `setError(\'root\', …)`, or its children while there is none. Read out as it appears. Draws nothing when both are empty.',
  },
  {
    name: 'useFormField',
    type: '() => { id, name, formItemId, formDescriptionId, formMessageId, error, invalid }',
    description: 'The ids and the error of the field around it, for a part of your own.',
  },
]

const usageCode = `import { Button, Input } from '@refraction-ui/react'
import { signUp } from './account'
import {
  Form,
  FormField,
  FormItem,
  FormLabel,
  FormControl,
  FormDescription,
  FormMessage,
  useForm,
} from '@refraction-ui/react/form'

export function SignUpForm() {
  const form = useForm({ defaultValues: { email: '' } })

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(({ email }) => signUp(email))} className="grid gap-5">
        <FormField
          control={form.control}
          name="email"
          rules={{ required: 'Enter your email.' }}
          render={({ field }) => (
            <FormItem>
              <FormLabel>Email</FormLabel>
              <FormControl>
                <Input type="email" {...field} />
              </FormControl>
              <FormDescription>We send your receipts here.</FormDescription>
              <FormMessage />
            </FormItem>
          )}
        />
        <Button type="submit">Sign up</Button>
      </form>
    </Form>
  )
}`

const brandCode = `/* Once for the whole app, or on any element around some forms. */
:root {
  --rfr-form-gap: 0.625rem;
  --rfr-form-label-font-weight: 700;
  --rfr-form-label-fg-invalid: hsl(var(--foreground));
  --rfr-form-message-font-size: 0.875rem;
}`

export default function FormPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Form</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          The parts of a field: label, control, help and error, tied together for screen readers. Any control becomes a
          labelled field that says what is wrong with its value.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A whole form</h2>
        <p className="text-sm text-muted-foreground">
          Every field has the same parts, whatever its control: a label, the control, help if it needs some, and its
          error. Send it empty to see the errors.
        </p>
        <FormExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Validation</h2>
        <p className="text-sm text-muted-foreground">
          Give <code className="text-xs bg-muted px-1 rounded-sm">FormField</code> the <code className="text-xs bg-muted px-1 rounded-sm">rules</code> of its
          value. <code className="text-xs bg-muted px-1 rounded-sm">FormMessage</code> says what is wrong, and
          the control shows it too. Correct the address and the error goes. For what is wrong with the form as a whole,
          such as an answer of your server, call{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">form.setError(&apos;root&apos;, …)</code>:{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">FormError</code> shows it, and the next attempt takes it away.
        </p>
        <FormExamples section="validation" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <p className="text-sm text-muted-foreground">
          Form keeps its values with <code className="text-xs bg-muted px-1 rounded-sm">react-hook-form</code>, which you install beside it.
        </p>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react react-hook-form' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, size and gap follows the theme until you set its custom property. The export{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">formTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Parts</h2>
        <PropsTable props={formProps} />
      </section>
    </div>
  )
}
