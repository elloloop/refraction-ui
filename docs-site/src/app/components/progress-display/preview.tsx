import { ProgressBar, StatsGrid } from '@refraction-ui/react-progress-display'

/** What the components page shows for ProgressDisplay. */
export default function Preview() {
  return (
    <div className="w-60 space-y-4">
      <StatsGrid
        stats={[
          { label: 'Lessons', value: 18, color: 'primary' },
          { label: 'Day streak', value: 7, color: 'success' },
        ]}
      />
      <ProgressBar value={72} aria-label="Course" />
    </div>
  )
}
