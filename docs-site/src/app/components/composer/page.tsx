import Link from 'next/link'
import { ComposerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'
const link = 'text-primary underline underline-offset-4'
const partHeading = 'pt-2 text-base font-semibold tracking-tight text-foreground'

const textProps = [
  { name: 'value', type: 'string', description: 'The text, when you keep it yourself. Left out, the composer keeps it.' },
  { name: 'defaultValue', type: 'string', description: 'The text it starts with, when the composer keeps it.' },
  { name: 'onChange', type: '(value: string) => void', description: 'Called with the text after every change a person makes, and with an empty one after sending.' },
  { name: 'placeholder', type: 'string', default: "'Message'", description: 'Shown while the text is empty.' },
  { name: 'minLines', type: 'number', default: '1', description: 'How many lines high it is when empty.' },
  { name: 'maxLines', type: 'number', default: '6', description: 'How many lines it grows to. After that the text scrolls.' },
  { name: 'maxLength', type: 'number', description: 'How many characters fit, an emoji counting as one. What is left shows once a fifth remains.' },
  { name: 'triggers', type: 'ComposerTrigger[]', description: 'The characters that open a list, such as `@`. Read once, when the composer first appears.' },
  { name: 'prefixModes', type: 'ComposerPrefixMode[]', description: 'Characters that switch an empty message into a mode, each `{ id, symbol, label, placeholder? }`. Read once, when the composer first appears.' },
  { name: 'collapsePastes', type: 'boolean | { minLines?, minChars?, label? }', default: 'false', description: 'Shows a long paste as one short piece of the text and sends all of it. Long is 10 lines or 1000 characters unless you say otherwise.' },
  { name: 'suggestionsHeading', type: '(trigger: ComposerTrigger) => string | null | undefined', description: 'Words above the rows of the list a trigger opened, read as the name of the group of rows. Nothing for none.' },
  { name: 'renderSuggestion', type: '(candidate, { active, index }) => ReactNode', description: 'What a row of the list shows, in place of `display` and `subtitle`.' },
  { name: 'emojiArtwork', type: 'boolean', default: 'false', description: 'Draws emoji as pictures that look the same on every system.' },
  { name: 'twemojiBaseUrl', type: 'string', description: 'Your own copy of those pictures. Left out, they come from a public server.' },
  { name: 'dir', type: "'ltr' | 'rtl' | 'auto'", description: 'The direction of the text and of the row under it.' },
  { name: 'autoFocus', type: 'boolean', description: 'Puts the cursor in it when it first appears.' },
]

const sendingProps = [
  {
    name: 'onSubmit',
    type: '(submission: ComposerSubmission) => void',
    description: 'Called with what to send: `plainText`, `tokens`, `attachments`, and `editingMessageId`, `replyToMessageId` or `prefixMode` when there is one. The text is already cleared.',
  },
  { name: 'submitOnEnter', type: 'boolean', description: 'Whether Enter sends. Left out, it does, except on a touch screen, where it starts a new line.' },
  { name: 'validator', type: '(text, tokens) => { isValid, reason? }', description: 'Looks at a message before it is sent. A refused one stays, with the `reason` above it.' },
  { name: 'busy', type: 'boolean', default: 'false', description: 'Makes the send button a stop button. Nothing can be sent meanwhile.' },
  { name: 'onStop', type: '() => void', description: 'Called when the stop button is pressed.' },
  { name: 'onRetry', type: '() => void', description: 'Called when the Retry button of the error banner is pressed. Without it the banner has no button.' },
  { name: 'history', type: 'ComposerHistoryEntry[]', description: 'Messages sent before, the oldest first, each `{ text, prefixMode? }`. What is sent from here is added by itself.' },
  { name: 'maxHistory', type: 'number', default: '500', description: 'How many of them are kept.' },
  { name: 'onEditLastRequested', type: '() => void', description: 'Called on the up arrow in an empty composer. Start an edit of the last message here.' },
  { name: 'onEditCancel', type: '() => void', description: 'Called when an edit is cancelled.' },
  { name: 'replyToMessageId', type: 'string', description: 'The message this one answers. It is handed back to `onSubmit`.' },
  { name: 'draftKey', type: 'string', description: 'The name an unsent text is kept under in `draftStore`.' },
  { name: 'draftStore', type: 'ComposerDraftStore', description: 'Where to keep it: an object with `read`, `write` and `clear`.' },
  { name: 'onTypingActivity', type: '() => void', description: 'Called while somebody types, at most once in three seconds.' },
]

const attachmentProps = [
  { name: 'initialAttachments', type: 'ComposerAttachmentDraft[]', description: 'Files that are there from the start.' },
  { name: 'maxAttachments', type: 'number', description: 'How many files a message takes.' },
  { name: 'maxAttachmentSizeBytes', type: 'number', description: 'How large each may be.' },
  { name: 'acceptAttachment', type: '(file) => boolean | string', description: 'Refuses a file. A string is the reason, which `onAttachmentRejected` gets as `detail`.' },
  { name: 'onAttachmentAdd', type: '(attachment, file: File) => void', description: 'Called for each file that is pasted or dropped, with the file itself to upload.' },
  { name: 'onAttachmentRejected', type: '(event) => void', description: 'Called for each file that is not taken, with its `name` and the `reason`.' },
  { name: 'onImagesPasted', type: '(images: File[]) => void', description: 'Takes over pasted PNG and JPEG pictures. Text pasted with them still goes into the message.' },
  { name: 'onPasteError', type: '(error: unknown) => void', description: 'Called when a pasted picture is empty or larger than `maxAttachmentSizeBytes`, or 100 MB without it. None of that paste is taken.' },
  { name: 'attachmentTray', type: 'boolean', default: 'true', description: 'Whether the composer shows the files. Turn it off to show them yourself.' },
]

const lookProps = [
  { name: 'surface', type: "'outlined' | 'filled'", default: "'outlined'", description: 'On the fill of the page, or on a quiet one of its own.' },
  { name: 'leading', type: 'ReactNode', description: 'Your buttons at the start of the row under the text.' },
  { name: 'trailing', type: 'ReactNode', description: 'Your buttons at its end, before the send button.' },
  { name: 'primaryAction', type: '({ hasText, canSend, busy }) => ReactNode', description: 'Your own button in place of send and stop.' },
  { name: 'accessoryPanel', type: 'ReactNode', description: 'What opens under the text, such as an emoji picker. It brings the button that opens it.' },
  { name: 'defaultAccessoryPanelOpen', type: 'boolean', default: 'false', description: 'Whether it is open at first.' },
  { name: 'accessoryPanelOpen', type: 'boolean', description: 'Whether it is open, when you keep that yourself.' },
  { name: 'onAccessoryPanelToggle', type: '(open: boolean) => void', description: 'Called when its button is pressed.' },
  { name: 'readOnly', type: 'boolean', default: 'false', description: 'The text can be selected and copied, not changed.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Nobody can write.' },
  { name: 'disabledPlaceholder', type: 'string', description: 'Shown in place of `placeholder` while it is disabled, such as the reason.' },
  { name: 'strings', type: 'Partial<RefractionComposerStrings>', description: 'Every word it says itself, for another language or another tone. `DEFAULT_COMPOSER_STRINGS` lists them.' },
  { name: 'apiRef', type: 'Ref<ComposerAPI>', description: 'What your code can call: `beginEdit`, `addAttachment`, `updateAttachment`, `insertTextAtCursor`, `setError`, `submit` and more.' },
  { name: 'onEvent', type: '(event: ComposerEvent) => void', description: 'Everything it reports, in one place: `typing`, `paste-trimmed`, `insert-rejected`, `edit-rejected` and `attachment-rejected`.' },
  { name: 'className', type: 'string', description: 'Classes for the box around everything. The ref goes to the text field.' },
]

const triggerProps = [
  { name: 'id', type: 'string', description: 'Required. The `type` of what is picked, in the `tokens` of a message.' },
  { name: 'symbol', type: 'string', description: 'Required. What opens the list: `@`, `/`, `#` or more than one character.' },
  { name: 'resolve', type: '(query) => ComposerCandidate[] | Promise<…>', description: 'Required. The rows for what was typed after the symbol, each `{ id, display, subtitle?, hint?, metadata? }`.' },
  { name: 'scope', type: "'anywhere' | 'startOfLine' | 'startOfMessage'", default: "'anywhere'", description: 'Where the symbol counts.' },
  { name: 'closeOnSpace', type: 'boolean', default: 'true', description: 'Whether a space ends the search.' },
  { name: 'debounceMs', type: 'number', default: '0', description: 'How long to wait after a key before `resolve` is called.' },
  { name: 'maxVisibleResults', type: 'number', default: '6', description: 'How many rows show at most.' },
  { name: 'maxQueryLength', type: 'number', default: '40', description: 'After how many characters the search ends by itself.' },
  { name: 'queryPattern', type: 'RegExp', description: 'What may be typed after the symbol. Anything else ends the search.' },
  { name: 'allowMidWord', type: 'boolean', default: 'false', description: 'Whether the symbol counts inside a word too, as in an email address.' },
  { name: 'extraBoundaryChars', type: 'string[]', description: 'Characters it may follow besides a space, such as `(`.' },
  { name: 'wrapNavigation', type: 'boolean', default: 'true', description: 'Whether the arrow keys go on from the last row to the first.' },
  { name: 'toDisplay', type: '(candidate) => string', description: 'What goes into the text. Left out, it is the symbol and `display`.' },
]

const usageCode = `import { RefractionComposer, type ComposerTrigger } from '@refraction-ui/react'

const people = [
  { id: 'ada', display: 'Ada Lovelace', subtitle: 'Design' },
  { id: 'alan', display: 'Alan Turing', subtitle: 'Engineering' },
]

const mentions: ComposerTrigger = {
  id: 'mention',
  symbol: '@',
  // May also return a promise, so the people can come from your server.
  resolve: (query) =>
    people.filter(({ display }) => display.toLowerCase().includes(query.toLowerCase())),
}

export function MessageField({ onSend }: { onSend: (text: string) => void }) {
  return (
    <RefractionComposer
      placeholder="Send a message…"
      triggers={[mentions]}
      onSubmit={({ plainText }) => onSend(plainText)}
    />
  )
}`

const attachCode = `import { useRef } from 'react'
import { Paperclip } from 'lucide-react'
import { Button, RefractionComposer, type ComposerAPI } from '@refraction-ui/react'

export function MessageWithFiles({ upload }: { upload: (file: File) => Promise<void> }) {
  const composer = useRef<ComposerAPI>(null)
  const input = useRef<HTMLInputElement>(null)

  async function send(id: string, file: File) {
    composer.current?.updateAttachment(id, { status: 'uploading' })
    try {
      await upload(file)
      composer.current?.updateAttachment(id, { status: 'ready' })
    } catch {
      composer.current?.updateAttachment(id, { status: 'error', errorMessage: 'Not uploaded' })
    }
  }

  return (
    <>
      <input
        ref={input}
        type="file"
        hidden
        onChange={(event) => {
          const file = event.target.files?.[0]
          event.target.value = ''
          if (!file) return
          const id = composer.current?.addAttachment({ kind: 'file', name: file.name, sizeBytes: file.size })
          if (id) send(id, file)
        }}
      />
      <RefractionComposer
        apiRef={composer}
        onAttachmentAdd={({ id }, file) => send(id, file)}
        leading={
          <Button size="icon-sm" variant="ghost" aria-label="Attach a file" onClick={() => input.current?.click()}>
            <Paperclip aria-hidden="true" className="size-4" />
          </Button>
        }
      />
    </>
  )
}`

const brandCode = `:root {
  --rfr-composer-bg: hsl(var(--muted));
  --rfr-composer-border: transparent;
  --rfr-composer-radius: 1.75rem;
  --rfr-composer-padding-x: 1.25rem;
  --rfr-composer-send-bg: hsl(var(--foreground));
  --rfr-composer-send-fg: hsl(var(--background));
  --rfr-composer-send-radius: 0.75rem;
}`

const astroUsageCode = `---
import { RefractionInteractiveComposer } from '@refraction-ui/astro'
---

<RefractionInteractiveComposer id="message" placeholder="Send a message…" />

<script>
  document.getElementById('message')?.addEventListener('refraction:submit', (event) => {
    const { plainText, attachments } = (event as CustomEvent).detail
    console.log(plainText, attachments)
  })
</script>`

const astroPartsCode = `---
import { Button, Composer, RefractionInteractiveComposer } from '@refraction-ui/astro'
---

<!-- Buttons of your own, and pictures that are pasted. -->
<RefractionInteractiveComposer id="reply" placeholder="Write a reply…" maxAttachments={5}>
  <Button slot="leading" size="sm" variant="ghost">Attach</Button>
</RefractionInteractiveComposer>

<!-- Nothing to write in: for a visitor who has not signed in. -->
<Composer placeholder="Sign in to join the conversation" />

<script>
  document.getElementById('reply')?.addEventListener('refraction:images-pasted', (event) => {
    const { images, api } = (event as CustomEvent).detail
    for (const file of images) {
      const id = api.addAttachment({ kind: 'image', name: file.name, sizeBytes: file.size })
      // Upload the file, then:
      if (id) api.updateAttachment(id, { status: 'ready' })
    }
  })
</script>`

export default function ComposerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Composer</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The place where a chat message is written. It grows with the text, lists people, commands and emoji while you
          type, takes files, and hands you the finished message.
        </p>
      </div>

      <section className="space-y-4">
        <ComposerExamples section="basic" />
        <p className="text-sm text-muted-foreground">
          Enter sends, Shift and Enter start a new line. A message without words or files cannot be sent.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Mentions</h2>
        <p className="text-sm text-muted-foreground">
          A trigger is a character and a function that finds what fits. What is picked becomes one piece of the text:
          Backspace removes all of it, and <code className={code}>onSubmit</code> says who was meant.
        </p>
        <ComposerExamples section="mentions" />
        <p className="text-sm text-muted-foreground">
          The faces come from <code className={code}>renderSuggestion</code>. While a promise is under way the list says
          so, and when it fails it offers to try again.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Commands and emoji</h2>
        <p className="text-sm text-muted-foreground">
          With the scope <code className={code}>startOfMessage</code>, a <code className={code}>/</code> in the middle
          of a sentence stays a slash. <code className={code}>createEmojiTrigger()</code> is a ready-made trigger for every
          emoji, and turns a finished <code className={code}>:fire:</code> into one by itself.
        </p>
        <ComposerExamples section="slashAndEmoji" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Attachments</h2>
        <p className="text-sm text-muted-foreground">
          Files can be pasted, dropped on it, or added by a button of yours. Each one shows what kind it is, how far its
          upload is, or that it failed. Uploading is up to you.
        </p>
        <ComposerExamples section="attachments" />
        <CodeBlock frameworks={{ react: attachCode }} />
        <p className="text-sm text-muted-foreground">
          To show the files your own way, set <code className={code}>attachmentTray={'{false}'}</code>. The composer
          still counts them and sends them.
        </p>
        <ComposerExamples section="hostAttachments" />
        <p className="text-sm text-muted-foreground">
          <code className={code}>onImagesPasted</code> hands you pasted PNG and JPEG pictures and keeps the text that
          came with them. Without it, a paste with files in it adds the files alone.
        </p>
        <ComposerExamples section="clipboard" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Emoji panel</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>accessoryPanel</code> opens under the text, inside the composer, so it never covers what
          is being written. This one holds an{' '}
          <Link href="/components/emoji-picker" className={link}>
            emoji picker
          </Link>
          .
        </p>
        <ComposerExamples section="expressionPanel" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Emoji as pictures</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>emojiArtwork</code> draws emoji the same on every system. Copying, undoing and the
          cursor work as before, and an emoji without a picture stays as the system draws it.
        </p>
        <ComposerExamples section="unicode" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Buttons of your own</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>leading</code> and <code className={code}>trailing</code> put them in the row under the
          text. Give a button that is only an icon an <code className={code}>aria-label</code>.
        </p>
        <ComposerExamples section="toolbar" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While an answer is written</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className={code}>busy</code> and the send button becomes a stop button. The next message can be
          written meanwhile, but not sent.
        </p>
        <ComposerExamples section="busyStop" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">For a coding agent</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>prefixModes</code> a first character switches the message into a mode, as{' '}
          <code className={code}>!</code> does for a shell command; Backspace in the empty field leaves it. With{' '}
          <code className={code}>history</code> the up arrow brings back what was sent, and Ctrl and R search it.
        </p>
        <ComposerExamples section="agent" />
        <p className="text-sm text-muted-foreground">
          <code className={code}>collapsePastes</code> shows a long paste as one short piece and sends all of it. The{' '}
          <code className={code}>hint</code> of a command says what may follow it, until somebody types that.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Editing a message</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>beginEdit</code> puts a sent message back into the composer, and{' '}
          <code className={code}>onSubmit</code> then says which one it was. Esc cancels and brings back what was being
          written before.
        </p>
        <ComposerExamples section="editMode" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Surface</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>filled</code> is quieter, and takes the fill of the page while somebody writes.
        </p>
        <ComposerExamples section="surface" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <ComposerExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In Astro</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>RefractionInteractiveComposer</code> writes, sends, and takes pasted pictures. Lists of
          suggestions, the emoji panel, dropped files and editing are in React only.{' '}
          <code className={code}>Composer</code> is the same frame without a field to write in. Both take buttons in the
          slots <code className={code}>leading</code> and <code className={code}>trailing</code>.
        </p>
        <CodeBlock frameworks={{ astro: astroPartsCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          The text is a real text field, so spelling, dictation and undo work as everywhere else. In an open list the
          arrow keys move, Enter and Tab pick, and Esc closes it, while the cursor stays in the text. A screen reader
          hears how many rows there are and why a message was refused.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, corners and sizes are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>composerTokens</code> lists them all. The list of suggestions looks like every other
          menu (<code className={code}>--rfr-menu-*</code>).
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <p className="text-sm text-muted-foreground">These are the props of the React component.</p>
        <h3 className={partHeading}>The text</h3>
        <PropsTable props={textProps} />
        <h3 className={partHeading}>Sending and editing</h3>
        <PropsTable props={sendingProps} />
        <h3 className={partHeading}>Attachments</h3>
        <PropsTable props={attachmentProps} />
        <h3 className={partHeading}>Look, buttons and control</h3>
        <PropsTable props={lookProps} />
        <h3 className={partHeading}>ComposerTrigger</h3>
        <PropsTable props={triggerProps} />
      </section>
    </div>
  )
}
