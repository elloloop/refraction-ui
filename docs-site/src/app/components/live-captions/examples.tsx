'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { LiveCaptions } from '@refraction-ui/react-live-captions'
import type { CaptionCue } from '@refraction-ui/react-live-captions'
import { Scenery } from '../scenery'

interface LiveCaptionsExamplesProps {
  section: 'single-line' | 'two-speakers' | 'interim'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border'

export function LiveCaptionsExamples({ section }: LiveCaptionsExamplesProps) {
  if (section === 'single-line') {
    return (
      <Film scene="sea">
        <LiveCaptions
          cues={[{ id: '1', text: 'Nobody had set foot on the island for eleven years.', final: true }]}
          maxLines={1}
          position="absolute"
          className="inset-x-4 bottom-4 text-center"
        />
      </Film>
    )
  }

  if (section === 'two-speakers') {
    return (
      <Film scene="night">
        <LiveCaptions
          cues={[
            { id: '1', speaker: 'Mina', text: 'Is that the lighthouse?', final: true },
            { id: '2', speaker: 'Theo', text: 'No, that is the moon.', final: true },
          ]}
          position="absolute"
          className="inset-x-4 bottom-4"
        />
      </Film>
    )
  }

  if (section === 'interim') {
    return <InterimExample />
  }

  return null
}

function Film({ scene, children }: { scene: 'sea' | 'night'; children: React.ReactNode }) {
  return (
    <div className={`relative h-72 overflow-hidden ${frame}`}>
      <Scenery wide scene={scene} className="absolute inset-0 size-full" />
      {children}
    </div>
  )
}

const answer = 'We could take the early ferry and be back for lunch.'.split(' ')

function InterimExample() {
  const [heard, setHeard] = React.useState(5)
  const [speaking, setSpeaking] = React.useState(false)

  React.useEffect(() => {
    if (!speaking) return
    if (heard === answer.length) {
      setSpeaking(false)
      return
    }
    const timer = setTimeout(() => setHeard(heard + 1), 300)
    return () => clearTimeout(timer)
  }, [heard, speaking])

  const done = heard === answer.length
  const cues: CaptionCue[] = [
    { id: '1', speaker: 'Mina', text: 'What are we doing tomorrow?', final: true },
    { id: '2', speaker: 'Theo', text: answer.slice(0, heard).join(' '), final: done },
  ]

  return (
    <div className={`space-y-4 bg-card p-6 sm:p-8 ${frame}`}>
      <LiveCaptions cues={cues} />
      <div className="flex justify-center">
        <Button
          size="sm"
          variant="outline"
          disabled={speaking}
          onClick={() => {
            if (done) setHeard(1)
            setSpeaking(true)
          }}
        >
          {done ? 'Hear it again' : 'Let Theo finish'}
        </Button>
      </div>
    </div>
  )
}
