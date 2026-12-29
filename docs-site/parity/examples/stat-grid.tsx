import { StatGrid } from '@refraction-ui/react-stat-grid'
import type { Examples } from '../main'

const figures = [
  { value: '10k+', label: 'Students' },
  { value: '$4.2M', label: 'Raised' },
  { value: '99.9%', label: 'Uptime' },
]

const dashboard = [
  { label: 'Revenue', value: '$48.2k', description: '+12% vs last month', tone: 'positive' as const },
  { label: 'Refunds', value: '$1,204', description: '+3% vs last month', tone: 'negative' as const },
  { label: 'Open tickets', value: '37', description: '9 older than a week', tone: 'caution' as const },
  { label: 'Orders', value: '1,284' },
]

const examples: Examples = {
  plain: () => <StatGrid items={figures} />,
  cards: () => <StatGrid variant="card" layout="label-first" columns="auto" items={dashboard} />,
  tones: () => <StatGrid columns={4} items={dashboard} />,
  one: () => <StatGrid items={[{ value: '42', label: 'Answers', description: 'Counted this week' }]} />,
  two: () => <StatGrid variant="card" items={figures.slice(0, 2)} />,
  long: () => (
    <StatGrid
      variant="card"
      items={[
        { value: '1,000,000,000,000,000,000,000', label: 'Instructions carried out by the analytical engine since it started' },
        { value: '7', label: 'Short', description: 'A line that explains at some length how this figure was counted, and from what.' },
        { value: '12', label: 'Teams' },
      ]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <StatGrid variant="card" items={dashboard.slice(0, 3)} />
    </div>
  ),
  empty: () => (
    <div>
      <StatGrid items={[]} />
      <p>Below an empty grid.</p>
    </div>
  ),
}
export default examples
