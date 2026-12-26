'use client'

import * as React from 'react'
import { NumberedSteps } from '@refraction-ui/react-numbered-steps'

interface NumberedStepsExamplesProps {
  section: 'four-steps' | 'three-steps' | 'custom-columns'
}

const THREE_STEPS = [
  { title: 'Book a time', body: 'Pick a day and an hour. We confirm by message.' },
  { title: 'Bring the bike', body: 'We look it over with you and agree on a price.' },
  { title: 'Ride home', body: 'Most repairs are done the same day.' },
]

const FOUR_STEPS = [
  { title: 'Invite the team', body: 'Send a link, or add people by email.' },
  { title: 'Import your work', body: 'Bring boards, files and comments across.' },
  { title: 'Agree on a rhythm', body: 'Pick the day on which the week is planned.' },
  { title: 'Share the plan', body: 'Everyone sees what comes next.' },
]

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-background p-4 sm:p-8'

export function NumberedStepsExamples({ section }: NumberedStepsExamplesProps) {
  if (section === 'three-steps') {
    return (
      <div className={frame}>
        <NumberedSteps items={THREE_STEPS} />
      </div>
    )
  }

  if (section === 'four-steps') {
    return (
      <div className={frame}>
        <NumberedSteps
          items={FOUR_STEPS}
          style={{ '--rfr-numbered-steps-min-width': '10rem' } as React.CSSProperties}
        />
      </div>
    )
  }

  if (section === 'custom-columns') {
    return (
      <div className={frame}>
        <NumberedSteps items={FOUR_STEPS} columns={2} />
      </div>
    )
  }

  return null
}
