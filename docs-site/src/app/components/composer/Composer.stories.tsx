import * as React from 'react'
import { RefractionComposer, type ComposerAPI, type ComposerTrigger } from '@refraction-ui/react-composer'
import { Button } from '@refraction-ui/react-button'
import { ComposerExamples } from './examples'

const meta = { title: 'Chat & AI/Composer' }
export default meta

type Draft = Omit<React.ComponentProps<typeof RefractionComposer>, 'apiRef'> & { onReady?: (api: ComposerAPI) => void }

/** A composer brought into a state that only its API reaches. */
function Draft({ onReady, ...props }: Draft) {
  const api = React.useRef<ComposerAPI>(null)
  React.useEffect(() => {
    if (api.current) onReady?.(api.current)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])
  return <RefractionComposer apiRef={api} {...props} />
}

const type = (text: string) => (api: ComposerAPI) => api.setValue(text, { start: text.length, end: text.length })

const people = (resolve: ComposerTrigger['resolve']): ComposerTrigger[] => [{ id: 'mention', symbol: '@', resolve }]

const found: ComposerTrigger['resolve'] = () => [
  { id: 'design', display: 'Design', subtitle: '8 people' },
  { id: 'support', display: 'Support', subtitle: 'Answers within a working day' },
  { id: 'platform', display: 'Platform engineering and reliability', subtitle: '24 people' },
  { id: 'everyone', display: 'Everyone' },
]

const paperclip = (
  <svg aria-hidden="true" viewBox="0 0 24 24" className="size-4" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
    <path d="m21.4 11.1-9.2 9.2a6 6 0 0 1-8.5-8.5l8.6-8.6a4 4 0 1 1 5.6 5.7l-8.6 8.5a2 2 0 0 1-2.8-2.8l8.5-8.5" />
  </svg>
)

const attach = <Button size="icon-sm" variant="ghost" aria-label="Attach a file" className="text-muted-foreground">{paperclip}</Button>

/** Every state side by side: this is what is looked at in every theme. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <div className="grid grid-cols-4 items-start gap-4 pb-44">
        <Draft triggers={people(found)} onReady={type('Thanks @')} />
        <Draft triggers={people(() => [])} onReady={type('Thanks @zed')} />
        <Draft triggers={people(() => new Promise(() => undefined))} onReady={type('Thanks @de')} />
        <Draft triggers={people(() => Promise.reject(new Error('People could not be loaded.')))} onReady={type('Thanks @de')} />
      </div>
      <div className="grid grid-cols-3 items-start gap-4">
        <RefractionComposer placeholder="Send a message…" leading={attach} />
        <RefractionComposer surface="filled" placeholder="Send a message…" leading={attach} />
        <RefractionComposer defaultValue="We ship on Thursday, after the last review." leading={attach} />
        <RefractionComposer minLines={3} placeholder="Three lines when empty" accessoryPanel="Emoji" />
        <RefractionComposer surface="filled" accessoryPanel={<p className="p-4 text-sm text-muted-foreground">What the host puts in the panel.</p>} defaultAccessoryPanelOpen placeholder="Panel open" />
        <RefractionComposer busy placeholder="Writing an answer…" />
        <RefractionComposer readOnly defaultValue="You can select and copy this." />
        <RefractionComposer readOnly placeholder="Nothing here yet" />
        <RefractionComposer disabled disabledPlaceholder="Messages are turned off" leading={attach} />
        <Draft
          defaultValue="A draft that is kept"
          onReady={(api) => api.setError('The message could not be sent. Check your connection, then try again.')}
        />
        <Draft onReady={(api) => api.beginEdit({ value: 'We ship on Friday.', messageId: 'm1' })} />
        <div className="space-y-4">
          <RefractionComposer maxLength={40} defaultValue="Nearly as long as it may be, so" />
          <RefractionComposer maxLength={40} defaultValue="Longer than it may be, so it cannot be sent yet" />
        </div>
      </div>
      <div className="grid grid-cols-2 items-start gap-4">
        <Draft
          defaultValue="Everything for the review"
          leading={attach}
          initialAttachments={[
            { kind: 'file', name: 'notes.pdf' },
            { kind: 'image', name: 'a-photograph-with-a-name-that-goes-on-for-far-too-long.png' },
            { kind: 'image', name: 'plan.png' },
            { kind: 'video', name: 'tour.mp4' },
            { kind: 'audio', name: 'call.m4a' },
            { kind: 'file', name: 'archive.zip' },
            { kind: 'text', name: 'Pasted text' },
          ]}
          onReady={(api) => {
            const [, long, plan, tour, call, archive] = api.getState().attachments
            api.updateAttachment(long.id, { status: 'ready' })
            api.updateAttachment(plan.id, { status: 'uploading', progress: 0.65 })
            api.updateAttachment(tour.id, { status: 'uploading' })
            api.updateAttachment(call.id, { status: 'ready' })
            api.updateAttachment(archive.id, { status: 'error', errorMessage: 'Larger than 10 MB' })
          }}
        />
        <Draft
          defaultValue="Hello"
          triggers={people(found)}
          onReady={(api) => {
            api.setValue('@de', { start: 3, end: 3 })
            setTimeout(() => {
              api.applySuggestion(0)
              api.insertTextAtCursor(' will look at it this afternoon, and anything that is still open then goes to the next release.')
            })
          }}
        />
      </div>
    </div>
  ),
}

/** A brand's own composer, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-[28rem]"
      style={{
        '--rfr-composer-bg': 'hsl(var(--muted))',
        '--rfr-composer-border': 'transparent',
        '--rfr-composer-border-hover': 'transparent',
        '--rfr-composer-ring': 'hsl(var(--foreground))',
        '--rfr-composer-radius': '1.75rem',
        '--rfr-composer-padding-x': '1.25rem',
        '--rfr-composer-font-size': '1rem',
        '--rfr-composer-shadow': 'none',
        '--rfr-composer-placeholder': 'hsl(var(--foreground))',
        '--rfr-composer-chip-bg': 'hsl(var(--background))',
        '--rfr-composer-chip-radius': '9999px',
        '--rfr-composer-send-radius': '0.75rem',
        '--rfr-composer-send-size': '2.5rem',
        '--rfr-composer-send-bg': 'hsl(var(--foreground))',
        '--rfr-composer-send-fg': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      <RefractionComposer
        placeholder="Tell us about your project"
        leading={attach}
        initialAttachments={[{ kind: 'file', name: 'brief.pdf' }]}
      />
    </div>
  ),
}

export const Basic = { render: () => <ComposerExamples section="basic" /> }
export const Mentions = { render: () => <ComposerExamples section="mentions" /> }
export const SlashAndEmoji = {
  render: () => <ComposerExamples section="slashAndEmoji" />,
}
export const Attachments = {
  render: () => <ComposerExamples section="attachments" />,
}
export const HostDrawnAttachments = {
  render: () => <ComposerExamples section="hostAttachments" />,
}
export const BusyStop = { render: () => <ComposerExamples section="busyStop" /> }
export const EditMode = { render: () => <ComposerExamples section="editMode" /> }
export const States = { render: () => <ComposerExamples section="states" /> }

export const KeyboardUnicode = { render: () => <ComposerExamples section="unicode" /> }
export const ClipboardPaste = { render: () => <ComposerExamples section="clipboard" /> }

export const IconToolbar = { render: () => <ComposerExamples section="toolbar" /> }

export const CodingAgent = { render: () => <ComposerExamples section="agent" /> }
