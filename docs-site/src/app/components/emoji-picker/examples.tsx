'use client'
import { useEffect, useRef, useState } from 'react'
import {
  EmojiPicker,
  EmojiText,
  STARTER_STICKER_SET,
  defaultStickerRenderer,
  getAllEmojis,
  nativeEmojiRenderer,
  type EmojiEntry,
  type EmojiPickerProps,
} from '@refraction-ui/react-emoji-picker'
import { Textarea } from '@refraction-ui/react-textarea'
import { siteFolder } from '../site-files'

interface EmojiPickerExamplesProps {
  section: 'basic' | 'artwork' | 'text' | 'stickers'
}

const FRAME = 'rounded-xl border border-border bg-card p-4 sm:p-8'
/** Never wider than the frame on a phone. */
const PICKER = 'w-full max-w-80'
const BESIDE = 'grid gap-6 md:grid-cols-[20rem_minmax(0,1fr)] md:gap-8'

const recent = ['🎉', '👍', '❤️', '😂', '🙏', '🔥', '👀', '🚀'].flatMap(
  (emoji) => getAllEmojis().find((entry) => entry.emoji === emoji) ?? [],
)

function WriteExample() {
  const field = useRef<HTMLTextAreaElement>(null)
  // Until somebody puts the cursor in the text, it counts as being at the end.
  const hasCursor = useRef(false)
  const [message, setMessage] = useState('The bridge opens on Friday 🎉')

  /** Where the cursor is, in place of what is selected. */
  const insert = ({ emoji }: EmojiEntry) => {
    const { current } = field
    if (!current) return
    const end = current.value.length
    const [from, to] = hasCursor.current ? [current.selectionStart, current.selectionEnd] : [end, end]
    current.setRangeText(emoji, from, to, 'end')
    hasCursor.current = true
    setMessage(current.value)
  }

  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <div className={PICKER}>
        <EmojiPicker className="w-full" recentEmojis={recent} onSelect={insert} />
      </div>
      <div className="space-y-2">
        <label htmlFor="emoji-picker-message" className="text-sm font-medium text-foreground">
          Message
        </label>
        <Textarea
          ref={field}
          id="emoji-picker-message"
          rows={5}
          value={message}
          onFocus={() => {
            hasCursor.current = true
          }}
          onChange={(event) => setMessage(event.target.value)}
        />
        <p className="text-sm text-muted-foreground">An emoji goes in where the cursor is.</p>
      </div>
    </div>
  )
}

function ArtworkExample() {
  const pickers: { name: string; props: EmojiPickerProps }[] = [
    { name: 'The same everywhere', props: {} },
    { name: 'As this system draws them', props: { emojiRenderer: nativeEmojiRenderer } },
  ]
  return (
    <div className={`${FRAME} grid justify-items-center gap-6 sm:grid-cols-2`}>
      {pickers.map(({ name, props }) => (
        <figure key={name} className={`${PICKER} space-y-3`}>
          <EmojiPicker className="h-72 w-full" stickerSets={[]} {...props} />
          <figcaption className="text-center text-sm text-muted-foreground">{name}</figcaption>
        </figure>
      ))}
    </div>
  )
}

function TextExample() {
  const text = 'Keyboard: 🔥 ❤️ ❤️‍🔥 👩‍💻 👨‍👩‍👧‍👦 🇬🇧 1️⃣ 🏳️‍🌈 · native fallback: 👍🏽 ✈︎'
  const heading = 'text-sm font-medium text-muted-foreground'
  return (
    <div className={`${FRAME} space-y-4 text-xl leading-loose text-foreground sm:text-2xl sm:leading-loose`}>
      <section>
        <h3 className={heading}>As this system draws them</h3>
        <p data-testid="unicode-before">{text}</p>
      </section>
      <section>
        <h3 className={heading}>With artwork</h3>
        <p data-testid="unicode-after">
          <EmojiText text={text} emojiArtwork twemojiBaseUrl={siteFolder('emoji')} />
        </p>
      </section>
      <section>
        <h3 className={heading}>When the artwork cannot be loaded</h3>
        <p>
          <EmojiText data-testid="unicode-offline" text={text} emojiArtwork twemojiBaseUrl="/missing-emoji" />
        </p>
      </section>
    </div>
  )
}

function StickersExample() {
  const picker = useRef<HTMLDivElement>(null)
  const [sent, setSent] = useState(STARTER_STICKER_SET.stickers[0])

  // The example is about the stickers, so it starts on their tab.
  useEffect(() => {
    picker.current?.querySelector<HTMLElement>('[role="tab"][aria-label="Stickers"]')?.click()
  }, [])

  return (
    <div className={`${FRAME} ${BESIDE}`}>
      <div className={PICKER}>
        <EmojiPicker ref={picker} className="h-72 w-full" onStickerSelect={setSent} />
      </div>
      <figure className="flex flex-col items-center justify-center gap-3">
        <div className="size-32">{defaultStickerRenderer(sent)}</div>
        <figcaption role="status" className="text-sm text-muted-foreground">
          {sent.label}
        </figcaption>
      </figure>
    </div>
  )
}

export function EmojiPickerExamples({ section }: EmojiPickerExamplesProps) {
  if (section === 'basic') return <WriteExample />
  if (section === 'artwork') return <ArtworkExample />
  if (section === 'text') return <TextExample />
  return <StickersExample />
}
