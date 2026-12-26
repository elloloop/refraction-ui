import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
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
} from '../src/index.js'

type ItemProps = Pick<React.ComponentProps<typeof FormItem>, 'required' | 'optional' | 'optionalLabel'>

function EmailForm({ message, described = true, error, item }: { message?: string; described?: boolean; error?: string; item?: ItemProps }) {
  const form = useForm({
    defaultValues: { email: '' },
    errors: error ? { email: { type: 'required', message: error } } : undefined,
  })
  return (
    <Form {...form}>
      <form>
        <FormField
          control={form.control}
          name="email"
          render={({ field }) => (
            <FormItem {...item}>
              <FormLabel>Email</FormLabel>
              <FormControl>
                <input {...field} />
              </FormControl>
              {described && <FormDescription>We never share your email.</FormDescription>}
              <FormMessage>{message}</FormMessage>
            </FormItem>
          )}
        />
      </form>
    </Form>
  )
}

describe('Form primitives (SSR)', () => {
  it('renders the FormItem/FormLabel/FormControl/FormDescription structure with ARIA wiring', () => {
    const html = renderToString(<EmailForm />)
    // FormItem wrapper div
    expect(html).toMatch(/<div class="flex min-w-0 flex-col /)
    // Label and control share the generated -form-item id
    expect(html).toMatch(/<label[^>]*for="[^"]+-form-item"/)
    expect(html).toMatch(/<input[^>]*id="[^"]+-form-item"/)
    // Valid field: control points at the description, no aria-invalid
    expect(html).toMatch(/aria-describedby="[^"]+-form-item-description"/)
    expect(html).not.toContain('aria-invalid')
    // Description text rendered
    expect(html).toContain('We never share your email.')
  })

  it('describes the control only by words that are there', () => {
    expect(renderToString(<EmailForm described={false} />)).not.toContain('aria-describedby')
    expect(renderToString(<EmailForm described={false} error="Enter your email." />)).toMatch(
      /aria-describedby="[^" ]+-form-item-message"/,
    )
  })

  it('binds the label htmlFor and control id to the same field id', () => {
    const html = renderToString(<EmailForm />)
    const forMatch = html.match(/<label[^>]*for="([^"]+)"/)
    const idMatch = html.match(/<input[^>]*id="([^"]+)"/)
    expect(forMatch?.[1]).toBeTruthy()
    expect(forMatch?.[1]).toBe(idMatch?.[1])
  })

  it('FormMessage renders children under the message id, and nothing when empty', () => {
    const withMessage = renderToString(<EmailForm message="Required" />)
    expect(withMessage).toMatch(/<p[^>]*id="[^"]+-form-item-message"[^>]*>Required/)

    const withoutMessage = renderToString(<EmailForm />)
    expect(withoutMessage).not.toContain('-form-item-message')
  })

  it('marks a required field with an asterisk, and tells a screen reader of it', () => {
    const html = renderToString(<EmailForm item={{ required: true, optional: true }} />)
    expect(html).toMatch(/Email<span aria-hidden="true"[^>]*>\*<\/span><\/label>/)
    expect(html).toMatch(/<input[^>]*aria-required="true"/)
    expect(html).not.toContain('(optional)')
    expect(html).not.toMatch(/<div[^>]* (required|optional)=/)
  })

  it('says after the label that a field may stay empty', () => {
    expect(renderToString(<EmailForm item={{ optional: true }} />)).toMatch(/Email<span[^>]*> \(optional\)<\/span>/)
    expect(renderToString(<EmailForm item={{ optional: true, optionalLabel: '(freiwillig)' }} />)).toContain(' (freiwillig)')
    const plain = renderToString(<EmailForm />)
    expect(plain).toContain('>Email</label>')
    expect(plain).not.toContain('aria-required')
  })
})

describe('FormError', () => {
  function Failed({ message, children }: { message?: string; children?: React.ReactNode }) {
    const form = useForm({
      defaultValues: { email: '' },
      errors: message ? { root: { type: 'server', message } } : undefined,
    })
    return (
      <Form {...form}>
        <FormError className="mt-4">{children}</FormError>
      </Form>
    )
  }

  it('shows the error of the whole form, which a screen reader reads out', () => {
    const html = renderToString(<Failed message="We could not reach the shop." />)
    expect(html).toMatch(/^<div role="alert" class="[^"]*bg-\[var\(--rfr-form-error-bg,[^"]* mt-4"/)
    expect(html).toContain('We could not reach the shop.')
  })

  it('shows its children while there is none, and nothing without them', () => {
    expect(renderToString(<Failed>Try it again.</Failed>)).toContain('Try it again.')
    expect(renderToString(<Failed />)).toBe('')
  })
})
