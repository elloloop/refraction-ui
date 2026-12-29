import { LineChart } from '@refraction-ui/react-line-chart'
import type { Examples } from '../main'

const days = Array.from({ length: 30 }, (_, i) => `${i + 1} June`)
const wave = days.map((_, i) => 40 + ((i * 17) % 23))
const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']
const names = ['North', 'South', 'East', 'West', 'Central', 'Overseas']
const money = (n: number) => `$${n.toLocaleString('en-US')}`

const examples: Examples = {
  many: () => <LineChart ariaLabel="Orders each day" labels={days} series={[{ id: 'orders', name: 'Orders', data: wave }]} />,
  money: () => (
    <LineChart
      ariaLabel="Sales"
      labels={months}
      series={[{ id: 'sales', name: 'Sales', data: [1250000, 1480000, 1320000, 1900000, 2100000, 2450000] }]}
      formatValue={money}
      formatTick={(n) => `$${n / 1000000}M`}
    />
  ),
  negative: () => (
    <LineChart ariaLabel="Balance" labels={months} series={[{ id: 'b', name: 'Balance', data: [-12, -4, 6, 2, -8, 15] }]} area />
  ),
  gaps: () => (
    <LineChart
      ariaLabel="Readings"
      labels={months}
      series={[
        { id: 'a', name: 'Sensor A', data: [3, 5, null, 6, null, 9] },
        { id: 'b', name: 'Sensor B', data: [null, 2, 4, 3, 5, null] },
      ]}
      noValueLabel="none"
    />
  ),
  colours: () => (
    <LineChart
      ariaLabel="Sales by region"
      labels={months}
      series={names.map((name, s) => ({ id: name, name: `${name} region`, data: months.map((_, i) => 10 + s * 7 + ((i * (s + 3)) % 5)) }))}
      height={300}
    />
  ),
  bare: () => (
    <LineChart
      ariaLabel="Visits"
      labels={months}
      series={[{ id: 'v', name: 'Visits', color: 'hsl(var(--destructive))', data: [5, 9, 7, 12, 10, 14] }]}
      showLegend={false}
      height={140}
    />
  ),
  single: () => <LineChart ariaLabel="One reading" labels={['Today']} series={[{ id: 'a', name: 'Reading', data: [7] }]} />,
  empty: () => <LineChart ariaLabel="Nothing yet" labels={[]} series={[]} />,
}

export default examples
