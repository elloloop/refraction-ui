import { StepsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const stepsProps = [
  {
    name: 'orientation',
    type: "'vertical' | 'horizontal'",
    default: "'vertical'",
    description: 'Layout direction of the step list.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the container.',
  },
]

const stepProps = [
  {
    name: 'status',
    type: "'completed' | 'active' | 'upcoming'",
    default: "'upcoming'",
    description:
      'Where the step stands. Completed fills the indicator and colours the line after it, active outlines the indicator and says `aria-current="step"`, upcoming is muted.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const titleProps = [
  {
    name: 'as',
    type: "'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6' | 'div'",
    default: "'h4'",
    description: 'The heading level that fits the page around the steps, or `div` for a title that is no heading. The look is the same.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const triggerProps = [
  {
    name: 'onClick',
    type: '() => void',
    description: 'Goes to the step. It is called for a press anywhere on the step, and for Enter and Space.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'A step nobody can go to yet. It looks as it does without a trigger.',
  },
]

const triggerCode = `<Step status="completed">
  <StepIndicator status="completed">✓</StepIndicator>
  <StepContent>
    <StepTitle as="h3">
      <StepTrigger onClick={() => goTo(0)}>Account</StepTrigger>
    </StepTitle>
    <StepDescription>Sign in to get started.</StepDescription>
  </StepContent>
</Step>`

const usageCode = `import {
  Steps,
  Step,
  StepIndicator,
  StepContent,
  StepTitle,
  StepDescription,
} from '@refraction-ui/react'

export function Checkout() {
  return (
    <Steps orientation="vertical">
      <Step status="completed">
        <StepIndicator status="completed">✓</StepIndicator>
        <StepContent>
          <StepTitle>Account</StepTitle>
          <StepDescription>Sign in to get started.</StepDescription>
        </StepContent>
      </Step>
      <Step status="active">
        <StepIndicator status="active">2</StepIndicator>
        <StepContent>
          <StepTitle>Shipping</StepTitle>
          <StepDescription>Where should we deliver?</StepDescription>
        </StepContent>
      </Step>
      <Step status="upcoming">
        <StepIndicator status="upcoming">3</StepIndicator>
        <StepContent>
          <StepTitle>Payment</StepTitle>
        </StepContent>
      </Step>
    </Steps>
  )
}`

const astroUsageCode = `---
import {
  Steps,
  Step,
  StepIndicator,
  StepContent,
  StepTitle,
  StepDescription,
} from '@refraction-ui/astro'
---

<Steps orientation="vertical">
  <Step status="completed">
    <StepIndicator status="completed">✓</StepIndicator>
    <StepContent>
      <StepTitle>Account</StepTitle>
      <StepDescription>Sign in to get started.</StepDescription>
    </StepContent>
  </Step>
  <Step status="active">
    <StepIndicator status="active">2</StepIndicator>
    <StepContent>
      <StepTitle>Shipping</StepTitle>
      <StepDescription>Where should we deliver?</StepDescription>
    </StepContent>
  </Step>
  <Step status="upcoming">
    <StepIndicator status="upcoming">3</StepIndicator>
    <StepContent>
      <StepTitle>Payment</StepTitle>
    </StepContent>
  </Step>
</Steps>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-steps-indicator-size: 1.75rem;
  --rfr-steps-indicator-radius: 6px;
  --rfr-steps-indicator-bg-active: hsl(var(--foreground));
  --rfr-steps-indicator-fg-active: hsl(var(--background));
  --rfr-steps-connector-width: 1px;
  --rfr-steps-gap: 1.25rem;
}`

export default function StepsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Steps</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A composable step indicator for multi-stage flows like checkout, onboarding, or wizards.
          Built from <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">Step</code>,{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">StepIndicator</code>, and content parts.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Vertical</h2>
        <p className="text-sm text-muted-foreground">
          The default orientation. Each step carries a <code className="text-xs bg-muted px-1 rounded">status</code>{' '}
          that styles its indicator.
        </p>
        <StepsExamples section="vertical" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Horizontal</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">orientation=&quot;horizontal&quot;</code> to lay steps out in a row,
          each with its text below the indicator.
        </p>
        <StepsExamples section="horizontal" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Steps to press</h2>
        <p className="text-sm text-muted-foreground">
          Put a <code className="text-xs bg-muted px-1 rounded">StepTrigger</code> in the title of each step a person may
          open. It is one button that reaches over the whole step; the steps without one stay as they are.
        </p>
        <StepsExamples section="pressable" />
        <CodeBlock code={triggerCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The indicator, the line, the room between steps and the type are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">stepsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Steps props</h2>
        <PropsTable props={stepsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Step props</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">Step</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">StepIndicator</code> share the same{' '}
          <code className="text-xs bg-muted px-1 rounded">status</code> prop.{' '}
          <code className="text-xs bg-muted px-1 rounded">StepContent</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">StepDescription</code> accept standard HTML attributes.
        </p>
        <PropsTable props={stepProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">StepTitle props</h2>
        <PropsTable props={titleProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">StepTrigger props</h2>
        <p className="text-sm text-muted-foreground">Every attribute of a button, among them:</p>
        <PropsTable props={triggerProps} />
      </section>
    </div>
  )
}
