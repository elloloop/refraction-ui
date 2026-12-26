import { StepCardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const STEP_STATUS_TYPE =
  "'notDetermined' | 'needed' | 'checking' | 'granted' | 'failed'"

const stepCardProps = [
  {
    name: 'title',
    type: 'string',
    description: 'Name of the step. It is the heading of the card, names the card and starts each announcement. Required.',
  },
  {
    name: 'headingLevel',
    type: 'number',
    default: '3',
    description: 'Level of the title as a heading, 1 to 6, to fit the headings around the card.',
  },
  {
    name: 'icon',
    type: 'React.ReactNode',
    description: 'Decorative icon shown in a muted square; hidden from screen readers.',
  },
  {
    name: 'reason',
    type: 'React.ReactNode',
    description: 'Why the app needs this step. Always shown, even when collapsed.',
  },
  {
    name: 'status',
    type: `StepStatus (${STEP_STATUS_TYPE})`,
    default: "'notDetermined'",
    description:
      'Current status. Shown as a pill with an icon and text; a change is announced politely.',
  },
  {
    name: 'statusLabel',
    type: 'string',
    description:
      'Visible status text. Defaults to "Not checked yet", "Needed", "Checking…", "Granted" or "Failed".',
  },
  {
    name: 'actionLabel',
    type: 'string',
    description: 'Label of the single action button. Without it no button is rendered.',
  },
  {
    name: 'onAction',
    type: '() => void',
    description: 'Called when the action button is pressed. Without it the button is disabled.',
  },
  {
    name: 'instructions',
    type: 'readonly string[]',
    description:
      'What to do, as a numbered list. `**words**` are bold and `{token}` is replaced by a node of `inline`. Blank ones are left out.',
  },
  {
    name: 'instructionsTitle',
    type: 'string',
    description: 'Label above the instructions; also names the list.',
  },
  {
    name: 'troubleshooting',
    type: 'string | readonly string[]',
    description:
      'Tips that open below the action, written like `instructions`. One string is a paragraph, several are a list.',
  },
  {
    name: 'troubleshootingTitle',
    type: 'string',
    default: "'Having trouble?'",
    description: 'Words of the button that opens the tips.',
  },
  {
    name: 'liveHint',
    type: 'string',
    description: "Hint shown while `status` is `'checking'`, and read with the announcement.",
  },
  {
    name: 'expanded',
    type: 'boolean',
    default: 'true',
    description:
      'Shows the instructions, the action and the tips. With `false` the card is its icon, title, reason, status and hint.',
  },
  {
    name: 'inline',
    type: 'Record<string, React.ReactNode>',
    description: 'Nodes for `{token}` placeholders in instructions and troubleshooting.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the card root.',
  },
]

const instructionListProps = [
  {
    name: 'steps',
    type: 'readonly string[]',
    description:
      'The steps in order. `**words**` are bold and `{token}` is replaced by a node of `inline`. Blank ones are left out, and with none left nothing is shown. Required.',
  },
  {
    name: 'title',
    type: 'string',
    description: 'Label above the list; also names the list for screen readers.',
  },
  {
    name: 'inline',
    type: 'Record<string, React.ReactNode>',
    description: 'Nodes for `{token}` placeholders in the steps.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the muted well.',
  },
]

const usageCode = `import { StepCard, type StepStatus } from '@refraction-ui/react'
import { MicIcon } from './icons'

interface MicrophoneStepProps {
  status: StepStatus // 'notDetermined' | 'needed' | 'checking' | 'granted' | 'failed'
  openSettings: () => void
}

export function MicrophoneStep({ status, openSettings }: MicrophoneStepProps) {
  return (
    <StepCard
      icon={<MicIcon />}
      title="Microphone"
      reason="So people in your calls can hear you."
      status={status}
      actionLabel="Open System Settings"
      onAction={openSettings}
      instructionsTitle="How to allow it"
      instructions={[
        'Open **System Settings** with {settingsKey}.',
        'Go to **Privacy & Security → Microphone**.',
        'Turn on **Refraction**.',
      ]}
      inline={{ settingsKey: <kbd>⌘ ,</kbd> }}
      liveHint="Waiting for you to turn on Refraction…"
      troubleshooting="If Refraction is not listed, quit and reopen the app."
    />
  )
}`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-step-card-radius: 1rem;
  --rfr-step-card-shadow: none;
  --rfr-step-card-icon-radius: 9999px;
  --rfr-step-card-icon-bg: hsl(var(--primary));
  --rfr-step-card-icon-fg: hsl(var(--primary-foreground));
  --rfr-instruction-list-bg: hsl(var(--accent));
  --rfr-instruction-list-fg: hsl(var(--accent-foreground));
}`

const code = (value: string) => <code className="text-xs bg-muted px-1 rounded-sm">{value}</code>

export default function StepCardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Step Card</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One step of a setup, such as giving an app the microphone. The card says why the step is
          needed, how to do it and where it stands, and its status changes in place as the person
          goes along. {code('InstructionList')} is its numbered list on its own.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          The instructions are plain strings. {code('**Privacy & Security**')} is bold, as the words
          to look for on the screen should be, and {code('inline')} puts a node such as a key in the
          place of {code('{settingsKey}')}.
        </p>
        <StepCardExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Statuses</h2>
        <p className="text-sm text-muted-foreground">
          There are five, each with its own icon and words, so that none is told by its colour
          alone. {code('statusLabel')} changes the words.
        </p>
        <StepCardExamples section="statuses" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Live status</h2>
        <p className="text-sm text-muted-foreground">
          Press the button: the card goes to {code('checking')} and shows its{' '}
          {code('liveHint')}, and two seconds later to {code('granted')}. Each change is read out
          by a screen reader.
        </p>
        <StepCardExamples section="live" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Setup guide</h2>
        <p className="text-sm text-muted-foreground">
          Several cards make a guide. {code('expanded')} opens only the step the person is at; the
          others show their name, reason and status.
        </p>
        <StepCardExamples section="guide" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Instruction list</h2>
        <p className="text-sm text-muted-foreground">
          A numbered list in a muted well, for instructions outside a card.
        </p>
        <StepCardExamples section="instruction-list" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The card, its icon, the hint and the instructions are custom properties. Each one left
          out follows the theme; {code('stepCardTokens')} and {code('instructionListTokens')} list
          them all. The action follows the properties of Button, the status those of Badge.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-1 pl-5 text-sm text-muted-foreground">
          <li>
            The card is a {code('role="group"')} named by its title, which is a heading of
            level 3; {code('headingLevel')} sets another.
          </li>
          <li>
            The status is a visible text label with an icon; colour only reinforces it.
          </li>
          <li>
            Status changes are announced through a visually hidden {code('role="status"')}{' '}
            {code('aria-live="polite"')} region with the step title (and the live hint while
            checking). The first render is silent, and label-only changes are not re-announced.
          </li>
          <li>
            Instructions are a real {code('<ol>')} with native numbers, named by the
            instructions title.
          </li>
          <li>
            The action and the troubleshooting disclosure are native buttons with the focus-visible
            ring; the disclosure exposes {code('aria-expanded')} and {code('aria-controls')}, and
            the troubleshooting button takes a press over a height of 44 px.
          </li>
          <li>
            The spinner and the disclosure animation stop under {code('prefers-reduced-motion')}.
          </li>
        </ul>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In Flutter</h2>
        <p className="text-sm text-muted-foreground">
          The Flutter package has the same two as {code('RefractionStepCard')} and{' '}
          {code('RefractionInstructionList')}. Their properties have the names used here, and{' '}
          {code('RefractionStepStatus')} has the same five statuses. {code('troubleshooting')} is
          always a list there.
        </p>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">StepCard props</h2>
        <PropsTable props={stepCardProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">InstructionList props</h2>
        <PropsTable props={instructionListProps} />
      </section>
    </div>
  )
}
