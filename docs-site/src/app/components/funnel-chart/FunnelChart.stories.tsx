import * as React from 'react'
import { FunnelChart } from '@refraction-ui/react-funnel-chart'
import { FunnelChartExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Data Display/FunnelChart' }
export default meta

export const Basic = { render: () => <FunnelChartExamples section="basic" /> }
export const CustomCopy = { render: () => <FunnelChartExamples section="copy" /> }

const checkout = [
  { id: 'visit', label: 'Visitors', description: 'Landed on the site', value: 12400 },
  { id: 'signup', label: 'Sign-ups', description: 'Created an account', value: 3100 },
  { id: 'buy', label: 'Purchases', value: 420 },
]

function Case({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <figure className="min-w-0">
      <figcaption className="mb-2 text-sm text-muted-foreground">{title}</figcaption>
      {children}
    </figure>
  )
}

export const Everything = {
  render: () => (
    <div className="grid grid-cols-2 gap-8">
      <Case title="With and without a description">
        <FunnelChart aria-label="Checkout" steps={checkout} />
      </Case>
      <Case title="Grows, stays the same, falls to nothing">
        <FunnelChart
          aria-label="Referrals"
          steps={[
            { id: 'a', label: 'Invited', value: 80 },
            { id: 'b', label: 'Joined', description: 'With friends they brought', value: 120 },
            { id: 'c', label: 'Active', value: 120 },
            { id: 'd', label: 'Paying', value: 0 },
          ]}
        />
      </Case>
      <Case title="Long text and numbers">
        <FunnelChart
          aria-label="Long"
          steps={[
            { id: 'a', label: 'People who opened the page from any of the campaigns of this quarter', description: 'Counted once each, whatever device they came from and however often they came back', value: 1284000512 },
            { id: 'b', label: 'Donaudampfschifffahrtsgesellschaftskapitänswitwenversicherung', value: 96400 },
          ]}
        />
      </Case>
      <Case title="In 220 px, and right to left">
        <div className="flex gap-6">
          <div className="w-[220px] shrink-0">
            <FunnelChart aria-label="Narrow" steps={checkout} />
          </div>
          <div dir="rtl" className="min-w-0 flex-1">
            <FunnelChart aria-label="Right to left" steps={checkout} />
          </div>
        </div>
      </Case>
      <Case title="One step">
        <FunnelChart aria-label="One" steps={checkout.slice(0, 1)} />
      </Case>
      <Case title="On a card">
        <div className="rounded-xl border border-border bg-card p-4">
          <FunnelChart aria-label="On a card" steps={checkout.slice(0, 2)} />
        </div>
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="max-w-xl"
      style={
        {
          '--rfr-funnel-chart-bg': 'transparent',
          '--rfr-funnel-chart-border': 'hsl(var(--tertiary) / 0.4)',
          '--rfr-funnel-chart-border-width': '2px',
          '--rfr-funnel-chart-radius': '0px',
          '--rfr-funnel-chart-padding-x': '1.25rem',
          '--rfr-funnel-chart-padding-y': '1rem',
          '--rfr-funnel-chart-gap': '1rem',
          '--rfr-funnel-chart-bar-bg': 'hsl(var(--tertiary) / 0.14)',
          '--rfr-funnel-chart-icon-fg': 'hsl(var(--foreground))',
          '--rfr-funnel-chart-label-font-weight': '700',
          '--rfr-funnel-chart-value-font-size': '1.5rem',
          '--rfr-funnel-chart-value-font-weight': '400',
          '--rfr-funnel-chart-conversion-fg': 'hsl(var(--foreground))',
          '--rfr-funnel-chart-dropped-fg': 'hsl(var(--muted-foreground))',
        } as React.CSSProperties
      }
    >
      <FunnelChart aria-label="Checkout" steps={checkout} />
    </div>
  ),
}
