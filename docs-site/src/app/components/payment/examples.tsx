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
  PaymentMethods,
  PaymentSummary,
  PaymentTitle,
  type PaymentProps,
} from '@refraction-ui/react-payment'

interface PaymentExamplesProps {
  section: 'basic' | 'order' | 'disabled' | 'declined'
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

const cardIcon = (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
    <rect width="20" height="14" x="2" y="5" rx="2" />
    <path d="M2 10h20" />
  </svg>
)

const bankIcon = (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
    <path d="M3 10l9-6 9 6M4 10h16M6 10v8M10 10v8M14 10v8M18 10v8M3 20h18" />
  </svg>
)

/** What is bought, and how to pay for it. */
export function Order(props: PaymentProps) {
  return (
    <Payment {...props}>
      <PaymentContent>
        <PaymentSummary
          items={[
            { id: 'plan', name: 'Team plan', description: 'Billed every month', price: 12, quantity: 3 },
            { id: 'setup', name: 'Setup', price: 5 },
          ]}
          taxAmount={3.28}
        />
        <PaymentMethods
          methods={[
            { id: 'card', title: 'Card', description: 'Ending in 4242', icon: cardIcon },
            { id: 'bank', title: 'Bank transfer', icon: bankIcon },
          ]}
        />
      </PaymentContent>
      <PaymentFooter>
        <PaymentButton type="button">Pay $44.28</PaymentButton>
      </PaymentFooter>
    </Payment>
  )
}

export function PaymentExamples({ section }: PaymentExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-background p-4 sm:p-8">
      {section === 'basic' && <Checkout note="You can cancel at any time." />}
      {section === 'order' && <Order />}
      {section === 'declined' && <Checkout filled error="Your card was declined. Try another one." />}
      {section === 'disabled' && <Checkout filled disabled aria-busy action="Paying…" />}
    </div>
  )
}
