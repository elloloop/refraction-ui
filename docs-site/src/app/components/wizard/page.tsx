import { WizardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const wizardProps = [
  {
    name: 'steps',
    type: 'WizardStep[]',
    description:
      'The steps in order, each `{ id, label, optional? }`. An `optional` step is marked and gets a Skip button. Required.',
  },
  {
    name: 'children',
    type: 'ReactNode | ((currentIndex: number) => ReactNode)',
    description:
      'What the wizard shows. A function gets the current step, counted from 0, and returns its content. In Astro use a slot for each step: `step-0`, `step-1` and so on.',
  },
  {
    name: 'step',
    type: 'number',
    description:
      'The current step, counted from 0, when you keep it yourself. In Astro it is the step to start at.',
  },
  {
    name: 'defaultStep',
    type: 'number',
    default: '0',
    description: 'React only. The step to start at when the wizard keeps the current step itself.',
  },
  {
    name: 'onStepChange',
    type: '(index: number) => void',
    description:
      'React only. Called with the step to go to after Back, Skip or Next. In Astro listen for `rfr-wizard-step`.',
  },
  {
    name: 'onComplete',
    type: '() => void',
    description:
      'React only. Called when the button of the last step is pressed. In Astro listen for `rfr-wizard-complete`.',
  },
  {
    name: 'orientation',
    type: "'vertical' | 'horizontal'",
    default: "'vertical'",
    description: 'Puts the steps beside the content or above it.',
  },
  {
    name: 'nextLabel',
    type: 'ReactNode',
    default: "'Next'",
    description: 'Text of the button that goes on. In Astro the labels are plain text.',
  },
  {
    name: 'backLabel',
    type: 'ReactNode',
    default: "'Back'",
    description: 'Text of the button that goes back.',
  },
  {
    name: 'completeLabel',
    type: 'ReactNode',
    default: "'Complete'",
    description: 'Text of the button on the last step. Say what it does, such as Place order.',
  },
  {
    name: 'skipLabel',
    type: 'ReactNode',
    default: "'Skip'",
    description: 'Text of the button that passes an optional step.',
  },
  {
    name: 'optionalLabel',
    type: 'ReactNode',
    default: "'(Optional)'",
    description: 'What an optional step says below its label. In Astro it is plain text.',
  },
  {
    name: 'progressLabel',
    type: 'string',
    default: "'Progress'",
    description: 'What a screen reader calls the list of steps.',
  },
  {
    name: 'openFinishedSteps',
    type: 'boolean',
    default: 'false',
    description: 'Lets a press on a finished step go back to it, with the same `onStepChange` as Back.',
  },
  {
    name: 'loading',
    type: 'boolean',
    default: 'false',
    description: 'Work is under way: the main button shows a spinner, and the wizard stays on its step.',
  },
  {
    name: 'loadingLabel',
    type: 'string',
    description: 'The words beside that spinner, such as `Sending…`. Without them it takes the place of the button’s text.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the wizard. In Astro it is `class`.',
  },
]

const usageCode = `import { useState } from 'react'
import { Field, Input, Wizard, type WizardStep } from '@refraction-ui/react'

const steps: WizardStep[] = [
  { id: 'workspace', label: 'Workspace' },
  { id: 'team', label: 'Team', optional: true },
  { id: 'review', label: 'Review' },
]

export function NewWorkspace({ onCreate }: { onCreate: (name: string, people: string) => void }) {
  const [name, setName] = useState('')
  const [people, setPeople] = useState('')

  return (
    <Wizard steps={steps} completeLabel="Create workspace" onComplete={() => onCreate(name, people)}>
      {(index) => {
        if (index === 0)
          return (
            <Field label="Workspace name">
              <Input value={name} onChange={(event) => setName(event.target.value)} />
            </Field>
          )
        if (index === 1)
          return (
            <Field label="Email addresses" hint="Put a comma between two addresses.">
              <Input value={people} onChange={(event) => setPeople(event.target.value)} />
            </Field>
          )
        return (
          <p>
            {name}, with {people || 'nobody else yet'}
          </p>
        )
      }}
    </Wizard>
  )
}`

const astroUsageCode = `---
import { Field, Input, Wizard } from '@refraction-ui/astro'

const steps = [
  { id: 'workspace', label: 'Workspace' },
  { id: 'team', label: 'Team', optional: true },
  { id: 'review', label: 'Review' },
]
---

<form id="new-workspace" method="post">
  <Wizard steps={steps} completeLabel="Create workspace">
    <Field slot="step-0" label="Workspace name" htmlFor="name">
      <Input id="name" name="name" />
    </Field>
    <Field slot="step-1" label="Email addresses" htmlFor="people">
      <Input id="people" name="people" />
    </Field>
    <p slot="step-2">Go back to change something, or create the workspace.</p>
  </Wizard>
</form>

<script>
  const form = document.querySelector<HTMLFormElement>('#new-workspace')
  form?.addEventListener('rfr-wizard-complete', () => form.requestSubmit())
</script>`

const controlledCode = `const [step, setStep] = useState(0)
const [email, setEmail] = useState('')
const [refused, setRefused] = useState(false)

function goTo(next: number) {
  const missing = next > step && !email.includes('@')
  setRefused(missing)
  if (!missing) setStep(next)
}

<Wizard steps={steps} step={step} onStepChange={goTo} nextLabel="Continue" backLabel="Go back">
  …
</Wizard>`

const sendCode = `const [sending, setSending] = useState(false)

async function send() {
  setSending(true)
  await placeOrder(answers)
  setSending(false)
}

<Wizard
  steps={steps}
  openFinishedSteps
  loading={sending}
  loadingLabel="Placing your order…"
  completeLabel="Place order"
  onComplete={send}
>
  …
</Wizard>`

const brandCode = `/* Once for the whole app, or on any element around some wizards. */
:root {
  --rfr-wizard-indicator-size: 1.75rem;
  --rfr-wizard-indicator-radius: 6px;
  --rfr-wizard-indicator-border-width: 0px;
  --rfr-wizard-indicator-font-size: 0.75rem;
  --rfr-wizard-indicator-bg: hsl(var(--muted));
  --rfr-wizard-indicator-bg-current: hsl(var(--foreground));
  --rfr-wizard-indicator-fg-current: hsl(var(--background));
  --rfr-wizard-indicator-bg-complete: hsl(var(--muted));
  --rfr-wizard-indicator-fg-complete: hsl(var(--success-text));
  --rfr-wizard-connector-width: 1px;
  --rfr-wizard-connector-bg-complete: hsl(var(--success-text));

  /* The buttons are those of Button. */
  --rfr-button-bg: hsl(var(--foreground));
  --rfr-button-fg: hsl(var(--background));
  --rfr-button-bg-hover: hsl(var(--foreground) / 0.85);
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function WizardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Wizard</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          Takes people through a longer task one step at a time, such as setting up an account or placing an order.
          They always see where they are and what is still to come.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Next and Back move between the steps, and an optional step can be skipped. Where the steps and the content do
          not fit side by side, the content moves below.
        </p>
        <WizardExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          In React only the current step is on the page, so keep the answers in state outside it. In Astro every step is
          on the page from the start, and the others are hidden.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Horizontal</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className={code}>orientation="horizontal"</code> to put the steps above the content. On a narrow
          screen the steps scroll sideways.
        </p>
        <WizardExamples section="horizontal" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Check a step before going on</h2>
        <p className="text-sm text-muted-foreground">
          Keep the current step yourself with <code className={code}>step</code> and{' '}
          <code className={code}>onStepChange</code>. The wizard then moves only when you change{' '}
          <code className={code}>step</code>, so you can refuse until an answer is right.
        </p>
        <WizardExamples section="controlled" />
        <CodeBlock code={controlledCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Go back to a step, and wait at the end</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>openFinishedSteps</code> a press on a finished step opens it again. While{' '}
          <code className={code}>loading</code> is set, the main button is busy and nobody can leave the step.
        </p>
        <WizardExamples section="sending" />
        <CodeBlock code={sendCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The numbers, the line between them, the labels and the spacing are custom properties. What you leave out
          follows the theme; <code className={code}>wizardTokens</code> lists them all.
        </p>
        <WizardExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={wizardProps} />
      </section>
    </div>
  )
}
