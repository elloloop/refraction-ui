'use client'

import * as React from 'react'
import {
  RefractionComposer,
  composerMenuClass,
  composerMenuHintVariants,
  composerMenuItemVariants,
  createEmojiTrigger,
  type ComposerAPI,
  type ComposerAttachmentDraft,
  type ComposerCandidate,
  type ComposerHistoryEntry,
  type ComposerPrefixMode,
  type ComposerSubmission,
  type ComposerTrigger,
} from '@refraction-ui/react-composer'
import { Button } from '@refraction-ui/react-button'
import { DropdownMenu, DropdownMenuTrigger, DropdownMenuContent, DropdownMenuItem } from '@refraction-ui/react-dropdown-menu'
import { EmojiPicker } from '@refraction-ui/react-emoji-picker'
import { MessageRow } from '@refraction-ui/react-message-row'
import { cast, Face, Glyph, type CastMember } from '../cast'
import { Scenery } from '../scenery'
import { siteFolder } from '../site-files'

interface ComposerExamplesProps {
  section:
    | 'unicode'
    | 'toolbar'
    | 'basic'
    | 'mentions'
    | 'slashAndEmoji'
    | 'expressionPanel'
    | 'surface'
    | 'clipboard'
    | 'attachments'
    | 'hostAttachments'
    | 'busyStop'
    | 'editMode'
    | 'states'
    | 'agent'
}

const FRAME = 'rounded-xl border border-border bg-card p-4 sm:p-8'
const BESIDE = 'grid gap-8 sm:grid-cols-2'

export function ComposerExamples({ section }: ComposerExamplesProps) {
  if (section === 'unicode') return <UnicodeExample />
  if (section === 'toolbar') return <ToolbarExample />
  if (section === 'basic') return <BasicExample />
  if (section === 'mentions') return <MentionsExample />
  if (section === 'slashAndEmoji') return <SlashAndEmojiExample />
  if (section === 'expressionPanel') return <ExpressionPanelExample />
  if (section === 'surface') return <SurfaceExample />
  if (section === 'clipboard') return <ClipboardExample />
  if (section === 'attachments') return <AttachmentsExample />
  if (section === 'hostAttachments') return <HostAttachmentsExample />
  if (section === 'busyStop') return <BusyStopExample />
  if (section === 'editMode') return <EditModeExample />
  if (section === 'states') return <StatesExample />
  if (section === 'agent') return <AgentExample />
  return null
}

/** A small heading over one of several composers in a frame. */
function Named({ name, children }: { name: React.ReactNode; children: React.ReactNode }) {
  return (
    <div className="min-w-0 space-y-2">
      <p className="text-xs font-medium text-muted-foreground">{name}</p>
      {children}
    </div>
  )
}

/* ── Lists of suggestions ──────────────────────────────────────── */

const TEAMS: Record<CastMember, string> = {
  ada: 'Design',
  alan: 'Engineering',
  katherine: 'Data',
  barbara: 'Support',
  grace: 'Releases',
  edsger: 'Engineering',
  margaret: 'Product',
}

const people: ComposerCandidate[] = (Object.keys(cast) as CastMember[]).map((who) => ({
  id: who,
  display: cast[who],
  subtitle: TEAMS[who],
}))

const isPerson = (id: string): id is CastMember => id in cast

const mentionTrigger: ComposerTrigger = {
  id: 'mention',
  symbol: '@',
  resolve: (query) =>
    people.filter(({ display }) => display.split(' ').some((word) => word.toLowerCase().startsWith(query.toLowerCase()))),
}

const commands: ComposerCandidate[] = [
  { id: 'summarise', display: 'summarise', subtitle: 'What was said so far' },
  { id: 'remind', display: 'remind', subtitle: 'Come back to this later' },
  { id: 'poll', display: 'poll', subtitle: 'Ask everyone' },
]

const slashTrigger: ComposerTrigger = {
  id: 'slash',
  symbol: '/',
  scope: 'startOfMessage',
  resolve: (query) => commands.filter(({ display }) => display.startsWith(query.toLowerCase())),
}

const emojiTrigger = createEmojiTrigger()

/** What a row shows anyway, with a face before the name of a person. */
function suggestion({ id, display, subtitle }: ComposerCandidate, { active }: { active: boolean }) {
  return (
    <>
      {isPerson(id) && <Face who={id} />}
      <span className="min-w-0 flex-1 truncate">{display}</span>
      <span className={composerMenuHintVariants({ active: active ? 'true' : 'false' })}>{subtitle}</span>
    </>
  )
}

