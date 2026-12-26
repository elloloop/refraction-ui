import { LineChart } from '@refraction-ui/react-line-chart'

const labels = ['Mon', 'Tue', 'Wed']

export const area = (
  <LineChart ariaLabel="Orders by day" labels={labels} showLegend={false} series={[{ id: 'orders', name: 'Orders', data: [1200, 900, 2400] }]} />
)

export const belowZero = (
  <LineChart ariaLabel="Balance by day" labels={labels} area={false} series={[{ id: 'balance', name: 'Balance', color: 'teal', data: [-20, 10, 35] }]} />
)

export const onePoint = <LineChart ariaLabel="Orders today" labels={['Mon']} series={[{ id: 'orders', name: 'Orders', data: [12] }]} />
