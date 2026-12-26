'use client'
import { SlideViewer } from '@refraction-ui/react-slide-viewer'
import { deck } from './sample-deck'

interface SlideViewerExamplesProps { section: 'basic' }
export function SlideViewerExamples({ section }: SlideViewerExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
        <div className="mx-auto h-80 max-w-lg">
          <SlideViewer slides={deck} />
        </div>
      </div>
    )
  }
  return null
}