/** A picture of the open list: the real one is there only while somebody types. */
function OpenList({ draft, options }: { draft: string; options: ComposerCandidate[] }) {
  return (
    <div inert className="self-end">
      <div className={`${composerMenuClass} mb-1`}>
        {options.map((option, index) => (
          <div key={option.id} className={composerMenuItemVariants({ active: index === 0 ? 'true' : 'false' })}>
            {suggestion(option, { active: index === 0 })}
          </div>
        ))}
      </div>
      <RefractionComposer defaultValue={draft} />
    </div>
  )
}

const code = 'rounded-sm bg-muted px-1'

function MentionsExample() {
  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <OpenList draft="Thanks @a" options={people.filter(({ id }) => id === 'ada' || id === 'alan')} />
      <div className="space-y-2 self-end">
        <p className="text-xs text-muted-foreground">
          Your turn: type <code className={code}>@</code> and a letter.
        </p>
        <RefractionComposer
          placeholder="Mention someone…"
          triggers={[mentionTrigger]}
          renderSuggestion={suggestion}
        />
      </div>
    </div>
  )
}

function SlashAndEmojiExample() {
  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <OpenList draft="/" options={commands} />
      <div className="space-y-2 self-end">
        <p className="text-xs text-muted-foreground">
          Your turn: start with <code className={code}>/</code>, or type <code className={code}>:fi</code> anywhere.
        </p>
        <RefractionComposer placeholder="Send a message…" triggers={[slashTrigger, emojiTrigger]} />
      </div>
    </div>
  )
}

/* ── For a coding agent ────────────────────────────────────────── */

const agentCommands: ComposerCandidate[] = [
  { id: 'review', display: 'review', subtitle: 'Look at a pull request', hint: '<pull request>' },
  { id: 'compact', display: 'compact', subtitle: 'Shorten the conversation', hint: '[instructions]' },
]

const agentTrigger: ComposerTrigger = {
  id: 'command',
  symbol: '/',
  scope: 'startOfMessage',
  resolve: (query) => agentCommands.filter(({ display }) => display.startsWith(query.toLowerCase())),
}

const agentModes: ComposerPrefixMode[] = [
  { id: 'shell', symbol: '!', label: 'Shell command', placeholder: 'Run a command…' },
]

const agentHistory: ComposerHistoryEntry[] = [
  { text: 'Run the tests and fix what fails' },
  { text: 'git status', prefixMode: 'shell' },
]

function AgentExample() {
  const shell = React.useRef<ComposerAPI>(null)
  React.useEffect(() => shell.current?.setPrefixMode('shell'), [])
  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <div inert className="self-end">
        <RefractionComposer apiRef={shell} defaultValue="git status" prefixModes={agentModes} />
      </div>
      <div className="space-y-2 self-end">
        <p className="text-xs text-muted-foreground">
          Your turn: start with <code className={code}>!</code> or <code className={code}>/</code>, press the up arrow
          or Ctrl and R, or paste ten lines.
        </p>
        <RefractionComposer
          placeholder="Ask for a change…"
          triggers={[agentTrigger]}
          prefixModes={agentModes}
          history={agentHistory}
          collapsePastes
        />
      </div>
    </div>
  )
}

/* ── In a conversation ─────────────────────────────────────────── */

/** Opens the file dialog and hands what is picked to the composer. */
function AttachButton({ composer }: { composer: React.RefObject<ComposerAPI | null> }) {
  const input = React.useRef<HTMLInputElement>(null)
  return (
    <>
      <input
        ref={input}
        type="file"
        multiple
        hidden
        onChange={(event) => {
          for (const file of Array.from(event.target.files ?? [])) {
            composer.current?.addAttachment({
              kind: file.type.startsWith('image/') ? 'image' : 'file',
              name: file.name,
              mimeType: file.type || undefined,
              sizeBytes: file.size,
              // Nothing is uploaded here, so the file is ready at once.
              status: 'ready',
            })
          }
          event.target.value = ''
        }}
      />
      <Button size="icon-sm" variant="ghost" className="text-muted-foreground" aria-label="Attach files" onClick={() => input.current?.click()}>
        <svg aria-hidden="true" viewBox="0 0 24 24" className="size-4" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
          <path d="m21.4 11.1-9.2 9.2a6 6 0 0 1-8.5-8.5l8.6-8.6a4 4 0 1 1 5.6 5.7l-8.6 8.5a2 2 0 0 1-2.8-2.8l8.5-8.5" />
        </svg>
      </Button>
    </>
  )
}

/** Matches the avatar of `size="sm"`. */
const AVATAR_SIZE_PX = 32

const notes: ComposerAttachmentDraft[] = [{ kind: 'file', name: 'release-notes.pdf', status: 'ready' }]

