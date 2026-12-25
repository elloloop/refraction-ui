import type * as React from 'react'
import { SandboxFrame } from '@refraction-ui/react-sandbox-frame'

const html = `<p><strong>Your trip is booked</strong></p>
<p>Friday 14 March, 09:40, platform 6. <a href="https://example.com/trip">See the ticket</a></p>
<p>Seats 11 and 12, by the window.</p>`

/** What the components page shows for SandboxFrame. */
export default function Preview() {
  return (
    <div
      className="w-full max-w-72"
      style={{ '--rfr-sandbox-frame-font-size': '0.875rem' } as React.CSSProperties}
    >
      {/* Only with scripts can the frame tell how high the message is, and be just as high. */}
      <SandboxFrame title="Booking message" html={html} allowScripts maxHeight={200} />
    </div>
  )
}
