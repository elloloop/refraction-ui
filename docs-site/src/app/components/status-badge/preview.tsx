import type { ReactNode } from 'react'
import { StatusBadge } from '@refraction-ui/react-status-badge'

const Blocked = () => (
  <svg viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth={2}>
    <path d="M4.500 4.500l7 7M11.500 4.500l-7 7" strokeLinecap="round" />
  </svg>
)

const PERMISSIONS: [name: string, badge: ReactNode][] = [
  ['Camera', <StatusBadge key="camera" label="Allowed" dotColor="success" />],
  ['Microphone', <StatusBadge key="microphone" label="Allowed" dotColor="success" />],
  ['Notifications', <StatusBadge key="notifications" label="Off" dotColor="muted" />],
  ['Screen recording', <StatusBadge key="screen" label="Blocked" variant="destructive" icon={<Blocked />} />],
]

/** What the components page shows for Status Badge. */
export default function Preview() {
  return (
    <ul className="w-full max-w-[17.5rem] divide-y divide-border rounded-[var(--card-radius,var(--radius))] border border-border bg-card text-sm text-card-foreground">
      {PERMISSIONS.map(([name, badge]) => (
        <li key={name} className="flex items-center justify-between gap-3 px-3.5 py-2.5">
          {name}
          {badge}
        </li>
      ))}
    </ul>
  )
}
