import { LineChartExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const props = [
  { name: 'series', type: '{ id: string; name: string; color?: string; data: (number | null)[] }[]', description: 'The lines, with one value for each label; `null` leaves a gap. Without a `color` they take `--chart-1` to `--chart-5` in turn.' },
  { name: 'labels', type: 'string[]', description: 'The words along the bottom, one for each value.' },
  { name: 'ariaLabel', type: 'string', description: 'Says what the chart shows, for screen readers. Always give one.' },
  { name: 'height', type: 'number', default: '230', description: 'Height of the plot in pixels, without the legend.' },
  { name: 'width', type: 'number', default: '760', description: 'Width of the first drawing, on the server. In the browser the chart is as wide as the room it has.' },
  { name: 'formatValue', type: '(value: number) => string', default: 'two decimals at most', description: 'Writes a value in the tooltip and for a screen reader.' },
  { name: 'formatTick', type: '(value: number) => string', default: 'formatValue', description: 'Writes a number along the side.' },
  { name: 'area', type: 'boolean', default: 'true for one line', description: 'Fills the area under each line.' },
  { name: 'showLegend', type: 'boolean', default: 'true', description: 'Shows the names of the lines under the chart.' },
  { name: 'noValueLabel', type: 'string', default: "'—'", description: 'Stands for a value that is missing, in the tooltip and for a screen reader.' },
  { name: 'className', type: 'string', description: 'Classes for the element around the chart.' },
]

const usageCode = `import { LineChart } from '@refraction-ui/react'

export function Growth() {
  return (
    <LineChart
      ariaLabel="Visitors and sign-ups by month, in thousands"
      labels={['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']}
      series={[
        { id: 'visitors', name: 'Visitors', data: [30, 34, 29, 41, 45, 50] },
        { id: 'signups', name: 'Sign-ups', data: [8, 9, 7, 12, 14, 15] },
      ]}
      formatValue={(value) => \`\${value}k\`}
    />
  )
}`

const astroUsageCode = `---
import { LineChart } from '@refraction-ui/astro'
---

<LineChart
  ariaLabel="Visitors and sign-ups by month, in thousands"
  labels={['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']}
  series={[
    { id: 'visitors', name: 'Visitors', data: [30, 34, 29, 41, 45, 50] },
    { id: 'signups', name: 'Sign-ups', data: [8, 9, 7, 12, 14, 15] },
  ]}
  formatValue={(value) => \`\${value}k\`}
/>`

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const brandCode = `/* The lines take the theme's --chart-1 to --chart-5. */
.revenue {
  --chart-1: 262 60% 55%;
  --rfr-line-chart-line-width: 3px;
  --rfr-line-chart-area-opacity: 0.3;
  --rfr-line-chart-grid-border: hsl(262 60% 55% / 0.15);
  --rfr-line-chart-tooltip-radius: 0px;
}`

export default function LineChartPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Line Chart</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows how numbers change over time, one line for each thing you count. Point at the chart to read the values
          of a month, or focus it and use the arrow keys. Escape puts them away.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Visitors and sign-ups</h2>
        <p className="text-sm text-muted-foreground">
          All lines share one scale, so you can compare them.
        </p>
        <LineChartExamples section="multi" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One line</h2>
        <p className="text-sm text-muted-foreground">
          A single line gets a soft fill under it. <code className={code}>area</code> turns the fill on or off.
        </p>
        <LineChartExamples section="single" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own numbers</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>formatValue</code> writes the values in the tooltip and{' '}
          <code className={code}>formatTick</code> the numbers along the side.
        </p>
        <LineChartExamples section="formatted" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Missing values</h2>
        <p className="text-sm text-muted-foreground">
          A <code className={code}>null</code> leaves a gap in the line, and{' '}
          <code className={code}>noValueLabel</code> says so in the tooltip.
        </p>
        <LineChartExamples section="missing" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on the chart or on anything around it. Whatever you leave out follows the theme;{' '}
          <code className={code}>lineChartTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={props} />
      </section>
    </div>
  )
}
