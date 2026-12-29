import * as React from 'react'
import { BadgeDisplay, ProgressBar, StatsGrid } from '@refraction-ui/react-progress-display'
import type { Examples } from '../main'

const column = 'flex w-full max-w-[560px] flex-col gap-4'
const row = 'flex flex-wrap items-end gap-6'

const Star = () => (
  <svg width="1em" height="1em" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M12 3l2.5 6 6.5.5-5 4.2 1.6 6.3L12 16.6 6.4 20 8 13.7 3 9.5 9.5 9z" />
  </svg>
)

const stats = [
  { label: 'Lessons done', value: 18 },
  { label: 'Right answers', value: '94%', color: 'primary' },
  { label: 'Streak', value: 12, color: 'success' },
  { label: 'To review', value: 7, color: 'warning' },
  { label: 'Missed', value: 3, color: 'destructive' },
]

const badges = [
  { name: 'First week', description: 'Learned seven days in a row', icon: <Star />, isUnlocked: true },
  { name: 'Quick study', icon: <Star />, isUnlocked: true },
  { name: 'Hundred right answers in one sitting', icon: <Star />, isUnlocked: false },
  { name: 'Night owl', icon: <Star />, isUnlocked: false },
  { name: 'Mentor', icon: '#1', isUnlocked: false },
]

const examples: Examples = {
  bars: () => (
    <div className={column}>
      <ProgressBar value={18} max={25} size="sm" label="Small" />
      <ProgressBar value={18} max={25} label="Medium" />
      <ProgressBar value={18} max={25} size="lg" label="Large" />
      <ProgressBar value={0} label="Not begun" />
      <ProgressBar value={100} label="All done" />
      <ProgressBar value={150} label="Past the end" />
      <ProgressBar value={40} aria-label="Upload" />
    </div>
  ),
  circles: () => (
    <div className={row}>
      <ProgressBar type="circular" size="sm" value={25} label="Small" />
      <ProgressBar type="circular" value={60} label="Medium" />
      <ProgressBar type="circular" size="lg" value={75} label="Large" />
      <ProgressBar type="circular" value={0} label="None" />
      <ProgressBar type="circular" value={98} label="Nearly" />
      <ProgressBar type="circular" value={100} label="Done" />
      <ProgressBar type="circular" value={40} aria-label="Upload" />
    </div>
  ),
  stats: () => (
    <div className={column}>
      <StatsGrid stats={stats.map((stat) => ({ ...stat, icon: <Star /> }))} />
    </div>
  ),
  'stats-plain': () => (
    <div className={column}>
      <StatsGrid columns={2} stats={stats.slice(0, 3)} />
      <StatsGrid
        columns={4}
        stats={[
          { label: 'Money raised for the school library', value: '$12,480,300.50' },
          { label: 'Readers', value: '1,204' },
          { label: 'Books', value: 312 },
          { label: 'Rooms', value: 4 },
        ]}
      />
    </div>
  ),
  badges: () => (
    <div className={column}>
      <BadgeDisplay badges={badges} />
      <BadgeDisplay columns={3} lockedLabel="Not yet" badges={badges.slice(1, 4)} />
    </div>
  ),
  long: () => (
    <div className="flex w-80 max-w-full flex-col gap-4">
      <ProgressBar value={40} label="Reading the whole of the notes on the analytical engine, with every table in them" />
      <ProgressBar type="circular" value={40} label="Reading the whole of the notes on the analytical engine, with every table in them" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <ProgressBar value={30} label="Lessons" />
      <div className={row}>
        <ProgressBar type="circular" value={30} label="Lessons" />
      </div>
      <StatsGrid stats={stats.slice(0, 3)} />
      <BadgeDisplay badges={badges.slice(0, 3)} />
    </div>
  ),
}
export default examples
