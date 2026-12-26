'use client'

import { useId, type ReactNode } from 'react'
import { Input, type InputProps } from '@refraction-ui/react-input'
import {
  Payment,
  PaymentButton,
  PaymentContent,
  PaymentDescription,
  PaymentFooter,
  PaymentHeader,
  PaymentTitle,
  type PaymentProps,
} from '@refraction-ui/react-payment'

interface PaymentExamplesProps {
  section: 'basic' | 'disabled' | 'declined'
}

function Field({ label, error, ...props }: InputProps & { label: string; error?: string }) {
  const id = useId()
  return (
    <div className="min-w-0 flex-1">
      <label htmlFor={id} className="mb-1.5 block text-sm font-medium text-foreground">{label}</label>
      <Input
        id={id}
        inputMode="numeric"
        aria-invalid={error ? true : undefined}
        aria-describedby={error && `${id}-error`}
        {...props}
      />
      {error && (
        <p id={`${id}-error`} className="mt-1.5 text-xs text-[color:hsl(var(--destructive-text,var(--destructive)))]">
          {error}
        </p>
      )}
    </div>
  )
}

/** A checkout by card, empty or filled in. */
export function Checkout({
  filled,
  error,
  action = 'Pay $49.00',
  note,
  ...props
}: PaymentProps & { filled?: boolean; error?: string; action?: string; note?: ReactNode }) {
  return (
    <Payment {...props}>
      <PaymentHeader>
        <PaymentTitle>Payment details</PaymentTitle>
        <PaymentDescription>Enter your card to complete the purchase.</PaymentDescription>
      </PaymentHeader>
      <PaymentContent>
        <Field
          label="Card number"
          autoComplete="cc-number"
          placeholder="1234 1234 1234 1234"
          defaultValue={filled ? '4242 4242 4242 4242' : undefined}
          error={error}
        />
        <div className="flex gap-4">
          <Field label="Expiry" autoComplete="cc-exp" placeholder="MM / YY" defaultValue={filled ? '08 / 29' : undefined} />
          <Field label="CVC" autoComplete="cc-csc" placeholder="CVC" defaultValue={filled ? '314' : undefined} />
        </div>
      </PaymentContent>
      <PaymentFooter>
        <PaymentButton type="button">{action}</PaymentButton>
        {note && <PaymentDescription className="text-center">{note}</PaymentDescription>}
      </PaymentFooter>
    </Payment>
  )
}

export function PaymentExamples({ section }: PaymentExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-background p-4 sm:p-8">
      {section === 'basic' && <Checkout note="You can cancel at any time." />}
      {section === 'declined' && <Checkout filled error="Your card was declined. Try another one." />}
      {section === 'disabled' && <Checkout filled disabled aria-busy action="Paying…" />}
    </div>
  )
}
