import { StatGrid } from '@refraction-ui/react-stat-grid'

const items = [
  { value: '128', label: 'Members', description: '12 joined this week', tone: 'positive' as const },
  { value: '3', label: 'Overdue', tone: 'negative' as const },
  { value: '64%', label: 'Done' },
]

export const plain = <StatGrid items={items} />

export const cards = <StatGrid items={items} columns={3} variant="card" layout="label-first" />
