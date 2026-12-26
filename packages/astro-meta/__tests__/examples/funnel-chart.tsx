import { FunnelChart } from '@refraction-ui/react-funnel-chart'

export default (
  <FunnelChart
    aria-label="From visit to order"
    steps={[
      { id: 'visit', label: 'Visited', description: 'Opened the shop', value: 1200 },
      { id: 'basket', label: 'Filled a basket', value: 300 },
      { id: 'order', label: 'Ordered', value: 0 },
    ]}
  />
)