function BasicExample() {
  const composer = React.useRef<ComposerAPI>(null)
  const [sent, setSent] = React.useState<ComposerSubmission[]>([])

  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-6 [&>*]:mx-auto [&>*]:max-w-2xl">
      <div className="space-y-1.5">
        <MessageRow
          authorName={cast.grace}
          avatar={<Face who="grace" size="sm" />}
          avatarSize={AVATAR_SIZE_PX}
          timestamp="10:41"
          body="Is the release cut? The notes have to go out today."
        />
        <MessageRow
          authorName={cast.alan}
          avatar={<Face who="alan" size="sm" />}
          avatarSize={AVATAR_SIZE_PX}
          timestamp="10:45"
          body="Yes, and every test is green."
        />
        {sent.map(({ plainText, attachments }, index) => (
          <MessageRow
            key={index}
            authorName={cast.ada}
            avatar={<Face who="ada" size="sm" />}
            avatarSize={AVATAR_SIZE_PX}
            timestamp="Now"
            continuation={index > 0}
            body={<span className="whitespace-pre-wrap break-words">{plainText}</span>}
            footer={
              attachments.length > 0 && (
                <span className="flex flex-wrap gap-x-3 gap-y-1 text-xs text-muted-foreground">
                  {attachments.map(({ id, name }) => (
                    <span key={id} className="inline-flex items-center gap-1">
                      <Glyph name="file" className="size-3.5" />
                      {name}
                    </span>
                  ))}
                </span>
              )
            }
          />
        ))}
      </div>
      <RefractionComposer
        className="mt-4"
        apiRef={composer}
        placeholder="Send a message…"
        defaultValue="The notes are ready. Could you check the dates before they go out?"
        initialAttachments={notes}
        triggers={[mentionTrigger, emojiTrigger]}
        renderSuggestion={suggestion}
        leading={<AttachButton composer={composer} />}
        onSubmit={(submission) => setSent((before) => [...before, submission])}
      />
    </div>
  )
}

/* ── Emoji panel ───────────────────────────────────────────────── */

/** The picker as a part of the composer: without a frame of its own. */
const PANEL =
  'h-72 w-full [--rfr-menu-border-width:0px] [--rfr-menu-radius:0px] [--rfr-menu-shadow:none]'

function ExpressionPanelExample() {
  const composer = React.useRef<ComposerAPI>(null)
  const field = React.useRef<HTMLTextAreaElement>(null)
  return (
    <div className={FRAME}>
      <RefractionComposer
        className="mx-auto max-w-md"
        ref={field}
        apiRef={composer}
        placeholder="Send a message…"
        defaultValue="The bridge is open "
        strings={{ accessoryPanelLabel: 'Emoji' }}
        defaultAccessoryPanelOpen
        accessoryPanel={
          <EmojiPicker
            className={PANEL}
            stickerSets={[]}
            onSelect={({ emoji }) => {
              composer.current?.insertTextAtCursor(emoji)
              field.current?.focus()
            }}
          />
        }
      />
    </div>
  )
}

/* ── Surface ───────────────────────────────────────────────────── */

function SurfaceExample() {
  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <Named name="outlined">
        <RefractionComposer placeholder="Send a message…" />
      </Named>
      <Named name="filled">
        <RefractionComposer surface="filled" placeholder="Send a message…" />
      </Named>
    </div>
  )
}

/* ── Attachments ───────────────────────────────────────────────── */

const uploads: ComposerAttachmentDraft[] = [
  { kind: 'image', name: 'coast.jpg', status: 'ready' },
  { kind: 'video', name: 'ferry.mp4', status: 'uploading', progress: 0.65 },
  { kind: 'file', name: 'every-photo.zip', status: 'error', errorMessage: 'Larger than 100 MB' },
]

function AttachmentsExample() {
  const composer = React.useRef<ComposerAPI>(null)
  return (
    <div className={FRAME}>
      <RefractionComposer
        className="mx-auto max-w-lg"
        apiRef={composer}
        maxAttachments={5}
        initialAttachments={uploads}
        placeholder="Say something about the files…"
        leading={<AttachButton composer={composer} />}
      />
    </div>
  )
}

const ownUploads = [
  { id: 'coast', kind: 'image', name: 'coast.jpg', meta: '65%', progress: 0.65, picture: <Scenery scene="sea" /> },
  { id: 'dates', kind: 'file', name: 'dates.csv', meta: '12 KB', progress: undefined, picture: <Glyph name="file" /> },
] as const

