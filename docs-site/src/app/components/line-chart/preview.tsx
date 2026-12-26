import { LineChart } from '@refraction-ui/react-line-chart'

/** What the components page shows for LineChart. */
export default function Preview() {
  return (
    <div className="w-full max-w-[17.5rem]">
      <LineChart
        ariaLabel="Visitors and sign-ups by month"
        labels={['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']}
        height={140}
        width={260}
        series={[
          { id: 'visitors', name: 'Visitors', data: [30, 34, 29, 41, 50, 58] },
          { id: 'signups', name: 'Sign-ups', data: [8, 12, 11, 18, 21, 27] },
        ]}
      />
    </div>
  )
}
