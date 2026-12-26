'use client'

import * as React from 'react'
import { MasteryBar } from '@refraction-ui/react-mastery-bar'

interface MasteryBarExamplesProps {
  section: 'basic' | 'labeled' | 'muted' | 'sizes'
}

const lessons = [
  { id: 'lesson-adding', name: 'Adding fractions', value: 100 },
  { id: 'lesson-unlike', name: 'Unlike denominators', value: 75 },
  { id: 'lesson-multiplying', name: 'Multiplying fractions', value: 40 },
  { id: 'lesson-dividing', name: 'Dividing fractions', value: 0 },
]

export function MasteryBarExamples({ section }: MasteryBarExamplesProps) {
  if (section === 'basic') {
    return (
      <ul className="divide-y divide-border rounded-xl border border-border bg-card px-6 py-2 sm:px-8">
        {lessons.map((lesson) => (
          <li key={lesson.id} className="grid grid-cols-2 items-center gap-4 py-3">
            <span id={lesson.id} className="text-sm text-foreground">
              {lesson.name}
            </span>
            <MasteryBar value={lesson.value} aria-labelledby={lesson.id} />
          </li>
        ))}
      </ul>
    )
  }

  if (section === 'labeled') {
    return (
      <div className="rounded-xl border border-border bg-card p-8 space-y-4">
        <MasteryBar value={90} leadingLabel="Fractions" label="90%" />
        <MasteryBar value={65} leadingLabel="Decimals" label="65%" />
        <MasteryBar value={30} leadingLabel="Percentages" label="30%" />
      </div>
    )
  }

  if (section === 'muted') {
    return (
      <div className="rounded-xl border border-border bg-card p-8 space-y-4">
        <MasteryBar value={70} leadingLabel="Geometry" label="70%" />
        <MasteryBar value={45} leadingLabel="Algebra" label="Paused at 45%" muted />
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className="rounded-xl border border-border bg-card p-8 space-y-6">
        <MasteryBar value={60} size="sm" leadingLabel="sm" />
        <MasteryBar value={60} size="md" leadingLabel="md (default)" />
        <MasteryBar value={60} size="lg" leadingLabel="lg" />
      </div>
    )
  }

  return null
}
