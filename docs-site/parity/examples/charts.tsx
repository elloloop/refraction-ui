import { Bars, Chart, Circles, Histogram, Line, PieChart, ScatterPlot, XAxis, YAxis } from '@refraction-ui/react-charts'
import type { Examples } from '../main'

const revenue = [
  { month: 'Jan', value: 32 },
  { month: 'Feb', value: 38 },
  { month: 'Mar', value: 35 },
  { month: 'Apr', value: 44 },
  { month: 'May', value: 41 },
  { month: 'Jun', value: 52 },
]
const change = [
  { month: 'Jan', value: 12 },
  { month: 'Feb', value: -8 },
  { month: 'Mar', value: 20 },
  { month: 'Apr', value: -15 },
  { month: 'May', value: 6 },
]
const visits = [18, 22, 21, 36, 31, 49].map((count, i) => ({ week: i + 1, count }))
const hours = [1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 5, 5, 6, 6, 7, 8, 9, 10, 12, 13, 16]
const articles = [
  [2, 3.1], [3, 4.4], [4, 3.8], [5, 6.2], [6, 5.4], [8, 7.1], [10, 8.8], [12, 10.7], [14, 12.6], [18, 17.2],
].map(([length, minutes]) => ({ length, minutes }))
const traffic = [
  { source: 'Direct', visits: 420 },
  { source: 'Search', visits: 310 },
  { source: 'Social', visits: 180 },
  { source: 'Email', visits: 90 },
]

const size = { width: 320, height: 240 }
const margin = { top: 16, right: 16, bottom: 36, left: 44 }
const plot = { width: 260, height: 188 }

const examples: Examples = {
  bars: () => (
    <Chart {...size} margin={margin} aria-label="Revenue by month">
      <YAxis ticks={[0, 20, 40, 60]} scale={(v) => plot.height * (1 - Number(v) / 60)} tickSize={-plot.width} />
      <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} yDomain={[0, 60]} name="Revenue" />
    </Chart>
  ),
  plain: () => (
    <Chart {...size} aria-label="Change by month">
      <Bars data={change} x={(d) => d.month} y={(d) => d.value} />
    </Chart>
  ),
  line: () => (
    <Chart {...size} margin={margin} aria-label="Visits by week">
      <YAxis ticks={[0, 20, 40, 60]} scale={(v) => plot.height * (1 - Number(v) / 60)} tickSize={-plot.width} />
      <XAxis ticks={[1, 2, 3, 4, 5, 6]} scale={(v) => ((Number(v) - 1) / 5) * plot.width} height={plot.height} />
      <Line data={visits} x={(d) => d.week} y={(d) => d.count} xDomain={[1, 6]} yDomain={[0, 60]} area />
      <Circles data={visits} cx={(d) => d.week} cy={(d) => d.count} xDomain={[1, 6]} yDomain={[0, 60]} name="Visits" />
    </Chart>
  ),
  histogram: () => <Histogram data={hours} {...size} aria-label="Hours to reply" />,
  scatter: () => (
    <ScatterPlot data={articles} x={(d) => d.length} y={(d) => d.minutes} {...size} aria-label="Reading time" />
  ),
  pie: () => (
    <PieChart data={traffic} value={(d) => d.visits} label={(d) => d.source} width={240} height={240} aria-label="Visits by source" />
  ),
  donut: () => (
    <PieChart data={traffic} value={(d) => d.visits} label={(d) => d.source} holeRadius={60} width={240} height={240} aria-label="Visits by source" />
  ),
  empty: () => (
    <div className="flex flex-col gap-4">
      <Chart width={320} height={160} aria-label="No revenue yet">
        <Bars data={[] as typeof revenue} x={(d) => d.month} y={(d) => d.value} />
      </Chart>
      <PieChart data={[] as typeof traffic} value={(d) => d.visits} width={160} height={160} aria-label="No visits yet" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <Chart {...size} margin={margin} aria-label="Revenue by month">
        <YAxis ticks={[0, 20, 40, 60]} scale={(v) => plot.height * (1 - Number(v) / 60)} tickSize={-plot.width} />
        <Bars data={revenue} x={(d) => d.month} y={(d) => d.value} yDomain={[0, 60]} name="Revenue" />
      </Chart>
    </div>
  ),
}

export default examples
