import type * as React from 'react'
import { Timeline } from '@refraction-ui/react-timeline'

/** What the components page shows for Timeline. */
export default function Preview() {
  return (
    <Timeline
      className="w-full max-w-[13.5rem]"
      style={{ '--rfr-timeline-gap': '1rem' } as React.CSSProperties}
      items={[
        { id: 'packed', title: 'Order packed', time: '11:40 AM', status: 'done' },
        { id: 'transit', title: 'Out for delivery', time: '1:15 PM', status: 'current' },
        { id: 'delivered', title: 'Delivered', time: 'By 5 PM', status: 'upcoming' },
      ]}
    />
  )
}
