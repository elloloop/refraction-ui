'use client'

import type { ReactNode } from 'react'
import { Bars, Chart, Circles, Histogram, Line, PieChart, ScatterPlot, XAxis, YAxis } from '@refraction-ui/react-charts'

interface ChartsExamplesProps {
  section: 'bars' | 'line' | 'pie' | 'ready-made'
}

const revenue = [
  { month: 'Jan', value: 32 },
  { month: 'Feb', value: 38 },
  { month: 'Mar', value: 35 },
  { month: 'Apr', value: 44 },
  { month: 'May', value: 41 },
  { month: 'Jun', value: 52 },
  { month: 'Jul', value: 49 },
  { month: 'Aug', value: 46 },
  { month: 'Sep', value: 58 },
  { month: 'Oct', value: 64 },
  { month: 'Nov', value: 61 },
  { month: 'Dec', value: 73 },
]

const toPoints = (values: number[]) => values.map((signUps, i) => ({ week: i + 1, signUps }))
const thisQuarter = toPoints([18, 22, 21, 27, 31, 29, 36, 41, 38, 46, 49, 55])
const lastQuarter = toPoints([12, 15, 19, 18, 22, 25, 23, 28, 27, 31, 30, 34])

const traffic = [
  { source: 'Direct', visits: 420 },
  { source: 'Search', visits: 310 },
  { source: 'Social', visits: 180 },
  { source: 'Email', visits: 90 },
]

const articles = [
  [2, 3.1], [3, 4.4], [4, 3.8], [5, 6.2], [6, 5.4], [7, 7.9], [8, 7.1], [9, 9.6],
  [10, 8.8], [11, 11.9], [12, 10.7], [13, 13.8], [14, 12.6], [16, 15.1], [18, 17.2],
].map(([length, minutes]) => ({ length, minutes }))

const hoursToReply = [1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 5, 5, 6, 6, 7, 8, 9, 10, 12, 13, 16]

const size = { width: 768, height: 300 }
const margin = { top: 12, right: 8, bottom: 28, left: 32 }
const plot = { width: size.width - margin.left - margin.right, height: size.height - margin.top - margin.bottom }

const panel = 'rounded-lg border border-border bg-card p-6'

function Panel({ title, unit, legend, children }: { title: string; unit: string; legend?: ReactNode; children: ReactNode }) {
  return (
    <div className={panel}>
      <div className="mb-5 flex flex-wrap items-baseline justify-between gap-x-6 gap-y-2">
        <p className="text-sm font-semibold text-foreground">
          {title} <span className="ms-1.5 font-normal text-muted-foreground">{unit}</span>
        </p>
        {legend}
      </div>
      {children}
    </div>
  )
}

function Series({ color, children }: { color: string; children: ReactNode }) {
  return (
    <span className="flex items-center gap-2">
      <span aria-hidden="true" className="h-0.5 w-3.5 rounded-full" style={{ background: color }} />
      {children}
    </span>
  )
}

export function ChartsExamples({ section }: ChartsExamplesProps) {
  if (section === 'bars') {
    return (
      <Panel title="Revenue" unit="thousands of dollars">
        <Chart
          {...size}
          margin={margin}
          aria-label="Revenue by month"
        >
          <YAxis
            ticks={[0, 20, 40, 60, 80]}
            scale={(v) => plot.height * (1 - Number(v) / 80)}
            tickSize={-plot.width}
          />
          <Bars
            data={revenue}
            x={(d) => d.month}
            y={(d) => d.value}
            yDomain={[0, 80]}
            formatValue={(value) => `$${value},000`}
          />
        </Chart>
      </Panel>
    )
  }

  if (section === 'line') {
    const lastColor = 'hsl(var(--muted-foreground))'
    return (
      <Panel
        title="Sign-ups"
        unit="by week of the quarter"
        legend={
          <div className="flex gap-5 text-xs text-muted-foreground">
            <Series color="hsl(var(--chart-1))">This quarter</Series>
            <Series color={lastColor}>Last quarter</Series>
          </div>
        }
      >
        <Chart
          {...size}
          margin={{ ...margin, right: 16 }}
          aria-label="Sign-ups by week: from 18 to 55 this quarter, from 12 to 34 in the last one"
        >
          <YAxis
            ticks={[0, 20, 40, 60]}
            scale={(v) => plot.height * (1 - Number(v) / 60)}
            tickSize={8 - plot.width}
          />
          <XAxis
            ticks={thisQuarter.map((d) => d.week)}
            scale={(week) => ((Number(week) - 1) / 11) * (plot.width - 8)}
            height={plot.height}
            tickSize={0}
          />
          <Line data={lastQuarter} x={(d) => d.week} y={(d) => d.signUps} yDomain={[0, 60]} stroke={lastColor} />
          <Line data={thisQuarter} x={(d) => d.week} y={(d) => d.signUps} yDomain={[0, 60]} area />
          <Circles
            data={thisQuarter}
            cx={(d) => d.week}
            cy={(d) => d.signUps}
            yDomain={[0, 60]}
            name="This quarter"
            label={(d) => `Week ${d.week}`}
          />
        </Chart>
      </Panel>
    )
  }

  if (section === 'ready-made') {
    const half = { width: 344, height: 220, margin: { top: 8, right: 12, bottom: 28, left: 28 } }
    return (
      <div className="grid gap-4 sm:grid-cols-2">
        <Panel title="Reading time" unit="minutes, by hundreds of words">
          <ScatterPlot
            {...half}
            data={articles}
            x={(d) => d.length}
            y={(d) => d.minutes}
            aria-label="Reading time by length: the longer the article, the longer it is read"
          />
        </Panel>
        <Panel title="First reply" unit="questions, by hours waited">
          <Histogram {...half} data={hoursToReply} bins={5} aria-label="Hours to the first reply: most questions are answered within 7" />
        </Panel>
      </div>
    )
  }

  return (
    <div className={`${panel} flex flex-wrap items-center justify-center gap-x-16 gap-y-8`}>
      {[0, 70].map((holeRadius) => (
        <PieChart
          key={holeRadius}
          data={traffic}
          value={(d) => d.visits}
          label={(d) => d.source}
          width={240}
          height={240}
          holeRadius={holeRadius}
          aria-label={holeRadius ? 'Visits by source, as a ring' : 'Visits by source'}
        />
      ))}
      <ul className="grid min-w-52 gap-3 text-sm">
        {traffic.map((d, i) => (
          <li key={d.source} className="flex items-center gap-2.5">
            <span
              aria-hidden="true"
              className="size-2.5 rounded-full"
              style={{ background: `hsl(var(--chart-${i + 1}))` }}
            />
            <span className="text-muted-foreground">{d.source}</span>
            <span className="ml-auto font-medium tabular-nums text-foreground">{d.visits}</span>
          </li>
        ))}
      </ul>
    </div>
  )
}
