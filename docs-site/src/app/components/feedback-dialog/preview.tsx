import type * as React from 'react'
import { FeedbackDialog } from '@refraction-ui/react-feedback-dialog'

/** What the components page shows for Feedback Dialog: the dialog in place, so nothing covers the page. */
export default function Preview() {
  return (
    <div
      style={
        {
          '--rfr-dialog-padding-x': '1.25rem',
          '--rfr-dialog-padding-y': '1rem',
          '--rfr-dialog-gap': '0.75rem',
          '--rfr-feedback-dialog-comment-height': '2.5rem',
          '--rfr-feedback-dialog-field-gap': '0.5rem',
          '--rfr-input-height': '2rem',
          '--rfr-button-height': '2rem',
        } as React.CSSProperties
      }
    >
      <FeedbackDialog open withOverlay={false} className="static! w-72! max-w-full! translate-none! [&>:last-child]:flex-row! [&>:last-child]:justify-end!" />
    </div>
  )
}
