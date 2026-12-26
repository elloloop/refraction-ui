'use client'
import { StatusIndicator, type StatusType } from '@refraction-ui/react-status-indicator'

interface StatusIndicatorExamplesProps {
  section: 'basic' | 'children' | 'show-label'
}

const REGIONS = ['Europe', 'North America', 'Asia']

/** One status for each region. */
const SERVICES: { name: string; regions: StatusType[] }[] = [
  { name: 'API', regions: ['success', 'success', 'success'] },
  { name: 'Search', regions: ['success', 'warning', 'success'] },
  { name: 'Webhooks', regions: ['error', 'success', 'pending'] },
]

const WORDS: Partial<Record<StatusType, string>> = {
  success: 'operational',
  warning: 'slower than usual',
  error: 'not delivering',
  pending: 'reconnecting',
}

export function StatusIndicatorExamples({ section }: StatusIndicatorExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-center gap-x-8 gap-y-4">
          <StatusIndicator type="success" label="Operational" pulse />
          <StatusIndicator type="warning" label="Degraded" pulse />
          <StatusIndicator type="error" label="Outage" pulse />
          <StatusIndicator type="info" label="Maintenance" />
          <StatusIndicator type="pending" label="Reconnecting" />
          <StatusIndicator type="neutral" label="Unknown" />
        </div>
      </div>
    )
  }

  if (section === 'children') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-col gap-3">
          <StatusIndicator type="success">
            <strong className="font-medium text-foreground">API</strong> is operational
          </StatusIndicator>
          <StatusIndicator type="warning">
            <strong className="font-medium text-foreground">Search</strong> is slower than usual
          </StatusIndicator>
          <StatusIndicator type="error">
            <strong className="font-medium text-foreground">Webhooks</strong> are not delivering
          </StatusIndicator>
          <StatusIndicator type="pending">Reconnecting to the database…</StatusIndicator>
        </div>
      </div>
    )
  }

  if (section === 'show-label') {
    return (
      <div className="overflow-x-auto rounded-xl border border-border bg-card px-8 py-4">
        <table className="w-full text-sm text-foreground">
          <thead>
            <tr className="border-b border-border text-muted-foreground">
              <th scope="col" className="py-3 text-start font-medium">Service</th>
              {REGIONS.map((region) => (
                <th key={region} scope="col" className="px-3 py-3 text-center font-medium">{region}</th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y divide-border">
            {SERVICES.map(({ name, regions }) => (
              <tr key={name}>
                <th scope="row" className="py-3 text-start font-medium">{name}</th>
                {regions.map((type, index) => (
                  <td key={REGIONS[index]} className="px-3 py-3 text-center">
                    <StatusIndicator
                      type={type}
                      label={`${name} in ${REGIONS[index]}: ${WORDS[type]}`}
                      showLabel={false}
                    />
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    )
  }

  return null
}
