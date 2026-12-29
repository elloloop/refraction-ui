import { Button } from '@refraction-ui/react-button'
import { Form, FormControl, FormDescription, FormError, FormField, FormItem, FormLabel, FormMessage, useForm } from '@refraction-ui/react-form'
import { Input } from '@refraction-ui/react-input'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'

function Signup() {
  const form = useForm({ defaultValues: { name: '', email: '', nickname: '' } })
  return (
    <Form {...form}>
      <form noValidate className={column} onSubmit={form.handleSubmit(() => {})}>
        <FormField
          control={form.control}
          name="name"
          rules={{ required: 'Enter your name.' }}
          render={({ field }) => (
            <FormItem required>
              <FormLabel>Name</FormLabel>
              <FormControl><Input placeholder="Ada Lovelace" {...field} /></FormControl>
              <FormDescription>As it should appear to others.</FormDescription>
              <FormMessage />
            </FormItem>
          )}
        />
        <FormField
          control={form.control}
          name="email"
          rules={{ required: 'Enter your email.', pattern: { value: /.+@.+\..+/, message: 'Enter an address such as ada@example.com.' } }}
          render={({ field }) => (
            <FormItem required>
              <FormLabel>Email</FormLabel>
              <FormControl><Input placeholder="ada@example.com" {...field} /></FormControl>
              <FormMessage />
            </FormItem>
          )}
        />
        <FormField
          control={form.control}
          name="nickname"
          render={({ field }) => (
            <FormItem optional>
              <FormLabel>Nickname</FormLabel>
              <FormControl><Input {...field} /></FormControl>
            </FormItem>
          )}
        />
        <Button type="submit">Create account</Button>
      </form>
    </Form>
  )
}

function Refused() {
  const form = useForm({ defaultValues: { email: 'ada@example.com' } })
  return (
    <Form {...form}>
      <form
        noValidate
        className={column}
        onSubmit={form.handleSubmit(() => form.setError('root', { message: 'That address and password do not match.' }))}
      >
        <FormField
          control={form.control}
          name="email"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Email</FormLabel>
              <FormControl><Input {...field} /></FormControl>
            </FormItem>
          )}
        />
        <Button type="submit">Sign in</Button>
        <FormError />
      </form>
    </Form>
  )
}

function Saving() {
  const form = useForm({ defaultValues: { name: 'Grace Hopper' } })
  return (
    <Form {...form}>
      <form noValidate className={column} onSubmit={form.handleSubmit(() => new Promise<void>(() => {}))}>
        <FormField
          control={form.control}
          name="name"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Name</FormLabel>
              <FormControl><Input {...field} /></FormControl>
              <FormDescription>Everyone in the workspace can see it.</FormDescription>
            </FormItem>
          )}
        />
        <Button type="submit" loading={form.formState.isSubmitting}>Save changes</Button>
      </form>
    </Form>
  )
}

const examples: Examples = {
  signup: () => <Signup />,
  refused: () => <Refused />,
  saving: () => <Saving />,
  rtl: () => (
    <div dir="rtl">
      <Signup />
    </div>
  ),
}
export default examples
