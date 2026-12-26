import type * as React from 'react'
import { MarkupText, type MarkupTextMention } from '@refraction-ui/react-markup-text'
import { MarkupTextExamples } from './examples'

const meta = { title: 'Data Display/MarkupText' }
export default meta

export const Instructions = {
  render: () => <MarkupTextExamples section="instructions" />,
}
export const Message = {
  render: () => <MarkupTextExamples section="message" />,
}
export const LinkSafety = {
  render: () => <MarkupTextExamples section="safety" />,
}
export const Alignment = {
  render: () => <MarkupTextExamples section="alignment" />,
}

const message =
  '**Release day.** @Noor Haddad merged `fix/tide-table` into `main`. Notes are at https://example.com/notes, questions go to mailto:crew@example.com or @harbour.'

const mention = (label: string): MarkupTextMention => {
  const start = message.indexOf(label)
  return { id: label, start, end: start + label.length }
}
const mentions = [mention('@Noor Haddad'), mention('@harbour')]

/** Every kind of run, plain and pressable, in the sizes and on the surfaces text comes in, and across lines. */
export const Everything = {
  render: () => (
    <div className="grid gap-6 text-foreground sm:grid-cols-2">
      <MarkupText as="p" mode="message" text={message} mentions={mentions} onMentionClick={() => {}} />
      <MarkupText as="p" mode="message" text={message} mentions={mentions} className="text-sm text-muted-foreground" />
      <div className="max-w-52 rounded-lg border border-border bg-card p-4 text-sm">
        <MarkupText as="p" mode="message" text={message} mentions={mentions} />
      </div>
      <div className="max-w-52 rounded-lg bg-muted p-4 text-xs">
        <MarkupText as="p" mode="message" text={message} mentions={mentions} onMentionClick={() => {}} />
      </div>
    </div>
  ),
}

/** A brand's own runs, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg text-foreground"
      style={{
        '--rfr-markup-text-strong-fg': 'hsl(var(--primary-text))',
        '--rfr-markup-text-strong-font-weight': '700',
        '--rfr-markup-text-link': 'hsl(var(--foreground))',
        '--rfr-markup-text-link-font-weight': '600',
        '--rfr-markup-text-code-bg': 'hsl(var(--secondary))',
        '--rfr-markup-text-code-fg': 'hsl(var(--secondary-foreground))',
        '--rfr-markup-text-code-radius': '0px',
        '--rfr-markup-text-mention-bg': 'hsl(var(--foreground))',
        '--rfr-markup-text-mention-fg': 'hsl(var(--background))',
        '--rfr-markup-text-mention-radius': '9999px',
      } as React.CSSProperties}
    >
      <MarkupText as="p" mode="message" text={message} mentions={mentions} />
    </div>
  ),
}
