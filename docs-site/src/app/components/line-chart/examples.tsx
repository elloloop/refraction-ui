'use client'

import * as React from 'react'
import { LineChart } from '@refraction-ui/react-line-chart'

interface LineChartExamplesProps {
  section: 'single' | 'multi' | 'formatted' | 'missing'
}

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const revenue = [12, 18, 15, 24, 28, 26, 31, 35, 33, 40, 44, 52]
const visitors = [30, 34, 29, 41, 45, 50, 48, 57, 61, 58, 66, 72]
const signups = [8, 9, 7, 12, 14, 15, 13, 18, 19, 17, 22, 25]

const panel = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6'

export function LineChartExamples({ section }: LineChartExamplesProps) {
  if (section === 'multi') {
    return (
      <div className={panel}>
        <p className="mb-5 text-sm font-medium text-foreground">
          Visitors and sign-ups <span className="font-normal text-muted-foreground">in thousands</span>
        </p>
        <LineChart
          ariaLabel="Visitors and sign-ups by month, in thousands"
          labels={months}
          series={[
            { id: 'visitors', name: 'Visitors', data: visitors },
            { id: 'signups', name: 'Sign-ups', data: signups },
          ]}
          formatValue={(value) => `${value}k`}
        />
      </div>
    )
  }

  if (section === 'single') {
    return (
      <div className={panel}>
        <LineChart
          ariaLabel="Visitors by month, in thousands"
          labels={months}
          series={[{ id: 'visitors', name: 'Visitors', data: visitors }]}
          showLegend={false}
        />
      </div>
    )
  }

  if (section === 'missing') {
    return (
      <div className={panel}>
        <LineChart
          ariaLabel="Visitors by month, in thousands. Nothing was counted in April and May."
          labels={months}
          height={180}
          series={[{ id: 'visitors', name: 'Visitors', data: visitors.map((value, i) => (i === 3 || i === 4 ? null : value)) }]}
          noValueLabel="not counted"
          showLegend={false}
        />
      </div>
    )
  }

  return (
    <div className={panel}>
      <LineChart
        ariaLabel="Revenue by month"
        labels={months}
        height={180}
        series={[{ id: 'revenue', name: 'Revenue', color: 'hsl(var(--chart-2))', data: revenue }]}
        formatValue={(value) => `$${value.toFixed(1)}k`}
        formatTick={(value) => (value === 0 ? '$0' : `$${value}k`)}
        showLegend={false}
      />
    </div>
  )
}
