import { BadgeDisplay, ProgressBar, StatsGrid } from '@refraction-ui/react-progress-display'

const badges = [
  { name: 'First steps', description: 'Finish one lesson', icon: '🎯', isUnlocked: true, unlockedAt: '2026-01-15' },
  { name: 'On a roll', description: 'Learn seven days in a row', icon: '🔥', isUnlocked: false },
]

export const bar = <ProgressBar value={3} max={8} size="lg" aria-label="Lessons" />

export const labelled = <ProgressBar value={60} label="Uploading" />

export const circle = <ProgressBar value={45} type="circular" size="sm" label="Processing" />

export const grid = (
  <StatsGrid
    stats={[
      { label: 'Lessons', value: 12, icon: '📘' },
      { label: 'Streak', value: 5 },
    ]}
    badges={badges}
    columns={2}
  />
)

export const badgesAlone = <BadgeDisplay badges={badges} columns={3} />
