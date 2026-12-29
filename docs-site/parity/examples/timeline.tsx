import { Timeline } from '@refraction-ui/react-timeline'
import type { Examples } from '../main'

const release = [
  { id: 'plan', title: 'Planned', time: '2 January', description: 'The work was written down and agreed.', status: 'done' as const },
  { id: 'build', title: 'Built', time: '9 January', description: 'Both halves are in place.', status: 'done' as const },
  { id: 'review', title: 'In review', time: '15 January', description: 'Grace Hopper is reading it.', status: 'current' as const },
  { id: 'ship', title: 'Shipping', time: '22 January', status: 'upcoming' as const },
]

const examples: Examples = {
  vertical: () => <Timeline items={release} />,
  horizontal: () => <Timeline items={release} orientation="horizontal" />,
  'horizontal-short': () => <Timeline items={release.slice(1, 3)} orientation="horizontal" />,
  plain: () => (
    <Timeline
      items={[
        { id: 'a', title: 'Account opened' },
        { id: 'b', title: 'First project made' },
        { id: 'c', title: 'First member invited' },
      ]}
    />
  ),
  long: () => (
    <Timeline
      items={[
        {
          id: 'a',
          title: 'A very long title of an event that has to wrap over more than one line on a narrow screen',
          time: 'Thursday 15 January 2026 at a quarter past nine in the morning',
          description: 'A long description that goes on and on, saying what happened, who did it, why it mattered and what is going to happen next.',
          status: 'current',
        },
        { id: 'b', title: 'Short' },
      ]}
    />
  ),
  empty: () => <Timeline items={[]} />,
  rtl: () => (
    <div dir="rtl">
      <Timeline items={release} />
    </div>
  ),
  'rtl-horizontal': () => (
    <div dir="rtl">
      <Timeline items={release} orientation="horizontal" />
    </div>
  ),
}
export default examples
