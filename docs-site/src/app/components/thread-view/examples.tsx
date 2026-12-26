'use client'

import { useState, type FormEvent } from 'react'
import { Button } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { ThreadView, type MessageData } from '@refraction-ui/react-thread-view'
import { cast, portraits, type CastMember } from '../cast'

const ME = 'ada'
const author = (who: CastMember) => ({ id: who, name: cast[who], avatarUrl: portraits[who] })

// Local times, so that the server and the browser write the same wherever the page is read.
const at = (minutes: number) => new Date(2026, 0, 15, 14, minutes)

const thread: MessageData[] = [
  {
    id: 'm1',
    author: author('grace'),
    content: 'The new map is live. Zooming is smooth now, also on older phones 🎉',
    timestamp: at(2),
    reactions: [
      { emoji: '🎉', count: 4, userReacted: true },
      { emoji: '👏', count: 2, userReacted: false },
    ],
  },
  {
    id: 'm2',
    author: author('alan'),
    content: 'Does it still work without a connection?',
    timestamp: at(5),
    replies: [{ id: 'r1', author: author('grace'), content: 'Yes, for the places you saved.', timestamp: at(6) }],
  },
  {
    id: 'm3',
    author: author(ME),
    content: 'Here is what we measured, before and after.',
    timestamp: at(9),
    edited: true,
    attachments: [
      { id: 'a1', name: 'map-loading-times.pdf', url: 'https://example.com/map-loading-times.pdf', type: 'application/pdf' },
    ],
  },
]

interface ThreadViewExamplesProps {
  section: 'default'
}

export function ThreadViewExamples({ section }: ThreadViewExamplesProps) {
  if (section === 'default') return <LiveThread />
  return null
}

function LiveThread() {
  const [messages, setMessages] = useState(thread)
  const [replyingTo, setReplyingTo] = useState<string>()
  const [draft, setDraft] = useState('')

  const change = (id: string, update: (message: MessageData) => MessageData) =>
    setMessages((all) => all.map((message) => (message.id === id ? update(message) : message)))

  const react = (id: string, emoji: string) =>
    change(id, (message) => ({
      ...message,
      reactions: message.reactions?.map((reaction) =>
        reaction.emoji === emoji
          ? { ...reaction, userReacted: !reaction.userReacted, count: reaction.count + (reaction.userReacted ? -1 : 1) }
          : reaction,
      ),
    }))

  const send = (event: FormEvent) => {
    event.preventDefault()
    if (!replyingTo || !draft.trim()) return
    change(replyingTo, (message) => {
      const replies = message.replies ?? []
      const reply = { id: `${message.id}-${replies.length}`, author: author(ME), content: draft, timestamp: at(12) }
      return { ...message, replies: [...replies, reply] }
    })
    setDraft('')
    setReplyingTo(undefined)
  }

  const answered = messages.find((message) => message.id === replyingTo)

  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-2 sm:p-4">
      <ThreadView
        messages={messages}
        currentUserId={ME}
        onReact={react}
        onReply={(id) => setReplyingTo(id)}
        // There is no file behind this example.
        onAttachmentClick={(_attachment, event) => event.preventDefault()}
      />
      {answered && (
        <form onSubmit={send} className="mt-2 flex items-center gap-2 border-t border-border px-2 pt-3 sm:px-4 sm:pt-4">
          <Input
            key={answered.id}
            autoFocus
            aria-label={`Reply to ${answered.author.name}`}
            placeholder={`Reply to ${answered.author.name}`}
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
          />
          <Button type="submit">Send</Button>
        </form>
      )}
    </div>
  )
}
