'use client'

import * as React from 'react'
import { ChatAttachmentView, ChatBubble } from '@refraction-ui/react-chat-bubble'
import { STARTER_STICKER_SET } from '@refraction-ui/react-emoji-picker'
import { cast } from '../cast'
import { at, film, picture, plan, sheet, sound } from './content'

export type ChatBubbleExampleSection = 'basic' | 'attachments' | 'large' | 'open' | 'branded'

function Frame({ children }: { children: React.ReactNode }) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <div className="mx-auto max-w-md">{children}</div>
    </div>
  )
}

function Basic() {
  return (
    <Frame>
      <ChatBubble authorName={cast.grace} text="Is the hall booked for Friday?" createdAt={at(9, 41)} />
      <ChatBubble outgoing text="Yes, from nine. I was there this morning and took some pictures of the stage." createdAt={at(9, 43)} status="read" />
      <ChatBubble outgoing attachments={[picture('morning'), picture('noon'), picture('evening')]} text="Morning, noon and evening" createdAt={at(9, 44)} status="read" />
      <ChatBubble authorName={cast.grace} text="That is it. Thank you!" createdAt={at(9, 46)} />
      <ChatBubble authorName={cast.grace} text="🎉" createdAt={at(9, 46)} />
      <ChatBubble outgoing text="See you on Friday" createdAt={at(9, 47)} status="delivered" />
    </Frame>
  )
}

function Attachments() {
  return (
    <Frame>
      <ChatBubble attachments={[picture('autumn')]} createdAt={at(11, 2)} />
      <ChatBubble attachments={[plan, sheet]} text="Both are ready for you." createdAt={at(11, 4)} />
      <ChatBubble outgoing attachments={[film]} createdAt={at(11, 9)} status="sent" />
      <ChatBubble outgoing attachments={[plan]} text="With my notes in it" createdAt={at(11, 12)} status="sent" />
      <ChatBubble outgoing attachments={[sound]} createdAt={at(11, 15)} status="sending" />
    </Frame>
  )
}

function Large() {
  return (
    <Frame>
      <ChatBubble text="👋" createdAt={at(8, 58)} />
      <ChatBubble outgoing text="🙌🚀" createdAt={at(8, 59)} status="read" />
      <ChatBubble sticker={STARTER_STICKER_SET.stickers[0]} createdAt={at(9, 0)} />
    </Frame>
  )
}

function Opened() {
  const [opened, setOpened] = React.useState<string>()
  return (
    <Frame>
      <ChatBubble
        attachments={(['morning', 'noon', 'evening', 'night', 'autumn', 'winter'] as const).map(picture)}
        text="All six from the walk"
        createdAt={at(17, 20)}
        onAttachmentClick={(attachment, event) => {
          event.preventDefault()
          setOpened(attachment.name)
        }}
      />
      <p role="status" className="text-sm text-muted-foreground">
        {opened ? `Your app opens ${opened}.` : 'Press a picture.'}
      </p>
    </Frame>
  )
}

export const brand = {
  '--rfr-chat-bubble-radius': '1.25rem',
  '--rfr-chat-bubble-radius-tail': '1.25rem',
  '--rfr-chat-bubble-padding-x': '1rem',
  '--rfr-chat-bubble-font-size': '0.9375rem',
} as React.CSSProperties

function Branded() {
  return (
    <Frame>
      <div style={brand} className="[&_[data-outgoing]]:[--rfr-chat-bubble-bg:hsl(var(--foreground))] [&_[data-outgoing]]:[--rfr-chat-bubble-fg:hsl(var(--background))]">
        <ChatBubble authorName={cast.alan} text="Does it look like ours now?" createdAt={at(14, 5)} />
        <ChatBubble outgoing attachments={[sheet]} text="It does. Here is the list." createdAt={at(14, 6)} status="delivered" />
      </div>
    </Frame>
  )
}

/** Attachments on their own, as in a list of files. */
export function Alone() {
  return (
    <div className="flex flex-col items-start gap-3">
      {[picture('winter'), film, sound, plan].map((attachment) => (
        <ChatAttachmentView key={attachment.id} attachment={attachment} maxWidth={240} />
      ))}
    </div>
  )
}

const sections: Record<ChatBubbleExampleSection, () => React.JSX.Element> = {
  basic: Basic,
  attachments: Attachments,
  large: Large,
  open: Opened,
  branded: Branded,
}

export function ChatBubbleExamples({ section }: { section: ChatBubbleExampleSection }) {
  const Section = sections[section]
  return <Section />
}
