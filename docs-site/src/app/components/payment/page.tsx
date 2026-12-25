import { PaymentExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const paymentProps = [
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Dims the card and keeps the pointer and the keyboard out of it.',
  },
  {
    name: 'children',
    type: 'React.ReactNode',
    description: 'The parts of the card, or your own fields and buttons.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the card.',
  },
]

const usageCode = `import {
  Payment,
  PaymentHeader,
  PaymentTitle,
  PaymentDescription,
  PaymentContent,
  PaymentFooter,
  PaymentButton,
  Input,
} from '@refraction-ui/react'

export function Checkout({ onPay, paying }) {
  return (
    <form onSubmit={onPay}>
      <Payment disabled={paying}>
        <PaymentHeader>
          <PaymentTitle>Payment details</PaymentTitle>
          <PaymentDescription>Enter your card to complete the purchase.</PaymentDescription>
        </PaymentHeader>
        <PaymentContent>
          <label className="grid gap-1.5 text-sm font-medium">
            Card number
            <Input name="number" inputMode="numeric" autoComplete="cc-number" placeholder="1234 1234 1234 1234" />
          </label>
          <div className="grid grid-cols-2 gap-4">
            <label className="grid gap-1.5 text-sm font-medium">
              Expiry
              <Input name="expiry" inputMode="numeric" autoComplete="cc-exp" placeholder="MM / YY" />
            </label>
            <label className="grid gap-1.5 text-sm font-medium">
              CVC
              <Input name="cvc" inputMode="numeric" autoComplete="cc-csc" placeholder="CVC" />
            </label>
          </div>
        </PaymentContent>
        <PaymentFooter>
          <PaymentButton>{paying ? 'Paying…' : 'Pay $49.00'}</PaymentButton>
          <PaymentDescription className="text-center">You can cancel at any time.</PaymentDescription>
        </PaymentFooter>
      </Payment>
    </form>
  )
}`

const astroCode = `---
import {
  Payment,
  PaymentHeader,
  PaymentTitle,
  PaymentDescription,
  PaymentContent,
  PaymentFooter,
  PaymentButton,
  Input,
} from '@refraction-ui/astro'
---

<form method="post">
  <Payment>
    <PaymentHeader>
      <PaymentTitle>Payment details</PaymentTitle>
      <PaymentDescription>Enter your card to complete the purchase.</PaymentDescription>
    </PaymentHeader>
    <PaymentContent>
      <label class="grid gap-1.5 text-sm font-medium">
        Card number
        <Input name="number" inputmode="numeric" autocomplete="cc-number" placeholder="1234 1234 1234 1234" />
      </label>
      <div class="grid grid-cols-2 gap-4">
        <label class="grid gap-1.5 text-sm font-medium">
          Expiry
          <Input name="expiry" inputmode="numeric" autocomplete="cc-exp" placeholder="MM / YY" />
        </label>
        <label class="grid gap-1.5 text-sm font-medium">
          CVC
          <Input name="cvc" inputmode="numeric" autocomplete="cc-csc" placeholder="CVC" />
        </label>
      </div>
    </PaymentContent>
    <PaymentFooter>
      <PaymentButton>Pay $49.00</PaymentButton>
      <PaymentDescription class="text-center">You can cancel at any time.</PaymentDescription>
    </PaymentFooter>
  </Payment>
</form>`

const brandCode = `:root {
  --rfr-payment-bg: hsl(var(--muted));
  --rfr-payment-border: transparent;
  --rfr-payment-shadow: none;
  --rfr-payment-radius: 1.75rem;
  --rfr-payment-padding: 2rem;
  /* The button that pays is a Button. */
  --rfr-button-radius: var(--radius-pill);
}`

export default function PaymentPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Payment</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The card of a checkout: a title, the fields, and one button as wide as the card. The fields are yours,
          or those of your payment provider.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">Payment</code> is the card. Inside, use the parts for
          the header, the fields and the footer, or leave out the ones you do not need.
        </p>
        <PaymentExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While it pays</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded">disabled</code> while the payment is on its way.
          The card dims, and neither the pointer nor the keyboard can press Pay a second time.
        </p>
        <PaymentExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Declined</h2>
        <p className="text-sm text-muted-foreground">
          Say what went wrong at the field it is about, and leave the rest of the form as it was.
        </p>
        <PaymentExamples section="declined" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour and size is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">paymentTokens</code> lists its own, and{' '}
          <code className="text-xs bg-muted px-1 rounded">buttonTokens</code> those of its button.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={paymentProps} />
      </section>
    </div>
  )
}
