import { IncomingCallCardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const incomingCallCardProps = [
  {
    name: 'callerName',
    type: 'string',
    description: "Required. Who is calling. The avatar shows its initials when there is no picture.",
  },
  {
    name: 'avatarUrl',
    type: 'string',
    description: "The caller's picture. The initials show until it is there.",
  },
  {
    name: 'kind',
    type: "'audio' | 'video'",
    default: "'audio'",
    description: 'The kind of call. It changes the line under the name and the icon of Accept.',
  },
  {
    name: 'kindLabel',
    type: 'string',
    description: 'Your own words in place of “Incoming audio call” or “Incoming video call”.',
  },
  {
    name: 'detail',
    type: 'React.ReactNode',
    description: 'Where the call comes from, such as a meeting or a team.',
  },
  {
    name: 'onAccept',
    type: '() => void',
    description: 'Required. Called when Accept is pressed.',
  },
  {
    name: 'onDecline',
    type: '() => void',
    description: 'Required. Called when Decline is pressed, on Esc with `escapeBehavior="decline"`, and when the time is up and there is no `onTimeout`.',
  },
  {
    name: 'onDismiss',
    type: '() => void',
    description: 'Called on Esc with `escapeBehavior="dismiss"`. Hide the card here; the call goes on ringing.',
  },
  {
    name: 'onTimeout',
    type: '() => void',
    description: 'Called once when the time is up. Without it, `onDecline` is called.',
  },
  {
    name: 'acceptLabel',
    type: 'string',
    default: "'Accept'",
    description: 'The words on Accept.',
  },
  {
    name: 'declineLabel',
    type: 'string',
    default: "'Decline'",
    description: 'The words on Decline.',
  },
  {
    name: 'timeoutSeconds',
    type: 'number',
    description: 'How long the call rings, in seconds. Shows the time left, which the card counts down itself.',
  },
  {
    name: 'remaining',
    type: 'number',
    description: 'The seconds left, when your app keeps the time. The card then counts nothing itself.',
  },
  {
    name: 'countdownLabel',
    type: '(remainingSeconds: number, time: string) => string',
    default: 'Ends in m:ss',
    description: 'The words for the time left, which it gets in seconds and as m:ss.',
  },
  {
    name: 'escapeBehavior',
    type: "'none' | 'decline' | 'dismiss'",
    default: "'none'",
    description: 'What Esc does while the focus is in the card.',
  },
  {
    name: 'layout',
    type: "'overlay' | 'window'",
    default: "'overlay'",
    description: 'A card over your app, at the top right on a wide screen, or all of a small window of its own.',
  },
  {
    name: 'autoFocus',
    type: 'boolean',
    default: 'true',
    description: 'Move the focus to the card when it appears, and back when it goes.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the card.',
  },
]

const usageCode = `import { IncomingCallCard } from '@refraction-ui/react'

interface RingingProps {
  call: { from: { name: string; avatarUrl: string }; video: boolean; team: string }
  onAnswer: () => void
  onReject: () => void
  onHide: () => void
  onMissed: () => void
}

export function Ringing({ call, onAnswer, onReject, onHide, onMissed }: RingingProps) {
  return (
    <IncomingCallCard
      callerName={call.from.name}
      avatarUrl={call.from.avatarUrl}
      kind={call.video ? 'video' : 'audio'}
      detail={call.team}
      timeoutSeconds={30}
      escapeBehavior="dismiss"
      onAccept={onAnswer}
      onDecline={onReject}
      onDismiss={onHide}
      onTimeout={onMissed}
    />
  )
}`

const brandCode = `.our-app {
  --rfr-incoming-call-card-radius: 1.75rem;
  --rfr-incoming-call-card-width: 20rem;
  --rfr-incoming-call-card-halo-border: hsl(var(--success) / 0.4);
  --rfr-incoming-call-card-pulse-bg: hsl(var(--success) / 0.4);
  --rfr-incoming-call-card-button-radius: 0.75rem;
}`

export default function IncomingCallCardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Incoming Call Card</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Someone is calling: who it is, where from, and how long it still rings, with Accept and Decline. It is
          hard to miss and hard to answer by accident, over your app or in a small window of its own.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Over your app</h2>
        <p className="text-sm text-muted-foreground">
          Answer, decline, or let the 20 seconds run out. With{' '}
          <code className={code}>escapeBehavior=&quot;dismiss&quot;</code> Esc hides the card and the call goes on
          ringing. A click beside the card does nothing.
        </p>
        <IncomingCallCardExamples section="overlay" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Video call</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>kind=&quot;video&quot;</code> changes the line under the name and the icon of
          Accept. <code className={code}>detail</code> says where the call comes from.
        </p>
        <IncomingCallCardExamples section="video" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A window of its own</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>layout=&quot;window&quot;</code> fills whatever it is in, such as the small call
          window of a desktop app. The words on the buttons are yours to set.
        </p>
        <IncomingCallCardExamples section="window" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own clock</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className={code}>remaining</code> when your app knows how long the call still rings. The card
          shows it, and calls <code className={code}>onTimeout</code> once at zero.
        </p>
        <IncomingCallCardExamples section="countdown" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every part follows the theme. To change one, set its custom property on the card or on
          anything around it; <code className={code}>incomingCallCardTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The card takes the focus when it appears, so a screen reader says who is calling, what kind of call it
            is and where it comes from.
          </li>
          <li>
            The focus is on the card and not on Accept, so a stray Enter or Space answers nothing. Tab goes to
            Decline, then to Accept. When the card goes, the focus returns to where it was.
          </li>
          <li>
            Your app stays usable while it rings. Esc does nothing unless you set{' '}
            <code className={code}>escapeBehavior</code>.
          </li>
          <li>
            Accept and Decline each have words and an icon of their own beside their colour, and are at least 44
            pixels high.
          </li>
          <li>
            The time left is not read out every second.
          </li>
          <li>
            For people who ask for less motion, the pulse around the picture stands still. The card makes no sound;
            the ringing is up to your app.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={incomingCallCardProps} />
      </section>
    </div>
  )
}
