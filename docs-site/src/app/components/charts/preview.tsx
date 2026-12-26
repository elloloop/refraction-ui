import type { ReactNode } from 'react'
import { Bars, Chart, Circles, Gradient, Line, PieChart, ScatterPlot, XAxis, YAxis } from '@refraction-ui/react-charts'

const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
const visits = [38, 52, 47, 64, 71, 29, 24].map((value, i) => ({ day: days[i], value }))
const plot = { width: 262, height: 116 }

const sources = [
  { name: 'Search', share: 46, colour: 'hsl(var(--chart-1))' },
  { name: 'Social', share: 26, colour: 'hsl(var(--chart-5))' },
  { name: 'Email', share: 17, colour: 'hsl(var(--chart-2))' },
  { name: 'Ads', share: 11, colour: 'hsl(var(--chart-3))' },
]

const orders = [18, 26, 22, 35, 31, 44, 41, 53].map((value, month) => ({ month, value }))
const MONTHS = ['Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct']
const months = ['Mar', 'May', 'Jul', 'Sep']

const reads = [
  [1, 14], [1.5, 22], [2, 19], [2.4, 31], [3, 28], [3.2, 40], [4, 37], [4.4, 52],
  [5, 47], [5.6, 58], [6, 51], [6.3, 69], [7, 64], [7.7, 72], [8, 80],
].map(([length, minutes]) => ({ length, minutes }))

function Panel({ title, figure, className = '', children }: { title: string; figure: string; className?: string; children: ReactNode }) {
  return (
    <div className={`stage-lift rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground ${className}`}>
      <p className="flex items-baseline justify-between gap-3 text-sm font-semibold">
        {title}
        <span className="text-xs font-normal tabular-nums text-muted-foreground">{figure}</span>
      </p>
      <div className="mt-2.5">{children}</div>
    </div>
  )
}

/** What the components page shows for Charts: four kinds, put together from its parts. */
export default function Preview() {
  return (
    <div className="grid w-full gap-3 @md:grid-cols-[1.45fr_1fr]">
      <Panel title="Visits" figure="1,204 this week">
        <Chart width={292} height={148} margin={{ top: 8, right: 0, bottom: 24, left: 30 }} aria-label="Visits by weekday">
          <defs>
            <Gradient id="charts-preview-bars" from="hsl(var(--chart-1))" to="hsl(var(--chart-5))" />
          </defs>
          <YAxis ticks={[20, 40, 60]} scale={(v) => plot.height * (1 - Number(v) / 71)} tickSize={-plot.width} />
          <Bars data={visits} x={(d) => d.day} y={(d) => d.value} fill="url(#charts-preview-bars)" />
        </Chart>
      </Panel>
      <Panel title="Sources" figure="4" className="hidden @md:block">
        <div className="flex h-[9.25rem] items-center gap-3">
          <PieChart
            data={sources}
            value={(d) => d.share}
            label={(d) => d.name}
            formatValue={(share) => `${share}%`}
            width={96}
            height={96}
            colors={sources.map((d) => d.colour)}
            className="shrink-0"
            aria-label="Where visits come from"
          />
          <ul className="grid flex-1 gap-1.5 text-xs">
            {sources.map(({ name, share, colour }) => (
              <li key={name} className="flex items-center gap-1.5">
                <span className="size-2 rounded-full" style={{ background: colour }} />
                {name}
                <span className="ms-auto tabular-nums text-muted-foreground">{share}%</span>
              </li>
            ))}
          </ul>
        </div>
      </Panel>
      <Panel title="Orders" figure="+18%" className="hidden @md:block">
        <Chart width={292} height={126} margin={{ top: 10, right: 8, bottom: 24, left: 8 }} aria-label="Orders by month">
          <Line data={orders} x={(d) => d.month} y={(d) => d.value} stroke="hsl(var(--chart-4))" strokeWidth={2.5} area />
          <Circles
            data={orders}
            cx={(d) => d.month}
            cy={(d) => d.value}
            label={(d) => MONTHS[d.month]}
            r={3.5}
            fill="hsl(var(--chart-4))"
          />
          <XAxis ticks={months} scale={(m) => (months.indexOf(String(m)) * 2 * 276) / 7} height={92} tickSize={0} />
        </Chart>
      </Panel>
      <Panel title="Reading time" figure="15 posts" className="hidden @md:block">
        <ScatterPlot
          data={reads}
          x={(d) => d.length}
          y={(d) => d.minutes}
          width={196}
          height={126}
          margin={{ top: 8, right: 6, bottom: 24, left: 26 }}
          r={4}
          fill="hsl(var(--chart-2))"
          aria-label="Reading time by length"
        />
      </Panel>
    </div>
  )
}
