import * as React from 'react'
import { LineChart } from '@refraction-ui/react-line-chart'
import type { LineChartProps } from '@refraction-ui/react-line-chart'
import { LineChartExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Data Display/LineChart' }
export default meta

export const Single = { render: () => <LineChartExamples section="single" /> }
export const Multi = { render: () => <LineChartExamples section="multi" /> }
export const Formatted = { render: () => <LineChartExamples section="formatted" /> }
export const Missing = { render: () => <LineChartExamples section="missing" /> }

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const visitors = { id: 'visitors', name: 'Visitors', data: [30, 34, 29, 41, 45, 50, 48, 57, 61, 58, 66, 72] }
const signups = { id: 'signups', name: 'Sign-ups', data: [8, 9, 7, 12, 14, 15, 13, 18, 19, 17, 22, 25] }

/** Opens the tooltip as a pointer over the month at `at` would. */
function Pointed({ at, ...props }: LineChartProps & { at: number }) {
  const ref = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    ref.current?.querySelector(`[data-index="${at}"]`)?.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }))
  }, [at])
  return <LineChart ref={ref} {...props} />
}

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
      <Case title="Values shown on the left">
        <Pointed at={2} ariaLabel="Visitors and sign-ups" labels={months} series={[visitors, signups]} />
      </Case>
      <Case title="On the right edge">
        <Pointed at={11} ariaLabel="Visitors" labels={months} series={[visitors]} />
      </Case>
      <Case title="Five series, filled">
        <LineChart
          ariaLabel="Five regions"
          area
          labels={months}
          series={['North', 'East', 'South', 'West', 'A region with quite a long name'].map((name, i) => ({
            id: name,
            name,
            data: visitors.data.map((v) => v * (1 - i * 0.18)),
          }))}
        />
      </Case>
      <Case title="Below zero, with long numbers and labels">
        <LineChart
          ariaLabel="Balance by month"
          labels={['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September']}
          series={[{ id: 'balance', name: 'Balance', data: [4200, 1800, -900, -2600, -1200, 800, 2400, 5100, 6400] }]}
          formatTick={(v) => v.toLocaleString('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 })}
        />
      </Case>
      <Case title="Gaps, a value alone, and only below zero">
        <div className="grid grid-cols-2 gap-4">
          <Pointed
            at={3}
            ariaLabel="With gaps"
            height={160}
            labels={months.slice(0, 7)}
            noValueLabel="not counted"
            series={[{ id: 'a', name: 'Counted', data: [4, 6, null, null, 5, null, 7] }]}
          />
          <LineChart
            ariaLabel="Below zero"
            height={160}
            labels={months.slice(0, 7)}
            series={[{ id: 'a', name: 'Below zero', data: [-4, -6, -3, -8, -7, -2, -5] }]}
          />
        </div>
      </Case>
      <Case title="In 240 px">
        <div className="w-60">
          <Pointed at={6} ariaLabel="Visitors and sign-ups" labels={months} height={160} series={[visitors, signups]} />
        </div>
      </Case>
      <Case title="One value, shorter series, no values, zeros">
        <div className="grid grid-cols-2 gap-4">
          <LineChart ariaLabel="One value" height={120} labels={['Jan']} series={[{ id: 'a', name: 'One value', data: [4] }]} />
          <LineChart
            ariaLabel="Shorter series"
            height={120}
            labels={['Jan', 'Feb', 'Mar']}
            series={[
              { id: 'a', name: 'All', data: [4, 6, 5] },
              { id: 'b', name: 'Until now', data: [2, 3] },
            ]}
          />
          <LineChart ariaLabel="No values" height={120} labels={['Jan', 'Feb', 'Mar']} series={[]} />
          <LineChart
            ariaLabel="Zeros"
            height={120}
            labels={['Jan', 'Feb', 'Mar']}
            series={[{ id: 'a', name: 'Zeros', data: [0, 0, 0] }]}
          />
        </div>
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="max-w-2xl"
      style={
        {
          '--chart-1': 'var(--tertiary)',
          '--chart-2': 'var(--primary)',
          '--rfr-line-chart-line-width': '3px',
          '--rfr-line-chart-area-opacity': '0.3',
          '--rfr-line-chart-marker-border-width': '3px',
          '--rfr-line-chart-axis-fg': 'hsl(var(--foreground))',
          '--rfr-line-chart-axis-font-size': '0.8125rem',
          '--rfr-line-chart-grid-border': 'hsl(var(--primary) / 0.15)',
          '--rfr-line-chart-crosshair-border': 'hsl(var(--primary))',
          '--rfr-line-chart-tooltip-bg': 'hsl(var(--foreground))',
          '--rfr-line-chart-tooltip-border': 'hsl(var(--foreground))',
          '--rfr-line-chart-tooltip-fg': 'hsl(var(--background))',
          '--rfr-line-chart-tooltip-name-fg': 'hsl(var(--background))',
          '--rfr-line-chart-tooltip-radius': '0px',
          '--rfr-line-chart-tooltip-shadow': 'none',
          '--rfr-line-chart-tooltip-padding-x': '1rem',
          '--rfr-line-chart-legend-font-size': '0.875rem',
        } as React.CSSProperties
      }
    >
      <Pointed at={4} area ariaLabel="Visitors and sign-ups" labels={months} series={[visitors]} />
    </div>
  ),
}
