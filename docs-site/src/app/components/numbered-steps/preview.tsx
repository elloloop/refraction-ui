import type * as React from 'react'
import { NumberedSteps } from '@refraction-ui/react-numbered-steps'

const items = [
  { title: 'Draw the route', body: 'Drop pins on the map, in any order.' },
  { title: 'Invite the others', body: 'They see the map and move the pins.' },
  { title: 'Go', body: 'It works on the phone, without a signal.' },
]

const look = { '--rfr-numbered-steps-min-width': '8rem', '--rfr-numbered-steps-gap': '0.75rem', '--rfr-numbered-steps-padding': '1rem' } as React.CSSProperties

/** What the components page shows for Numbered Steps. */
export default function Preview() {
  return (
    <div className="w-full">
      <NumberedSteps className="hidden @md:grid" style={look} items={items} />
      <NumberedSteps className="@md:hidden" style={look} items={items.slice(0, 2)} />
    </div>
  )
}
