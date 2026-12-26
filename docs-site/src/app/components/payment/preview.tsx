'use client'

import {
  Payment,
  PaymentButton,
  PaymentContent,
  PaymentDescription,
  PaymentFooter,
  PaymentHeader,
  PaymentTitle,
} from '@refraction-ui/react-payment'

const lines = [
  ['Team plan', '$40.00'],
  ['Tax', '$9.00'],
]

/** What the components page shows for Payment: a small checkout. */
export default function Preview() {
  return (
    <Payment className="max-w-[15rem] p-4">
      <PaymentHeader className="mb-3">
        <PaymentTitle>Checkout</PaymentTitle>
        <PaymentDescription>Card ending in 4242</PaymentDescription>
      </PaymentHeader>
      <PaymentContent className="text-xs tabular-nums">
        <div className="space-y-1">
          {lines.map(([name, price]) => (
            <div key={name} className="flex justify-between">
              <span className="text-muted-foreground">{name}</span>
              <span>{price}</span>
            </div>
          ))}
        </div>
      </PaymentContent>
      <PaymentFooter className="mt-3">
        <PaymentButton type="button">Pay $49.00</PaymentButton>
      </PaymentFooter>
    </Payment>
  )
}
