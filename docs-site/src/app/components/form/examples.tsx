'use client'

import * as React from 'react'
import {
  Form,
  FormControl,
  FormDescription,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
  useForm,
} from '@refraction-ui/react-form'
import { Button } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { Textarea } from '@refraction-ui/react-textarea'

interface FormExamplesProps {
  section: 'basic' | 'validation'
}

const boxClass = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 text-card-foreground sm:p-8'

const emailRules = {
  required: 'Enter your email.',
  pattern: { value: /.+@.+\..+/, message: 'Enter an address such as ada@example.com.' },
}

interface ContactValues {
  name: string
  email: string
  topic: string
  message: string
}

/** A contact form: three kinds of control, each in the same five parts. */
function ContactExample() {
  const [sentTo, setSentTo] = React.useState('')
  const form = useForm<ContactValues>({
    defaultValues: { name: '', email: '', topic: 'order', message: '' },
  })

  return (
    <div className={boxClass}>
      <Form {...form}>
        <form
          noValidate
          onSubmit={form.handleSubmit((values) => {
            setSentTo(values.email)
            form.reset()
          })}
          className="grid max-w-xl gap-5"
        >
          <div className="grid items-start gap-5 sm:grid-cols-2">
            <FormField
              control={form.control}
              name="name"
              rules={{ required: 'Enter your name.' }}
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Name</FormLabel>
                  <FormControl>
                    <Input autoComplete="name" placeholder="Ada Lovelace" {...field} />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />
            <FormField
              control={form.control}
              name="email"
              rules={emailRules}
              render={({ field }) => (
                <FormItem>
                  <FormLabel>Email</FormLabel>
                  <FormControl>
                    <Input type="email" autoComplete="email" placeholder="ada@example.com" {...field} />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )}
            />
          </div>
          <FormField
            control={form.control}
            name="topic"
            render={({ field }) => (
              <FormItem>
                <FormLabel>What is it about?</FormLabel>
                <FormControl>
                  <NativeSelect containerClassName="w-full" {...field}>
                    <option value="order">An order</option>
                    <option value="return">A return</option>
                    <option value="other">Something else</option>
                  </NativeSelect>
                </FormControl>
              </FormItem>
            )}
          />
          <FormField
            control={form.control}
            name="message"
            rules={{ required: 'Write a few words, so that we can help.' }}
            render={({ field }) => (
              <FormItem>
                <FormLabel>Message</FormLabel>
                <FormControl>
                  <Textarea rows={4} {...field} />
                </FormControl>
                <FormDescription>If it is about an order, give its number.</FormDescription>
                <FormMessage />
              </FormItem>
            )}
          />
          <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
            <Button type="submit">Send message</Button>
            <p role="status" className="text-sm text-muted-foreground">
              {sentTo ? `Sent. We will answer to ${sentTo}.` : ''}
            </p>
          </div>
        </form>
      </Form>
    </div>
  )
}

/** One field that is wrong from the start, so that its error shows; correct it and the error goes. */
function ValidationExample() {
  const [saved, setSaved] = React.useState('')
  const form = useForm({ mode: 'onChange', defaultValues: { email: 'ada.example.com' } })
  const { trigger } = form

  React.useEffect(() => {
    void trigger('email')
  }, [trigger])

  return (
    <div className={boxClass}>
      <Form {...form}>
        <form
          noValidate
          onSubmit={form.handleSubmit((values) => setSaved(values.email))}
          className="grid max-w-sm gap-5"
        >
          <FormField
            control={form.control}
            name="email"
            rules={emailRules}
            render={({ field }) => (
              <FormItem>
                <FormLabel>Email</FormLabel>
                <FormControl>
                  <Input type="email" autoComplete="email" {...field} />
                </FormControl>
                <FormDescription>We send your receipts here.</FormDescription>
                <FormMessage />
              </FormItem>
            )}
          />
          <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
            <Button type="submit">Save</Button>
            <p role="status" className="text-sm text-muted-foreground">
              {saved ? `Saved ${saved}.` : ''}
            </p>
          </div>
        </form>
      </Form>
    </div>
  )
}

export function FormExamples({ section }: FormExamplesProps) {
  return section === 'basic' ? <ContactExample /> : <ValidationExample />
}
