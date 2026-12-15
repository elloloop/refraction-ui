'use client'

import * as React from 'react'
import {
  RefractionComposer,
  createEmojiTrigger,
  type ComposerAPI,
  type ComposerAttachmentDraft,
  type ComposerSubmission,
  type ComposerTrigger,
} from '@refraction-ui/react-composer'
import { Button } from '@refraction-ui/react-button'
import { DropdownMenu, DropdownMenuTrigger, DropdownMenuContent, DropdownMenuItem } from '@refraction-ui/react-dropdown-menu'
import { EmojiPicker } from '@refraction-ui/react-emoji-picker'

interface ComposerExamplesProps {
  section:
    | 'unicode'
    | 'toolbar'
    | 'basic'
    | 'mentions'
    | 'slashAndEmoji'
    | 'expressionPanel'
    | 'clipboard'
    | 'attachments'
    | 'hostAttachments'
    | 'busyStop'
    | 'editMode'
    | 'states'
    | 'agent'
}

const card = 'rounded-xl border border-border bg-card p-8'

export function ComposerExamples({ section }: ComposerExamplesProps) {
  if (section === 'unicode') return <UnicodeExample />
  if (section === 'toolbar') return <ToolbarExample />
  if (section === 'basic') return <BasicExample />
  if (section === 'mentions') return <MentionsExample />
  if (section === 'slashAndEmoji') return <SlashAndEmojiExample />
  if (section === 'expressionPanel') return <ExpressionPanelExample />
  if (section === 'clipboard') return <ClipboardExample />
  if (section === 'attachments') return <AttachmentsExample />
  if (section === 'hostAttachments') return <HostAttachmentsExample />
  if (section === 'busyStop') return <BusyStopExample />
  if (section === 'editMode') return <EditModeExample />
  if (section === 'states') return <StatesExample />
  if (section === 'agent') return <AgentExample />
  return null
}

/* ── Coding agent ──────────────────────────────────────────────── */

const AGENT_COMMANDS = [
  { id: 'review', display: 'review', subtitle: 'Review a pull request', hint: '<pull request>' },
  { id: 'compact', display: 'compact', subtitle: 'Summarize the conversation so far', hint: '[instructions]' },
  { id: 'init', display: 'init', subtitle: 'Write a CLAUDE.md for this folder' },
]

const AGENT_FILES = ['src/app.tsx', 'src/app.test.tsx', 'src/routes/index.ts', 'package.json', 'README.md']

const agentTriggers: ComposerTrigger[] = [
  {
    id: 'command',
    symbol: '/',
    scope: 'startOfMessage',
    resolve: (query) => AGENT_COMMANDS.filter((c) => c.display.startsWith(query.toLowerCase())),
  },
  {
    id: 'file',
    symbol: '@',
    maxQueryLength: 200,
    queryPattern: /^[^\s]*$/,
    resolve: (query) =>
      AGENT_FILES.filter((path) => path.includes(query)).map((path) => ({ id: path, display: path })),
  },
]

const agentModes = [{ id: 'shell', symbol: '!', label: 'Shell command', placeholder: 'Run a command in this folder' }]

