'use client'

import * as React from 'react'
import { AnimatedText, TypewriterText } from '@refraction-ui/react-animated-text'
import { Button } from '@refraction-ui/react-button'

interface AnimatedTextExamplesProps {
  section: 'basic'
}

/** The colour of the word that changes. A token and not a class, which the component's own would win over. */
export const accent = {
  '--rfr-animated-text-fg': 'hsl(var(--primary-text,var(--primary)))',
} as React.CSSProperties

export function AnimatedTextExamples({ section }: AnimatedTextExamplesProps) {
  const [run, setRun] = React.useState(0)
  const [entrance, setEntrance] = React.useState(0)

  if (section === 'basic') {
    return (
      <div className="divide-y divide-border rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
        <div className="space-y-3 p-6 sm:p-8">
          <p className="text-xs font-medium text-muted-foreground">Word carousel</p>
          <p className="text-3xl font-semibold leading-tight tracking-tight" style={accent}>
            Interfaces that are <AnimatedText words={['calm.', 'beautiful.', 'accessible.', 'fast.']} />
          </p>
        </div>
        <div className="space-y-3 p-6 sm:p-8">
          <div className="flex h-8 items-center justify-between gap-4">
            <p className="text-xs font-medium text-muted-foreground">A text that comes in</p>
            <Button variant="outline" size="sm" onClick={() => setEntrance((count) => count + 1)}>
              Bring it in again
            </Button>
          </div>
          <div key={entrance} className="space-y-1">
            <p className="text-lg font-semibold">
              <AnimatedText text="Your trip is booked" type="slide-up" />
            </p>
            <p className="text-muted-foreground">
              <AnimatedText text="Three nights in Lisbon, from 12 to 15 May." duration={900} />
            </p>
          </div>
        </div>
        <div className="space-y-3 p-6 sm:p-8">
          <div className="flex h-8 items-center justify-between gap-4">
            <p className="text-xs font-medium text-muted-foreground">Typewriter</p>
            <Button variant="outline" size="sm" onClick={() => setRun((count) => count + 1)}>
              Type it again
            </Button>
          </div>
          <p className="max-w-prose text-lg leading-relaxed">
            <TypewriterText key={run} text="Good morning. Three people replied overnight, and the report you asked for is ready." />
          </p>
        </div>
      </div>
    )
  }

  return null
}
