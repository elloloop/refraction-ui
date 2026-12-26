'use client'

import * as React from 'react'
import { RatingScale } from '@refraction-ui/react-rating-scale'

interface RatingScaleExamplesProps {
  section: 'basic' | 'labeled' | 'controlled' | 'states'
}

function Frame({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex flex-wrap items-start justify-center gap-x-12 gap-y-8 rounded-xl border border-border bg-card p-4 sm:p-8">
      {children}
    </div>
  )
}

/** A question with its scale below. */
function Question({ id, text, children }: { id: string; text: string; children: React.ReactNode }) {
  return (
    <div className="min-w-0 space-y-4">
      <p id={id} className="text-sm font-medium text-foreground">
        {text}
      </p>
      {children}
    </div>
  )
}

export function RatingScaleExamples({ section }: RatingScaleExamplesProps) {
  if (section === 'basic') {
    return (
      <Frame>
        <Question id="rating-stay" text="How was your stay?">
          <RatingScale aria-labelledby="rating-stay" defaultValue={4} minLabel="Poor" maxLabel="Excellent" />
        </Question>
      </Frame>
    )
  }

  if (section === 'labeled') {
    return (
      <Frame>
        <Question id="rating-recommend" text="How likely are you to recommend us to a friend?">
          <RatingScale
            aria-labelledby="rating-recommend"
            count={10}
            defaultValue={9}
            minLabel="Not likely"
            maxLabel="Very likely"
          />
        </Question>
      </Frame>
    )
  }

  if (section === 'controlled') {
    return <WordsExample />
  }

  if (section === 'states') {
    return (
      <Frame>
        <Question id="rating-small" text="Small">
          <RatingScale aria-labelledby="rating-small" size="sm" defaultValue={3} />
        </Question>
        <Question id="rating-none" text="Nothing chosen yet">
          <RatingScale aria-labelledby="rating-none" />
        </Question>
        <Question id="rating-closed" text="Disabled">
          <RatingScale aria-labelledby="rating-closed" defaultValue={5} disabled />
        </Question>
      </Frame>
    )
  }

  return null
}

const AGREEMENT = [
  { value: 1, label: 'Strongly disagree' },
  { value: 2, label: 'Disagree' },
  { value: 3, label: 'Neutral' },
  { value: 4, label: 'Agree' },
  { value: 5, label: 'Strongly agree' },
]

function WordsExample() {
  const [value, setValue] = React.useState(4)
  return (
    <Frame>
      <Question id="rating-agree" text="I know what is expected of me at work.">
        <RatingScale aria-labelledby="rating-agree" points={AGREEMENT} value={value} onValueChange={setValue} />
        <p className="text-sm text-muted-foreground">Counts as {value} of 5.</p>
      </Question>
    </Frame>
  )
}
