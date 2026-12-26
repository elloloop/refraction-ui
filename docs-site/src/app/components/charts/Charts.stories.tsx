import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Chart,
  Bars,
  Line,
  Circles,
  Gradient,
  Histogram,
  PieChart,
  ScatterPlot,
  XAxis,
  YAxis,
} from '@refraction-ui/react-charts'

const meta: Meta<typeof Chart> = {
  title: 'Data Display/Charts',
  component: Chart,
}
export default meta

type Story = StoryObj<typeof Chart>

const revenue = [
  { month: 'Jan', value: 32 },
  { month: 'Feb', value: 48 },
  { month: 'Mar', value: 41 },
  { month: 'Apr', value: 64 },
  { month: 'May', value: 58 },
  { month: 'Jun', value: 76 },
]

const series = [
  { x: 0, y: 12 },
  { x: 1, y: 28 },
  { x: 2, y: 22 },
  { x: 3, y: 40 },
  { x: 4, y: 34 },
  { x: 5, y: 52 },
]

const traffic = [
  { source: 'Direct', visits: 420 },
  { source: 'Search', visits: 310 },
  { source: 'Social', visits: 180 },
  { source: 'Email', visits: 90 },
]

export const BarsChart: StoryObj<any> = {
  render: () => (
    <div className="text-primary">
      <Chart width={520} height={280} margin={{ top: 16, right: 16, bottom: 32, left: 32 }}>
        <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} fill="currentColor" />
      </Chart>
    </div>
  ),
}

export const LineChart: StoryObj<any> = {
  render: () => (
    <div className="text-primary">
      <Chart width={520} height={280} margin={{ top: 16, right: 16, bottom: 32, left: 32 }}>
        <Line data={series} x={(d) => d.x} y={(d) => d.y} stroke="currentColor" strokeWidth={2} />
        <Circles data={series} cx={(d) => d.x} cy={(d) => d.y} r={4} fill="currentColor" />
      </Chart>
    </div>
  ),
}

export const Pie: StoryObj<any> = {
  render: () => (
    <PieChart data={traffic} value={(d) => d.visits} width={280} height={280} />
  ),
}

const margin = { top: 16, right: 16, bottom: 32, left: 40 }
const plot = { width: 424, height: 192 }
const spread = [2, 3, 3, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 7, 7, 8, 9, 11, 12, 15]
const people = Array.from({ length: 24 }, (_, i) => ({ x: (i * 37) % 50, y: 20 + ((i * 53) % 61) }))
const balance = [12, -8, 20, 5, -16].map((value, i) => ({ month: `M${i + 1}`, value }))
const change = [-10, 14, 26, 8, -18, 6].map((y, x) => ({ x, y }))
const many = Array.from({ length: 30 }, (_, i) => ({ month: `Day ${i + 1}`, value: 20 + ((i * 17) % 40) }))

function Case({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <figure>
      <figcaption className="mb-2 text-sm text-muted-foreground">{title}</figcaption>
      {children}
    </figure>
  )
}

function Revenue() {
  return (
    <Chart width={480} height={240} margin={margin} aria-label="Revenue by month">
      <YAxis ticks={[0, 20, 40, 60, 80]} scale={(v) => plot.height * (1 - Number(v) / 80)} tickSize={-plot.width} />
      <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} yDomain={[0, 80]} />
    </Chart>
  )
}

function SignUps() {
  return (
    <Chart width={480} height={240} margin={margin} aria-label="Sign-ups by week">
      <YAxis
        ticks={[0, 20, 40, 60]}
        scale={(v) => plot.height * (1 - Number(v) / 60)}
        tickSize={-plot.width}
      />
      <XAxis ticks={[0, 1, 2, 3, 4, 5]} scale={(x) => (Number(x) / 5) * plot.width} height={plot.height} />
      <Line data={series} x={(d) => d.x} y={(d) => d.y} yDomain={[0, 60]} />
      <Circles data={series} cx={(d) => d.x} cy={(d) => d.y} yDomain={[0, 60]} />
    </Chart>
  )
}

