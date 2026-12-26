import { PinnedBar } from '@refraction-ui/react-pinned-bar'

/** What the components page shows for PinnedBar. */
export default function Preview() {
  return (
    <div className="w-full max-w-80 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <p className="border-b border-border px-4 py-2 text-sm font-semibold text-foreground"># engineering</p>
      <PinnedBar
        items={[
          { id: 'p1', author: 'Ada Lovelace', snippet: 'Standup moves to 10:30' },
          { id: 'p2', author: 'Grace Hopper', snippet: 'Release checklist is in the wiki' },
          { id: 'p3', author: 'Alan Turing', snippet: 'Migration plan is ready for review' },
        ]}
      />
      <p className="px-4 py-3 text-sm text-foreground">Good morning, everyone.</p>
    </div>
  )
}
