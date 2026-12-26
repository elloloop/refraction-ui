import { StatusIndicator, type StatusType } from '@refraction-ui/react-status-indicator'

const SERVICES: [name: string, type: StatusType, label: string][] = [
  ['API', 'success', 'Operational'],
  ['Search', 'warning', 'Slower than usual'],
  ['Webhooks', 'error', 'Not delivering'],
  ['Exports', 'info', 'Maintenance'],
]

/** What the components page shows for Status Indicator. */
export default function Preview() {
  return (
    <ul className="w-full max-w-[17.5rem] divide-y divide-border rounded-[var(--card-radius,var(--radius))] border border-border bg-card text-sm text-card-foreground">
      {SERVICES.map(([name, type, label]) => (
        <li key={name} className="flex items-center justify-between gap-3 px-3.5 py-2.5">
          <span className="font-medium">{name}</span>
          <StatusIndicator type={type} label={label} pulse={false} />
        </li>
      ))}
    </ul>
  )
}
