'use client'

import { StatsGrid, ProgressBar, BadgeDisplay } from '@refraction-ui/react-progress-display'

interface ProgressDisplayExamplesProps {
  section: 'basic' | 'stats' | 'bars' | 'circles' | 'badges'
}

const BADGES = [
  { name: 'First week', description: 'Learned on seven days in a row', icon: '🔥', isUnlocked: true },
  { name: 'Quick start', description: 'Finished five lessons in one day', icon: '🚀', isUnlocked: true },
  { name: 'Sharp eye', description: 'Answered twenty questions without a mistake', icon: '🎯', isUnlocked: true },
  { name: 'Course done', description: 'Finished every lesson of the course', icon: '🏆', isUnlocked: false },
]

const FRAME = 'rounded-xl border border-border bg-card p-4 sm:p-8'

/** A bar with its name and its figure above it. */
function Bar({ name, figure, value, size }: { name: string; figure: string; value: number; size?: 'sm' | 'md' | 'lg' }) {
  return (
    <div className="space-y-2">
      <div className="flex items-baseline justify-between gap-4 text-sm">
        <span className="font-medium text-foreground">{name}</span>
        <span className="tabular-nums text-muted-foreground">{figure}</span>
      </div>
      <ProgressBar value={value} size={size} aria-label={name} />
    </div>
  )
}

export function ProgressDisplayExamples({ section }: ProgressDisplayExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={`${FRAME} space-y-6`}>
        <StatsGrid
          stats={[
            { label: 'Lessons done', value: 18, color: 'primary' },
            { label: 'Days in a row', value: 7, color: 'success' },
            { label: 'Right answers', value: '94%' },
          ]}
        />
        <Bar name="French for travellers" figure="18 of 25 lessons" value={72} />
        <BadgeDisplay badges={BADGES} />
      </div>
    )
  }

  if (section === 'stats') {
    return (
      <div className={FRAME}>
        <StatsGrid
          stats={[
            { label: 'Orders', value: 128 },
            { label: 'New customers', value: 36, color: 'primary' },
            { label: 'Paid', value: '$12.4k', color: 'success' },
            { label: 'Waiting for stock', value: 9, color: 'warning' },
            { label: 'Failed payments', value: 3, color: 'destructive' },
            { label: 'Out for delivery', value: 41, icon: '🚚' },
          ]}
        />
      </div>
    )
  }

  if (section === 'bars') {
    return (
      <div className={`${FRAME} space-y-6`}>
        <Bar name="Uploading photos" figure="45%" value={45} size="sm" />
        <Bar name="Storage" figure="11.2 of 15 GB" value={75} />
        <Bar name="Fundraiser" figure="$9,000 of $10,000" value={90} size="lg" />
      </div>
    )
  }

  if (section === 'circles') {
    return (
      <div className={`${FRAME} flex flex-wrap items-end justify-center gap-10`}>
        <ProgressBar type="circular" size="sm" value={25} label="Photos" />
        <ProgressBar type="circular" value={45} label="Videos" />
        <ProgressBar type="circular" size="lg" value={80} label="Documents" />
      </div>
    )
  }

  if (section === 'badges') {
    return (
      <div className={FRAME}>
        <BadgeDisplay badges={BADGES} />
      </div>
    )
  }

  return null
}