function AgentExample() {
  const [sent, setSent] = React.useState<ComposerSubmission[]>([])
  return (
    <div className={`${card} space-y-4`}>
      <RefractionComposer
        placeholder="Ask Claude to do something in this folder"
        triggers={agentTriggers}
        prefixModes={agentModes}
        history={[{ text: 'Run the tests and fix what fails' }, { text: 'git status', prefixMode: 'shell' }]}
        collapsePastes
        minLines={2}
        onSubmit={(submission) => setSent((all) => [...all, submission])}
      />
      <p className="text-xs text-muted-foreground">
        Type / for commands, @ for files, ! for a shell command. ArrowUp walks what you sent; Ctrl+R searches it.
        Paste ten lines or more to see them collapse.
      </p>
      {sent.length > 0 && (
        <ul className="space-y-1 text-sm">
          {sent.map((submission, index) => (
            <li key={index} className="truncate">
              {submission.prefixMode === 'shell' ? '! ' : ''}
              {submission.plainText.split('\n').length > 1
                ? `${submission.plainText.split('\n')[0]} … (${submission.plainText.split('\n').length} lines)`
                : submission.plainText}
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

/* ── Basic ─────────────────────────────────────────────────────── */

function BasicExample() {
  const [sent, setSent] = React.useState<string | null>(null)
  return (
    <div className={`${card} space-y-4`}>
      <RefractionComposer
        placeholder="Send a message…"
        onSubmit={(submission) => setSent(submission.plainText)}
      />
      {sent !== null && (
        <p className="text-sm text-muted-foreground">Sent: {sent}</p>
      )}
    </div>
  )
}

/* ── Mentions ──────────────────────────────────────────────────── */

const TEAMMATES = [
  { id: 'u1', display: 'Alice Chen', subtitle: 'Design' },
  { id: 'u2', display: 'Alan Turing', subtitle: 'Engineering' },
  { id: 'u3', display: 'Bob Marley', subtitle: 'Support' },
  { id: 'u4', display: 'Carol Danvers', subtitle: 'Product' },
  { id: 'u5', display: 'Dmitri Ivanov', subtitle: 'Data' },
]

const mentionTrigger: ComposerTrigger = {
  id: 'mention',
  symbol: '@',
  resolve: (query) =>
    TEAMMATES.filter((t) => t.display.toLowerCase().includes(query.toLowerCase())),
}

function MentionsExample() {
  return (
    <div className={card}>
      <RefractionComposer
        placeholder="Type @ to mention a teammate…"
        triggers={[mentionTrigger]}
        onSubmit={() => undefined}
      />
    </div>
  )
}

/* ── Slash commands + emoji ────────────────────────────────────── */

const SLASH_COMMANDS = [
  { id: 'summarize', display: 'summarize', subtitle: 'Summarize the thread' },
  { id: 'remind', display: 'remind', subtitle: 'Set a reminder' },
  { id: 'poll', display: 'poll', subtitle: 'Start a quick poll' },
]

const slashTrigger: ComposerTrigger = {
  id: 'slash',
  symbol: '/',
  scope: 'startOfMessage',
  resolve: (query) =>
    SLASH_COMMANDS.filter((c) => c.display.startsWith(query.toLowerCase())),
}

// The `:` trigger resolves against the FULL shared emoji set (~1900 emoji) — the
// same source the picker uses. No hand-maintained map to drift out of sync.
const emojiTrigger = createEmojiTrigger()

function SlashAndEmojiExample() {
  return (
    <div className={card}>
      <RefractionComposer
        placeholder="Type / for commands or :fir for emoji…"
        triggers={[slashTrigger, emojiTrigger]}
        onSubmit={() => undefined}
      />
    </div>
  )
}

/* ── Inline expression panel + filled surface ──────────────────── */

function ExpressionPanelExample() {
  const composerRef = React.useRef<HTMLTextAreaElement>(null)
  return (
    <div className={`${card} space-y-4`}>
      <RefractionComposer
        ref={composerRef}
        surface="filled"
        placeholder="Tap the smiley to open the emoji panel — your text stays visible…"
        triggers={[emojiTrigger]}
        onSubmit={() => undefined}
        accessoryPanel={
          <EmojiPicker
            className="w-full border-0 shadow-none"
            onSelect={(entry) => {
              const el = composerRef.current
              if (!el) return
              // Insert the glyph at the caret and keep focus in the field.
              const start = el.selectionStart ?? el.value.length
              const end = el.selectionEnd ?? el.value.length
              el.setRangeText(entry.emoji, start, end, 'end')
              el.dispatchEvent(new Event('input', { bubbles: true }))
              el.focus()
            }}
          />
        }
      />
      <p className="text-xs text-muted-foreground">
        The panel docks <strong>below the field, inside the composer</strong> — it never floats
        over the message you are typing. Uses the <code>filled</code> surface.
      </p>
    </div>
  )
}

/* ── Attachments ───────────────────────────────────────────────── */

/* ── Attachments the host draws ─────────────────────────────────── */

const HOST_STAGED: ComposerAttachmentDraft[] = [
  { kind: 'file', name: 'quarterly-report.pdf', mimeType: 'application/pdf', sizeBytes: 482_000 },
]

function HostAttachmentsExample() {
  return (
    <div className={`${card} space-y-3`}>
      <ul aria-label="Files the host is uploading" className="flex gap-2">
        {HOST_STAGED.map((file) => (
          <li
            key={file.name}
            className="rounded-lg border border-border bg-muted px-3 py-2 text-sm text-foreground"
          >
            {file.name} · uploading 64%
          </li>
        ))}
      </ul>
      <RefractionComposer
        attachmentTray={false}
        initialAttachments={HOST_STAGED}
        placeholder="The host draws the file row above; the composer still sends it…"
        onSubmit={() => undefined}
      />
    </div>
  )
}

function AttachmentsExample() {
  const apiRef = React.useRef<ComposerAPI>(null)
  const fileRef = React.useRef<HTMLInputElement>(null)
  return (
    <div className={card}>
      <input
        ref={fileRef}
        type="file"
        multiple
        className="hidden"
        onChange={(event) => {
          for (const file of Array.from(event.target.files ?? [])) {
            apiRef.current?.addAttachment({
              kind: file.type.startsWith('image/') ? 'image' : 'file',
              name: file.name,
              mimeType: file.type || undefined,
              sizeBytes: file.size,
              previewUrl: URL.createObjectURL(file),
            })
          }
          event.target.value = ''
        }}
      />
      <RefractionComposer
        apiRef={apiRef}
        maxAttachments={5}
        placeholder="Attach files with the paperclip — or drop them here…"
        onSubmit={() => undefined}
        leading={
          <button
            type="button"
            aria-label="Attach a file"
            className="flex h-8 w-8 items-center justify-center rounded-lg text-muted-foreground transition-colors hover:bg-accent hover:text-foreground"
            onClick={() => fileRef.current?.click()}
          >
            📎
          </button>
        }
      />
    </div>
  )
}

/* ── Busy / stop ───────────────────────────────────────────────── */

function BusyStopExample() {
  const [busy, setBusy] = React.useState(false)
  const [reply, setReply] = React.useState('')
  const timerRef = React.useRef<ReturnType<typeof setInterval> | null>(null)

  const stop = React.useCallback(() => {
    if (timerRef.current !== null) clearInterval(timerRef.current)
    timerRef.current = null
    setBusy(false)
  }, [])

  React.useEffect(() => stop, [stop])

  const startStreaming = (submission: ComposerSubmission) => {
    const full = `You said: “${submission.plainText}” — streaming a slow reply…`
    setReply('')
    setBusy(true)
    let index = 0
    timerRef.current = setInterval(() => {
      index += 1
      setReply(full.slice(0, index))
      if (index >= full.length) stop()
    }, 40)
  }

  return (
    <div className={`${card} space-y-4`}>
      {reply !== '' && <p className="text-sm text-muted-foreground">{reply}</p>}
      <RefractionComposer
        busy={busy}
        onStop={stop}
        placeholder="Send something to start a fake stream…"
        onSubmit={startStreaming}
      />
    </div>
  )
}

/* ── Edit in place ─────────────────────────────────────────────── */

function EditModeExample() {
  const apiRef = React.useRef<ComposerAPI>(null)
  const [message, setMessage] = React.useState('We ship on Thursday.')

  const beginEdit = () => {
    apiRef.current?.beginEdit({ value: message, messageId: 'msg-1' })
  }

  return (
    <div className={`${card} space-y-4`}>
      <div className="flex items-center gap-3 rounded-lg bg-muted px-3 py-2 text-sm">
        <span className="flex-1">{message}</span>
        <button type="button" className="font-medium underline" onClick={beginEdit}>
          Edit
        </button>
      </div>
      <RefractionComposer
        apiRef={apiRef}
        placeholder="Press ↑ on an empty field to edit the last message…"
        onEditLastRequested={beginEdit}
        onSubmit={(submission) => {
          if (submission.editingMessageId === 'msg-1') setMessage(submission.plainText)
        }}
      />
    </div>
  )
}

/* ── States ────────────────────────────────────────────────────── */

function StatesExample() {
  return (
    <div className={`${card} space-y-6`}>
      <div className="space-y-2">
        <p className="text-xs font-medium uppercase tracking-wide text-muted-foreground">Disabled</p>
        <RefractionComposer disabled disabledPlaceholder="Messaging is turned off" />
      </div>
      <div className="space-y-2">
        <p className="text-xs font-medium uppercase tracking-wide text-muted-foreground">Read-only</p>
        <RefractionComposer readOnly defaultValue="You can select and copy this draft, but not edit it." />
      </div>
      <div className="space-y-2">
        <p className="text-xs font-medium uppercase tracking-wide text-muted-foreground">
          Validation error (try sending the word “spam”)
        </p>
        <RefractionComposer
          defaultValue="This message contains spam"
          validator={(plainText) =>
            plainText.includes('spam')
              ? { isValid: false, reason: 'Messages may not contain “spam”.' }
              : { isValid: true }
          }
          onSubmit={() => undefined}
        />
      </div>
      <div className="space-y-2">
        <p className="text-xs font-medium uppercase tracking-wide text-muted-foreground">
          Counter near the limit (maxLength 80)
        </p>
        <RefractionComposer
          maxLength={80}
          defaultValue="This prefilled draft is deliberately close to the eighty character limit now."
          onSubmit={() => undefined}
        />
      </div>
    </div>
  )
}


function UnicodeExample() {
  const value = 'Keyboard 🔥 ❤️‍🔥 👨‍👩‍👧‍👦 🇬🇧 1️⃣ · native 👍🏽 ✈︎'
  return <div className={`${card} space-y-4`}>
    <div data-testid="unicode-composer-before"><RefractionComposer defaultValue={value} emojiArtwork={false} /></div>
    <div data-testid="unicode-composer-after"><RefractionComposer defaultValue={value} emojiArtwork twemojiBaseUrl="/emoji" /></div>
  </div>
}

function ClipboardExample() {
  const apiRef = React.useRef<ComposerAPI>(null)
  const [files, setFiles] = React.useState<string[]>([])
  return <div className={`${card} space-y-4`}>
    <p className="text-sm text-muted-foreground">Local fixture: paste PNG/JPEG images and text. Nothing is uploaded or sent.</p>
    <RefractionComposer defaultValue="A draft worth keeping" apiRef={apiRef}
      onImagesPasted={images => {
        setFiles(images.map(file => `${file.name} (${file.size} bytes)`))
        for (const file of images) {
          const id = apiRef.current?.addAttachment({ kind: 'image', name: file.name, mimeType: file.type, sizeBytes: file.size })
          // Demo only: a production host marks ready after its uploader completes.
          if (id) apiRef.current?.updateAttachment(id, { status: 'ready' })
        }
      }} />
    <p role="status" className="text-xs text-muted-foreground">{files.join(', ')}</p>
  </div>
}

/* The existing action slots keep the editor mounted while actions change. */
function ToolbarExample() {
  const [language, setLanguage] = React.useState('Auto')
  const [requested, setRequested] = React.useState(false)
  const [sent, setSent] = React.useState<string | null>(null)
  return (
    <div className={`${card} space-y-4`} data-testid="composer-toolbar-example">
      <RefractionComposer
        minLines={3}
        defaultValue={'Please review the release notes.\nI will send this after review.'}
        leading={
          <div className="flex items-center gap-0.5">
            <Button size="icon" variant="ghost" aria-label="Dictate" onClick={() => setRequested(true)}>
              <svg aria-hidden="true" viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor"><rect x="9" y="2" width="6" height="13" rx="3" /><path d="M5 10v2a7 7 0 0 0 14 0v-2M12 19v3" /></svg>
            </Button>
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button size="icon" variant="ghost" aria-label="Dictation language">
                  <svg aria-hidden="true" viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor"><path d="m6 9 6 6 6-6" /></svg>
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent>
                {['Auto', 'English', 'Telugu'].map((name) => (
                  <DropdownMenuItem key={name} onSelect={() => setLanguage(name)}>{name}</DropdownMenuItem>
                ))}
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        }
        onSubmit={({ plainText }) => setSent(plainText)}
      />
      <p role="status" className="text-sm text-muted-foreground">
        Language: {language}. {requested ? 'Dictate requested; connect your recording service.' : 'Example actions only; no microphone is opened.'}
      </p>
      {sent !== null && <p>Submitted draft: {sent}</p>}
    </div>
  )
}