export const Everything: StoryObj<any> = {
  render: () => (
    <div className="grid grid-cols-2 gap-8">
      <Case title="Bars with axes">
        <Revenue />
      </Case>
      <Case title="Line and points">
        <SignUps />
      </Case>
      <Case title="Above and below zero">
        <Chart width={480} height={160} margin={margin}>
          <Bars data={balance} x={(d) => d.month} y={(d) => d.value} />
        </Chart>
      </Case>
      <Case title="Thirty bars, own colour">
        <Chart width={480} height={160} margin={margin}>
          <Bars data={many} x={(d) => d.month} y={(d) => d.value} fill="hsl(var(--chart-2))" />
        </Chart>
      </Case>
      <Case title="8px between bars, a colour for the last">
        <Chart width={480} height={160} margin={margin}>
          <Bars
            data={revenue}
            x={(d) => d.month}
            y={(d) => d.value}
            barSpacing={8}
            fill={(_, i) => (i === revenue.length - 1 ? undefined : 'hsl(var(--muted-foreground))')}
          />
        </Chart>
      </Case>
      <Case title="Area of a line that begins later">
        <Chart width={480} height={160} margin={margin}>
          <Line data={series.slice(1)} x={(d) => d.x} y={(d) => d.y} xDomain={[0, 5]} yDomain={[0, 60]} area />
          <Circles data={series.slice(1)} cx={(d) => d.x} cy={(d) => d.y} xDomain={[0, 5]} yDomain={[0, 60]} />
        </Chart>
      </Case>
      <Case title="Area above and below zero">
        <Chart width={480} height={160} margin={margin}>
          <Line data={change} x={(d) => d.x} y={(d) => d.y} stroke="hsl(var(--chart-3))" area />
        </Chart>
      </Case>
      <Case title="Filled with a gradient">
        <Chart width={480} height={160} margin={margin}>
          <Gradient id="charts-story-gradient" from="hsl(var(--chart-5))" to="hsl(var(--chart-1))" />
          <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} fill="url(#charts-story-gradient)" />
        </Chart>
      </Case>
      <Case title="One bar, one point">
        <div className="flex gap-4">
          <Chart width={230} height={160} margin={margin}>
            <Bars data={revenue.slice(0, 1)} x={(d) => d.month} y={(d) => d.value} />
          </Chart>
          <Chart width={230} height={160} margin={margin}>
            <Circles data={series.slice(0, 1)} cx={(d) => d.x} cy={(d) => d.y} />
          </Chart>
        </div>
      </Case>
      <Case title="Histogram">
        <Histogram data={spread} width={480} height={240} margin={margin} aria-label="Days to first reply" />
      </Case>
      <Case title="Scatter plot">
        <ScatterPlot data={people} x={(d) => d.x} y={(d) => d.y} width={480} height={240} margin={margin} />
      </Case>
      <Case title="Histogram: every value the same, no values">
        <div className="flex gap-4">
          <Histogram data={[4, 4, 4]} width={230} height={160} margin={margin} />
          <Histogram data={[]} width={230} height={160} margin={margin} />
        </div>
      </Case>
      <Case title="Scatter plot: one point, no points">
        <div className="flex gap-4">
          <ScatterPlot data={people.slice(3, 4)} x={(d) => d.x} y={(d) => d.y} width={230} height={160} margin={margin} />
          <ScatterPlot data={[]} x={() => 0} y={() => 0} width={230} height={160} margin={margin} />
        </div>
      </Case>
      <Case title="Pie: four slices, twelve, thin ones">
        <div className="flex gap-4">
          <PieChart data={traffic} value={(d) => d.visits} width={150} height={150} />
          <PieChart data={Array(12).fill(1)} value={(d) => d} width={150} height={150} />
          <PieChart data={[60, 30, 1, 0.5, 0.2]} value={(d) => d} width={150} height={150} />
        </div>
      </Case>
      <Case title="Pie: one value, own colours, nothing">
        <div className="flex gap-4">
          <PieChart data={[1]} value={(d) => d} width={150} height={150} />
          <PieChart data={[2, 1]} value={(d) => d} colors={['hsl(var(--success))', 'hsl(var(--muted))']} width={150} height={150} />
          <PieChart data={[0, 0]} value={(d) => d} width={150} height={150} />
        </div>
      </Case>
      <Case title="Ring: four slices, one value, nothing">
        <div className="flex gap-4">
          <PieChart data={traffic} value={(d) => d.visits} width={150} height={150} holeRadius={40} />
          <PieChart data={[1]} value={(d) => d} width={150} height={150} holeRadius={40} />
          <PieChart data={[]} value={Number} width={150} height={150} holeRadius={40} />
        </div>
      </Case>
      <Case title="Scatter plot: a colour of their own for some">
        <ScatterPlot
          data={people}
          x={(d) => d.x}
          y={(d) => d.y}
          fill={(d) => (d.y > 60 ? 'hsl(var(--chart-2))' : undefined)}
          width={480}
          height={160}
          margin={margin}
        />
      </Case>
    </div>
  ),
}

/** On a phone: text keeps its size, and names and numbers without room are left out. */
export const Narrow: StoryObj<any> = {
  render: () => (
    <div className="grid w-64 gap-8">
      <Revenue />
      <SignUps />
      <Chart width={480} height={160} margin={margin} aria-label="Visits by day">
        <Bars data={many} x={(d) => d.month} y={(d) => d.value} />
      </Chart>
      <Histogram data={spread} width={480} height={240} margin={margin} aria-label="Days to first reply" />
      <ScatterPlot data={people} x={(d) => d.x} y={(d) => d.y} width={480} height={240} margin={margin} aria-label="People" />
    </div>
  ),
}

export const Branded: StoryObj<any> = {
  render: () => (
    <div
      className="flex flex-wrap items-center gap-8"
      style={
        {
          '--chart-1': 'var(--chart-4)',
          '--chart-2': 'var(--chart-5)',
          '--rfr-charts-axis-fg': 'hsl(var(--foreground))',
          '--rfr-charts-axis-font-size': '0.8125rem',
          '--rfr-charts-grid-border': 'hsl(var(--chart-4) / 0.2)',
          '--rfr-charts-axis-border': 'hsl(var(--chart-4))',
          '--rfr-charts-bar-radius': '12px',
          '--rfr-charts-line-width': '3px',
          '--rfr-charts-area-opacity': '0.35',
        } as React.CSSProperties
      }
    >
      <Revenue />
      <SignUps />
      <Chart width={480} height={160} margin={margin} aria-label="Change by week">
        <Line data={series} x={(d) => d.x} y={(d) => d.y} yDomain={[0, 60]} area />
      </Chart>
      <PieChart data={traffic.slice(0, 3)} value={(d) => d.visits} width={200} height={200} />
    </div>
  ),
}
