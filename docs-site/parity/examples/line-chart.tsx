import { LineChart } from '@refraction-ui/react-line-chart'
import type { Examples } from '../main'

const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']
const revenue = { id: 'revenue', name: 'Revenue', data: [12, 18, 15, 24, 28, 35] }
const costs = { id: 'costs', name: 'Costs', data: [8, 11, 14, 13, 17, 19] }

const examples: Examples = {
  two: () => <LineChart ariaLabel="Revenue and costs" labels={labels} series={[revenue, costs]} />,
  one: () => <LineChart ariaLabel="Revenue" labels={labels} series={[revenue]} />,
  area: () => <LineChart ariaLabel="Revenue and costs" labels={labels} series={[revenue, costs]} area />,
  rtl: () => (
    <div dir="rtl">
      <LineChart ariaLabel="Revenue and costs" labels={labels} series={[revenue, costs]} />
    </div>
  ),
}

export default examples
