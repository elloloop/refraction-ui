import { PaymentMethods, PaymentSummary } from '@refraction-ui/react-payment'

export const summary = (
  <PaymentSummary
    items={[
      { id: 'plan', name: 'Team plan', description: 'Billed every month', price: 12, quantity: 3 },
      { id: 'setup', name: 'Setup', price: 5 },
    ]}
    taxAmount={3.28}
    shippingAmount={4}
  />
)

export const methods = (
  <PaymentMethods
    name="pay-by"
    defaultValue="bank"
    methods={[
      { id: 'card', title: 'Card', description: 'Ending in 4242' },
      { id: 'bank', title: 'Bank transfer' },
    ]}
  />
)