function HostAttachmentsExample() {
  const composer = React.useRef<ComposerAPI>(null)
  const [files, setFiles] = React.useState<readonly (typeof ownUploads)[number][]>(ownUploads)
  return (
    <div className={FRAME}>
      <div className="mx-auto max-w-lg space-y-3">
        {files.length > 0 && (
          <ul aria-label="Files" className="grid gap-2 sm:grid-cols-2">
            {files.map(({ id, name, meta, progress, picture }) => (
              <li key={id} className="flex items-center gap-3 rounded-lg border border-border bg-background p-2 text-sm">
                <span className="flex size-10 shrink-0 items-center justify-center overflow-hidden rounded-md bg-muted text-muted-foreground">
                  {picture}
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block truncate font-medium text-foreground">{name}</span>
                  <span className="flex items-center gap-2 text-xs tabular-nums text-muted-foreground">
                    {progress !== undefined && (
                      <span className="h-1 flex-1 overflow-hidden rounded-full bg-muted">
                        <span className="block h-full rounded-full bg-primary" style={{ width: `${progress * 100}%` }} />
                      </span>
                    )}
                    {meta}
                  </span>
                </span>
                <Button
                  size="icon-xs"
                  variant="ghost"
                  className="text-muted-foreground"
                  aria-label={`Remove ${name}`}
                  onClick={() => {
                    composer.current?.removeAttachment(id)
                    setFiles(files.filter((file) => file.id !== id))
                  }}
                >
                  <svg aria-hidden="true" viewBox="0 0 24 24" className="size-3.5" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round">
                    <path d="M18 6 6 18M6 6l12 12" />
                  </svg>
                </Button>
              </li>
            ))}
          </ul>
        )}
        <RefractionComposer
          apiRef={composer}
          attachmentTray={false}
          initialAttachments={ownUploads.map(({ id, kind, name }) => ({ id, kind, name }))}
          placeholder="Say something about the files…"
          onSubmit={() => setFiles([])}
        />
      </div>
    </div>
  )
}

function ClipboardExample() {
  const composer = React.useRef<ComposerAPI>(null)
  const [pasted, setPasted] = React.useState('')
  return (
    <div className={FRAME}>
      <div className="mx-auto max-w-lg">
        <RefractionComposer
          apiRef={composer}
          defaultValue="This is the picture I meant: "
          onImagesPasted={(images) => {
            setPasted(images.map(({ name, size }) => `${name} (${Math.ceil(size / 1024)} KB)`).join(', '))
            for (const { name, type, size } of images) {
              composer.current?.addAttachment({ kind: 'image', name, mimeType: type, sizeBytes: size, status: 'ready' })
            }
          }}
        />
        <p role="status" className="pt-3 text-xs text-muted-foreground">
          {pasted ? `Pasted: ${pasted}` : 'Copy a picture, then paste it into the text.'}
        </p>
      </div>
    </div>
  )
}

/* ── Busy ──────────────────────────────────────────────────────── */

const ANSWER =
  'No model runs behind this page, so this answer was written beforehand. It arrives word by word, and while it does the send button is a stop button.'

function BusyStopExample() {
  const [busy, setBusy] = React.useState(false)
  const [question, setQuestion] = React.useState('')
  const [answer, setAnswer] = React.useState('')
  const timer = React.useRef<ReturnType<typeof setInterval> | null>(null)

  const stop = React.useCallback(() => {
    if (timer.current !== null) clearInterval(timer.current)
    timer.current = null
    setBusy(false)
  }, [])

  React.useEffect(() => stop, [stop])

  const ask = ({ plainText }: ComposerSubmission) => {
    const words = ANSWER.split(' ')
    let count = 0
    setQuestion(plainText)
    setAnswer('')
    setBusy(true)
    timer.current = setInterval(() => {
      count += 1
      setAnswer(words.slice(0, count).join(' '))
      if (count >= words.length) stop()
    }, 120)
  }

  return (
    <div className={FRAME}>
      <div className="mx-auto max-w-lg space-y-4 text-sm leading-6 text-foreground">
        {question && <p className="ms-auto w-fit max-w-[85%] break-words rounded-2xl bg-muted px-4 py-2">{question}</p>}
        {answer && <p>{answer}</p>}
        <RefractionComposer
          busy={busy}
          onStop={stop}
          placeholder="Ask something else…"
          defaultValue="What did we decide on Monday?"
          onSubmit={ask}
        />
      </div>
    </div>
  )
}

/* ── Edit in place ─────────────────────────────────────────────── */

const FIRST_VERSION = 'We ship on Thursday.'

