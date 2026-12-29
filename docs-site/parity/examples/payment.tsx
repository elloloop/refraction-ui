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
} from '@refraction-ui/react-payment'
import { Mail } from '../icons'
import type { Examples } from '../main'

const nothing = () => {}

const CardIcon = () => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M2 5h20v14H2zM2 10h20" />
  </svg>
)

const items = [
  { id: 'pro', name: 'Pro plan', description: 'Billed every year', price: 1200 },
  { id: 'seat', name: 'Extra seat', price: 15, quantity: 3 },
]
const one = [{ id: 'book', name: 'A book', price: 20 }]
const methods = [
  { id: 'card', title: 'Card', description: 'Visa or Mastercard', icon: <CardIcon /> },
  { id: 'invoice', title: 'Invoice', description: 'Sent by email', icon: <Mail /> },
  { id: 'bank', title: 'Bank transfer' },
]

const Checkout = ({ disabled }: { disabled?: boolean }) => (
  <Payment disabled={disabled}>
    <PaymentHeader>
      <PaymentTitle>Checkout</PaymentTitle>
      <PaymentDescription>Choose how you want to pay.</PaymentDescription>
    </PaymentHeader>
    <PaymentContent>
      <PaymentSummary items={one} />
      <PaymentMethods methods={methods.slice(0, 2)} />
      <PaymentButton onClick={nothing}>Pay - $20.00</PaymentButton>
    </PaymentContent>
  </Payment>
)

const examples: Examples = {
  checkout: () => <Checkout />,
  disabled: () => <Checkout disabled />,
  summary: () => (
    <Payment>
      <PaymentContent>
        <PaymentSummary items={items} taxAmount={99.6} shippingAmount={5} />
        <PaymentButton onClick={nothing}>Pay - $1,349.60</PaymentButton>
      </PaymentContent>
    </Payment>
  ),
  methods: () => (
    <Payment>
      <PaymentContent>
        <PaymentMethods methods={methods} defaultValue="invoice" />
        <PaymentButton onClick={nothing}>Pay - $0.00</PaymentButton>
      </PaymentContent>
    </Payment>
  ),
  card: () => (
    <Payment>
      <PaymentHeader>
        <PaymentTitle>Payment details</PaymentTitle>
        <PaymentDescription>Enter your card to complete the purchase.</PaymentDescription>
      </PaymentHeader>
      <PaymentContent>
        <p>The card fields of your provider go here.</p>
      </PaymentContent>
      <PaymentFooter>
        <PaymentButton onClick={nothing}>Pay $49.00</PaymentButton>
        <PaymentButton disabled>Pay later</PaymentButton>
      </PaymentFooter>
    </Payment>
  ),
  rtl: () => (
    <div dir="rtl">
      <Checkout />
    </div>
  ),
}

export default examples
