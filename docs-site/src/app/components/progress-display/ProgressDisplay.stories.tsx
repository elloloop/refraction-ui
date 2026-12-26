import * as React from 'react'
import {
  StatsGrid,
  ProgressBar,
  BadgeDisplay,
} from '@refraction-ui/react-progress-display'
import { ProgressDisplayExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Data Display/ProgressDisplay' }
export default meta

export const Basic = {
  render: () => <ProgressDisplayExamples section="basic" />,
}

export const Stats = {
  render: () => (
    <StatsGrid
      stats={[
        { label: 'Users', value: '1,234', color: 'primary' },
        { label: 'Revenue', value: '$12.4k', color: 'success' },
        { label: 'Errors', value: '23', color: 'destructive' },
      ]}
    />
  ),
}

export const ProgressBarSizes = {
  render: () => (
    <div className="w-72 space-y-3">
      <ProgressBar value={45} size="sm" aria-label="Small" />
      <ProgressBar value={60} aria-label="Medium" />
      <ProgressBar value={90} size="lg" aria-label="Large" />
    </div>
  ),
}

export const Circles = {
  render: () => <ProgressDisplayExamples section="circles" />,
}

export const Badges = {
  render: () => (
    <BadgeDisplay
      badges={[
        { name: 'Early Adopter', description: 'Joined in the first month', icon: '🌟', isUnlocked: true },
        { name: 'Top Contributor', description: 'Ten accepted changes', icon: '🏆', isUnlocked: true },
        { name: 'Beta Tester', description: 'Tried a feature early', icon: '🧪', isUnlocked: false },
      ]}
    />
  ),
}

const stats = [
  { label: 'Users', value: '1,234' },
  { label: 'Sessions', value: 5120, color: 'primary' },
  { label: 'Revenue', value: '$12.4k', color: 'success' },
  { label: 'Pending', value: 7, color: 'warning' },
  { label: 'Errors', value: 23, color: 'destructive' },
]

const badges = [
  { name: 'Early Adopter', description: 'Joined in the first month', icon: '🌟', isUnlocked: true },
  { name: 'Top Contributor', description: 'Ten accepted changes', icon: '🏆', isUnlocked: true },
  { name: 'Beta Tester', description: 'Tried a feature early', icon: '🧪', isUnlocked: false },
  { name: 'Hundred days in a row', description: 'Came back every day', icon: '🔥', isUnlocked: false },
]

function Case({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <figure className="min-w-0">
      <figcaption className="mb-3 text-sm text-muted-foreground">{title}</figcaption>
      {children}
    </figure>
  )
}

export const Everything = {
  render: () => (
    <div className="grid max-w-2xl gap-10">
      <Case title="Stats in each colour">
        <StatsGrid stats={stats} />
      </Case>
      <Case title="Stats with icons">
        <StatsGrid
          stats={[
            { label: 'Day streak', value: 7, icon: '🔥', color: 'warning' },
            { label: 'Lessons', value: 18, icon: '📘' },
            { label: 'Accuracy', value: '94%', icon: '🎯', color: 'success' },
          ]}
        />
      </Case>
      <Case title="Bars: small, medium, large, empty, full">
        <div className="space-y-4">
          <ProgressBar value={45} size="sm" aria-label="Small" />
          <ProgressBar value={60} aria-label="Medium" />
          <ProgressBar value={90} size="lg" aria-label="Large" />
          <ProgressBar value={0} aria-label="Empty" />
          <ProgressBar value={100} aria-label="Full" />
          <ProgressBar value={60} label="With a label" />
        </div>
      </Case>
      <Case title="Circles: small, medium, large, empty, almost full, full">
        <div className="flex flex-wrap items-end gap-6">
          <ProgressBar type="circular" value={45} size="sm" label="Small" />
          <ProgressBar type="circular" value={60} label="Medium" />
          <ProgressBar type="circular" value={90} size="lg" label="Large" />
          <ProgressBar type="circular" value={0} aria-label="Empty" />
          <ProgressBar type="circular" value={99} aria-label="Almost full" />
          <ProgressBar type="circular" value={100} aria-label="Full" />
        </div>
      </Case>
      <Case title="Badges, unlocked and locked">
        <BadgeDisplay badges={badges} />
      </Case>
      <Case title="In little room">
        <div className="w-64 space-y-4">
          <StatsGrid stats={[...stats.slice(0, 3), { label: 'Requests answered', value: '1,284,000,000,000' }]} />
          <BadgeDisplay badges={badges} />
        </div>
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid max-w-xl gap-6"
      style={
        {
          '--rfr-progress-display-gap': '2px',
          '--rfr-progress-display-stat-bg': 'hsl(var(--muted))',
          '--rfr-progress-display-stat-border-width': '0px',
          '--rfr-progress-display-stat-radius': '0px',
          '--rfr-progress-display-stat-shadow': 'none',
          '--rfr-progress-display-stat-font-weight': '300',
          '--rfr-progress-display-stat-font-size': '2.25rem',
          '--rfr-progress-display-stat-label-fg': 'hsl(var(--foreground))',
          '--rfr-progress-display-bar-bg': 'hsl(var(--foreground))',
          '--rfr-progress-display-bar-radius': '0px',
          '--rfr-progress-display-bar-height': '2px',
          '--rfr-progress-display-circle-stroke-width': '2px',
          '--rfr-progress-display-label-font-weight': '400',
          '--rfr-progress-display-badge-radius': '0px',
          '--rfr-progress-display-badge-shadow': 'none',
          '--rfr-progress-display-badge-border': 'hsl(var(--foreground))',
        } as React.CSSProperties
      }
    >
      <StatsGrid
        stats={[
          { label: 'Users', value: '1,234' },
          { label: 'Sessions', value: 5120 },
          { label: 'Revenue', value: '$12.4k' },
        ]}
      />
      <ProgressBar value={60} label="Course" />
      <ProgressBar type="circular" value={60} label="Course" />
      <BadgeDisplay badges={badges.slice(1, 4)} />
    </div>
  ),
}
