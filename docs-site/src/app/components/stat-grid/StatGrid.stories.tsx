import * as React from 'react'
import { StatGrid, type StatGridItem } from '@refraction-ui/react-stat-grid'
import { StatGridExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Marketing/StatGrid' }
export default meta

export const ThreeStats = { render: () => <StatGridExamples section="three-stats" /> }
export const TwoStats = { render: () => <StatGridExamples section="two-stats" /> }
export const CustomColumns = { render: () => <StatGridExamples section="custom-columns" /> }
export const KpiCards = { render: () => <StatGridExamples section="kpi-cards" /> }

const kpis: StatGridItem[] = [
  { value: '$48.2k', label: 'Revenue', tone: 'positive', description: '+12% vs last month' },
  { value: '1,284', label: 'Orders', description: 'Completed checkouts' },
  { value: '23', label: 'Refunds', tone: 'negative', description: '1.8% of orders' },
  { value: '7', label: 'Pending review', tone: 'caution', description: 'Older than 48 hours' },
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
    <div className="grid max-w-4xl gap-10">
      <Case title="Plain, value first, each tone">
        <StatGrid items={kpis} columns={4} />
      </Case>
      <Case title="Plain, label first">
        <StatGrid items={kpis.slice(0, 3)} layout="label-first" />
      </Case>
      <Case title="Cards, label first, each tone">
        <StatGrid items={kpis} variant="card" layout="label-first" columns={4} />
      </Case>
      <Case title="Cards, value first, as many as fit">
        <StatGrid items={kpis.map(({ description: _, ...item }) => item)} variant="card" columns="auto" />
      </Case>
      <Case title="Long words and figures in little room">
        <div className="w-56">
          <StatGrid
            variant="card"
            layout="label-first"
            columns="auto"
            items={[
              {
                value: '1,284,000,000,000.00',
                label: 'Requests answered since the first release',
                description: 'Counted at the edge, without retries and health checks',
              },
              { value: '—', label: 'No figure yet' },
            ]}
          />
        </div>
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid max-w-3xl gap-10"
      style={
        {
          '--rfr-stat-grid-value-fg': 'hsl(var(--foreground))',
          '--rfr-stat-grid-value-font-size': '3rem',
          '--rfr-stat-grid-value-font-weight': '300',
          '--rfr-stat-grid-value-positive-fg': 'hsl(var(--foreground))',
          '--rfr-stat-grid-label-fg': 'hsl(var(--foreground))',
          '--rfr-stat-grid-card-bg': 'hsl(var(--muted))',
          '--rfr-stat-grid-card-border-width': '0px',
          '--rfr-stat-grid-card-radius': '0px',
          '--rfr-stat-grid-card-shadow': 'none',
          '--rfr-stat-grid-card-gap': '2px',
        } as React.CSSProperties
      }
    >
      <StatGrid
        items={[
          { value: '10k+', label: 'Active users worldwide' },
          { value: '$4.2M', label: 'Revenue generated' },
          { value: '99.9%', label: 'Uptime across all regions' },
        ]}
      />
      <StatGrid items={kpis.slice(0, 2)} variant="card" layout="label-first" />
    </div>
  ),
}
