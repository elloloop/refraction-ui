import * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Form,
  FormControl,
  FormDescription,
  FormError,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
  useForm,
} from '@refraction-ui/react-form'
import { Button } from '@refraction-ui/react-button'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { Input } from '@refraction-ui/react-input'
import { Textarea } from '@refraction-ui/react-textarea'

const meta: Meta<typeof Form> = {
  title: 'Inputs/Form',
  component: Form,
  parameters: {
    layout: 'centered',
  },
  args: {
  },
  argTypes: {
  },
}

export default meta
type Story = StoryObj<typeof meta>

interface SignUpValues {
  email: string
  username: string
}

const longText = 'Words that go on for longer than one line is, as they do in some languages'

interface EverythingValues {
  name: string
  email: string
  bio: string
  plan: string
  terms: boolean
}

function EverythingForm({ className, style }: { className: string; style?: React.CSSProperties }) {
  const form = useForm<EverythingValues>({
    defaultValues: { name: '', email: 'ada.example.com', bio: '', plan: 'Free', terms: true },
    errors: {
      email: { type: 'pattern', message: 'Enter an address with an @ in it.' },
      bio: { type: 'required', message: longText },
      root: { type: 'server', message: 'We could not create the account. Try again in a minute.' },
    },
  })
  return (
    <Form {...form}>
      <form className={className} style={style}>
        <FormField
          control={form.control}
          name="name"
          render={({ field }) => (
            <FormItem required>
              <FormLabel>Name</FormLabel>
              <FormControl>
                <Input placeholder="As others see it" {...field} />
              </FormControl>
              <FormDescription>You can change it later.</FormDescription>
              <FormMessage />
            </FormItem>
          )}
        />
        <FormField
          control={form.control}
          name="email"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Email</FormLabel>
              <FormControl>
                <Input {...field} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />
        <FormField
          control={form.control}
          name="bio"
          render={({ field }) => (
            <FormItem optional>
              <FormLabel>{longText}</FormLabel>
              <FormControl>
                <Textarea rows={2} {...field} />
              </FormControl>
              <FormDescription>{longText}</FormDescription>
              <FormMessage />
            </FormItem>
          )}
        />
        <FormField
          control={form.control}
          name="plan"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Plan</FormLabel>
              <FormControl>
                <Input {...field} disabled />
              </FormControl>
              <FormDescription>Ask an owner to change it.</FormDescription>
            </FormItem>
          )}
        />
        <FormField
          control={form.control}
          name="terms"
          render={({ field: { value, onChange, ...field } }) => (
            <FormItem className="flex-row items-center gap-2">
              <FormControl>
                <Checkbox checked={value} onCheckedChange={onChange} {...field} />
              </FormControl>
              <FormLabel>I agree to the terms</FormLabel>
            </FormItem>
          )}
        />
        <FormError className="col-span-2" />
        <div>
          <Button type="submit">Create account</Button>
        </div>
      </form>
    </Form>
  )
}

/** Every state of a field, with short and long words, and a checkbox before its label. */
export const Everything: Story = {
  render: () => <EverythingForm className="grid w-full grid-cols-3 items-start gap-6" />,
}

/** A brand's own form, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <EverythingForm
      className="grid w-full grid-cols-3 items-start gap-6"
      style={{
        '--rfr-form-gap': '0.625rem',
        '--rfr-form-label-font-size': '1rem',
        '--rfr-form-label-font-weight': '700',
        '--rfr-form-label-fg-invalid': 'hsl(var(--destructive-text))',
        '--rfr-form-description-font-size': '0.875rem',
        '--rfr-form-message-font-size': '0.875rem',
        '--rfr-form-message-font-weight': '600',
        '--rfr-form-error-radius': '1rem',
        '--rfr-form-error-padding': '1rem',
        '--rfr-form-error-border-width': '2px',
        '--rfr-input-height': '3rem',
        '--rfr-input-border-width': '2px',
      } as React.CSSProperties}
    />
  ),
}

export const Default: Story = {
  render: (args) => {
    const form = useForm<SignUpValues>({
      defaultValues: { email: '', username: '' },
    })
    
    return (
      <Form {...form} {...args}>
        <form
          onSubmit={form.handleSubmit((values) => alert(JSON.stringify(values, null, 2)))}
          className="w-80 space-y-6"
        >
          <FormField
            control={form.control}
            name="username"
            render={({ field }) => (
              <FormItem>
                <FormLabel>Username</FormLabel>
                <FormControl>
                  <Input placeholder="ada" {...field} />
                </FormControl>
                <FormDescription>This is your public display name.</FormDescription>
                <FormMessage />
              </FormItem>
            )}
          />
          <Button type="submit">Submit</Button>
        </form>
      </Form>
    )
  },
}

export const Validation: Story = {
  render: (args) => {
    const form = useForm<SignUpValues>({
      defaultValues: { email: '', username: '' },
    })
    
    return (
      <Form {...form} {...args}>
        <form
          onSubmit={form.handleSubmit((values) => alert(JSON.stringify(values, null, 2)))}
          className="w-80 space-y-6"
        >
          <FormField
            control={form.control}
            name="email"
            rules={{
              required: 'Email is required.',
              pattern: { value: /.+@.+\..+/, message: 'Enter a valid email address.' },
            }}
            render={({ field }) => (
              <FormItem>
                <FormLabel>Email</FormLabel>
                <FormControl>
                  <Input placeholder="you@example.com" {...field} />
                </FormControl>
                <FormMessage />
              </FormItem>
            )}
          />
          <Button type="submit">Validate</Button>
        </form>
      </Form>
    )
  },
}
