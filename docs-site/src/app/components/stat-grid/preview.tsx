import { StatGrid } from '@refraction-ui/react-stat-grid'

/** What the components page shows for StatGrid. */
export default function Preview() {
  return (
    <StatGrid
      className="w-72 grid-cols-2"
      variant="card"
      layout="label-first"
      columns={1}
      items={[
        { value: '$48.2k', label: 'Revenue', tone: 'positive', description: '+12% in May' },
        { value: '1,284', label: 'Orders', description: 'Since Monday' },
      ]}
    />
  )
}
