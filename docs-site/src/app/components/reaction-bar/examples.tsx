'use client'
import { useEffect, useRef, useState, type ReactNode } from 'react'
import { ReactionBar, type Reaction } from '@refraction-ui/react-reaction-bar'
import { EmojiPicker } from '@refraction-ui/react-emoji-picker'
import { Face, cast, type CastMember } from '../cast'

interface ReactionBarExamplesProps { section: 'basic' | 'work-chat' }

/** The current user's entry in a reaction's reactor list. */
const YOU = 'You'

/** Flip the current user's reaction, keeping the count and names in step. */
function toggled(reaction: Reaction): Reaction {
  const userReacted = !reaction.userReacted
  const others = (reaction.reactors ?? []).filter((name) => name !== YOU)
  return {
    ...reaction,
    userReacted,
    count: reaction.count + (userReacted ? 1 : -1),
    reactors: reaction.reactors && (userReacted ? [YOU, ...others] : others),
  }
}

function toggle(reactions: Reaction[], emoji: string): Reaction[] {
  return reactions
    .map((r) => (r.emoji === emoji ? toggled(r) : r))
    .filter((r) => r.count > 0)
}

/** The message that people react to, with their reactions below it. */
function Message({ who, at, text, children }: { who: CastMember; at: string; text: string; children: ReactNode }) {
  return (
    <div className="mx-auto flex max-w-md items-start gap-3">
      <Face who={who} size="sm" />
      <div className="min-w-0 flex-1 space-y-2">
        <p className="text-sm">
          <span className="font-medium text-foreground">{cast[who]}</span>{' '}
          <span className="text-xs text-muted-foreground">{at}</span>
          <span className="mt-0.5 block text-foreground">{text}</span>
        </p>
        {children}
      </div>
    </div>
  )
}

function BasicExample() {
  const [reactions, setReactions] = useState<Reaction[]>([
    { emoji: '👍', count: 5, userReacted: false },
    { emoji: '❤️', count: 3, userReacted: true },
    { emoji: '🎉', count: 1, userReacted: false },
  ])
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <Message who="grace" at="10:42" text="The new release is out. Thank you all, it was a long week.">
        <ReactionBar
          reactions={reactions}
          onToggle={(emoji) => setReactions((prev) => toggle(prev, emoji))}
        />
      </Message>
    </div>
  )
}

function WorkChatExample() {
  const [reactions, setReactions] = useState<Reaction[]>([
    { emoji: '👍', label: 'Agree', count: 5, userReacted: true, reactors: [YOU, 'Dev Patel'] },
    { emoji: '👀', label: 'Looking', count: 2, userReacted: false, reactors: ['Ana', 'Sam'] },
    { emoji: '🎉', label: 'Celebrate', count: 1, userReacted: false, reactors: ['Kim'] },
    { emoji: '🚀', label: 'Ship it', count: 3, userReacted: false, reactors: ['Lee', 'Ana', 'Dev Patel'] },
    { emoji: '✅', label: 'Done', count: 1, userReacted: false, reactors: ['Someone who left'] },
  ])
  const [pickerOpen, setPickerOpen] = useState(false)
  const trigger = useRef<HTMLButtonElement | null>(null)
  const picker = useRef<HTMLDivElement>(null)

  // Opening the picker moves focus to its search; closing returns it to the
  // add button that opened it.
  useEffect(() => {
    if (pickerOpen) picker.current?.querySelector('input')?.focus()
  }, [pickerOpen])

  function closePicker() {
    setPickerOpen(false)
    trigger.current?.focus()
  }

  function add(emoji: string) {
    setReactions((prev) => {
      const existing = prev.find((r) => r.emoji === emoji)
      if (existing) return existing.userReacted ? prev : toggle(prev, emoji)
      return [...prev, { emoji, count: 1, userReacted: true, reactors: [YOU] }]
    })
    closePicker()
  }

  return (
    <div
      data-testid="reaction-bar-work-chat-example"
      className="rounded-xl border border-border bg-card p-8"
      onKeyDown={(event) => {
        if (event.key === 'Escape' && pickerOpen) closePicker()
      }}
    >
      <Message who="alan" at="14:05" text="Can we move the review to Thursday? The numbers need one more day.">
        <ReactionBar
          reactions={reactions}
          maxVisible={3}
          onToggle={(emoji) => setReactions((prev) => toggle(prev, emoji))}
          onAddReaction={(button) => {
            trigger.current = button
            setPickerOpen((open) => !open)
          }}
        />
      </Message>
      {pickerOpen && (
        <div className="mx-auto mt-4 max-w-md">
          <EmojiPicker ref={picker} stickerSets={[]} onSelect={(entry) => add(entry.emoji)} />
        </div>
      )}
    </div>
  )
}

export function ReactionBarExamples({ section }: ReactionBarExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'work-chat') return <WorkChatExample />
  return null
}
