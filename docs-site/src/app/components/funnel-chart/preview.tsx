import { FunnelChart } from '@refraction-ui/react-funnel-chart'

/** What the components page shows for FunnelChart. */
export default function Preview() {
  return (
    <FunnelChart
      aria-label="From visit to purchase"
      className="w-full max-w-[17.5rem]"
      steps={[
        { id: 'visit', label: 'Visitors', value: 12400 },
        { id: 'signup', label: 'Sign-ups', value: 5580 },
      ]}
    />
  )
}
