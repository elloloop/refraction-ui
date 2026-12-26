'use client'

import * as React from 'react'
import { EmojiGlyph, type EmojiGlyphProps } from '@refraction-ui/react-emoji-glyph'
import { Button } from '@refraction-ui/react-button'
import { cast, Face } from '../cast'
import { siteFolder } from '../site-files'

export type EmojiGlyphExampleSection = 'basic' | 'reactions' | 'fallback' | 'still' | 'self-hosted'

interface EmojiGlyphExamplesProps {
  section: EmojiGlyphExampleSection
}

const FRAME = 'rounded-xl border border-border bg-card p-4 sm:p-8'

const BASIC = [
  { emoji: '👍', name: 'Thumbs up' },
  { emoji: '❤️', name: 'Red heart' },
  { emoji: '😂', name: 'Tears of joy' },
  { emoji: '🎉', name: 'Party popper' },
  { emoji: '🔥', name: 'Fire' },
]

const FALLBACK = [
  { emoji: '🙏', name: 'Animated', note: 'Noto' },
  { emoji: '🇬🇧', name: 'A still picture', note: 'Twemoji' },
  { emoji: '❤︎', name: 'The system’s own', note: 'Asked for as text' },
]

const REACTIONS = [
  { emoji: '👍', label: 'Thumbs up', count: 4 },
  { emoji: '🎉', label: 'Party popper', count: 2 },
  { emoji: '👀', label: 'Eyes', count: 1 },
]

/** A labelled figure: the glyph is decorative, so the visible caption names it. */
function Captioned({ name, note, ...glyph }: { name: string; note?: string } & EmojiGlyphProps) {
  return (
    <figure className="flex flex-col items-center gap-3 text-center">
      <EmojiGlyph size={56} {...glyph} />
      <figcaption className="text-xs text-muted-foreground">
        <span className="block font-medium text-foreground">{name}</span>
        {note}
      </figcaption>
    </figure>
  )
}

function ReactionsExample() {
  const [pressed, setPressed] = React.useState<Record<string, boolean>>({ '👍': true })
  return (
    <div className={FRAME}>
      <div className="flex max-w-md gap-3">
        <Face who="grace" size="md" />
        <div className="min-w-0 space-y-2">
          <p className="text-sm font-medium text-foreground">{cast.grace}</p>
          <p className="text-sm text-foreground">
            The compiler passes every test. Thank you all, the release goes out tonight.
          </p>
          <div className="flex flex-wrap gap-2 pt-1" role="group" aria-label="Reactions">
            {REACTIONS.map(({ emoji, label, count }) => {
              const isPressed = pressed[emoji] ?? false
              const total = count + (isPressed ? 1 : 0)
              return (
                <Button
                  key={emoji}
                  variant={isPressed ? 'soft' : 'outline'}
                  aria-pressed={isPressed}
                  aria-label={`${label}, ${total} ${total === 1 ? 'reaction' : 'reactions'}`}
                  onClick={() => setPressed((current) => ({ ...current, [emoji]: !isPressed }))}
                  className="h-11 min-w-11 gap-1.5 rounded-full px-3"
                >
                  <EmojiGlyph emoji={emoji} size={20} />
                  <span className="text-sm tabular-nums">{total}</span>
                </Button>
              )
            })}
          </div>
        </div>
      </div>
    </div>
  )
}

export function EmojiGlyphExamples({ section }: EmojiGlyphExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={`${FRAME} grid grid-cols-2 gap-x-4 gap-y-8 sm:grid-cols-5`}>
        {BASIC.map((item) => (
          <Captioned key={item.emoji} {...item} />
        ))}
      </div>
    )
  }

  if (section === 'fallback') {
    return (
      <div className={`${FRAME} grid grid-cols-3 gap-4`}>
        {FALLBACK.map((item) => (
          <Captioned key={item.name} {...item} />
        ))}
      </div>
    )
  }

  if (section === 'still') {
    return (
      <div className={`${FRAME} grid grid-cols-2 gap-4`}>
        <Captioned emoji="😂" name="Plays" note="Unless you ask for less motion" />
        <Captioned emoji="😂" name="Holds still" note="animate={false}" animate={false} />
      </div>
    )
  }

  if (section === 'reactions') return <ReactionsExample />

  if (section === 'self-hosted') {
    const folders = { animatedBaseUrl: siteFolder('emoji-animated'), twemojiBaseUrl: siteFolder('emoji') }
    return (
      <div className={FRAME}>
        <p className="text-base text-foreground">
          Shipped it <EmojiGlyph emoji="🔥" {...folders} />
          <span className="sr-only">(fire)</span> Thank you all{' '}
          <EmojiGlyph emoji="❤️" {...folders} />
          <span className="sr-only">(red heart)</span>
        </p>
      </div>
    )
  }

  return null
}
