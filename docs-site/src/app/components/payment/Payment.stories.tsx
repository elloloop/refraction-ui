import * as React from 'react'
import { Skeleton } from '@refraction-ui/react-skeleton'
import {
  Payment,
  PaymentButton,
  PaymentContent,
  PaymentDescription,
  PaymentFooter,
  PaymentHeader,
  PaymentTitle,
} from '@refraction-ui/react-payment'
import { Checkout, Order, PaymentExamples } from './examples'

const meta = { title: 'Inputs/Payment' }
export default meta

/** One whose fields are still to come from the payment provider. */
function Loading() {
  return (
    <Payment aria-busy>
      <PaymentHeader>
        <PaymentTitle>Payment details</PaymentTitle>
        <PaymentDescription>Enter your card to complete the purchase.</PaymentDescription>
      </PaymentHeader>
      <PaymentContent>
        <Skeleton animate={false} height="3.875rem" />
        <div className="flex gap-4">
          <Skeleton animate={false} className="flex-1" height="3.875rem" />
          <Skeleton animate={false} className="flex-1" height="3.875rem" />
        </div>
      </PaymentContent>
      <PaymentFooter>
        <PaymentButton type="button" disabled>Pay $49.00</PaymentButton>
      </PaymentFooter>
    </Payment>
  )
}

/** Empty, waiting for the provider's fields, declined, and while it is paid. */
export const Everything = {
  render: () => (
    <div className="grid max-w-4xl items-start gap-6 sm:grid-cols-2">
      <Checkout note="You can cancel at any time." />
      <Loading />
      <Checkout filled error="Your card was declined. Try another one." />
      <Checkout filled disabled aria-busy action="Paying…" />
      <Order />
      <Order disabled />
    </div>
  ),
}

/** Everything a brand can set: a flat, filled card with round fields and a round button in ink. */
export const Branded = {
  render: () => (
    <div
      className="max-w-sm"
      style={{
        '--rfr-payment-bg': 'hsl(var(--muted))',
        '--rfr-payment-border': 'transparent',
        '--rfr-payment-shadow': 'none',
        '--rfr-payment-radius': '1.75rem',
        '--rfr-payment-padding': '2rem',
        '--rfr-payment-title-font-size': 'var(--font-size-2xl,1.5rem)',
        '--rfr-button-radius': '999px',
        '--rfr-button-height': '3rem',
        '--rfr-button-bg': 'hsl(var(--foreground))',
        '--rfr-button-bg-hover': 'hsl(var(--foreground))',
        '--rfr-button-fg': 'hsl(var(--background))',
        '--rfr-input-radius': '999px',
        '--rfr-input-padding-x': '1rem',
      } as React.CSSProperties}
    >
      <Checkout filled />
    </div>
  ),
}

export const Basic = { render: () => <PaymentExamples section="basic" /> }
export const WithOrder = { render: () => <PaymentExamples section="order" /> }
export const Declined = { render: () => <PaymentExamples section="declined" /> }
export const Disabled = { render: () => <PaymentExamples section="disabled" /> }

/** The button while it pays: a spinner in the place of its words. */
export const Paying = {
  render: () => (
    <div className="max-w-sm">
      <PaymentButton type="button" loading>
        Pay $49.00
      </PaymentButton>
    </div>
  ),
}