function EditModeExample() {
  const composer = React.useRef<ComposerAPI | null>(null)
  const field = React.useRef<HTMLTextAreaElement>(null)
  const [message, setMessage] = React.useState(FIRST_VERSION)

  // The page opens with the message being edited; a chat starts on the press of a button.
  const ready = React.useCallback((api: ComposerAPI | null) => {
    composer.current = api
    api?.beginEdit({ value: FIRST_VERSION, messageId: 'message' })
  }, [])

  const edit = () => {
    composer.current?.beginEdit({ value: message, messageId: 'message' })
    field.current?.focus()
  }

  return (
    <div className={FRAME}>
      <div className="mx-auto max-w-lg space-y-4">
        <div className="flex items-center gap-3 text-sm text-foreground">
          <Face who="ada" size="sm" />
          <span className="min-w-0 flex-1 break-words">{message}</span>
          <Button size="xs" variant="outline" onClick={edit}>
            Edit
          </Button>
        </div>
        <RefractionComposer
          ref={field}
          apiRef={ready}
          placeholder="Press ↑ to edit your last message…"
          onEditLastRequested={edit}
          onSubmit={({ editingMessageId, plainText }) => {
            if (editingMessageId === 'message') setMessage(plainText)
          }}
        />
      </div>
    </div>
  )
}

/* ── States ────────────────────────────────────────────────────── */

const noCardNumbers = (text: string) =>
  /(\d{4} ?){4}/.test(text)
    ? { isValid: false, reason: 'Leave out the card number: everyone in this chat can read it.' }
    : { isValid: true }

/** Sends as soon as the composer is there, so the message is shown refused. */
const send = (api: ComposerAPI | null) => {
  api?.submit()
}

function StatesExample() {
  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <Named name="An answer is being written">
        <RefractionComposer busy placeholder="Writing an answer…" />
      </Named>
      <Named name="Near the limit">
        <RefractionComposer
          maxLength={80}
          defaultValue="The bridge opens on Friday at nine, and the ferry stops for good on Sunday."
        />
      </Named>
      <Named name="Refused">
        <RefractionComposer apiRef={send} defaultValue="My card is 4242 4242 4242 4242" validator={noCardNumbers} />
      </Named>
      <Named name="Right to left">
        <RefractionComposer dir="rtl" placeholder="اكتب رسالة…" strings={{ messageLabel: 'رسالة', sendLabel: 'إرسال' }} />
      </Named>
      <Named name="Read-only">
        <RefractionComposer readOnly defaultValue="You can select and copy this, but not change it." />
      </Named>
      <Named name="Disabled">
        <RefractionComposer disabled disabledPlaceholder="Only admins can write here" />
      </Named>
    </div>
  )
}

/* ── Emoji as pictures ─────────────────────────────────────────── */

const greeting = 'Day 1️⃣ in London 🇬🇧 with all of us 👨‍👩‍👧‍👦, and it is 🔥 ❤️‍🔥'

function UnicodeExample() {
  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <Named name="As the system draws them">
        <div data-testid="unicode-composer-before">
          <RefractionComposer defaultValue={greeting} />
        </div>
      </Named>
      <Named name="emojiArtwork">
        <div data-testid="unicode-composer-after">
          <RefractionComposer defaultValue={greeting} emojiArtwork twemojiBaseUrl={siteFolder('emoji')} />
        </div>
      </Named>
    </div>
  )
}

/* ── Buttons of your own ───────────────────────────────────────── */

function ToolbarExample() {
  const [language, setLanguage] = React.useState('Auto')
  const [requested, setRequested] = React.useState(false)
  return (
    <div className={FRAME} data-testid="composer-toolbar-example">
      <div className="mx-auto max-w-lg">
        <RefractionComposer
          minLines={3}
          defaultValue={'Please review the release notes.\nI will send this after review.'}
          leading={
            <div className="flex items-center gap-0.5">
              <Button size="icon-sm" variant="ghost" className="text-muted-foreground" aria-label="Dictate" onClick={() => setRequested(true)}>
                <svg aria-hidden="true" viewBox="0 0 24 24" className="size-4" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round"><rect x="9" y="2" width="6" height="13" rx="3" /><path d="M5 10v2a7 7 0 0 0 14 0v-2M12 19v3" /></svg>
              </Button>
              <DropdownMenu>
                <DropdownMenuTrigger asChild>
                  <Button size="icon-sm" variant="ghost" className="text-muted-foreground" aria-label="Dictation language">
                    <svg aria-hidden="true" viewBox="0 0 24 24" className="size-4" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round"><path d="m6 9 6 6 6-6" /></svg>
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
        />
        <p role="status" className="pt-3 text-xs text-muted-foreground">
          {requested && 'Dictate requested. '}Language: {language}
        </p>
      </div>
    </div>
  )
}
