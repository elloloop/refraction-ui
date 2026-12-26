import { FeedbackDialogExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const dialogProps = [
  {
    name: 'children',
    type: 'ReactElement',
    description:
      'The button that opens it: a `FeedbackButton`, or any one element that takes `onClick` and a ref. In Astro, whatever stands inside.',
  },
  {
    name: 'onSubmit',
    type: '(data: FeedbackData) => void | Promise<void>',
    description:
      'Sends what was written. The form waits for the promise, then says thank you; when it fails, the form says so and keeps the text. In Astro this is the event `submit`, with the same data in `detail`: `waitUntil` takes the promise, and `preventDefault` says at once that it failed.',
  },
  {
    name: 'type',
    type: "'text' | 'video' | 'general'",
    default: "'general'",
    description: 'What the feedback is about. It comes back in the data, and `video` makes the dialog wider.',
  },
  {
    name: 'labels',
    type: 'Partial<FeedbackDialogLabels>',
    description: 'The words of the dialog, below. Each one you leave out stays in English.',
  },
  {
    name: 'open',
    type: 'boolean',
    description: 'Whether it is open, when your app holds that. In Astro, whether it starts open.',
  },
  {
    name: 'defaultOpen',
    type: 'boolean',
    default: 'false',
    description: 'Whether it starts open. React only.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when it opens or closes. In Astro this is the event `openchange`, with `open` in `detail`.',
  },
  {
    name: 'withOverlay',
    type: 'boolean',
    default: 'true',
    description: 'Whether it shades the page and holds it still. `false` suits a form that stands in the page.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'More classes for the dialog. In Astro this is `class`.',
  },
]

const dataFields = [
  { name: 'comment', type: 'string', description: 'What was written. It is never empty.' },
  { name: 'email', type: 'string', description: 'The address to answer to, where one was given.' },
  { name: 'type', type: "'text' | 'video' | 'general'", description: 'The `type` of the dialog.' },
]

const labelFields = [
  { name: 'title', type: 'string', default: "'Send Feedback'", description: 'The heading, which names the dialog.' },
  { name: 'description', type: 'string', description: 'A line under the heading that says more. Without one there is none.' },
  { name: 'comment', type: 'string', default: "'Feedback comment'", description: 'The name of the comment field, for a screen reader.' },
  { name: 'commentPlaceholder', type: 'string', default: "'Your feedback...'", description: 'What stands in it while it is empty.' },
  { name: 'email', type: 'string', default: "'Email'", description: 'The name of the address field, for a screen reader.' },
  { name: 'emailPlaceholder', type: 'string', default: "'Email (optional)'", description: 'What stands in it while it is empty.' },
  { name: 'cancel', type: 'string', default: "'Cancel'", description: 'The button that leaves the form.' },
  { name: 'submit', type: 'string', default: "'Submit'", description: 'The button that sends it.' },
  { name: 'submitting', type: 'string', default: "'Submitting...'", description: 'The same button while it is sent.' },
  { name: 'error', type: 'string', default: "'Your feedback could not be sent. Please try again.'", description: 'Said when it could not be sent.' },
  { name: 'success', type: 'string', default: "'Thank you for your feedback!'", description: 'The thank you.' },
  { name: 'close', type: 'string', default: "'Close'", description: 'The button under the thank you.' },
]

const usageCode = `import { FeedbackButton, FeedbackDialog, type FeedbackData } from '@refraction-ui/react'

async function send(feedback: FeedbackData) {
  const response = await fetch('/api/feedback', {
    method: 'POST',
    body: JSON.stringify(feedback),
  })
  // The form then says that it was not sent, and keeps the text.
  if (!response.ok) throw new Error('The feedback was not sent')
}

export function Feedback() {
  return (
    <FeedbackDialog onSubmit={send}>
      <FeedbackButton>Send feedback</FeedbackButton>
    </FeedbackDialog>
  )
}`

const astroCode = `---
import { FeedbackButton, FeedbackDialog } from '@refraction-ui/astro'
---

<FeedbackDialog id="feedback">
  <FeedbackButton>Send feedback</FeedbackButton>
</FeedbackDialog>

<script>
  import type { FeedbackSubmitEvent } from '@refraction-ui/astro'

  async function send(feedback: FeedbackSubmitEvent['detail']) {
    const response = await fetch('/api/feedback', { method: 'POST', body: JSON.stringify(feedback) })
    // The form then says that it was not sent, and keeps the text.
    if (!response.ok) throw new Error('The feedback was not sent')
  }

  document.getElementById('feedback')?.addEventListener('submit', (event) => {
    const { detail, waitUntil } = event as FeedbackSubmitEvent
    waitUntil(send(detail))
  })
</script>`

const labelsCode = `<FeedbackDialog
  onSubmit={send}
  labels={{
    title: 'Écrivez-nous',
    description: 'Ce qui marche, et ce qui gêne.',
    comment: 'Votre avis',
    commentPlaceholder: 'Votre avis…',
    email: 'E-mail',
    emailPlaceholder: 'E-mail (facultatif)',
    cancel: 'Annuler',
    submit: 'Envoyer',
    submitting: 'Envoi…',
    error: 'Votre avis n’est pas parti. Réessayez.',
    success: 'Merci !',
    close: 'Fermer',
  }}
>
  <FeedbackButton aria-label="Donner votre avis">Votre avis</FeedbackButton>
</FeedbackDialog>`

const typeCode = `<FeedbackDialog type="video" onSubmit={send}>
  <FeedbackButton className="border border-input bg-background text-foreground hover:bg-muted">
    Report a problem
  </FeedbackButton>
</FeedbackDialog>`

const typeAstroCode = `<FeedbackDialog type="video">
  <FeedbackButton class="border border-input bg-background text-foreground hover:bg-muted">
    Report a problem
  </FeedbackButton>
</FeedbackDialog>`

const brandCode = `/* On :root for every feedback dialog, or on any element around one. */
:root {
  --rfr-feedback-dialog-width: 24rem;
  --rfr-feedback-dialog-comment-height: 10rem;
  --rfr-feedback-dialog-field-gap: 1rem;
  --rfr-feedback-dialog-success-icon-fg: hsl(var(--primary));
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function FeedbackDialogPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Feedback Dialog</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A button and the short form it opens: a comment, an address to answer to, and a thank you once it is sent.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <FeedbackDialogExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Sending is up to your app. When it fails, the form says so, loses nothing, and can be sent again.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">About a video or a text</h2>
        <p className="text-sm text-muted-foreground">
          <Code>type</Code> says what the feedback is about. Classes on <Code>FeedbackButton</Code> replace its own look.
        </p>
        <FeedbackDialogExamples section="type" />
        <CodeBlock frameworks={{ react: typeCode, astro: typeAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In another language</h2>
        <p className="text-sm text-muted-foreground">
          <Code>labels</Code> holds the words of the form, of the thank you, and of what it says when it was not sent.
        </p>
        <CodeBlock frameworks={{ react: labelsCode, astro: labelsCode.replace('\n  onSubmit={send}', '') }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          <Code>feedbackDialogTokens</Code> lists what only this dialog has. The rest it shares: its panel follows{' '}
          <Code>--rfr-dialog-*</Code>, its fields <Code>--rfr-textarea-*</Code> and <Code>--rfr-input-*</Code>, its
          buttons <Code>--rfr-button-*</Code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>The focus goes to the comment, stays in the dialog, and comes back to the button.</li>
          <li>Escape, Cancel and a press beside it close it. What was written is still there when it opens again.</li>
          <li>The thank you is read out, and the focus moves to Close.</li>
          <li>That it could not be sent is read out at once, and the focus is on Submit again.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={dialogProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">What it sends</h2>
        <PropsTable props={dataFields} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Labels</h2>
        <PropsTable props={labelFields} />
      </section>
    </div>
  )
}
