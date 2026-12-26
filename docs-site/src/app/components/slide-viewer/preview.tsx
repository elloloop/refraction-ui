import type * as React from 'react'
import { SlideViewer } from '@refraction-ui/react-slide-viewer'

/** What the components page shows for SlideViewer. */
export default function Preview() {
  return (
    <div
      className="w-full max-w-72"
      style={{
        '--rfr-slide-viewer-padding-x': '0.875rem',
        '--rfr-slide-viewer-padding-y': '0.75rem',
        '--rfr-slide-viewer-bar-padding-y': '0.5rem',
        '--rfr-slide-viewer-font-size': '0.875rem',
        '--rfr-button-height': '1.875rem',
        '--rfr-button-padding-x': '0.75rem',
      } as React.CSSProperties}
    >
      <SlideViewer
        initialSlide={1}
        slides={[
          { id: '1', type: 'intro', content: 'Photosynthesis' },
          { id: '2', type: 'lesson', content: 'A leaf catches light first, then builds sugar.' },
          { id: '3', type: 'quiz', content: 'Which gas does it give off?' },
          { id: '4', type: 'summary', content: 'Sugar stays, oxygen leaves.' },
        ]}
      />
    </div>
  )
}
