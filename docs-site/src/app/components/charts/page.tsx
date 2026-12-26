import { ChartsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const chartProps = [
  {
    name: 'width',
    type: 'number',
    default: '600',
    description:
      'Width of the drawing in pixels, margins included. In a narrower container the plot is narrower: text keeps its size, and names and numbers without room are left out.',
  },
  {
    name: 'height',
    type: 'number',
    default: '400',
    description: 'Height of the drawing in pixels, margins included.',
  },
  {
    name: 'margin',
    type: 'Partial<Margin>',
    default: '{ top: 40, right: 30, bottom: 40, left: 75 }',
    description: 'Room around the plot for the axes and their labels.',
  },
  {
    name: 'children',
    type: 'ReactNode',
    description: 'The parts of the chart, drawn in this order: axes first, so that the marks lie over the gridlines.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description:
      'What the chart shows, in words. With it the chart is one image to a screen reader, described by its values, and the arrow keys go through them.',
  },
]

const seriesProps = [
  {
    name: 'data',
    type: 'T[]',
    description: 'What to draw, in this order.',
  },
  {
    name: 'x, y',
    type: '(d: T) => string | number, (d: T) => number',
    description: 'For `Bars` and `Line`: where an entry stands and how high. `x` is a name for `Bars`, which stands under the bar, and a number for `Line`.',
  },
  {
    name: 'cx, cy, r',
    type: '(d: T) => number, (d: T) => number, number',
    default: '4 for r',
    description: 'For `Circles`: where a point stands, how high, and its radius.',
  },
  {
    name: 'xDomain',
    type: '[number, number]',
    default: 'the least and greatest value of the data',
    description:
      'For `Line` and `Circles`: the values at the start and the end of the plot. Set it where the data covers only a part of the axis, and to the same for every series of a chart.',
  },
  {
    name: 'yDomain',
    type: '[number, number]',
    default: 'the least and greatest value of the data',
    description:
      'The values at the bottom and the top of the plot. Set it to end the axis on a round number, and give every series of a chart the same one. For `Bars` it always holds zero.',
  },
  {
    name: 'fill',
    type: 'string | ((d: T, index: number) => string | undefined)',
    default: "'hsl(var(--chart-1))'",
    description:
      'For `Bars` and `Circles`: color of the marks. Any CSS color; `currentColor` takes the color of the text around the chart. A function gives each mark its own, and one that gets none keeps the default. In Astro, a list with one for each mark.',
  },
  {
    name: 'stroke',
    type: 'string',
    default: "'hsl(var(--chart-1))'",
    description: 'For `Line`: its color, and that of its area.',
  },
  {
    name: 'area',
    type: 'boolean',
    default: 'false',
    description:
      'For `Line`: a light wash between the line and zero, or the end of the plot that is nearest to zero. It needs two points or more.',
  },
  {
    name: 'barSpacing',
    type: 'number',
    default: 'bars take a little less than two thirds of the plot',
    description:
      'For `Bars`: the room between two bars in pixels. A bar is at most 40 pixels wide, and the room is at most as wide as a bar where there are too many for it.',
  },
  {
    name: 'showLabels',
    type: 'boolean',
    default: 'true',
    description:
      'For `Bars`: the names under the bars, as many as fit. An `XAxis` in the chart takes their place, and without a margin under the plot there are none.',
  },
  {
    name: 'name',
    type: 'string',
    description: 'For `Bars` and `Circles`: what the series is of. It is said with its values.',
  },
  {
    name: 'label',
    type: '(d: T) => string',
    default: 'the number of cx',
    description: 'For `Circles`: what a point is the value of. In Astro, `labels` with one for each point.',
  },
  {
    name: 'formatValue',
    type: '(value: number) => string',
    default: 'at most two decimals',
    description: 'For `Bars` and `Circles`: what a value says on hover and to a screen reader.',
  },
  {
    name: 'strokeWidth',
    type: 'number',
    default: '2',
    description: 'For `Line`: its thickness in pixels.',
  },
]

const axisProps = [
  {
    name: 'ticks',
    type: '(number | string)[]',
    description: 'What to write along the axis.',
  },
  {
    name: 'scale',
    type: '(tick: number | string) => number',
    description: 'Where a tick goes, in pixels from the left or the top of the plot.',
  },
  {
    name: 'height',
    type: 'number',
    description: 'For `XAxis`: the height of the plot, under which it goes.',
  },
  {
    name: 'tickSize',
    type: 'number',
    default: '6',
    description: 'Length of the marks beside the ticks. Below zero they run across the plot instead, as gridlines.',
  },
]

const readyMadeProps = [
  {
    name: 'data',
    type: 'T[] | number[]',
    description: 'What to draw. `Histogram` takes the bare numbers and counts them itself.',
  },
  {
    name: 'value',
    type: '(d: T) => number',
    description: 'For `PieChart`: the size of a slice.',
  },
  {
    name: 'x, y',
    type: '(d: T) => number',
    description: 'For `ScatterPlot`: the two values of a point.',
  },
  {
    name: 'label',
    type: '(d: T) => string',
    description:
      'For `PieChart` and `ScatterPlot`: what a slice or a point stands for. It is said with its value. In Astro, `labels` with one for each.',
  },
  {
    name: 'formatValue',
    type: '(value: number) => string',
    default: 'at most two decimals',
    description: 'For `PieChart`: what a value says on hover and to a screen reader.',
  },
  {
    name: 'colors',
    type: 'string[]',
    default: 'the five chart colors of the theme',
    description: 'For `PieChart`: the colors of the slices, in the order of the data.',
  },
  {
    name: 'holeRadius',
    type: 'number',
    default: '0',
    description:
      'For `PieChart`: radius of the hole that makes a ring of the pie, in pixels at its full width. The pie itself ends 10 pixels from the edge of the drawing. Where it is drawn narrower the hole shrinks with it.',
  },
  {
    name: 'fill',
    type: 'string | ((d: T, index: number) => string | undefined)',
    default: "'hsl(var(--chart-1))'",
    description:
      'Color of the marks of `ScatterPlot` and `Histogram`. `ScatterPlot` also takes a function for a color of each point; in Astro, a list with one for each.',
  },
  {
    name: 'r',
    type: 'number',
    default: '4',
    description: 'For `ScatterPlot`: the radius of a point.',
  },
  {
    name: 'bins',
    type: 'number',
    default: '10',
    description: 'For `Histogram`: into how many bars the numbers are put.',
  },
  {
    name: 'width, height',
    type: 'number',
    default: '600 and 400, PieChart 300',
    description: 'Size of the drawing in pixels. It is narrower in a narrower container, and its text keeps its size.',
  },
  {
    name: 'margin',
    type: 'Partial<Margin>',
    description: 'For `ScatterPlot` and `Histogram`: room for the numbers along the axes.',
  },
]

const usageCode = `import { Bars, Chart, YAxis } from '@refraction-ui/react'

const revenue = [
  { month: 'Jan', value: 32 },
  { month: 'Feb', value: 48 },
  { month: 'Mar', value: 41 },
  { month: 'Apr', value: 64 },
]

const margin = { top: 12, right: 8, bottom: 28, left: 32 }
// What the margins leave of 520 by 280
const plot = { width: 480, height: 240 }

export function Revenue() {
  return (
    <Chart width={520} height={280} margin={margin} aria-label="Revenue by month">
      <YAxis
        ticks={[0, 20, 40, 60, 80]}
        scale={(value) => plot.height * (1 - Number(value) / 80)}
        tickSize={-plot.width}
      />
      <Bars
        data={revenue}
        x={(d) => d.month}
        y={(d) => d.value}
        yDomain={[0, 80]}
        formatValue={(value) => \`$\${value},000\`}
      />
    </Chart>
  )
}`

const astroCode = `---
import { Bars, Chart, YAxis } from '@refraction-ui/astro'

const months = ['Jan', 'Feb', 'Mar', 'Apr']
const revenue = [32, 48, 41, 64]

const margin = { top: 12, right: 8, bottom: 28, left: 32 }
// What the margins leave of 520 by 280
const width = 480
const height = 240

const ticks = [0, 20, 40, 60, 80]
---

<Chart width={520} height={280} margin={margin} aria-label="Revenue by month">
  <YAxis ticks={ticks} positions={ticks.map((tick) => height * (1 - tick / 80))} tickSize={-width} />
  <Bars
    labels={months}
    values={revenue}
    yDomain={[0, 80]}
    boundedWidth={width}
    boundedHeight={height}
    formatValue={(value) => \`$\${value},000\`}
  />
</Chart>`

const brandCode = `/* The colors of the data are the theme's --chart-1 to --chart-5. */
.revenue {
  --chart-1: 262 60% 55%;
  --rfr-charts-bar-radius: 12px;
  --rfr-charts-area-opacity: 0.3;
  --rfr-charts-axis-fg: hsl(262 40% 50%);
  --rfr-charts-grid-border: hsl(262 60% 55% / 0.15);
}`

export default function ChartsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Charts</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Bars, lines, points and axes that you put together in a{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">Chart</code>, and three charts that are
          ready to use. All of them are plain SVG in the colors of the theme.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Bar chart</h2>
        <p className="text-sm text-muted-foreground">
          Every bar stands on the zero line with its name under it. The pointer and the arrow keys show the value of a
          bar. An axis whose <code className="text-xs bg-muted px-1 rounded">tickSize</code> is below zero draws
          gridlines.
        </p>
        <ChartsExamples section="bars" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Line chart</h2>
        <p className="text-sm text-muted-foreground">
          One <code className="text-xs bg-muted px-1 rounded">Line</code> for each series, and{' '}
          <code className="text-xs bg-muted px-1 rounded">Circles</code> for its points, which show their values. The
          same{' '}
          <code className="text-xs bg-muted px-1 rounded">yDomain</code> on all of them puts them on one scale, and{' '}
          <code className="text-xs bg-muted px-1 rounded">area</code> gives one a light wash down to zero.
        </p>
        <ChartsExamples section="line" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Pie chart</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">PieChart</code> needs no{' '}
          <code className="text-xs bg-muted px-1 rounded">Chart</code> around it. It takes the chart colors of the theme,
          or your own <code className="text-xs bg-muted px-1 rounded">colors</code>, and a{' '}
          <code className="text-xs bg-muted px-1 rounded">holeRadius</code> makes it a ring. Name the slices in a list
          beside it.
        </p>
        <ChartsExamples section="pie" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Scatter plot and histogram</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">ScatterPlot</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">Histogram</code> need no{' '}
          <code className="text-xs bg-muted px-1 rounded">Chart</code> around them: they work out and draw their own axes.
        </p>
        <ChartsExamples section="ready-made" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on the chart or on anything around it. Whatever you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">chartsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Chart props</h2>
        <PropsTable props={chartProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Bars, Line and Circles props</h2>
        <PropsTable props={seriesProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">XAxis and YAxis props</h2>
        <PropsTable props={axisProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">PieChart, ScatterPlot and Histogram props</h2>
        <PropsTable props={readyMadeProps} />
      </section>
    </div>
  )
}
