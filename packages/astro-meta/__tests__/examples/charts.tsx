import { Bars, Chart, Circles, Gradient, Histogram, Line, PieChart, ScatterPlot, XAxis, YAxis } from '@refraction-ui/react-charts'
import { astroOnly, type Pair } from '../to-astro'

const points = [
  { day: 'Mon', hours: 1, visits: 38 },
  { day: 'Tue', hours: 3, visits: 52 },
  { day: 'Wed', hours: 4, visits: 29 },
]
const days = points.map((point) => point.day)
const hours = points.map((point) => point.hours)
const visits = points.map((point) => point.visits)
const ticks = [20, 40, 60]
const margin = { top: 8, right: 0, bottom: 24, left: 24 }
const size = { width: 260, height: 160, margin }
const plot = { boundedWidth: 236, boundedHeight: 128 }
const across = (open: number | string) => ((Number(open) - 1) / 3) * 236
const thousands = (value: number) => `${value},000`
const up = (value: number | string) => 128 - Number(value)

/**
 * A part of an Astro chart does not know the chart around it, and takes no
 * function to read a point: it is given the values and the size of the plot.
 */
const AstroBars = astroOnly('Bars')
const AstroCircles = astroOnly('Circles')
const AstroLine = astroOnly('Line')
const AstroPieChart = astroOnly('PieChart')
const AstroScatterPlot = astroOnly('ScatterPlot')
const AstroXAxis = astroOnly('XAxis')
const AstroYAxis = astroOnly('YAxis')

export default {
  react: (
    <Chart {...size} aria-label="Visits by weekday">
      <YAxis ticks={ticks} scale={up} tickSize={-236} />
      <Bars data={points} x={(point) => point.day} y={(point) => point.visits} name="Visits" formatValue={thousands} />
    </Chart>
  ),
  astro: (
    <Chart {...size} aria-label="Visits by weekday">
      <AstroYAxis ticks={ticks} positions={ticks.map(up)} tickSize={-236} />
      <AstroBars labels={days} values={visits} {...plot} name="Visits" formatValue={thousands} />
    </Chart>
  ),
} satisfies Pair

export const line: Pair = {
  react: (
    <Chart {...size} aria-label="Visits by hours open">
      <Gradient id="visits" from="teal" to="transparent" />
      <Line data={points} x={(point) => point.hours} y={(point) => point.visits} fill="url(#visits)" />
      <Line data={points} x={(point) => point.hours} y={(point) => point.visits} strokeWidth={3} stroke="teal" />
      <Circles data={points} cx={(point) => point.hours} cy={(point) => point.visits} label={(point) => point.day} />
      <XAxis ticks={hours} scale={across} height={128} tickSize={0} />
    </Chart>
  ),
  astro: (
    <Chart {...size} aria-label="Visits by hours open">
      <Gradient id="visits" from="teal" to="transparent" />
      <AstroLine xValues={hours} yValues={visits} {...plot} fill="url(#visits)" />
      <AstroLine xValues={hours} yValues={visits} {...plot} strokeWidth={3} stroke="teal" />
      <AstroCircles xValues={hours} yValues={visits} {...plot} labels={days} />
      <AstroXAxis ticks={hours} positions={hours.map(across)} height={128} tickSize={0} />
    </Chart>
  ),
}

export const pie: Pair = {
  react: <PieChart data={points} value={(point) => point.visits} label={(point) => point.day} aria-label="Visits" />,
  astro: <AstroPieChart values={visits} labels={days} aria-label="Visits" />,
}

export const scatter: Pair = {
  react: <ScatterPlot data={points} x={(point) => point.hours} y={(point) => point.visits} aria-label="Visits by hours open" />,
  astro: <AstroScatterPlot xValues={hours} yValues={visits} aria-label="Visits by hours open" />,
}

export const histogram = <Histogram data={[1, 2, 2, 3, 5, 8, 8, 9]} bins={4} aria-label="Lengths" />
