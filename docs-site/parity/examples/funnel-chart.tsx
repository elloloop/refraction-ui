import { FunnelChart } from '@refraction-ui/react-funnel-chart'
import type { Examples } from '../main'

const signUp = [
  { id: 'visit', label: 'Visited the page', value: 12400 },
  { id: 'start', label: 'Started to sign up', value: 5300 },
  { id: 'verify', label: 'Verified the address', value: 3900 },
  { id: 'pay', label: 'Paid', value: 820 },
]

const examples: Examples = {
  basic: () => <FunnelChart steps={signUp} />,
  described: () => (
    <FunnelChart
      steps={[
        { id: 'read', label: 'Read the guide', description: 'Opened the first page', value: 900 },
        { id: 'try', label: 'Tried an example', description: 'Ran at least one example in the browser', value: 450 },
        { id: 'ask', label: 'Asked a question', value: 45 },
      ]}
    />
  ),
  formatted: () => (
    <FunnelChart
      steps={signUp}
      formatValue={(n) => `${n} people`}
      formatPercent={(n) => `${Math.round(n)} pct`}
      shareLabel={(share) => `${share} of everyone`}
      conversionLabel={(percent) => `${percent} carried on`}
      droppedLabel={(count) => `${count} left`}
    />
  ),
  gained: () => (
    <FunnelChart
      steps={[
        { id: 'invite', label: 'Invitations sent', value: 40 },
        { id: 'join', label: 'People who joined', value: 65 },
        { id: 'stay', label: 'Still active', value: 65 },
      ]}
    />
  ),
  tiny: () => (
    <FunnelChart
      steps={[
        { id: 'all', label: 'Everyone', value: 1000000 },
        { id: 'few', label: 'A very few', value: 3 },
        { id: 'none', label: 'Nobody', value: 0 },
        { id: 'after', label: 'After nobody', value: 0 },
      ]}
    />
  ),
  long: () => (
    <FunnelChart
      steps={[
        { id: 'a', label: 'Opened the invitation that Grace Hopper sent to the whole engineering group last spring', value: 1234567 },
        { id: 'b', label: 'Answered', description: 'A long description that has to wrap onto a second line on a narrow screen', value: 7 },
      ]}
    />
  ),
  empty: () => <FunnelChart steps={[]} />,
  rtl: () => (
    <div dir="rtl">
      <FunnelChart steps={signUp} />
    </div>
  ),
}

export default examples
