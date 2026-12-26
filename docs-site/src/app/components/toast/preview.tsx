'use client'

import { Toast } from '@refraction-ui/react-toast'

const still = { duration: 0, createdAt: 0 }
const nothing = () => {}

/** What the components page shows for Toast: good news, bad news, and a way back. */
export default function Preview() {
  return (
    <div className="grid w-full items-start gap-3 @md:grid-cols-2">
      <Toast
        entry={{ ...still, id: 'preview-published', variant: 'success', title: 'Published', message: 'Your changes are live.' }}
        onDismiss={nothing}
      />
      <Toast
        entry={{ ...still, id: 'preview-deleted', variant: 'default', title: 'Draft deleted', message: 'Kept for a week.', action: { label: 'Undo', onClick: nothing } }}
        onDismiss={nothing}
      />
      <div className="hidden @md:contents">
        <Toast
          entry={{ ...still, id: 'preview-refused', variant: 'error', title: 'Card refused', message: 'It has expired.', action: { label: 'Retry', onClick: nothing } }}
          onDismiss={nothing}
        />
        <Toast
          entry={{ ...still, id: 'preview-full', variant: 'warning', title: 'Almost full', message: '1.2 GB are left.' }}
          onDismiss={nothing}
        />
      </div>
    </div>
  )
}
