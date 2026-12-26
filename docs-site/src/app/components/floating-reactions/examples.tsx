'use client'

import {
  FloatingReactions,
  ReactionBurst,
  useFloatingReactions,
} from '@refraction-ui/react-floating-reactions'
import { Button } from '@refraction-ui/react-button'
import { VideoTile } from '@refraction-ui/react-video-tile'
import { CameraPicture } from '../video-tile/pictures'

interface FloatingReactionsExamplesProps {
  section: 'static' | 'lanes' | 'interactive'
}

const EMOJIS = ['👋', '❤️', '🎉', '😂', '👏']

export function FloatingReactionsExamples({ section }: FloatingReactionsExamplesProps) {
  if (section === 'static') {
    return <StaticExample />
  }

  if (section === 'lanes') {
    return <LanesExample />
  }

  if (section === 'interactive') {
    return <InteractiveExample />
  }

  return null
}

/** A call with a row of reactions under it; each one sent floats over the two people and is gone after 3 s. */
function InteractiveExample() {
  const { reactions, emit } = useFloatingReactions()

  return (
    <div className="overflow-hidden rounded-xl border border-border bg-card">
      <div className="relative p-3">
        <div className="grid grid-cols-2 gap-3">
          <VideoTile name="Maya Goldberg" speaking mediaSlot={<CameraPicture person="sky" />} />
          <VideoTile name="Dev Patel" micState="muted" mediaSlot={<CameraPicture person="leaf" />} />
        </div>
        <FloatingReactions reactions={reactions} lanes={EMOJIS.length} />
      </div>
      <div className="flex justify-center gap-1 border-t border-border p-2">
        {EMOJIS.map((emoji, lane) => (
          <Button
            key={emoji}
            variant="ghost"
            size="icon"
            onClick={() => emit(emoji, { lane })}
            aria-label={`Send ${emoji}`}
          >
            <span className="text-2xl leading-none">{emoji}</span>
          </Button>
        ))}
      </div>
    </div>
  )
}

/**
 * A burst moment held still. ReactionBurst items do not float away, so the
 * frame stays put; reactions in a FloatingReactions overlay always do.
 */
function StaticExample() {
  return (
    <div className="relative flex h-48 flex-col items-center justify-start gap-1 overflow-hidden rounded-xl border border-border bg-muted px-4 pt-12 text-center">
      <p className="text-xl font-semibold text-foreground">Welcome, Priya!</p>
      <p className="text-sm text-muted-foreground">Joining the support team from Monday</p>
      <ReactionBurst emoji="👋" lane={1} lanes={5} />
      <ReactionBurst emoji="❤️" lane={3} lanes={5} />
    </div>
  )
}

/** The five lane positions side by side, each under its number. */
function LanesExample() {
  return (
    <div className="relative h-40 overflow-hidden rounded-xl border border-border bg-muted">
      <div className="grid h-full grid-cols-5 divide-x divide-dashed divide-border">
        {EMOJIS.map((emoji, lane) => (
          <span key={emoji} className="pt-4 text-center text-sm tabular-nums text-muted-foreground">
            {`Lane ${lane}`}
          </span>
        ))}
      </div>
      {EMOJIS.map((emoji, lane) => (
        <ReactionBurst key={emoji} emoji={emoji} lane={lane} lanes={EMOJIS.length} />
      ))}
    </div>
  )
}
